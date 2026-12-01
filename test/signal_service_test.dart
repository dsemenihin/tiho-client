import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libsignal/libsignal.dart';

import 'package:messenger_client/data/database.dart';
import 'package:messenger_client/data/signal_stores.dart';
import 'package:messenger_client/services/signal_service.dart';

/// Тесты SignalService (Шаг 3): обмен сообщениями Алиса ↔ Боб
/// через реальные DB-сторы и сервис шифрования.
void main() {
  setUpAll(() async {
    await LibSignal.init();
  });

  late AppDatabase aliceDb;
  late AppDatabase bobDb;
  late SignalService alice;
  late SignalService bob;
  late ProtocolAddress aliceAddr;
  late ProtocolAddress bobAddr;

  Uint8List bytes(String s) => Uint8List.fromList(s.codeUnits);

  setUp(() {
    // ProtocolAddress создаём после LibSignal.init() (в setUpAll).
    aliceAddr = ProtocolAddress(name: 'alice', deviceId: 1);
    bobAddr = ProtocolAddress(name: 'bob', deviceId: 1);
    aliceDb = AppDatabase.forTesting(NativeDatabase.memory());
    bobDb = AppDatabase.forTesting(NativeDatabase.memory());
    alice = SignalService(db: aliceDb, localAddress: aliceAddr);
    bob = SignalService(db: bobDb, localAddress: bobAddr);
  });

  tearDown(() async {
    await aliceDb.close();
    await bobDb.close();
  });

  test('ensureIdentity идемпотентен', () async {
    final first = await alice.ensureIdentity();
    final second = await alice.ensureIdentity();
    expect(first.serialize(), second.serialize());
  });

  test('buildPreKeyBundle стабилен между вызовами', () async {
    final b1 = await bob.buildPreKeyBundle();
    final b2 = await bob.buildPreKeyBundle();
    // Поля PreKeyBundle — геттер-функции, сравниваем результат вызова.
    expect(b1.identityKey(), b2.identityKey());
    expect(b1.preKeyId(), b2.preKeyId());
    expect(b1.signedPreKeyId(), b2.signedPreKeyId());
    expect(b1.kyberPreKeyId(), b2.kyberPreKeyId());
  });

  test('первое сообщение — pre-key, ответ — обычное Signal', () async {
    final bobBundle = await bob.buildPreKeyBundle();

    // Алиса пишет Бобу впервые: сессии нет, передаём bundle.
    expect(await alice.hasSession(bobAddr), isFalse);
    final first = await alice.encrypt(
      bobAddr,
      bytes('привет, Боб!'),
      remoteBundle: bobBundle,
    );
    expect(first.isPreKey, isTrue);
    expect(await alice.hasSession(bobAddr), isTrue);

    // Боб расшифровывает pre-key сообщение.
    final decrypted = await bob.decrypt(
      aliceAddr,
      first.bytes,
      isPreKey: true,
    );
    expect(decrypted, bytes('привет, Боб!'));

    // Ответ Боба — обычное Signal-сообщение (сессия уже есть).
    final reply = await bob.encrypt(aliceAddr, bytes('привет, Алиса!'));
    expect(reply.isPreKey, isFalse);

    final aliceDecrypted = await alice.decrypt(
      bobAddr,
      reply.bytes,
      isPreKey: false,
    );
    expect(aliceDecrypted, bytes('привет, Алиса!'));
  });

  test('серия сообщений в обе стороны', () async {
    final bobBundle = await bob.buildPreKeyBundle();

    // Первое сообщение устанавливает сессию.
    final first = await alice.encrypt(
      bobAddr,
      bytes('m0'),
      remoteBundle: bobBundle,
    );
    expect(
      await bob.decrypt(aliceAddr, first.bytes, isPreKey: first.isPreKey),
      bytes('m0'),
    );

    // Ответ Боба переключает ratchet Алисы в обычный режим,
    // иначе её следующие сообщения остаются pre-key.
    final reply = await bob.encrypt(aliceAddr, bytes('r0'));
    expect(
      await alice.decrypt(bobAddr, reply.bytes, isPreKey: reply.isPreKey),
      bytes('r0'),
    );

    // Дальше — обычные сообщения в обе стороны.
    for (var i = 1; i <= 5; i++) {
      final a = await alice.encrypt(bobAddr, bytes('a$i'));
      expect(a.isPreKey, isFalse);
      expect(
        await bob.decrypt(aliceAddr, a.bytes, isPreKey: a.isPreKey),
        bytes('a$i'),
      );

      final b = await bob.encrypt(aliceAddr, bytes('b$i'));
      expect(b.isPreKey, isFalse);
      expect(
        await alice.decrypt(bobAddr, b.bytes, isPreKey: b.isPreKey),
        bytes('b$i'),
      );
    }
  });

  test('encrypt без сессии и без bundle — ошибка', () async {
    expect(
      () => alice.encrypt(bobAddr, bytes('x')),
      throwsA(isA<StateError>()),
    );
  });

  test('сессия сохраняется в БД (новый сервис читает её)', () async {
    final bobBundle = await bob.buildPreKeyBundle();
    final first = await alice.encrypt(
      bobAddr,
      bytes('раз'),
      remoteBundle: bobBundle,
    );
    await bob.decrypt(aliceAddr, first.bytes, isPreKey: first.isPreKey);

    // Ответ Боба переключает ratchet Алисы в обычный режим.
    final reply = await bob.encrypt(aliceAddr, bytes('ответ'));
    await alice.decrypt(bobAddr, reply.bytes, isPreKey: reply.isPreKey);

    // «Перезапуск» Алисы: новый SignalService на той же БД.
    final alice2 = SignalService(db: aliceDb, localAddress: aliceAddr);
    expect(await alice2.hasSession(bobAddr), isTrue);

    final next = await alice2.encrypt(bobAddr, bytes('после рестарта'));
    expect(next.isPreKey, isFalse);
    expect(
      await bob.decrypt(aliceAddr, next.bytes, isPreKey: next.isPreKey),
      bytes('после рестарта'),
    );
  });

  test('параллельные encrypt сериализуются AddressLock', () async {
    final bobBundle = await bob.buildPreKeyBundle();
    // Устанавливаем сессию первым сообщением.
    final first = await alice.encrypt(
      bobAddr,
      bytes('init'),
      remoteBundle: bobBundle,
    );
    await bob.decrypt(aliceAddr, first.bytes, isPreKey: first.isPreKey);

    // 10 параллельных encrypt — все должны расшифроваться по порядку.
    final futures = List.generate(
      10,
      (i) => alice.encrypt(bobAddr, bytes('p$i')),
    );
    final results = await Future.wait(futures);

    for (var i = 0; i < results.length; i++) {
      final decrypted = await bob.decrypt(
        aliceAddr,
        results[i].bytes,
        isPreKey: results[i].isPreKey,
      );
      expect(decrypted, bytes('p$i'));
    }
  });

  // ---------- Групповой E2E (Sender Key, per-sender) ----------

  test('группа: SKDM Алисы → Боб расшифровывает её сообщения', () async {
    const groupId = 'grp:alice,bob,carol';

    // Алиса инициирует свой sender key и получает SKDM.
    expect(await alice.hasOwnSenderKey(groupId), isFalse);
    final skdm = await alice.createSkdm(groupId);
    expect(await alice.hasOwnSenderKey(groupId), isTrue);

    // Боб обрабатывает SKDM Алисы (в реальности — через 1:1 enc=skdm).
    await bob.processSkdm(aliceAddr, groupId, skdm);

    // Алиса шифрует групповое сообщение, Боб расшифровывает.
    final cipher = await alice.groupEncrypt(groupId, bytes('всем привет'));
    final plain = await bob.groupDecrypt(aliceAddr, groupId, cipher);
    expect(plain, bytes('всем привет'));

    // Серия сообщений — ratchet sender key работает.
    for (var i = 0; i < 3; i++) {
      final c = await alice.groupEncrypt(groupId, bytes('g$i'));
      expect(await bob.groupDecrypt(aliceAddr, groupId, c), bytes('g$i'));
    }
  });

  test('группа: у каждого участника свой sender key', () async {
    const groupId = 'grp:alice,bob,carol';

    // Оба создают свои sender key и обмениваются SKDM.
    final aliceSkdm = await alice.createSkdm(groupId);
    final bobSkdm = await bob.createSkdm(groupId);
    await bob.processSkdm(aliceAddr, groupId, aliceSkdm);
    await alice.processSkdm(bobAddr, groupId, bobSkdm);

    // Алиса → Боб.
    final fromAlice = await alice.groupEncrypt(groupId, bytes('от Алисы'));
    expect(
      await bob.groupDecrypt(aliceAddr, groupId, fromAlice),
      bytes('от Алисы'),
    );

    // Боб → Алиса (свой ключ, независимый ratchet).
    final fromBob = await bob.groupEncrypt(groupId, bytes('от Боба'));
    expect(
      await alice.groupDecrypt(bobAddr, groupId, fromBob),
      bytes('от Боба'),
    );
  });

  test('группа: без SKDM расшифровка не удаётся', () async {
    const groupId = 'grp:alice,bob,carol';
    await alice.createSkdm(groupId);
    final cipher = await alice.groupEncrypt(groupId, bytes('секрет'));

    // Боб не получал SKDM Алисы — расшифровка должна упасть.
    expect(
      () => bob.groupDecrypt(aliceAddr, groupId, cipher),
      throwsA(anything),
    );
  });

  test('группа: повторный createSkdm не ротирует ключ (ratchet цел)', () async {
    const groupId = 'grp:alice,bob,carol';

    // Алиса создаёт ключ и рассылает SKDM Бобу.
    final skdm1 = await alice.createSkdm(groupId);
    await bob.processSkdm(aliceAddr, groupId, skdm1);

    // Первое сообщение — Боб расшифровывает.
    final c1 = await alice.groupEncrypt(groupId, bytes('m1'));
    expect(await bob.groupDecrypt(aliceAddr, groupId, c1), bytes('m1'));

    // Повторный createSkdm (как при каждой отправке в фиксе) — ключ НЕ
    // должен ротироваться: это тот же sender key, ratchet продолжается.
    final skdm2 = await alice.createSkdm(groupId);
    await bob.processSkdm(aliceAddr, groupId, skdm2);

    // Второе сообщение после повторного SKDM — Боб всё ещё расшифровывает.
    final c2 = await alice.groupEncrypt(groupId, bytes('m2'));
    expect(await bob.groupDecrypt(aliceAddr, groupId, c2), bytes('m2'));

    // И третье — серия продолжается без сбоев.
    final c3 = await alice.groupEncrypt(groupId, bytes('m3'));
    expect(await bob.groupDecrypt(aliceAddr, groupId, c3), bytes('m3'));
  });

  test('группа: createSkdm идемпотентен (кэш SKDM)', () async {
    const groupId = 'grp:alice,bob,carol';

    // Алиса создаёт ключ, шлёт сообщение (counter сдвигается).
    final skdm1 = await alice.createSkdm(groupId);
    await alice.groupEncrypt(groupId, bytes('до Боба'));

    // Повторный createSkdm после шифрования — из кэша, тот же SKDM.
    final skdm2 = await alice.createSkdm(groupId);
    expect(skdm1, skdm2);
  });

  test('группа: поздний участник получает SKDM и читает сообщения', () async {
    const groupId = 'grp:alice,bob,carol';

    // Алиса создаёт ключ и шлёт сообщение (Боб ещё не в группе).
    await alice.createSkdm(groupId);
    final c1 = await alice.groupEncrypt(groupId, bytes('до Боба'));

    // Боб «заходит позже»: получает SKDM (из кэша, counter=0)
    // и может расшифровать уже отправленное сообщение.
    final skdm = await alice.createSkdm(groupId);
    await bob.processSkdm(aliceAddr, groupId, skdm);
    expect(await bob.groupDecrypt(aliceAddr, groupId, c1), bytes('до Боба'));

    // И последующие сообщения тоже читаются.
    final c2 = await alice.groupEncrypt(groupId, bytes('после Боба'));
    expect(await bob.groupDecrypt(aliceAddr, groupId, c2), bytes('после Боба'));
  });

  test('группа: resetSenderKey инвалидирует кэш SKDM', () async {
    const groupId = 'grp:alice,bob,carol';

    final skdm1 = await alice.createSkdm(groupId);
    await alice.groupEncrypt(groupId, bytes('m1'));

    // Сброс ключа: кэш SKDM и sender key удаляются.
    await alice.resetSenderKey(groupId);
    expect(await alice.hasOwnSenderKey(groupId), isFalse);

    // Новый createSkdm генерирует НОВЫЙ ключ → другой SKDM.
    final skdm2 = await alice.createSkdm(groupId);
    expect(skdm1, isNot(skdm2));
  });

  // ---------- Детерминизм bundle и сохранение старых ключей ----------

  test('bundle публикуется с тем же signedPreKeyId, что хранится в БД',
      () async {
    // Собираем bundle — он создаёт и сохраняет signed pre-key.
    final bundle = await bob.buildPreKeyBundle();
    final store = DbSignedPreKeyStore(bobDb);

    // Опубликованный signedPreKeyId должен реально существовать в БД.
    expect(
      await store.containsSignedPreKey(bundle.signedPreKeyId()),
      isTrue,
      reason: 'bundle ссылается на signed pre-key, которого нет в БД',
    );

    // И это должен быть максимальный (последний созданный) id — детерминизм.
    final ids = await store.getAllSignedPreKeyIds();
    final maxId = ids.reduce((a, b) => a > b ? a : b);
    expect(bundle.signedPreKeyId(), maxId);

    // Повторная сборка bundle не меняет signedPreKeyId (стабильность).
    final bundle2 = await bob.buildPreKeyBundle();
    expect(bundle2.signedPreKeyId(), bundle.signedPreKeyId());
  });

  test('старый signed pre-key не удаляется при ротации', () async {
    // Первый bundle — фиксируем исходный signed pre-key.
    final bundle1 = await bob.buildPreKeyBundle();
    final oldSignedId = bundle1.signedPreKeyId();
    final store = DbSignedPreKeyStore(bobDb);

    // Имитируем ротацию: добавляем НОВЫЙ signed pre-key с большим id.
    final identity = await bob.ensureIdentity();
    final pair = PrivateKey.generate();
    final sig = identity.sign(
      message: pair.getPublicKey().serialize().toList(),
    );
    final newId = oldSignedId + 1000;
    final newRecord = SignedPreKeyRecord(
      id: newId,
      timestamp: BigInt.from(DateTime.now().millisecondsSinceEpoch),
      publicKey: pair.getPublicKey(),
      privateKey: pair,
      signature: sig.toList(),
    );
    await store.storeSignedPreKey(newId, newRecord);

    // Старый ключ должен остаться в БД (не удалён при ротации).
    expect(await store.containsSignedPreKey(oldSignedId), isTrue);

    // Новый bundle теперь ссылается на новый (максимальный) id.
    final bundle2 = await bob.buildPreKeyBundle();
    expect(bundle2.signedPreKeyId(), newId);

    // Алиса, закэшировавшая СТАРЫЙ bundle, всё ещё может установить сессию:
    // Боб найдёт старый signed pre-key и расшифрует pre-key сообщение.
    final first = await alice.encrypt(
      bobAddr,
      bytes('по старому bundle'),
      remoteBundle: bundle1,
    );
    expect(first.isPreKey, isTrue);
    final decrypted = await bob.decrypt(
      aliceAddr,
      first.bytes,
      isPreKey: true,
    );
    expect(decrypted, bytes('по старому bundle'));
  });
}
