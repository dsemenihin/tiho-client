import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/history_service.dart';
import 'data_providers.dart';

/// Сервис локальной истории (срок хранения, очистка, размеры).
///
/// Зависит от БД: пока пользователь не залогинен (`databaseProvider == null`),
/// провайдер возвращает `null`.
final historyServiceProvider = FutureProvider<HistoryService?>((ref) async {
  final db = ref.watch(databaseProvider);
  if (db == null) return null;
  final prefs = await SharedPreferences.getInstance();
  return HistoryService(db, prefs);
});
