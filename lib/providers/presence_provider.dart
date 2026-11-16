import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data_providers.dart';

/// Карта clientId -> online. Обновляется кадрами `presence` и
/// снимком из auth_ok (chats[].presence).
class PresenceNotifier extends Notifier<Map<String, bool>> {
  StreamSubscription<Map<String, dynamic>>? _sub;

  @override
  Map<String, bool> build() {
    final ws = ref.read(wsClientProvider);
    _sub = ws.frames.listen((frame) {
      if (frame['type'] != 'presence') return;
      final id = frame['client_id'] as String?;
      final online = frame['online'] as bool?;
      if (id == null || online == null) return;
      state = {...state, id: online};
    });
    ref.onDispose(() => _sub?.cancel());
    return const {};
  }

  void set(String id, bool online) {
    if (state[id] == online) return;
    state = {...state, id: online};
  }

  bool isOnline(String clientId) => state[clientId] ?? false;

  /// Запрашивает актуальный статус участника у сервера (PROTOCOL.md §3.2).
  /// Ответ придёт обычным кадром `presence` и обновит state.
  /// Нужно при открытии чата: push-события могли быть пропущены,
  /// пока чат был закрыт.
  void refresh(String clientId) {
    ref.read(wsClientProvider).sendPresenceQuery(clientId: clientId);
  }
}

final presenceProvider = NotifierProvider<PresenceNotifier, Map<String, bool>>(
  PresenceNotifier.new,
);
