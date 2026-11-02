import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../providers/auth_provider.dart';
import '../providers/data_providers.dart';
import 'chat_screen.dart';

final chatsProvider = StreamProvider<List<Chat>>((ref) {
  final db = ref.watch(databaseProvider);
  if (db == null) return const Stream.empty();
  return db.watchChats();
});

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chats = ref.watch(chatsProvider);
    final myId = switch (ref.watch(authProvider).value) {
      AuthAuthenticated(:final clientId) => clientId,
      _ => '?',
    };

    return Scaffold(
      appBar: AppBar(
        title: Text('Чаты — $myId'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: chats.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('Нет чатов'));
          }
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final chat = list[i];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.chat)),
                title: Text(opponentName(chat, myId)),
                subtitle: Text('last_seq: ${chat.lastSeq}'),
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ChatScreen(
                      chatId: chat.chatId,
                      title: opponentName(chat, myId),
                    ),
                  ));
                },
              );
            },
          );
        },
      ),
    );
  }
}

/// Имя оппонента в чате 1-1: members минус myId.
String opponentName(Chat chat, String myId) {
  final parts = chat.membersJson.split(',');
  for (final p in parts) {
    if (p.isNotEmpty && p != myId) return p;
  }
  return parts.where((p) => p.isNotEmpty).join(' ↔ ');
}
