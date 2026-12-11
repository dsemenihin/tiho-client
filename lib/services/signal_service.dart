import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:libsignal/libsignal.dart';
import 'package:uuid/uuid.dart';

import '../data/address_lock.dart';
import '../data/database.dart';
import '../data/signal_stores.dart';

/// Базовый HTTP-адрес сервера (тот же, что у аватарок).
const String _kHttpBase = String.fromEnvironment(
  'HTTP_URL',
  defaultValue: 'http://127.0.0.1:8080',
);

/// Тип шифрования в кадре сообщения (поле `enc`).
/// `none` — открытый текст (системные/служебные), `signal` — E2E.
/// `skdm` — служебный кадр с Sender Key Distribution Message для групп
/// (payload — SKDM, зашифрованный 1:1 через `encryptToPayload`).
const String kEncNone = 'none';
const String kEncSignal = 'signal';
const String kEncSkdm = 'skdm';

/// Результат шифрования: байты для поля `payload` и тип сообщения
/// (нужен получателю, чтобы отличить pre-key от обычного Signal-сообщения).
class EncryptedPayload {
  EncryptedPayload({required this.bytes, required this.isPreKey});

  /// Сериализованный шифротекст (base64-кодируется на уровне кадра).
  final Uint8List bytes;

  /// true — PreKeySignalMessage (установка сессии), false — SignalMessage.
  final bool isPreKey;
}

/// Ошибка TOFU: identity key собеседника изменился (новое устройство /
/// переустановка). libsignal отказывается работать со старым ключом, пока
/// пользователь явно не подтвердит новый. UI ловит эту ошибку, показывает
/// диалог с fingerprint и при подтверждении вызывает [SignalService.trustIdentity].
class UntrustedIdentityError implements Exception {
  UntrustedIdentityError(this.remoteName);

  /// Имя (client_id) собеседника, чей ключ изменился.
  final String remoteName;

  @override
  String toString() => 'UntrustedIdentityError($remoteName)';
}

/// Сервис E2E-шифрования поверх libsignal (Шаг 3).
///
/// Инкапсулирует:
/// - инициализацию своей identity-пары (через [ensureSignalIdentity]);
/// - сборку [PreKeyBundle] для публикации на сервере;
/// - шифрование исходящих (с автоматическим X3DH, если сессии ещё нет);
/// - расшифровку входящих (pre-key и обычных Signal-сообщений).
///
/// Все операции с сессией одного адреса сериализуются через [AddressLock],
/// чтобы ratchet не терял шаги при параллельных вызовах.
class SignalService {
  SignalService({
    required AppDatabase db,
    required ProtocolAddress localAddress,
    AddressLock? lock,
    String? httpBase,
  }) : _db = db,
       _localAddress = localAddress,
       _lock = lock ?? AddressLock(),
       _httpBase = httpBase ?? _kHttpBase;

  final AppDatabase _db;
  final ProtocolAddress _localAddress;
  final AddressLock _lock;

  /// База HTTP-запросов (pre-key bundle). Приходит из конфига сервера,
  /// введённого на экране логина; `_kHttpBase` — дефолт для тестов.
  final String _httpBase;

  // Сторы создаются один раз — они stateless, состояние живёт в БД.
  late final DbSessionStore _sessionStore = DbSessionStore(_db);
  late final DbIdentityKeyStore _identityStore = DbIdentityKeyStore(_db);
  late final DbPreKeyStore _preKeyStore = DbPreKeyStore(_db);
  late final DbSignedPreKeyStore _signedPreKeyStore = DbSignedPreKeyStore(_db);
  late final DbKyberPreKeyStore _kyberPreKeyStore = DbKyberPreKeyStore(_db);
  late final DbSenderKeyStore _senderKeyStore = DbSenderKeyStore(_db);

  ProtocolAddress get localAddress => _localAddress;

  /// Гарантирует наличие своей identity-пары и registrationId в БД.
  /// Возвращает identity-пару (генерирует при первом вызове).
  Future<IdentityKeyPair> ensureIdentity() => ensureSignalIdentity(_db);

