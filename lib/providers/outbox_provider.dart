import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:libsignal/libsignal.dart';
import 'package:uuid/uuid.dart';

import '../data/database.dart';
import '../services/signal_service.dart';
import 'auth_provider.dart';
import 'data_providers.dart';
import 'untrusted_provider.dart';

/// Результат подготовки исходящего сообщения к отправке.
/// [payload] — то, что уходит в кадр `msg` (для E2E — шифротекст).
/// [enc] — тип шифрования в кадре (`none` / `signal`).
/// [waitingKeys] — true, если нет сессии и bundle собеседника недоступен:
/// сообщение остаётся в outbox и уйдёт после получения ключей.
class _Prepared {
  _Prepared(
    this.payload,
    this.enc, {
    this.waitingKeys = false,
    this.untrusted = false,
  });
  final String payload;
  final String enc;
  final bool waitingKeys;

  /// true — identity key собеседника изменился (TOFU). Сообщение не
  /// отправляется, пока пользователь не подтвердит новый ключ.
  final bool untrusted;
}

/// Диагностический лог только в debug-сборке (как в auth_provider):
/// в лог попадают ТОЛЬКО метаданные (участник, маркер payload), без
/// текста сообщений и без ключей.
void _log(String message) {
  if (kDebugMode) debugPrint(message);
}

/// Бот (DeepSeek) работает без персистентности: при каждом перезапуске
/// генерирует новые ключи. Спрашивать пользователя про смену его identity
/// key бессмысленно (это не человек и не компрометация), а молчаливый сбой
/// SKDM/1:1 навсегда ломает переписку с ботом. Поэтому для бота новый ключ
/// принимаем автоматически; для людей TOFU-диалог остаётся.
bool _isBotId(String id) => id.toLowerCase() == 'deepseek';

/// Hex-маркер типа сообщения из payload (`0x03` PreKey / `0x02` Signal).
/// Нужен для диагностики: после сброса сессии SKDM обязан уходить как
/// PreKey (0x03), иначе бот с потерянными ключами его не расшифрует.
String _markerOf(String payload) {
  try {
    final raw = base64Decode(payload);
    if (raw.isEmpty) return '??';
    return raw[0].toRadixString(16).padLeft(2, '0');
  } catch (_) {
    return '??';
  }
}

class OutboxNotifier extends Notifier<void> {
  /// Чаты, для которых свой sender key уже создан и SKDM разослан.
  /// Нужно, чтобы не пересоздавать ключ и не спамить SKDM при каждой
  /// повторной попытке отправки (например, пока офлайн-участник не
  /// получил ключ). Ключ в памяти: после рестарта приложения разошлём
  /// SKDM заново — это безопасно (createSkdm идемпотентен для получателей).
  final Set<String> _skdmSent = <String>{};

  @override
  void build() {}

  /// Сбрасывает отметку «SKDM разослан» для всех чатов.
  ///
  /// Нужен при получении `key_request` от собеседника, потерявшего ключи
  /// (например, рестарт бота): мы сбрасываем свои sender keys в БД, но
  /// `_skdmSent` в памяти всё ещё содержит chatId. Без очистки
  /// `_broadcastSkdm` решит «уже разослано» и НЕ пересоздаст ключ, из-за
  /// чего `groupEncrypt` упадёт и сообщение зависнет в outbox. После
  /// очистки следующая отправка пересоздаст ключ и разошлёт новый SKDM.
  void resetSkdmSent() => _skdmSent.clear();

  Future<void> send({
    required String chatId,
    required String payload,
    Map<String, dynamic>? replyTo,
    Map<String, dynamic>? forwardedFrom,
    Map<String, dynamic>? media,
    String? mediaLocalPath,
  }) async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final ws = ref.read(wsClientProvider);
    final clientMsgId = const Uuid().v4();
    final clientTs = DateTime.now().millisecondsSinceEpoch;
    final myId = _myClientId();
    final replyToJson = replyTo != null ? jsonEncode(replyTo) : null;
    final forwardedJson =
        forwardedFrom != null ? jsonEncode(forwardedFrom) : null;
    final mediaJson = media != null ? jsonEncode(media) : null;

    final tempSeq = -DateTime.now().microsecondsSinceEpoch;

    // В БД храним открытый текст (для поиска/превью). Тип шифрования
    // фиксируем в поле enc: signal — 1:1 с E2E, none — группы/служебные.
    final isE2E = await _isE2EChat(chatId);

