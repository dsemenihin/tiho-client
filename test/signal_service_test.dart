import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:libsignal/libsignal.dart';

import 'package:messenger_client/data/database.dart';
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
}
