import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../data/database.dart';
import '../data/ws_client.dart';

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
