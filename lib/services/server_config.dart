/// Адрес сервера и режим локальной базы (выбор на экране логина).
///
/// Раньше WS/HTTP-адреса были compile-time константами (`--dart-define`).
/// Теперь адрес вводит пользователь, поэтому нужен один источник правды:
/// разбор «host[:port]», построение `http://`/`ws://` URL, имя файла
/// локальной БД и запоминание последнего выбора в `SharedPreferences`.
library;

import 'package:shared_preferences/shared_preferences.dart';

/// Порт по умолчанию, если пользователь ввёл только хост.
const int kDefaultServerPort = 8080;

/// Хост по умолчанию (совпадает с прежним `--dart-define`).
const String kDefaultServerHost = '127.0.0.1';

/// Режим локальной базы.
enum DbProfileMode {
  /// Общий профиль: история и ключи не зависят от адреса сервера —
  /// при переезде достаточно поменять адрес.
  common,

  /// Профиль сервера: у каждого `host:port` своя локальная база.
  server,
}

/// Адрес сервера: только хост и порт (без схемы и пути).
class ServerConfig {
  const ServerConfig({required this.host, required this.port});

  final String host;
  final int port;

  /// Адрес для первого запуска, когда сохранённого ещё нет.
  static const ServerConfig fallback = ServerConfig(
    host: kDefaultServerHost,
    port: kDefaultServerPort,
  );

  /// `host:port` — в таком виде адрес показываем и храним в prefs.
  String get authority => '$host:$port';

  /// База HTTP-запросов (медиа, аватарки, pre-key bundle).
  String get httpBase => 'http://$authority';

  /// WebSocket-адрес: путь `/ws` фиксирован протоколом сервера.
  String get wsUrl => 'ws://$authority/ws';

  /// Суффикс имени локальной БД в режиме [DbProfileMode.server]:
  /// `messenger_<clientId>@<host>_<port>.sqlite`.
  ///
  /// Двоеточия в имени файла избегаем (на Windows запрещены), поэтому
  /// порт отделяется подчёркиванием.
  String get dbSuffix => '@${host}_$port';

  /// Разобрать ввод пользователя. `null` — формат некорректен
  /// (причина — в [parseDetailed]).
  static ServerConfig? parse(String input) => parseDetailed(input).config;

  /// Разбор с текстом ошибки для UI.
  ///
  /// Принимаем только `host[:port]`: `localhost`, IPv4 или домен.
  /// Пустой порт (`host` или `host:`) заменяется на [kDefaultServerPort].
  static ServerParseResult parseDetailed(String raw) {
    final input = raw.trim();
    if (input.isEmpty) {
      return const ServerParseResult(error: 'Укажите адрес сервера');
    }
    if (input.contains('://')) {
      return const ServerParseResult(
        error: 'Введите адрес без схемы: host:port',
      );
    }
    // Путь, параметры, якорь и пробелы внутри адреса не допускаем.
    if (RegExp(r'[\s/?#]').hasMatch(input)) {
      return const ServerParseResult(
        error: 'Адрес должен быть в формате host:port',
      );
    }

    var hostPart = input;
    String? portPart;
    final colon = input.lastIndexOf(':');
    if (colon >= 0) {
      hostPart = input.substring(0, colon);
      portPart = input.substring(colon + 1);
      // Два и более двоеточий — это IPv6, который мы не поддерживаем.
      if (hostPart.contains(':')) {
        return const ServerParseResult(
          error: 'Поддерживается только host:port (без IPv6)',
        );
      }
    }

    final host = hostPart.toLowerCase();
    if (host.isEmpty) {
      return const ServerParseResult(error: 'Укажите имя или IP сервера');
    }
    if (!_kHostRe.hasMatch(host)) {
      return const ServerParseResult(
        error: 'Некорректное имя сервера: только латиница, цифры, «.» и «-»',
      );
    }
    // Числовой хост проверяем как IPv4: `999.1.1.1` — не адрес.
    if (_looksLikeIpv4(host) && !_isValidIpv4(host)) {
      return const ServerParseResult(error: 'Некорректный IP-адрес');
    }

    final portText = portPart?.trim() ?? '';
    if (portText.isEmpty) {
      return ServerParseResult(
        config: ServerConfig(host: host, port: kDefaultServerPort),
      );
    }
    final port = int.tryParse(portText);
    if (port == null || port < 1 || port > 65535) {
      return const ServerParseResult(error: 'Порт должен быть числом 1–65535');
    }
    return ServerParseResult(
      config: ServerConfig(host: host, port: port),
    );
  }

