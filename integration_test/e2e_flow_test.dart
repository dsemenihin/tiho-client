// Интеграционный тест сквозного сценария E2E-шифрования (Шаг 5).
//
// Запуск на реальном устройстве/десктопе:
//   flutter test integration_test/e2e_flow_test.dart -d linux
//
// Что проверяем:
// 1. libsignal инициализируется, SignalService генерирует identity в БД.
// 2. publishBundle реально шлёт POST /keys на локальный HTTP-сервер (200).
// 3. Сценарий с сообщением: без ключей собеседника сообщение попадает в БД
//    со статусом waiting_keys (не уходит открытым текстом в 1:1).
//
// Тест не требует GUI-взаимодействия: проверяем сервисы и БД напрямую,
// но запускается в реальном Flutter-окружении (Linux-десктоп).

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:libsignal/libsignal.dart';

import 'package:messenger_client/data/database.dart';
import 'package:messenger_client/data/signal_stores.dart';
import 'package:messenger_client/providers/auth_provider.dart';
import 'package:messenger_client/providers/data_providers.dart';
import 'package:messenger_client/providers/outbox_provider.dart';
import 'package:messenger_client/services/signal_service.dart';

/// Фейковый auth-нотифаер: сразу «авторизован» под заданным clientId.
/// Нужен, чтобы outbox._myClientId() вернул наш id без реального WS.
/// Наследуемся от AuthNotifier (тип нужен для overrideWith), но
/// переопределяем build() — без WS и secure storage.
class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier(this.clientId);

  final String clientId;

  @override
  Future<AuthState> build() async => AuthAuthenticated(clientId: clientId);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Инициализация libsignal — как в main.dart.
    await LibSignal.init();
  });

  testWidgets('identity генерируется и сохраняется в БД', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final signal = SignalService(
      db: db,
      localAddress: ProtocolAddress(name: 'alice', deviceId: 1),
    );

    // До первого вызова identity в БД нет — getIdentityKeyPair бросает StateError.
    await expectLater(
      DbIdentityKeyStore(db).getIdentityKeyPair(),
      throwsA(isA<StateError>()),
      reason: 'identity не должна существовать до init',
    );

    // ensureIdentity создаёт и сохраняет identity-пару.
    final identity = await signal.ensureIdentity();
    expect(identity.publicKey, isNotEmpty);

    // Повторный вызов возвращает ту же пару (не перегенерирует).
    final again = await signal.ensureIdentity();
    expect(again.publicKey, equals(identity.publicKey));

    // Запись реально лежит в БД.
    final stored = await DbIdentityKeyStore(db).getIdentityKeyPair();
    expect(stored, isNotNull);
    expect(stored.publicKey, equals(identity.publicKey));
  });

  testWidgets('publishBundle шлёт POST /keys на сервер (200)', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    // Локальный HTTP-сервер на :8080 (тот же адрес, что в SignalService).
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8080);
    addTearDown(() => server.close(force: true));

    String? receivedAuth;
    Map<String, dynamic>? receivedBody;

    // Обрабатываем один запрос POST /keys.
    final handled = Completer<void>();
    server.listen((req) async {
      if (req.method == 'POST' && req.uri.path == '/keys') {
        receivedAuth = req.headers.value('authorization');
        final raw = await utf8.decoder.bind(req).join();
        receivedBody = jsonDecode(raw) as Map<String, dynamic>;
        req.response.statusCode = 200;
        await req.response.close();
        if (!handled.isCompleted) handled.complete();
      } else {
        req.response.statusCode = 404;
        await req.response.close();
      }
    });

    final signal = SignalService(
      db: db,
      localAddress: ProtocolAddress(name: 'alice', deviceId: 1),
    );

    final ok = await signal.publishBundle(token: 'test-token');
    expect(ok, isTrue, reason: 'publishBundle должен вернуть true при 200');

    await handled.future.timeout(const Duration(seconds: 5));

    // Сервер получил корректный запрос.
    expect(receivedAuth, equals('Bearer test-token'));
    final body = receivedBody;
    expect(body, isNotNull);
    expect(body?['identityKey'], isA<String>());
    expect(body?['signedPreKeyPublic'], isA<String>());
    expect(body?['kyberPreKeyPublic'], isA<String>());
  });

  testWidgets('сообщение без ключей собеседника → waiting_keys', (
    tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    // Чат 1:1: alice ↔ bob.
    await db.upsertChat('alice|bob', ['alice', 'bob'], 0);

    // Контейнер с переопределениями: своя БД, свой clientId, «авторизован».
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clientIdProvider.overrideWith(() => _ClientIdNotifier('alice')),
        authProvider.overrideWith(() => _FakeAuthNotifier('alice')),
      ],
    );
    addTearDown(container.dispose);

    // Отправляем сообщение. Ключей bob на сервере нет (HTTP недоступен),
    // поэтому outbox должен оставить сообщение со статусом waiting_keys.
    await container
        .read(outboxProvider.notifier)
        .send(chatId: 'alice|bob', payload: 'привет, bob');

    // Читаем сообщение из БД.
    final rows = await db.select(db.messages).get();
    expect(rows, hasLength(1), reason: 'сообщение должно быть в БД');

    final msg = rows.single;
    expect(msg.payload, equals('привет, bob'));
    expect(msg.enc, equals(kEncSignal), reason: '1:1 должно идти с E2E');
    expect(
      msg.status,
      equals('waiting_keys'),
      reason: 'без ключей собеседника сообщение ждёт ключи, не уходит открытым',
    );
  });

  testWidgets('группа: SKDM Алисы → Боб расшифровывает сообщение', (
    tester,
  ) async {
    // Две независимые БД: Алиса и Боб (как два устройства).
    final aliceDb = AppDatabase.forTesting(NativeDatabase.memory());
    final bobDb = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(aliceDb.close);
    addTearDown(bobDb.close);

    final aliceAddr = ProtocolAddress(name: 'alice', deviceId: 1);
    final bobAddr = ProtocolAddress(name: 'bob', deviceId: 1);
    final alice = SignalService(db: aliceDb, localAddress: aliceAddr);
    final bob = SignalService(db: bobDb, localAddress: bobAddr);

    // Мок-чат группы.
    const groupId = 'grp:alice:bob';

    // 1. Алиса инициирует свой sender key и получает SKDM.
    expect(await alice.hasOwnSenderKey(groupId), isFalse);
    final skdm = await alice.createSkdm(groupId);
    expect(await alice.hasOwnSenderKey(groupId), isTrue);

    // 2. Боб «получает» SKDM (в реальности — через 1:1 enc=skdm) и
    //    сохраняет sender key Алисы.
    await bob.processSkdm(aliceAddr, groupId, skdm);

    // 3. Алиса шифрует групповое сообщение, Боб расшифровывает.
    final cipher = await alice.groupEncrypt(groupId, utf8.encode('всем привет'));
    final plain = await bob.groupDecrypt(aliceAddr, groupId, cipher);
    expect(utf8.decode(plain), equals('всем привет'));
  });
}

/// Простой notifier для clientIdProvider в тесте.
class _ClientIdNotifier extends ClientIdNotifier {
  _ClientIdNotifier(this.initial);

  final String initial;

  @override
  String? build() => initial;
}