  /// Собирает [PreKeyBundle] для публикации на сервере.
  ///
  /// Если в БД ещё нет signed/kyber ключей — генерирует и сохраняет их.
  /// Возвращает bundle с публичными ключами (приватные остаются локально).
  ///
  /// ⚠️ Одноразовый EC pre-key в bundle НЕ публикуется (`preKeyId: null`) —
  /// это штатный режим libsignal («no one-time pre-key», X3DH по signed +
  /// kyber). Причина: сервер хранит bundle как статичный blob и не «выдаёт»
  /// ключи по одному, а клиент выводит одноразовый ключ из эксплуатации после
  /// первой расшифровки. Второй PreKey-кадр (SKDM соседу, новое устройство,
  /// повтор после key_request) падал с `invalidKeyIdentifier`, пока не
  /// переопубликуем bundle — а переопубликация троттлится лимитом `keys_put`
  /// (10/мин). Отсюда были «штормы» key_request/SKDM в группах.
  Future<PreKeyBundle> buildPreKeyBundle() async {
    final identity = await ensureIdentity();
    final regId = await _identityStore.getLocalRegistrationId();

    // Подписанный pre-key (стабильный, не ротируется на каждом вызове).
    final signedPreKey = await _ensureSignedPreKey(identity);
    // Kyber (PQXDH) pre-key — last-resort: один и тот же ключ, переиспользуемый
    // разными собеседниками (защита от replay — учёт троек в store).
    final kyberPreKey = await _ensureKyberPreKey(identity);

    return PreKeyBundle(
      registrationId: regId,
      deviceId: _localAddress.deviceId(),
      signedPreKeyId: signedPreKey.id(),
      signedPreKeyPublic: signedPreKey.publicKey().toList(),
      signedPreKeySignature: signedPreKey.signature().toList(),
      identityKey: identity.publicKey.toList(),
      kyberPreKeyId: kyberPreKey.id(),
      kyberPreKeyPublic: kyberPreKey.getPublicKey().serialize().toList(),
      kyberPreKeySignature: kyberPreKey.signature().toList(),
    );
  }

  /// Шифрует [plaintext] для [remoteAddress].
  ///
  /// Если сессии ещё нет — требуется [remoteBundle]: выполняется X3DH
  /// (`processPreKeyBundle`), затем шифрование. Если сессия есть —
  /// [remoteBundle] игнорируется и шифрование идёт сразу.
  ///
  /// Всё выполняется под [AddressLock] для [remoteAddress].
  Future<EncryptedPayload> encrypt(
    ProtocolAddress remoteAddress,
    Uint8List plaintext, {
    PreKeyBundle? remoteBundle,
  }) {
    return _lock.run(remoteAddress, () async {
      final hasSession = await _sessionStore.containsSession(remoteAddress);
      if (!hasSession) {
        if (remoteBundle == null) {
          throw StateError(
            'Нет сессии с ${remoteAddress.name()}:${remoteAddress.deviceId()} '
            'и не передан PreKeyBundle для установки',
          );
        }
        // Своя identity-пара должна существовать до X3DH.
        await ensureIdentity();
        try {
          await SessionBuilder(
            localAddress: _localAddress,
            sessionStore: _sessionStore,
            identityKeyStore: _identityStore,
          ).processPreKeyBundle(remoteAddress, remoteBundle);
        } on LibSignalException catch (e) {
          // Ключ собеседника изменился — TOFU требует подтверждения.
          if (e.code == LibSignalErrorCode.untrustedIdentity) {
            throw UntrustedIdentityError(remoteAddress.name());
          }
          rethrow;
        }
      }

      final cipher = _cipher();
      try {
        final msg = await cipher.encrypt(remoteAddress, plaintext);
        return EncryptedPayload(
          bytes: msg.ciphertext,
          isPreKey: msg.isPreKeyMessage,
        );
      } on LibSignalException catch (e) {
        if (e.code == LibSignalErrorCode.untrustedIdentity) {
          throw UntrustedIdentityError(remoteAddress.name());
        }
        rethrow;
      }
    });
  }

  /// Расшифровывает входящее сообщение от [senderAddress].
  ///
  /// [isPreKey] — тип сообщения из кадра: true — PreKeySignalMessage
  /// (установка сессии), false — обычный SignalMessage.
  ///
  /// ВАЖНО: [senderAddress] — адрес ОТПРАВИТЕЛЯ, не свой.
  /// Всё выполняется под [AddressLock] для [senderAddress].
  Future<Uint8List> decrypt(
    ProtocolAddress senderAddress,
    Uint8List ciphertext, {
    required bool isPreKey,
  }) {
    return _lock.run(senderAddress, () async {
      final msg = CiphertextMessage.fromRaw(
        messageType: isPreKey
            ? CiphertextMessageType.preKey.value
            : CiphertextMessageType.signal.value,
        ciphertext: ciphertext,
      );
      try {
        return await _cipher().decrypt(senderAddress, msg);
      } on LibSignalException catch (e) {
        // Ключ отправителя изменился — TOFU требует подтверждения.
        if (e.code == LibSignalErrorCode.untrustedIdentity) {
          throw UntrustedIdentityError(senderAddress.name());
        }
        rethrow;
      }
    });
  }

