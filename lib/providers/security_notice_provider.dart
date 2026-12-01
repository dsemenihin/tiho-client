import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Уведомления безопасности для показа баннера в чате (Гибрид-режим TOFU).
///
/// Когда собеседник переустановил приложение, его identity key меняется.
/// Мы автоматически принимаем новый ключ (чтобы чат «сам лечился»), но
/// показываем пользователю жёлтый баннер: «Ключ безопасности изменился».
///
/// Ключ — chat_id, значение — true (баннер активен). Баннер можно закрыть
/// ([dismiss]), тогда запись удаляется.
class SecurityNoticeNotifier extends Notifier<Map<String, bool>> {
  @override
  Map<String, bool> build() => const {};

  /// Помечает чат: показать баннер «ключ безопасности изменился».
  void mark(String chatId) {
    state = {...state, chatId: true};
  }

  /// Скрывает баннер для чата (пользователь закрыл).
  void dismiss(String chatId) {
    if (!state.containsKey(chatId)) return;
    final next = {...state}..remove(chatId);
    state = next;
  }

  /// Активен ли баннер для чата.
  bool isActive(String chatId) => state[chatId] ?? false;
}

final securityNoticeProvider =
    NotifierProvider<SecurityNoticeNotifier, Map<String, bool>>(
      SecurityNoticeNotifier.new,
    );
