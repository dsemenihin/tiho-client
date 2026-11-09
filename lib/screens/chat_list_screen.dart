import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../providers/auth_provider.dart';
import '../providers/data_providers.dart';
import '../providers/presence_provider.dart';
import 'chat_screen.dart';
import 'settings_screen.dart';

final chatsProvider = StreamProvider<List<Chat>>((ref) {
  final db = ref.watch(databaseProvider);
  if (db == null) return const Stream.empty();
  return db.watchChats();
});

final lastMessagesProvider = StreamProvider<Map<String, Message>>((ref) {
  final db = ref.watch(databaseProvider);
  if (db == null) return const Stream.empty();
  return db.watchLastMessages();
});

final readHwmProvider =
    StreamProvider.family<List<ReadHwmData>, String>((ref, chatId) {
  final db = ref.watch(databaseProvider);
  if (db == null) return const Stream.empty();
  return db.watchReadHwm(chatId);
});

const _darkBg = Color(0xFF282E33);
const _darkName = Color(0xFFF5F5F5);
const _darkPreview = Color(0xFF7A808A);

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final chats = ref.watch(chatsProvider);
    final lastMessages = ref.watch(lastMessagesProvider).value ?? const {};
    final presence = ref.watch(presenceProvider);
    final myId = switch (ref.watch(authProvider).value) {
      AuthAuthenticated(:final clientId) => clientId,
      _ => '?',
    };

    final nameStyle = TextStyle(
      color: isDark ? _darkName : null,
      fontWeight: FontWeight.w500,
      fontSize: 28,
    );
    final previewStyle = TextStyle(
      color: isDark ? _darkPreview : null,
      fontSize: 20,
    );

    return Scaffold(
      backgroundColor: isDark ? _darkBg : null,
      appBar: AppBar(
        title: Text('Чаты — $myId', style: const TextStyle(fontSize: 28)),
        backgroundColor: isDark ? _darkBg : null,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, size: 28),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: chats.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
        data: (list) {
          return ListView.builder(
            itemCount: list.length + 1,
            itemBuilder: (context, i) {
              // Раздел «Настройки» внизу, с Divider перед ним.
              if (i == list.length) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.settings, size: 28),
                      title: const Text('Настройки',
                          style: TextStyle(fontSize: 28)),
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ));
                      },
                    ),
                  ],
                );
              }

              final chat = list[i];
              final opponent = opponentId(chat, myId);
              final online = presence[opponent] ?? false;

              final lastMsg = lastMessages[chat.chatId];
              final hwm = ref.watch(readHwmProvider(chat.chatId)).value ??
                  const <ReadHwmData>[];
              var myUpTo = 0;
              for (final h in hwm) {
                if (h.reader == myId && h.upTo > myUpTo) myUpTo = h.upTo;
              }
              final unread = lastMsg != null &&
                  lastMsg.from != myId &&
                  lastMsg.seq > myUpTo;

              final preview = previewText(lastMsg?.payload ?? '');

              return ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.chat, size: 28),
                ),
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(opponent, style: nameStyle),
                    const SizedBox(width: 6),
                    if (online) const OnlineDot(),
                  ],
                ),
                subtitle: Text(
                  preview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: previewStyle.copyWith(
                    fontWeight:
                        unread ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ChatScreen(
                      chatId: chat.chatId,
                      title: opponent,
                      opponentId: opponent,
                      membersJson: chat.membersJson,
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

String opponentId(Chat chat, String myId) {
  final parts = chat.membersJson.split(',');
  for (final p in parts) {
    if (p.isNotEmpty && p != myId) return p;
  }
  return '';
}

String previewText(String payload, {int maxChars = 60}) {
  var s = payload.trim();
  s = s.replaceAll(RegExp(r'[\r\n]+'), ' ');
  s = s.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '');
  s = s.trim();
  if (s.length > maxChars) {
    s = '${s.substring(0, maxChars)}...';
  }
  return s;
}

class OnlineDot extends StatelessWidget {
  const OnlineDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      decoration: const BoxDecoration(
        color: Colors.green,
        shape: BoxShape.circle,
      ),
    );
  }
}
