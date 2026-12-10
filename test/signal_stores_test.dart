import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libsignal/libsignal.dart';

import 'package:messenger_client/data/address_lock.dart';
import 'package:messenger_client/data/database.dart';
import 'package:messenger_client/data/signal_stores.dart';

/// Тесты DB-сторов Signal Protocol (Шаг 2).
///
/// Проверяем, что сессии/ключи реально сохраняются в SQLite и
/// восстанавливаются новым экземпляром сторов (имитация «перезапуска»),
/// а также что AddressLock сериализует параллельные encrypt.
void main() {
  setUpAll(() async {
    await LibSignal.init();
  });

  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  /// Готовит pre-key bundle Боба и кладёт его ключи в DB-сторы Боба.
  Future<PreKeyBundle> setupBob(AppDatabase bobDb) async {
    final identity = await ensureSignalIdentity(bobDb);
    final regId = await DbIdentityKeyStore(bobDb).getLocalRegistrationId();

    final preKeyPair = PrivateKey.generate();
    final preKey = PreKeyRecord(
      id: 42,
      publicKey: preKeyPair.getPublicKey(),
      privateKey: preKeyPair,
    );
    await DbPreKeyStore(bobDb).storePreKey(preKey.id(), preKey);

    final signedPair = PrivateKey.generate();
    final signedSig = identity.sign(
      message: signedPair.getPublicKey().serialize().toList(),
    );
    final signedPreKey = SignedPreKeyRecord(
      id: 22,
      timestamp: BigInt.from(DateTime.now().millisecondsSinceEpoch),
      publicKey: signedPair.getPublicKey(),
      privateKey: signedPair,
      signature: signedSig.toList(),
    );
    await DbSignedPreKeyStore(
      bobDb,
    ).storeSignedPreKey(signedPreKey.id(), signedPreKey);

    final kyberPair = KyberKeyPair.generate();
    final kyberSig = identity.sign(
      message: kyberPair.getPublicKey().serialize().toList(),
    );
    final kyberPreKey = KyberPreKeyRecord.create(
      id: 7,
      timestamp: BigInt.from(DateTime.now().millisecondsSinceEpoch),
      keyPair: kyberPair,
      signature: kyberSig.toList(),
    );
    await DbKyberPreKeyStore(
      bobDb,
    ).storeKyberPreKey(kyberPreKey.id(), kyberPreKey);

    return PreKeyBundle(
      registrationId: regId,
      deviceId: 1,
      preKeyId: preKey.id(),
      preKeyPublic: preKey.publicKey(),
      signedPreKeyId: signedPreKey.id(),
      signedPreKeyPublic: signedPreKey.publicKey().toList(),
      signedPreKeySignature: signedPreKey.signature().toList(),
      identityKey: identity.publicKey.toList(),
      kyberPreKeyId: kyberPreKey.id(),
      kyberPreKeyPublic: kyberPreKey.getPublicKey().serialize().toList(),
      kyberPreKeySignature: kyberPreKey.signature().toList(),
    );
  }

  SessionCipher cipherFor(AppDatabase d, ProtocolAddress local) {
    return SessionCipher(
      localAddress: local,
      sessionStore: DbSessionStore(d),
      identityKeyStore: DbIdentityKeyStore(d),
      preKeyStore: DbPreKeyStore(d),
      signedPreKeyStore: DbSignedPreKeyStore(d),
      kyberPreKeyStore: DbKyberPreKeyStore(d),
    );
  }

  test('X3DH + Double Ratchet через DB-сторы', () async {
    final aliceDb = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(aliceDb.close);

    await ensureSignalIdentity(aliceDb);
    final bundle = await setupBob(db);

    final aliceAddr = ProtocolAddress(name: 'alice', deviceId: 1);
    final bobAddr = ProtocolAddress(name: 'bob', deviceId: 1);

    final aliceBuilder = SessionBuilder(
      localAddress: aliceAddr,
      sessionStore: DbSessionStore(aliceDb),
      identityKeyStore: DbIdentityKeyStore(aliceDb),
    );
    await aliceBuilder.processPreKeyBundle(bobAddr, bundle);

    // Сессия Алисы должна лежать в БД.
    expect(await DbSessionStore(aliceDb).containsSession(bobAddr), isTrue);

    final aliceCipher = cipherFor(aliceDb, aliceAddr);
    final bobCipher = cipherFor(db, bobAddr);

    final plaintext = Uint8List.fromList('привет, Боб!'.codeUnits);
    final ciphertext = await aliceCipher.encrypt(bobAddr, plaintext);
    expect(ciphertext.isPreKeyMessage, isTrue);

    final decrypted = await bobCipher.decrypt(aliceAddr, ciphertext);
    expect(decrypted, plaintext);

    // Ответ Боба — обычное Signal-сообщение.
    final reply = Uint8List.fromList('привет, Алиса!'.codeUnits);
    final replyCipher = await bobCipher.encrypt(aliceAddr, reply);
    expect(replyCipher.isSignalMessage, isTrue);

    final aliceDecrypted = await aliceCipher.decrypt(bobAddr, replyCipher);
    expect(aliceDecrypted, reply);
  });

  test('сессия восстанавливается из БД после «перезапуска»', () async {
    final aliceDb = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(aliceDb.close);

    await ensureSignalIdentity(aliceDb);
    final bundle = await setupBob(db);

    final aliceAddr = ProtocolAddress(name: 'alice', deviceId: 1);
    final bobAddr = ProtocolAddress(name: 'bob', deviceId: 1);

    await SessionBuilder(
      localAddress: aliceAddr,
      sessionStore: DbSessionStore(aliceDb),
      identityKeyStore: DbIdentityKeyStore(aliceDb),
    ).processPreKeyBundle(bobAddr, bundle);

    // Первое сообщение — pre-key (X3DH), создаёт сессию у Боба.
    final first = await cipherFor(
      aliceDb,
      aliceAddr,
    ).encrypt(bobAddr, Uint8List.fromList('раз'.codeUnits));
    expect(first.isPreKeyMessage, isTrue);
    expect(
      await cipherFor(db, bobAddr).decrypt(aliceAddr, first),
      Uint8List.fromList('раз'.codeUnits),
    );

    // Ответ Боба — переключает ratchet Алисы в обычный режим.
    final reply = await cipherFor(
      db,
      bobAddr,
    ).encrypt(aliceAddr, Uint8List.fromList('ответ'.codeUnits));
    expect(
      await cipherFor(aliceDb, aliceAddr).decrypt(bobAddr, reply),
      Uint8List.fromList('ответ'.codeUnits),
    );

    // «Перезапуск»: новые экземпляры сторов читают сессию из той же БД.
    // Теперь сообщение Алисы — обычное Signal-сообщение (не pre-key).
    final second = await cipherFor(
      aliceDb,
      aliceAddr,
    ).encrypt(bobAddr, Uint8List.fromList('два'.codeUnits));
    expect(second.isSignalMessage, isTrue);
    expect(
      await cipherFor(db, bobAddr).decrypt(aliceAddr, second),
      Uint8List.fromList('два'.codeUnits),
    );
  });

  test('AddressLock сериализует параллельный encrypt', () async {
    final aliceDb = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(aliceDb.close);

    await ensureSignalIdentity(aliceDb);
    final bundle = await setupBob(db);

    final aliceAddr = ProtocolAddress(name: 'alice', deviceId: 1);
    final bobAddr = ProtocolAddress(name: 'bob', deviceId: 1);

    await SessionBuilder(
      localAddress: aliceAddr,
      sessionStore: DbSessionStore(aliceDb),
      identityKeyStore: DbIdentityKeyStore(aliceDb),
    ).processPreKeyBundle(bobAddr, bundle);

    final lock = AddressLock();
    final aliceCipher = cipherFor(aliceDb, aliceAddr);
    final bobCipher = cipherFor(db, bobAddr);

    // 10 параллельных encrypt под локом — все должны расшифроваться Бобом
    // по порядку (ratchet не теряет шаги).
    final texts = List.generate(10, (i) => 'msg$i');
    final futures = <Future<CiphertextMessage>>[];
    for (final t in texts) {
      futures.add(
        lock.run(
          bobAddr,
          () => aliceCipher.encrypt(bobAddr, Uint8List.fromList(t.codeUnits)),
        ),
      );
    }
    final ciphertexts = await Future.wait(futures);

    for (var i = 0; i < ciphertexts.length; i++) {
      final decrypted = await bobCipher.decrypt(aliceAddr, ciphertexts[i]);
      expect(decrypted, Uint8List.fromList(texts[i].codeUnits));
    }
  });

  test('markKyberPreKeyUsed: новые тройки true, повтор тройки false', () async {
    final store = DbKyberPreKeyStore(db);
    final identity = await ensureSignalIdentity(db);

    final kyberPair = KyberKeyPair.generate();
    final sig = identity.sign(
      message: kyberPair.getPublicKey().serialize().toList(),
    );
    final record = KyberPreKeyRecord.create(
      id: 99,
      timestamp: BigInt.from(DateTime.now().millisecondsSinceEpoch),
      keyPair: kyberPair,
      signature: sig.toList(),
    );
    await store.storeKyberPreKey(99, record);

    final baseKey = PrivateKey.generate().getPublicKey();
    // Новая тройка (kyber, signed, base) — PQXDH-соглашение принимается.
    expect(await store.markKyberPreKeyUsed(99, 22, baseKey), isTrue);
    // Last-resort: ключ НЕ выводится из эксплуатации, он и дальше отдаётся...
    expect(await store.loadKyberPreKey(99), isNotNull);
    // ...а защита от replay — повтор ТОЙ ЖЕ тройки (то же сообщение дважды).
    expect(await store.markKyberPreKeyUsed(99, 22, baseKey), isFalse);
    // Другой base key — другое соглашение (новый собеседник/новая сессия).
    expect(
      await store.markKyberPreKeyUsed(
        99,
        22,
        PrivateKey.generate().getPublicKey(),
      ),
      isTrue,
    );
  });

  test('TOFU: saveIdentity/isTrustedIdentity', () async {
    final store = DbIdentityKeyStore(db);
    await ensureSignalIdentity(db);

    final addr = ProtocolAddress(name: 'carol', deviceId: 1);
    final key1 = PrivateKey.generate().getPublicKey();
    final key2 = PrivateKey.generate().getPublicKey();

    // Нет ключа — доверяем (TOFU).
    expect(
      await store.isTrustedIdentity(addr, key1, Direction.sending),
      isTrue,
    );
    expect(await store.getIdentity(addr), isNull);

    // Первое сохранение — новый ключ.
    expect(await store.saveIdentity(addr, key1), isTrue);
    expect(
      await store.isTrustedIdentity(addr, key1, Direction.sending),
      isTrue,
    );

    // Другой ключ — не доверяем, saveIdentity сообщает об изменении.
    expect(
      await store.isTrustedIdentity(addr, key2, Direction.receiving),
      isFalse,
    );
    expect(await store.saveIdentity(addr, key2), isTrue);
    expect(
      await store.isTrustedIdentity(addr, key2, Direction.receiving),
      isTrue,
    );

    // Тот же ключ повторно — не изменение.
    expect(await store.saveIdentity(addr, key2), isFalse);
  });

  test('SenderKeyStore: сохранение и чтение по каноническому ключу', () async {
    final store = DbSenderKeyStore(db);
    final sender = ProtocolAddress(name: 'alice', deviceId: 1);
    // distributionId в верхнем регистре — должен нормализоваться.
    const upper = '01234567-89AB-CDEF-0123-456789ABCDEF';
    const lower = '01234567-89ab-cdef-0123-456789abcdef';

    final record = Uint8List.fromList([1, 2, 3, 4, 5]);
    await store.storeSenderKey(SenderKeyName(sender, upper), record);

    // Читаем по нижнему регистру — тот же ключ.
    final loaded = await store.loadSenderKey(SenderKeyName(sender, lower));
    expect(loaded, record);

    // Другой distributionId — пусто.
    expect(
      await store.loadSenderKey(
        SenderKeyName(sender, 'ffffffff-ffff-ffff-ffff-ffffffffffff'),
      ),
      isNull,
    );
  });

  test('SessionStore: deleteAllSessions и getSubDeviceSessions', () async {
    final store = DbSessionStore(db);
    final aliceDb = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(aliceDb.close);
    await ensureSignalIdentity(aliceDb);
    final bundle = await setupBob(db);

    // Создаём сессии Алисы к двум устройствам Боба.
    for (final deviceId in [1, 2]) {
      final bobAddr = ProtocolAddress(name: 'bob', deviceId: deviceId);
      await SessionBuilder(
        localAddress: ProtocolAddress(name: 'alice', deviceId: 1),
        sessionStore: DbSessionStore(aliceDb),
        identityKeyStore: DbIdentityKeyStore(aliceDb),
      ).processPreKeyBundle(bobAddr, bundle);
    }

    final aliceStore = DbSessionStore(aliceDb);
    final devices = await aliceStore.getSubDeviceSessions('bob');
    expect(devices.toSet(), {1, 2});

    await aliceStore.deleteAllSessions('bob');
    expect(await aliceStore.getSubDeviceSessions('bob'), isEmpty);
    expect(
      await aliceStore.containsSession(
        ProtocolAddress(name: 'bob', deviceId: 1),
      ),
      isFalse,
    );
    // store не тронут (используется только для проверки ниже).
    expect(store, isNotNull);
  });
}