    await db.into(db.messages).insert(MessagesCompanion.insert(
          chatId: chatId,
          seq: tempSeq,
          clientMsgId: clientMsgId,
          from: myId,
          payload: payload,
          enc: Value(isE2E ? kEncSignal : kEncNone),
          status: const Value('pending'),
          clientTs: Value(clientTs),
          replyToJson: Value(replyToJson),
          forwardedFromJson: Value(forwardedJson),
          mediaJson: Value(mediaJson),
          mediaLocalPath: Value(mediaLocalPath),
          mediaStatus: Value(media != null ? 'downloaded' : 'none'),
        ));

    // В outbox храним открытый текст: шифруем в момент отправки
    // (сессия может появиться позже, если сейчас ждём ключи).
    await db.enqueueOutbox(OutboxCompanion.insert(
      clientMsgId: clientMsgId,
      chatId: chatId,
      payload: payload,
      clientTs: clientTs,
      replyToJson: Value(replyToJson),
      forwardedFromJson: Value(forwardedJson),
      mediaJson: Value(mediaJson),
      mediaLocalPath: Value(mediaLocalPath),
    ));

    final prepared = await _prepare(chatId, payload);
    if (prepared.waitingKeys) {
      // Нет ключей собеседника — оставляем в outbox, помечаем статус.
      await db.updateMessageStatusByClientMsgId(clientMsgId, 'waiting_keys');
      return;
    }
    if (prepared.untrusted) {
      // Ключ собеседника изменился — ждём подтверждения пользователя.
      await db.updateMessageStatusByClientMsgId(
        clientMsgId,
        'untrusted_identity',
      );
      // Помечаем собеседника: UI покажет диалог TOFU (fingerprint
      // подтянется в диалоге заново).
      final opp = await _opponentId(chatId);
      if (opp != null) {
        ref.read(pendingUntrustedProvider.notifier).mark(opp, '');
      }
      return;
    }

