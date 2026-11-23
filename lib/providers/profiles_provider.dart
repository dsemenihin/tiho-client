import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import 'data_providers.dart';

/// Профили пользователей (client_id → имя + версия аватарки).
/// Наполняется из `auth_ok.profiles` и кадров `profile` (см. auth_provider).
final profilesProvider = StreamProvider<Map<String, Profile>>((ref) {
  final db = ref.watch(databaseProvider);
  if (db == null) return const Stream.empty();
  return db.watchProfiles();
});

/// Отображаемое имя пользователя: display_name, иначе fallback на client_id.
String displayNameOf(Map<String, Profile> profiles, String clientId) {
  final name = profiles[clientId]?.displayName.trim() ?? '';
  return name.isEmpty ? clientId : name;
}
