import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import 'data_providers.dart';

final messagesProvider =
    StreamProvider.family<List<Message>, String>((ref, chatId) {
  final db = ref.watch(databaseProvider);
  if (db == null) return const Stream.empty();
  return db.watchMessages(chatId);
});
