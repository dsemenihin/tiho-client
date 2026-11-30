import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:libsignal/libsignal.dart';

import '../data/database.dart';
import '../data/ws_client.dart';
import '../services/signal_service.dart';

const String kWsUrl = String.fromEnvironment(
  'WS_URL',
  defaultValue: 'ws://127.0.0.1:8080/ws',
);

/// Текущий clientId (null, пока не залогинен).
class ClientIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? id) => state = id;
}

final clientIdProvider =
    NotifierProvider<ClientIdNotifier, String?>(ClientIdNotifier.new);

/// БД, зависит от clientId. При смене clientId — новая БД,
/// старая закрывается (ref.onDispose).
final databaseProvider = Provider<AppDatabase?>((ref) {
  final clientId = ref.watch(clientIdProvider);
  if (clientId == null) return null;
  final db = AppDatabase(clientId);
  ref.onDispose(() => db.close());
  return db;
});

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final wsClientProvider = Provider<WsClient>((ref) {
  final client = WsClient(url: kWsUrl);
  ref.onDispose(() => client.dispose());
  return client;
});

/// Сервис E2E-шифрования (libsignal). null, пока нет БД/логина.
/// Адрес — (clientId, deviceId=1): мультиустройство не поддерживаем.
final signalServiceProvider = Provider<SignalService?>((ref) {
  final db = ref.watch(databaseProvider);
  final clientId = ref.watch(clientIdProvider);
  if (db == null || clientId == null) return null;
  return SignalService(
    db: db,
    localAddress: ProtocolAddress(name: clientId, deviceId: 1),
  );
});
