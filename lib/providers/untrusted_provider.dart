import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Состояние TOFU: собеседники, чей identity key изменился и ждёт
/// подтверждения пользователя. Ключ — client_id собеседника, значение —
/// fingerprint нового ключа (для показа в диалоге).
///
/// Привязано к конкретному userId: подтверждение одного собеседника
/// не сбрасывает ожидание для остальных.
class PendingUntrustedNotifier extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => const {};

  /// Помечает собеседника как «ключ изменился, ждёт подтверждения».
  void mark(String userId, String fingerprint) {
    state = {...state, userId: fingerprint};
  }

  /// Снимает ожидание для собеседника (после подтверждения/отмены).
  void clear(String userId) {
    if (!state.containsKey(userId)) return;
    final next = {...state}..remove(userId);
    state = next;
  }

  /// Есть ли ожидание для собеседника.
  bool isPending(String userId) => state.containsKey(userId);
}

final pendingUntrustedProvider =
    NotifierProvider<PendingUntrustedNotifier, Map<String, String>>(
      PendingUntrustedNotifier.new,
    );
