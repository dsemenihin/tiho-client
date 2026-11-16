import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../providers/auth_provider.dart';
import '../providers/data_providers.dart';
import '../providers/presence_provider.dart';
import '../services/video_thumb.dart';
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
                subtitle: _buildPreview(
                  lastMsg,
                  previewStyle.copyWith(
                    fontWeight:
                        unread ? FontWeight.bold : FontWeight.normal,
                  ),
                  isDark,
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

  Widget _buildPreview(Message? m, TextStyle style, bool isDark) {
    if (m == null) {
      return Text('Нет сообщений', style: style, maxLines: 1);
    }
    final media = _parseMedia(m);
    if (media == null) {
      return Text(
        previewText(m.payload),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    }
    final mime = (media['mime'] as String?) ?? '';
    final name = _mediaDisplayName(media);
    final localPath = m.mediaLocalPath;

    // Картинка — мини-превью 20×20 + текст
    if (mime.startsWith('image/') &&
        localPath != null &&
        File(localPath).existsSync()) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              width: 20,
              height: 20,
              child: Image.file(
                File(localPath),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) =>
                    const Icon(Icons.image, size: 20),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Фото',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ],
      );
    }

    // Видео — мини-превью 20×20 (если кадр уже сгенерирован) + текст
    if (mime.startsWith('video/')) {
      final thumb = localPath != null ? thumbPathFor(localPath) : null;
      final hasThumb =
          thumb != null && File(thumb).existsSync();
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasThumb)
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                width: 20,
                height: 20,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      File(thumb),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) =>
                          Icon(Icons.videocam, size: 20, color: style.color),
                    ),
                    const Center(
                      child: Icon(
                        Icons.play_circle_fill,
                        size: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Icon(Icons.videocam, size: 20, color: style.color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              hasThumb ? 'Видео' : name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ],
      );
    }

    // Документ — иконка + имя файла
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.insert_drive_file, size: 20, color: style.color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}

Map<String, dynamic>? _parseMedia(Message m) {
  if (m.mediaJson == null) return null;
  try {
    return jsonDecode(m.mediaJson!) as Map<String, dynamic>;
  } catch (_) {
    return null;
  }
}

String _mediaDisplayName(Map<String, dynamic> media) {
  final name = media['filename'];
  if (name is String && name.isNotEmpty) return name;
  final mime = media['mime'];
  if (mime is String && mime.isNotEmpty) return mime;
  return 'файл';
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