  /// Адрес по умолчанию для первого запуска: берём хост и порт из
  /// `--dart-define WS_URL`, чтобы `flutter run` без ввода работал как раньше.
  static ServerConfig fromDartDefines() {
    const ws = String.fromEnvironment(
      'WS_URL',
      defaultValue: 'ws://127.0.0.1:8080/ws',
    );
    final uri = Uri.tryParse(ws);
    if (uri == null || uri.host.isEmpty) return fallback;
    return ServerConfig(
      host: uri.host.toLowerCase(),
      port: uri.hasPort ? uri.port : kDefaultServerPort,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ServerConfig && other.host == host && other.port == port;

  @override
  int get hashCode => Object.hash(host, port);

  @override
  String toString() => authority;
}

/// Имя хоста: `localhost`, домен или IPv4 — латиница, цифры, «.» и «-».
final RegExp _kHostRe = RegExp(
  r'^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)*$',
);

/// Похоже на IPv4 (только цифры и точки) — такую строку проверяем строже.
bool _looksLikeIpv4(String host) =>
    host.contains('.') && RegExp(r'^[0-9.]+$').hasMatch(host);

/// Четыре числа 0–255 через точку.
bool _isValidIpv4(String host) {
  final parts = host.split('.');
  if (parts.length != 4) return false;
  for (final part in parts) {
    final value = int.tryParse(part);
    if (value == null || value < 0 || value > 255) return false;
  }
  return true;
}

/// Результат разбора адреса: либо [config], либо текст [error] для UI.
class ServerParseResult {
  const ServerParseResult({this.config, this.error});

  final ServerConfig? config;
  final String? error;

  bool get isValid => config != null;
}

/// Ключ локальной БД: `clientId` (общий профиль) или `clientId@host_port`
/// (профиль сервера). Из него строится имя файла `messenger_<ключ>.sqlite`.
String dbKeyFor({
  required String clientId,
  required DbProfileMode mode,
  required ServerConfig? server,
}) {
  if (mode == DbProfileMode.common || server == null) return clientId;
  return '$clientId${server.dbSuffix}';
}

/// Имя файла локальной БД по ключу: `messenger_<dbKey>.sqlite`.
/// Общий хелпер для `database.dart` (открытие) и экрана логина (проверка).
String dbFileName(String dbKey) => 'messenger_$dbKey.sqlite';

/// Хранилище последнего выбора на экране логина.
///
/// Ключи привязаны к слоту клиента (`--dart-define CLIENT_ID`), чтобы
/// несколько клиентов на одной машине не перетирали адрес и профиль.
class ServerConfigStore {
  ServerConfigStore(this._prefs, {required this.slot});

  final SharedPreferences _prefs;
  final String slot;

  static const _kServer = 'server_last';
  static const _kProfile = 'db_profile';
  static const _kLastClient = 'last_client';

  String get _serverKey => '${_kServer}_$slot';
  String get _profileKey => '${_kProfile}_$slot';
  String get _lastClientKey => '${_kLastClient}_$slot';

  /// Последний успешно авторизованный clientId.
  ///
  /// Нужен экрану логина: до `auth_ok` clientId неизвестен, а показать
  /// «Файл: messenger_<clientId>.sqlite» (и есть ли он) уже хочется.
  String? lastClientId() {
    final value = _prefs.getString(_lastClientKey);
    return (value == null || value.isEmpty) ? null : value;
  }

  Future<void> saveLastClientId(String clientId) =>
      _prefs.setString(_lastClientKey, clientId);

  /// Последний сохранённый адрес (null — ещё ни разу не вводили).
  ServerConfig? lastServer() {
    final raw = _prefs.getString(_serverKey);
    if (raw == null || raw.isEmpty) return null;
    return ServerConfig.parse(raw);
  }

  Future<void> saveServer(ServerConfig config) =>
      _prefs.setString(_serverKey, config.authority);

  DbProfileMode profileMode() =>
      _prefs.getString(_profileKey) == DbProfileMode.server.name
      ? DbProfileMode.server
      : DbProfileMode.common;

  Future<void> saveProfileMode(DbProfileMode mode) =>
      _prefs.setString(_profileKey, mode.name);
}