  /// Есть ли уже установленная сессия с [remoteAddress].
  Future<bool> hasSession(ProtocolAddress remoteAddress) =>
      _sessionStore.containsSession(remoteAddress);

  /// Сбрасывает сессию с [remoteAddress] (Double Ratchet).
  ///
  /// Нужен для авто-восстановления после рассинхрона: если собеседник
  /// переустановил приложение и потерял свои ключи, наша старая сессия
  /// ссылается на несуществующий у него signed pre-key. После сброса
  /// следующий [encrypt] выполнит X3DH заново по свежему bundle.
  Future<void> deleteSession(ProtocolAddress remoteAddress) {
    return _lock.run(remoteAddress, () async {
      await _sessionStore.deleteSession(remoteAddress);
    });
  }

  // ---------- TOFU: fingerprint и подтверждение смены ключа ----------

  /// Возвращает fingerprint (60 цифр, 12 групп по 5) для пары
  /// «мой ключ ↔ ключ собеседника». null — если ключ собеседника ещё
  /// не сохранён (сессии не было).
  Future<String?> fingerprint(ProtocolAddress remoteAddress) async {
    final remoteKey = await _identityStore.getIdentity(remoteAddress);
    if (remoteKey == null) return null;
    final local = await ensureIdentity();
    final fp = Fingerprint(
      iterations: 5200,
      version: 2,
      localIdentifier: utf8.encode(_localAddress.name()),
      localPublicKey: local.publicKey,
      remoteIdentifier: utf8.encode(remoteAddress.name()),
      remotePublicKey: remoteKey.serialize(),
    );
    return fp.displayString();
  }

  /// Подтверждает новый identity key собеседника (пользователь нажал
  /// «Подтвердить» в диалоге TOFU). Сохраняет новый ключ и сбрасывает
  /// старую сессию, чтобы следующий X3DH прошёл заново с новым ключом.
  ///
  /// [newKey] — новый публичный ключ собеседника (из свежего bundle).
  Future<void> trustIdentity(
    ProtocolAddress remoteAddress,
    PublicKey newKey,
  ) async {
    await _lock.run(remoteAddress, () async {
      await _identityStore.saveIdentity(remoteAddress, newKey);
      // Старый ratchet несовместим с новым ключом — удаляем сессию.
      await _sessionStore.deleteSession(remoteAddress);
    });
  }

  /// Авто-принятие нового identity key собеседника (Гибрид-режим).
  ///
  /// Вызывается при `UntrustedIdentityError`: собеседник переустановил
  /// приложение, его identity key изменился. Подтягиваем свежий bundle
  /// с сервера, берём из него новый identity key и сохраняем его через
  /// [trustIdentity] (это же сбрасывает старую сессию). Следующее
  /// сообщение установит новую сессию через X3DH.
  ///
  /// Возвращает true при успехе. false — если bundle недоступен
  /// (собеседник офлайн / ещё не опубликовал ключи).
  Future<bool> acceptNewIdentity({
    required String token,
    required ProtocolAddress remoteAddress,
  }) async {
    final bundle = await fetchBundle(
      token: token,
      userId: remoteAddress.name(),
    );
    if (bundle == null) return false;
    final newKey = PublicKey.deserialize(bytes: bundle.identityKey());
    await trustIdentity(remoteAddress, newKey);
    return true;
  }

  // ---------- Payload для кадра msg (enc=signal) ----------
  //
  // В кадре `msg` нет поля с типом сообщения (preKey/signal), а сервер
  // пересобирает кадр и лишние поля не пропускает. Поэтому тип кодируем
  // первым байтом payload (стандартные значения Signal Protocol:
  // 0x03 — PreKeySignalMessage, 0x02 — SignalMessage), затем base64.
  // Получатель читает маркер и передаёт остаток в decrypt с нужным типом.