    final ok = ws.sendMsg(
      chatId: chatId,
      clientMsgId: clientMsgId,
      payload: prepared.payload,
      enc: prepared.enc,
      replyTo: replyTo,
      forwardedFrom: forwardedFrom,
      media: media,
    );
    if (!ok) {
      await db.updateMessageStatusByClientMsgId(clientMsgId, 'queued');
    }
  }

  /// Отмена недоставленного сообщения (PROTOCOL.md §4.5).
  ///
  /// Если сообщение ещё не ушло на сервер (WS недоступен) — удаляем
  /// локально без запроса. Иначе шлём msg_cancel; удаление произойдёт
  /// по кадру msg_cancel_result (cancelled / not_found).
  Future<void> cancel({
    required String chatId,
    required String clientMsgId,
  }) async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final ws = ref.read(wsClientProvider);

    final ok = ws.sendMsgCancel(chatId: chatId, clientMsgId: clientMsgId);
    if (!ok) {
      // На сервер сообщение не попадало — чистим локально.
      await db.deleteMessageByClientMsgId(clientMsgId);
      await db.removeOutbox(clientMsgId);
    }
  }

  Future<void> resendAll() async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final ws = ref.read(wsClientProvider);
    if (!ws.isConnected) return;

    final pending = await db.pendingOutbox();
    for (final row in pending) {
      Map<String, dynamic>? replyTo;
      if (row.replyToJson != null) {
        try {
          replyTo = jsonDecode(row.replyToJson!) as Map<String, dynamic>;
        } catch (_) {}
      }
      Map<String, dynamic>? forwardedFrom;
      if (row.forwardedFromJson != null) {
        try {
          forwardedFrom =
              jsonDecode(row.forwardedFromJson!) as Map<String, dynamic>;
        } catch (_) {}
      }
      Map<String, dynamic>? media;
      if (row.mediaJson != null) {
        try {
          media = jsonDecode(row.mediaJson!) as Map<String, dynamic>;
        } catch (_) {}
      }

      // Шифруем в момент отправки (в outbox лежит открытый текст).
      final prepared = await _prepare(row.chatId, row.payload);
      if (prepared.waitingKeys) {
        // Ключей всё ещё нет — оставляем в outbox, попробуем позже.
        await db.updateMessageStatusByClientMsgId(
          row.clientMsgId,
          'waiting_keys',
        );
        continue;
      }
      if (prepared.untrusted) {
        // Ключ изменился — ждём подтверждения, не отправляем.
        await db.updateMessageStatusByClientMsgId(
          row.clientMsgId,
          'untrusted_identity',
        );
        final opp = await _opponentId(row.chatId);
        if (opp != null) {
          ref.read(pendingUntrustedProvider.notifier).mark(opp, '');
        }
        continue;
      }

      final ok = ws.sendMsg(
        chatId: row.chatId,
        clientMsgId: row.clientMsgId,
        payload: prepared.payload,
        enc: prepared.enc,
        replyTo: replyTo,
        forwardedFrom: forwardedFrom,
        media: media,
      );
      if (!ok) break;
      await db.incrementAttempts(row.clientMsgId);
    }
  }

  /// Готовит payload к отправке: для 1:1 — шифрует (E2E), для групп —
  /// шифрует через GroupCipher (Sender Key). Если сессии нет и bundle
  /// недоступен — просит ключи у собеседника и возвращает waitingKeys=true.
  Future<_Prepared> _prepare(String chatId, String plaintext) async {
    final signal = ref.read(signalServiceProvider);
    if (signal == null) return _Prepared(plaintext, kEncNone);

    final opponent = await _opponentId(chatId);
    if (opponent == null) {
      // Группа — шифруем через Sender Key (per-sender).
      return _prepareGroup(chatId, plaintext);
    }

    final remote = ProtocolAddress(name: opponent, deviceId: 1);
    final hasSession = await signal.hasSession(remote);

    PreKeyBundle? bundle;
    if (!hasSession) {
      final token = _token();
      if (token != null) {
        bundle = await signal.fetchBundle(token: token, userId: opponent);
      }
      if (bundle == null) {
        // Ключей нет — просим собеседника опубликовать bundle.
        ref.read(wsClientProvider).sendKeyRequest(to: opponent);
        return _Prepared(plaintext, kEncSignal, waitingKeys: true);
      }
    }

    try {
      final cipher = await signal.encryptToPayload(
        remote,
        Uint8List.fromList(utf8.encode(plaintext)),
        remoteBundle: bundle,
      );
      _log('1:1 to=$opponent marker=0x${_markerOf(cipher)}');
      return _Prepared(cipher, kEncSignal);
    } on UntrustedIdentityError {
      // Ключ собеседника изменился. Для бота (нет персистентности: после
      // рестарта новые ключи) принимаем новый ключ автоматически и сразу
      // повторяем — иначе 1:1 навсегда зависает в untrusted_identity.
      // Для людей оставляем TOFU-диалог с подтверждением.
      final token = _token();
      if (_isBotId(opponent) && token != null) {
        try {
          final accepted = await signal.acceptNewIdentity(
            token: token,
            remoteAddress: remote,
          );
          if (accepted) {
            final fresh = await signal.fetchBundle(
              token: token,
              userId: opponent,
            );
            final cipher = await signal.encryptToPayload(
              remote,
              Uint8List.fromList(utf8.encode(plaintext)),
              remoteBundle: fresh,
            );
            _log(
              '1:1 identity accepted to=$opponent marker=0x${_markerOf(cipher)}',
            );
            return _Prepared(cipher, kEncSignal);
          }
        } catch (_) {
          // Не получилось — сообщение останется в outbox до следующей попытки.
        }
      }
      // Ключ собеседника изменился — блокируем отправку до подтверждения.
      return _Prepared(plaintext, kEncSignal, untrusted: true);
    } catch (_) {
      // Шифрование не удалось — не отправляем открытым текстом в 1:1,
      // оставляем в outbox до следующей попытки.
      return _Prepared(plaintext, kEncSignal, waitingKeys: true);
    }
  }

  /// Готовит групповое сообщение: шифрует через Sender Key.
  ///
  /// SKDM (Sender Key Distribution Message) рассылается остальным участникам
  /// ПЕРЕД каждым сообщением, а не только при создании своего sender key.
  /// Причина: офлайн-участники или участники, зашедшие позже (или
  /// переустановившие БД), пропускают одноразовую рассылку и не могут
  /// расшифровать сообщения. `createDistributionMessage` в libsignal не
  /// ротирует существующий ключ (creates or updates), поэтому повторная
  /// рассылка безопасна и идемпотентна для получателей.
  ///
  /// SKDM уходит синхронно ДО текста, чтобы сервер присвоил ему меньший seq
  /// и получатель обработал ключ раньше сообщения. Офлайн-участник (нет
  /// сессии и bundle) НЕ блокирует отправку: он получит сообщение как
  /// enc='pending_key' и расшифрует его позже, когда дойдёт SKDM.
  Future<_Prepared> _prepareGroup(String chatId, String plaintext) async {
    final signal = ref.read(signalServiceProvider);
    if (signal == null) return _Prepared(plaintext, kEncNone);

    // distributionId группы = chat_id (детерминированно у всех участников).
    final distributionId = chatId;

    // ⚠️ ПОРЯДОК КРИТИЧЕН: SKDM ОБЯЗАН уйти ДО шифротекста сообщения.
    // _broadcastSkdm синхронно (await) отправляет SKDM всем участникам
    // через ws.sendMsg ДО того, как мы вернём зашифрованный текст в send().
    // Сервер присваивает seq в порядке поступления кадров, поэтому SKDM
    // получит меньший seq и получатель обработает ключ раньше сообщения.
    // НЕ выносить рассылку SKDM в фон (unawaited) и НЕ менять порядок:
    // иначе получатель увидит сообщение без ключа (enc='pending_key') и
    // сможет прочитать его только после повторной расшифровки по SKDM.
    // Рассылаем SKDM тем, кому можем. Офлайн-участник (нет сессии и
    // bundle) НЕ блокирует отправку: он получит сообщение как
    // enc='pending_key' и расшифрует его позже, когда дойдёт SKDM
    // (см. _retryPendingKey на приёмной стороне). Иначе один офлайн-
    // участник блокировал бы переписку всей группы.
    await _broadcastSkdm(chatId, distributionId);

    try {
      final cipher = await signal.groupEncrypt(
        distributionId,
        Uint8List.fromList(utf8.encode(plaintext)),
      );
      return _Prepared(cipher, kEncSignal);
    } catch (_) {
      // Шифрование не удалось — оставляем в outbox до следующей попытки.
      return _Prepared(plaintext, kEncSignal, waitingKeys: true);
    }
  }

  /// Создаёт свой sender key для группы и рассылает SKDM всем остальным
  /// участникам через 1:1 сессии (enc=skdm). Возвращает true, если SKDM
  /// доставлен всем участникам (или их нет). false — кому-то не удалось
  /// (нет сессии и bundle): тогда сообщение ждёт в outbox.
  ///
  /// Если sender key для чата уже создан и разослан (в этой сессии
  /// приложения), повторно SKDM не рассылаем — иначе при каждой попытке
  /// отправки (пока офлайн-участник не получил ключ) уходил бы новый SKDM.
  Future<bool> _broadcastSkdm(String chatId, String distributionId) async {
    final signal = ref.read(signalServiceProvider);
    final db = ref.read(databaseProvider);
    if (signal == null || db == null) return false;

    // Ключ уже создан и разослан в этой сессии — не спамим SKDM повторно.
    if (_skdmSent.contains(chatId)) return true;

    final chat = await db.getChat(chatId);
    if (chat == null) return false;
    final me = _myClientId();
    final members = chat.membersJson
        .split(',')
        .where((p) => p.isNotEmpty && p != me)
        .toList();

    // Генерируем свой sender key и получаем SKDM для рассылки.
    final skdm = await signal.createSkdm(distributionId);
    final skdmB64 = base64Encode(skdm);
    // Помечаем чат как «ключ создан»: даже если не всем удалось доставить
    // SKDM, повторно создавать ключ и рассылать его не нужно — офлайн-
    // участник получит сообщение как pending_key и расшифрует позже.
    _skdmSent.add(chatId);

    final ws = ref.read(wsClientProvider);
    final token = _token();
    var allDelivered = true;

    for (final member in members) {
      final payload = await _encryptSkdmFor(signal, token, member, skdmB64);
      if (payload == null) {
        // Нет сессии/ключей и авто-принятие не помогло — просим bundle,
        // SKDM дошлём позже (после bundle или следующего key_request).
        ws.sendKeyRequest(to: member);
        allDelivered = false;
        continue;
      }
      // Диагностика: 0x03 (PreKey) — сессия устанавливается заново;
      // 0x02 (Signal) — используется старая сессия. После key_request нам
      // нужен именно 0x03, иначе бот с потерянными ключами не расшифрует.
      _log('SKDM to=$member chat=$chatId marker=0x${_markerOf(payload)}');
      final ok = ws.sendMsg(
        chatId: chatId,
        clientMsgId: const Uuid().v4(),
        payload: payload,
        enc: kEncSkdm,
      );
      if (!ok) allDelivered = false;
    }
    return allDelivered;
  }

  /// Шифрует SKDM для участника [member] по его 1:1 сессии.
  ///
  /// Возвращает payload (base64 с маркером типа) или null, если доставить
  /// нельзя: нет сессии и bundle недоступен.
  ///
  /// При UntrustedIdentityError у бота автоматически принимаем новый
  /// identity key и повторяем попытку. Без этого SKDM молча не уходил бы
  /// (ошибка проглатывалась), и группа навсегда оставалась бы
  /// нерасшифровываемой у бота после его перезапуска.
  Future<String?> _encryptSkdmFor(
    SignalService signal,
    String? token,
    String member,
    String skdmB64,
  ) async {
    final remote = ProtocolAddress(name: member, deviceId: 1);
    final plaintext = Uint8List.fromList(utf8.encode(skdmB64));

    Future<String?> attempt() async {
      PreKeyBundle? bundle;
      if (!await signal.hasSession(remote)) {
        if (token == null) return null;
        bundle = await signal.fetchBundle(token: token, userId: member);
        if (bundle == null) return null;
      }
      return signal.encryptToPayload(remote, plaintext, remoteBundle: bundle);
    }

    try {
      return await attempt();
    } on UntrustedIdentityError {
      if (!_isBotId(member) || token == null) {
        _log('SKDM untrusted identity to=$member (нужно подтверждение)');
        return null;
      }
      try {
        final accepted = await signal.acceptNewIdentity(
          token: token,
          remoteAddress: remote,
        );
        if (!accepted) {
          _log('SKDM identity accept failed to=$member');
          return null;
        }
        _log('SKDM identity accepted to=$member (bot restart)');
        // После trustIdentity сессия удалена — attempt() выполнит X3DH
        // по свежему bundle и вернёт PreKeySignalMessage (0x03).
        return await attempt();
      } catch (_) {
        return null;
      }
    } catch (_) {
      return null;
    }
  }

  /// Принудительно пересоздаёт и рассылает SKDM во все групповые чаты.
  ///
  /// Вызывается по `key_request` от собеседника, потерявшего ключи
  /// (например, бот перезапустился и забыл все sender keys). Полагаться на
  /// [resendAll] нельзя: если outbox пуст, он ничего не отправит, и
  /// собеседник останется без ключа до следующего сообщения.
  Future<void> rebroadcastGroupKeys() async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final ws = ref.read(wsClientProvider);
    if (!ws.isConnected) return;
    final me = _myClientId();
    final chats = await db.allChats();
    for (final chat in chats) {
      final members = chat.membersJson
          .split(',')
          .where((p) => p.isNotEmpty)
          .toList();
      if (members.length <= 2) continue; // 1:1 — не группа
      if (!members.contains(me)) continue; // не наш чат (на всякий случай)
      // Снимаем отметку, иначе _broadcastSkdm решит «уже разослано».
      _skdmSent.remove(chat.chatId);
      final delivered = await _broadcastSkdm(chat.chatId, chat.chatId);
      _log('SKDM rebroadcast chat=${chat.chatId} delivered=$delivered');
    }
  }

  /// true, если чат 1:1 (ровно 2 участника) — для него включаем E2E.
  Future<bool> _isE2EChat(String chatId) async {
    final opponent = await _opponentId(chatId);
    return opponent != null;
  }

  /// Собеседник в 1:1-чате (единственный участник, кроме меня).
  /// null — если это группа или собеседника определить не удалось.
  Future<String?> _opponentId(String chatId) async {
    final db = ref.read(databaseProvider);
    if (db == null) return null;
    final chat = await db.getChat(chatId);
    if (chat == null) return null;
    final members = chat.membersJson
        .split(',')
        .where((p) => p.isNotEmpty)
        .toList();
    if (members.length != 2) return null; // группа
    final me = _myClientId();
    for (final m in members) {
      if (m != me) return m;
    }
    return null;
  }

  String? _token() {
    // Токен нужен для HTTP /keys. Берём из auth-нотифаера через рефлексию
    // состояния: он хранится в secure storage, но для запроса достаточно
    // того, что мы уже авторизованы (WS подключён).
    return ref.read(authTokenProvider);
  }

  String _myClientId() {
    final auth = ref.read(authProvider);
    return switch (auth.value) {
      AuthAuthenticated(:final clientId) => clientId,
      _ => '',
    };
  }
}

final outboxProvider =
    NotifierProvider<OutboxNotifier, void>(OutboxNotifier.new);
