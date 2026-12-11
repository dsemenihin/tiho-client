import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/server_config.dart';
import 'client_slot.dart';

/// Хранилище выбора логина (адрес + режим профиля) для текущего слота.
Future<ServerConfigStore> _store() async {
  final prefs = await SharedPreferences.getInstance();
  return ServerConfigStore(prefs, slot: kClientSlot);
}

/// Текущий адрес сервера.
///
/// build() отдаёт последний сохранённый адрес, иначе — дефолт из
/// `--dart-define`. `auth_provider` дожидается этого значения перед
/// автовходом, поэтому сохранённый сервер не «теряется» при рестарте.
class ServerConfigNotifier extends AsyncNotifier<ServerConfig> {
  @override
  Future<ServerConfig> build() async {
    final store = await _store();
    return store.lastServer() ?? ServerConfig.fromDartDefines();
  }

  /// Сохранить адрес: prefs + состояние (UI видит новое значение сразу).
  Future<void> save(ServerConfig config) async {
    final store = await _store();
    await store.saveServer(config);
    state = AsyncData(config);
  }
}

final serverConfigProvider =
    AsyncNotifierProvider<ServerConfigNotifier, ServerConfig>(
      ServerConfigNotifier.new,
    );

/// Режим локальной базы: общий профиль или профиль сервера.
class DbProfileModeNotifier extends AsyncNotifier<DbProfileMode> {
  @override
  Future<DbProfileMode> build() async {
    final store = await _store();
    return store.profileMode();
  }

  Future<void> save(DbProfileMode mode) async {
    final store = await _store();
    await store.saveProfileMode(mode);
    state = AsyncData(mode);
  }
}

final dbProfileModeProvider =
    AsyncNotifierProvider<DbProfileModeNotifier, DbProfileMode>(
      DbProfileModeNotifier.new,
    );

/// HTTP-база для сетевых сервисов (аватарки, медиа, pre-key bundle).
/// Пока конфиг грузится — дефолтный локальный адрес.
final httpBaseProvider = Provider<String>((ref) {
  final cfg = ref.watch(serverConfigProvider).value;
  return (cfg ?? ServerConfig.fallback).httpBase;
});

/// Последний успешно авторизованный clientId.
///
/// Нужен экрану логина: до `auth_ok` clientId неизвестен, а имя файла
/// локальной базы (`messenger_<clientId>.sqlite`) показать уже хочется.
final lastClientIdProvider = FutureProvider<String?>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return ServerConfigStore(prefs, slot: kClientSlot).lastClientId();
});