  static const int _kMarkerPreKey = 0x03;
  static const int _kMarkerSignal = 0x02;

  /// Шифрует [plaintext] и возвращает payload для кадра `msg` (base64
  /// с маркером типа в первом байте). [remoteBundle] нужен, если сессии
  /// ещё нет (первое сообщение — X3DH).
  Future<String> encryptToPayload(
    ProtocolAddress remoteAddress,
    Uint8List plaintext, {
    PreKeyBundle? remoteBundle,
  }) async {
    final enc = await encrypt(
      remoteAddress,
      plaintext,
      remoteBundle: remoteBundle,
    );
    final marker = enc.isPreKey ? _kMarkerPreKey : _kMarkerSignal;
    final buf = Uint8List(enc.bytes.length + 1);
    buf[0] = marker;
    buf.setRange(1, buf.length, enc.bytes);
    return base64Encode(buf);
  }

  /// Расшифровывает payload кадра `msg` (base64 с маркером типа).
  /// [senderAddress] — адрес отправителя.
  Future<Uint8List> decryptFromPayload(
    ProtocolAddress senderAddress,
    String payload,
  ) async {
    final raw = base64Decode(payload);
    if (raw.isEmpty) {
      throw StateError('Пустой payload enc=signal');
    }
    final marker = raw[0];
    final ciphertext = Uint8List.sublistView(raw, 1);
    final isPreKey = marker == _kMarkerPreKey;
    return decrypt(senderAddress, ciphertext, isPreKey: isPreKey);
  }

  // ---------- Обмен pre-key bundle через HTTP (PROTOCOL.md §4.10) ----------

