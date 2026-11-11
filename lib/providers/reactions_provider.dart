import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database.dart';
import 'data_providers.dart';

const List<String> kDefaultReactions = ['👍', '😁', '🔥', '😢', '🙏', '❤️'];
const String _kRecentKey = 'recent_reactions';
const int _kRecentMax = 6;

/// Последние использованные реакции (до 6). Сохраняется в shared_preferences.
class RecentReactionsNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    _load();
    return kDefaultReactions;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_kRecentKey);
      if (saved != null && saved.isNotEmpty) {
        state = saved;
      }
    } catch (_) {}
  }

  Future<void> push(String emoji) async {
    final list = [...state];
    list.remove(emoji);
    list.insert(0, emoji);
    if (list.length > _kRecentMax) {
      list.removeRange(_kRecentMax, list.length);
    }
    state = list;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_kRecentKey, list);
    } catch (_) {}
  }
}

final recentReactionsProvider =
    NotifierProvider<RecentReactionsNotifier, List<String>>(
  RecentReactionsNotifier.new,
);

/// Реакции чата (все сообщения).
final reactionsProvider =
    StreamProvider.family<List<Reaction>, String>((ref, chatId) {
  final db = ref.watch(databaseProvider);
  if (db == null) return const Stream.empty();
  return db.watchReactions(chatId);
});
