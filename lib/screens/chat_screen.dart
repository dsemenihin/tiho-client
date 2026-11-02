import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../providers/auth_provider.dart';
import '../providers/data_providers.dart';
import '../providers/messages_provider.dart';
import '../providers/outbox_provider.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.chatId, this.title});
  final String chatId;
  final String? title;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  late final FocusNode _focusNode = FocusNode(onKeyEvent: _onKeyEvent);
  int _lastCount = 0;
  int _maxVisibleSeq = 0;
  Timer? _readDebounce;

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final isEnter = event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    if (!isEnter) return KeyEventResult.ignored;
    // Shift+Enter — новая строка (отдаём дальше).
    if (HardwareKeyboard.instance.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    _send();
    return KeyEventResult.handled;
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      try {
        await ref.read(messagesProvider(widget.chatId).future);
        _scrollToBottom(jump: true);
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    _readDebounce?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    // Фокус остаётся в поле — можно печатать дальше.
    _focusNode.requestFocus();
    await ref.read(outboxProvider.notifier).send(
          chatId: widget.chatId,
          payload: text,
        );
    _scrollToBottom(jump: false);
  }

  void _scrollToBottom({required bool jump}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final max = _scrollController.position.maxScrollExtent;
      if (jump) {
        _scrollController.jumpTo(max);
      } else {
        _scrollController.animateTo(
          max,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _scheduleRead() {
    _readDebounce?.cancel();
    _readDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted || _maxVisibleSeq <= 0) return;
      ref.read(wsClientProvider).sendRead(
            chatId: widget.chatId,
            upTo: _maxVisibleSeq,
          );
    });
  }

  String _formatTime(int epochMs) {
    if (epochMs <= 0) return '';
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs);
    final now = DateTime.now();
    final isToday = dt.year == now.year &&
        dt.month == now.month &&
        dt.day == now.day;

    String two(int n) => n.toString().padLeft(2, '0');

    final hhmm = '${two(dt.hour)}:${two(dt.minute)}';
    if (isToday) return hhmm;

    final ymd = '${dt.year}-${two(dt.month)}-${two(dt.day)}';
    return '$ymd $hhmm';
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(messagesProvider(widget.chatId));

    messages.whenData((list) {
      if (list.length > _lastCount) {
        _lastCount = list.length;
        _scrollToBottom(jump: false);
      } else {
        _lastCount = list.length;
      }
    });

    final myId = switch (ref.watch(authProvider).value) {
      AuthAuthenticated(:final clientId) => clientId,
      _ => '',
    };

    final title = widget.title ?? widget.chatId;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(
        children: [
          Expanded(
            child: messages.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Ошибка: $e')),
              data: (list) {
                if (list.isEmpty) {
                  return const Center(child: Text('Нет сообщений'));
                }
                return ListView.builder(
                  controller: _scrollController,
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final m = list[i];
                    final isMine = m.from == myId;
                    final time = _formatTime(m.clientTs);

                    final tile = ListTile(
                      title: Align(
                        alignment: isMine
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Text(m.payload),
                      ),
                      subtitle: isMine
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text('$time · '),
                                Icon(_statusIcon(m.status), size: 14),
                              ],
                            )
                          : Text('${m.from}, $time'),
                    );

                    if (isMine) return tile;

                    return VisibilityDetector(
                      key: Key('msg-${m.chatId}-${m.seq}'),
                      onVisibilityChanged: (info) {
                        if (info.visibleFraction > 0.5 &&
                            m.seq > _maxVisibleSeq) {
                          _maxVisibleSeq = m.seq;
                          _scheduleRead();
                        }
                      },
                      child: tile,
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      minLines: 1,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        hintText: 'Сообщение',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    icon: const Icon(Icons.send),
                    onPressed: _send,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'read':
        return Icons.done_all;
      case 'delivered':
        return Icons.check;
      default:
        return Icons.schedule;
    }
  }
}
