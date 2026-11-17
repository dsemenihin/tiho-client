import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_provider.dart';
import 'data_providers.dart';
import 'notifications_provider.dart';

/// Счётчики непрочитанных сообщений по чатам (chatId -> количество).
///
/// Схема (согласована с пользователем):
/// - при входе в список чатов и при возврате из чата — один SQL с GROUP BY
///   (`AppDatabase.unreadCounts`);
/// - пока список чатов открыт — слушаем WS-фреймы и инкрементим счётчик;
/// - пока открыт чат, ничего не считаем: при возврате всё пересчитает SQL.
///
/// Точность не критична (это индикатор удобства), поэтому дедуп повторов
/// `msg` не делаем — при возврате в список счётчики всё равно пересчитаются.
class UnreadNotifier extends Notifier<Map<String, int>> {
  StreamSubscription<Map<String, dynamic>>? _sub;

  @override
  Map<String, int> build() {
    final ws = ref.watch(wsClientProvider);
    _sub = ws.frames.listen(_onFrame);
    // Провайдер должен жить всё время работы приложения, даже когда
    // список чатов не отрисован.
    ref.keepAlive();
    ref.onDispose(() => _sub?.cancel());

    // Начальный пересчёт по БД.
    Future.microtask(recount);
    return const {};
  }

  /// Пересчитать счётчики по БД (вход в список чатов, возврат из чата).
  Future<void> recount() async {
    final db = ref.read(databaseProvider);
    final myId = switch (ref.read(authProvider).value) {
      AuthAuthenticated(:final clientId) => clientId,
      _ => null,
    };
    if (db == null || myId == null) return;

    try {
      final counts = await db.unreadCounts(myId);
      state = counts;
    } catch (_) {
      // Не критично: оставляем прежние значения.
    }
  }

  /// Обнулить счётчик одного чата (например, при открытии чата).
  void clear(String chatId) {
    if (!state.containsKey(chatId)) return;
    final next = Map<String, int>.from(state)..remove(chatId);
    state = next;
  }

  void _onFrame(Map<String, dynamic> frame) {
    if (frame['type'] != 'msg') return;

    // Пока открыт чат — не считаем: при возврате пересчитает SQL.
    if (ref.read(activeChatIdProvider) != null) return;

    final chatId = frame['chat_id'] as String?;
    if (chatId == null) return;

    // Свои сообщения не считаем (страховка на случай ретрая outbox).
    final from = frame['from'] as String?;
    final me = switch (ref.read(authProvider).value) {
      AuthAuthenticated(:final clientId) => clientId,
      _ => null,
    };
    if (me == null || from == me) return;

    final next = Map<String, int>.from(state);
    next[chatId] = (next[chatId] ?? 0) + 1;
    state = next;
  }
}

final unreadProvider = NotifierProvider<UnreadNotifier, Map<String, int>>(
  UnreadNotifier.new,
);
