import 'package:flutter_test/flutter_test.dart';
import 'package:messenger_client/services/server_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Тесты разбора адреса сервера, построения URL и выбора локальной базы.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ServerConfig.parseDetailed', () {
    test('host:port — хост и порт как ввели', () {
      final r = ServerConfig.parseDetailed('10.0.0.5:8080');
      expect(r.isValid, isTrue);
      expect(r.config!.host, '10.0.0.5');
      expect(r.config!.port, 8080);
    });

    test('только хост — порт по умолчанию', () {
      final r = ServerConfig.parseDetailed('localhost');
      expect(r.config!.host, 'localhost');
      expect(r.config!.port, kDefaultServerPort);
    });

    test('двоеточие без порта — тоже порт по умолчанию', () {
      final r = ServerConfig.parseDetailed('example.com:');
      expect(r.config!.port, kDefaultServerPort);
    });

    test('регистр и пробелы нормализуются', () {
      final r = ServerConfig.parseDetailed('  My-Server.Local:9000  ');
      expect(r.config!.host, 'my-server.local');
      expect(r.config!.port, 9000);
    });

    test('пустой ввод — ошибка', () {
      final r = ServerConfig.parseDetailed('   ');
      expect(r.isValid, isFalse);
      expect(r.error, 'Укажите адрес сервера');
    });

    test('схема в вводе запрещена', () {
      final r = ServerConfig.parseDetailed('http://host:8080');
      expect(r.error, 'Введите адрес без схемы: host:port');
      final r2 = ServerConfig.parseDetailed('ws://host:8080/ws');
      expect(r2.error, 'Введите адрес без схемы: host:port');
    });

    test('путь в адресе запрещён', () {
      final r = ServerConfig.parseDetailed('host:8080/ws');
      expect(r.error, 'Адрес должен быть в формате host:port');
    });

    test('пробел внутри адреса запрещён', () {
      final r = ServerConfig.parseDetailed('my host:8080');
      expect(r.error, 'Адрес должен быть в формате host:port');
    });

    test('IPv6 не поддерживаем', () {
      final r = ServerConfig.parseDetailed('[::1]:8080');
      expect(r.isValid, isFalse);
      final r2 = ServerConfig.parseDetailed('host:8080:90');
      expect(r2.error, 'Поддерживается только host:port (без IPv6)');
    });

    test('недопустимые символы в имени', () {
      final r = ServerConfig.parseDetailed('сервер:8080');
      expect(
        r.error,
        'Некорректное имя сервера: только латиница, цифры, «.» и «-»',
      );
    });

    test('порт вне диапазона или не число', () {
      expect(
        ServerConfig.parseDetailed('host:0').error,
        'Порт должен быть числом 1–65535',
      );
      expect(
        ServerConfig.parseDetailed('host:65536').error,
        'Порт должен быть числом 1–65535',
      );
      expect(
        ServerConfig.parseDetailed('host:abc').error,
        'Порт должен быть числом 1–65535',
      );
      expect(
        ServerConfig.parseDetailed('host:-1').error,
        'Порт должен быть числом 1–65535',
      );
    });

    test('IPv4 проверяется по диапазону октетов', () {
      expect(
        ServerConfig.parseDetailed('999.1.1.1:80').error,
        'Некорректный IP-адрес',
      );
      expect(
        ServerConfig.parseDetailed('10.0.0.300').error,
        'Некорректный IP-адрес',
      );
      expect(ServerConfig.parseDetailed('10.0.0.5:80').isValid, isTrue);
    });

    test('граничные значения порта допустимы', () {
      expect(ServerConfig.parseDetailed('host:1').config!.port, 1);
      expect(ServerConfig.parseDetailed('host:65535').config!.port, 65535);
    });
  });

  group('URL и суффикс базы', () {
    const cfg = ServerConfig(host: '10.0.0.5', port: 8080);

    test('authority', () => expect(cfg.authority, '10.0.0.5:8080'));
    test('httpBase', () => expect(cfg.httpBase, 'http://10.0.0.5:8080'));
    test('wsUrl', () => expect(cfg.wsUrl, 'ws://10.0.0.5:8080/ws'));
    test(
      'dbSuffix без двоеточия',
      () => expect(cfg.dbSuffix, '@10.0.0.5_8080'),
    );
  });

  group('dbKeyFor', () {
    const cfg = ServerConfig(host: '10.0.0.5', port: 8080);

    test('общий профиль — только clientId', () {
      expect(
        dbKeyFor(clientId: 'alice', mode: DbProfileMode.common, server: cfg),
        'alice',
      );
    });

    test('профиль сервера — clientId@host_port', () {
      expect(
        dbKeyFor(clientId: 'alice', mode: DbProfileMode.server, server: cfg),
        'alice@10.0.0.5_8080',
      );
    });

    test('без адреса всегда общий профиль', () {
      expect(
        dbKeyFor(clientId: 'alice', mode: DbProfileMode.server, server: null),
        'alice',
      );
    });
  });

  group('ServerConfigStore', () {
    test('пустое хранилище: адреса нет, профиль общий', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = ServerConfigStore(prefs, slot: 'alice');

      expect(store.lastServer(), isNull);
      expect(store.profileMode(), DbProfileMode.common);
    });

    test('адрес и профиль сохраняются и читаются', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = ServerConfigStore(prefs, slot: 'alice');

      await store.saveServer(
        const ServerConfig(host: 'example.com', port: 9000),
      );
      await store.saveProfileMode(DbProfileMode.server);

      expect(
        store.lastServer(),
        const ServerConfig(host: 'example.com', port: 9000),
      );
      expect(store.profileMode(), DbProfileMode.server);
    });

    test('последний clientId сохраняется', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = ServerConfigStore(prefs, slot: 'alice');

      expect(store.lastClientId(), isNull);
      await store.saveLastClientId('alice');
      expect(store.lastClientId(), 'alice');
    });

    test('слоты клиентов не пересекаются', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final alice = ServerConfigStore(prefs, slot: 'alice');
      final bob = ServerConfigStore(prefs, slot: 'bob');

      await alice.saveServer(const ServerConfig(host: 'a.local', port: 81));
      await alice.saveProfileMode(DbProfileMode.server);

      expect(bob.lastServer(), isNull);
      expect(bob.profileMode(), DbProfileMode.common);
    });
  });

  group('ServerConfig.fromDartDefines', () {
    test('без --dart-define — локальный адрес по умолчанию', () {
      // В тестовом процессе WS_URL не задан.
      expect(ServerConfig.fromDartDefines(), ServerConfig.fallback);
    });
  });
}