  /// Публикует свой pre-key bundle на сервере (`POST /keys`).
  /// Возвращает true при успехе (HTTP 200).
  Future<bool> publishBundle({required String token}) async {
    try {
      final bundle = await buildPreKeyBundle();
      final body = jsonEncode(_bundleToJson(bundle));
      final resp = await http.post(
        Uri.parse('$_httpBase/keys'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: body,
      );
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Получает pre-key bundle собеседника (`GET /keys/{userId}`).
  /// Возвращает null, если ключей нет (404) или произошла ошибка.
  Future<PreKeyBundle?> fetchBundle({
    required String token,
    required String userId,
  }) async {
    try {
      final resp = await http.get(
        Uri.parse('$_httpBase/keys/$userId'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (resp.statusCode != 200) return null;
      final json = jsonDecode(resp.body) as Map<String, dynamic>;
      return _bundleFromJson(json);
    } catch (_) {
      return null;
    }
  }

  /// Сериализует [PreKeyBundle] в JSON (байты — base64).
  Map<String, dynamic> _bundleToJson(PreKeyBundle b) {
    String? b64(Uint8List? bytes) => bytes == null ? null : base64Encode(bytes);
    return {
      'registrationId': b.registrationId(),
      'deviceId': b.deviceId(),
      'preKeyId': b.preKeyId(),
      'preKeyPublic': b64(b.preKeyPublic()),
      'signedPreKeyId': b.signedPreKeyId(),
      'signedPreKeyPublic': base64Encode(b.signedPreKeyPublic()),
      'signedPreKeySignature': base64Encode(b.signedPreKeySignature()),
      'identityKey': base64Encode(b.identityKey()),
      'kyberPreKeyId': b.kyberPreKeyId(),
      'kyberPreKeyPublic': base64Encode(b.kyberPreKeyPublic()),
      'kyberPreKeySignature': base64Encode(b.kyberPreKeySignature()),
    };
  }

  /// Восстанавливает [PreKeyBundle] из JSON (см. [_bundleToJson]).
  PreKeyBundle _bundleFromJson(Map<String, dynamic> j) {
    Uint8List? b64(String? s) => s == null ? null : base64Decode(s);
    return PreKeyBundle(
      registrationId: j['registrationId'] as int,
      deviceId: j['deviceId'] as int,
      preKeyId: j['preKeyId'] as int?,
      preKeyPublic: b64(j['preKeyPublic'] as String?),
      signedPreKeyId: j['signedPreKeyId'] as int,
      signedPreKeyPublic: base64Decode(j['signedPreKeyPublic'] as String),
      signedPreKeySignature: base64Decode(j['signedPreKeySignature'] as String),
      identityKey: base64Decode(j['identityKey'] as String),
      kyberPreKeyId: j['kyberPreKeyId'] as int,
      kyberPreKeyPublic: base64Decode(j['kyberPreKeyPublic'] as String),
      kyberPreKeySignature: base64Decode(j['kyberPreKeySignature'] as String),
    );
  }

  SessionCipher _cipher() => SessionCipher(
    localAddress: _localAddress,
    sessionStore: _sessionStore,
    identityKeyStore: _identityStore,
    preKeyStore: _preKeyStore,
    signedPreKeyStore: _signedPreKeyStore,
    kyberPreKeyStore: _kyberPreKeyStore,
  );

  // ---------- Генерация и хранение своих ключей ----------

  Future<SignedPreKeyRecord> _ensureSignedPreKey(
    IdentityKeyPair identity,
  ) async {
    final ids = await _signedPreKeyStore.getAllSignedPreKeyIds();
    if (ids.isNotEmpty) {
      // Детерминированно берём последний созданный signed pre-key
      // (максимальный id). Старые ключи остаются в БД, чтобы расшифровать
      // сообщения, зашифрованные по ранее опубликованному bundle.
      final id = ids.reduce((a, b) => a > b ? a : b);
      final existing = await _signedPreKeyStore.loadSignedPreKey(id);
      if (existing != null) return existing;
    }
    final pair = PrivateKey.generate();
    final sig = identity.sign(
      message: pair.getPublicKey().serialize().toList(),
    );
    final record = SignedPreKeyRecord(
      id: _nextId(),
      timestamp: BigInt.from(DateTime.now().millisecondsSinceEpoch),
      publicKey: pair.getPublicKey(),
      privateKey: pair,
      signature: sig.toList(),
    );
    await _signedPreKeyStore.storeSignedPreKey(record.id(), record);
    return record;
  }

  Future<KyberPreKeyRecord> _ensureKyberPreKey(IdentityKeyPair identity) async {
    // Один стабильный ключ на всё устройство (last-resort). Сервер отдаёт
    // его в bundle всем собеседникам, и он же переиспользуется при повторных
    // X3DH — libsignal это допускает, а защита от replay живёт в
    // markKyberPreKeyUsed (учёт троек kyber+signed+base).
    //
    // Раньше здесь брались только НЕиспользованные ключи и каждый расход
    // порождал новый: bundle «протухал» сразу после первой расшифровки, а до
    // переопубликации второй PreKey-кадр не расшифровывался вообще.
    final ids = await _kyberPreKeyStore.getAllKyberPreKeyIds();
    if (ids.isNotEmpty) {
      final id = ids.reduce((a, b) => a > b ? a : b);
      final existing = await _kyberPreKeyStore.loadKyberPreKey(id);
      if (existing != null) return existing;
    }
    final pair = KyberKeyPair.generate();
    final sig = identity.sign(
      message: pair.getPublicKey().serialize().toList(),
    );
    final record = KyberPreKeyRecord.create(
      id: _nextId(),
      timestamp: BigInt.from(DateTime.now().millisecondsSinceEpoch),
      keyPair: pair,
      signature: sig.toList(),
    );
    await _kyberPreKeyStore.storeKyberPreKey(record.id(), record);
    return record;
  }

  /// Простой генератор id ключей (в пределах int32, как ждёт libsignal).
  int _nextId() => DateTime.now().microsecondsSinceEpoch % 0x7FFFFFFF;

  // ---------- Групповой E2E (Sender Key, per-sender) ----------
  //
  // В Signal у каждого участника группы СВОЙ sender key. При первом
  // сообщении в группе клиент генерирует свой ключ и рассылает SKDM
  // (Sender Key Distribution Message) остальным участникам через их
  // 1:1 сессии. Получатели сохраняют ключ и могут расшифровывать.
  //
  // distributionId = chat_id (детерминированно, одинаков у всех участников).

  /// GroupCipher поверх тех же сторов, что и 1:1 (identity + sender keys).
  GroupCipher _groupCipher() => GroupCipher(
    senderKeyStore: _senderKeyStore,
    identityKeyStore: _identityStore,
  );

  /// Namespace для детерминированного UUID группы (v5 от chat_id).
  /// Фиксированный UUID — одинаков у всех участников, поэтому
  /// distributionId совпадает на всех устройствах.
  static const String _kGroupNamespace = '6ba7b810-9dad-11d1-80b4-00c04fd430c8';

  /// libsignal требует, чтобы distributionId был валидным UUID.
  /// chat_id (например `grp:alice,bob`) не UUID, поэтому детерминированно
  /// преобразуем его в UUID v5 — одинаково у всех участников группы.
  String _distributionId(String chatId) =>
      const Uuid().v5(_kGroupNamespace, chatId);

  /// Есть ли у нас уже свой sender key для группы [chatId].
  /// Если нет — мы ещё не инициировали рассылку SKDM в этой группе.
  Future<bool> hasOwnSenderKey(String chatId) async {
    final record = await _senderKeyStore.loadSenderKey(
      SenderKeyName(_localAddress, _distributionId(chatId)),
    );
    return record != null;
  }

  /// Возвращает SKDM своего sender key для группы [chatId].
  ///
  /// ВАЖНО: `createDistributionMessage` в libsignal НЕ идемпотентен — после
  /// шифрования он возвращает SKDM с уже продвинутым counter, и получатель
  /// не сможет расшифровать более ранние сообщения (ошибка `old counter`).
  /// Поэтому исходный SKDM (counter=0) кэшируем при создании ключа и
  /// переиспользуем при повторной рассылке (офлайн-участникам, поздним
  /// участникам и т.п.). Кэш инвалидируется в [resetSenderKey].
  Future<Uint8List> createSkdm(String chatId) async {
    await ensureIdentity();
    final distId = _distributionId(chatId);

    // Есть кэш — возвращаем сохранённый SKDM (counter=0), не трогая ключ.
    final cached = await _db.getCachedSkdm(distId);
    if (cached != null) return cached;

    // Кэша нет — создаём ключ и запоминаем исходный SKDM.
    final skdm = await _groupCipher().createDistributionMessage(
      _localAddress,
      distId,
    );
    await _db.putCachedSkdm(distId, skdm);
    return skdm;
  }

  /// Сбрасывает свой sender key для группы [chatId] и кэш SKDM.
  ///
  /// Нужен при ротации ключа (например, при смене состава группы или
  /// компрометации): следующий [createSkdm] сгенерирует новый ключ и
  /// новый SKDM, а старый кэш не будет выслан повторно.
  Future<void> resetSenderKey(String chatId) async {
    final distId = _distributionId(chatId);
    await _senderKeyStore.deleteSenderKey(SenderKeyName(_localAddress, distId));
    await _db.deleteCachedSkdm(distId);
  }

  /// Сбрасывает ВСЕ свои sender keys и весь кэш SKDM.
  ///
  /// Нужен при получении `key_request` от собеседника, потерявшего ключи
  /// (например, после рестарта бота): следующая отправка в любую группу
  /// пересоздаст sender key и разошлёт новый SKDM, который собеседник
  /// сможет расшифровать.
  Future<void> resetAllSenderKeys() async {
    await _senderKeyStore.deleteAllSenderKeys();
    await _db.deleteAllCachedSkdm();
  }

  /// Обрабатывает входящий SKDM от участника [senderAddress].
  /// Сохраняет его sender key, чтобы расшифровывать его сообщения.
  /// Повторный SKDM от того же отправителя заменяет старый ключ (TOFU).
  Future<void> processSkdm(
    ProtocolAddress senderAddress,
    String chatId,
    Uint8List skdm,
  ) async {
    await _groupCipher().processDistributionMessage(
      senderAddress,
      _distributionId(chatId),
      skdm,
    );
  }

  /// Шифрует сообщение для группы своим sender key.
  /// Требует, чтобы свой sender key уже был создан ([createSkdm]).
  /// Возвращает base64-шифротекст для поля `payload` (enc=signal).
  Future<String> groupEncrypt(String chatId, Uint8List plaintext) async {
    final cipher = await _groupCipher().encrypt(
      _localAddress,
      _distributionId(chatId),
      plaintext.toList(),
    );
    return base64Encode(cipher);
  }

  /// Расшифровывает групповое сообщение от [senderAddress].
  /// Требует, чтобы был обработан SKDM этого отправителя.
  Future<Uint8List> groupDecrypt(
    ProtocolAddress senderAddress,
    String chatId,
    String payload,
  ) async {
    final cipher = base64Decode(payload);
    final plain = await _groupCipher().decrypt(
      senderAddress,
      _distributionId(chatId),
      cipher,
    );
    return Uint8List.fromList(plain);
  }
}
