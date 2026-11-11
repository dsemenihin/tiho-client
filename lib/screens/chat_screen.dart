import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../data/database.dart';
import '../providers/auth_provider.dart';
import '../providers/data_providers.dart';
import '../providers/messages_provider.dart';
import '../providers/outbox_provider.dart';
import '../providers/presence_provider.dart';
import '../providers/reactions_provider.dart';
import 'chat_list_screen.dart' show OnlineDot, chatsProvider;

const _darkBg = Color(0xFF18191D);
const _darkInputBg = Color(0xFF282E33);
const _darkMsgBg = Color(0xFF2A2F33);
const _darkMsgText = Color(0xFFF5F5F5);
const _darkTime = Color(0xFF737F87);
const _darkCheck = Color(0xFF40E6C5);
const _darkReactionOwn = Color(0xFF50D4C3);
const _darkReactionOther = Color(0xFF254949);

final _urlRegex = RegExp(r'https?://[^\s]+');

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({
    super.key,
    required this.chatId,
    this.title,
    this.opponentId,
    this.membersJson,
  });
  final String chatId;
  final String? title;
  final String? opponentId;
  final String? membersJson;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  late final FocusNode _focusNode;

  final ItemScrollController _scrollController = ItemScrollController();
  final ItemPositionsListener _positionsListener =
      ItemPositionsListener.create();

  List<Message> _messages = const [];
  int _maxVisibleSeq = 0;
  Timer? _readDebounce;
  bool _didInitialScroll = false;

  Message? _replyTo;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode(onKeyEvent: _onKeyEvent);
    _positionsListener.itemPositions.addListener(_onPositionsChanged);
    Future.microtask(_initialScroll);
  }

  @override
  void dispose() {
    _readDebounce?.cancel();
    _positionsListener.itemPositions.removeListener(_onPositionsChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final isEnter = event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    if (!isEnter) return KeyEventResult.ignored;
    if (HardwareKeyboard.instance.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    _send();
    return KeyEventResult.handled;
  }

  Future<void> _initialScroll() async {
    try {
      final list = await ref.read(messagesProvider(widget.chatId).future);
      if (!mounted || list.isEmpty) return;

      await Future.delayed(const Duration(milliseconds: 150));
      if (!mounted || _didInitialScroll) return;
      if (!_scrollController.isAttached) return;

      final myId = _myId();
      if (myId.isEmpty) return;

      final db = ref.read(databaseProvider);
      if (db == null) return;

      final hwm = await db.watchReadHwm(widget.chatId).first;
      var myUpTo = 0;
      for (final h in hwm) {
        if (h.reader == myId && h.upTo > myUpTo) myUpTo = h.upTo;
      }

      var firstUnread = -1;
      for (var i = 0; i < list.length; i++) {
        final m = list[i];
        if (m.from != myId && m.seq > myUpTo) {
          firstUnread = i;
          break;
        }
      }

      if (!mounted) return;
      _didInitialScroll = true;
      if (firstUnread >= 0) {
        _scrollController.jumpTo(index: firstUnread);
      } else {
        _scrollController.jumpTo(index: list.length - 1);
      }
    } catch (_) {}
  }

  void _onPositionsChanged() {
    if (!_didInitialScroll) return;

    final visible = _positionsListener.itemPositions.value;
    if (visible.isEmpty) return;

    var maxSeq = _maxVisibleSeq;
    final myId = _myId();
    for (final p in visible) {
      if (p.index < 0 || p.index >= _messages.length) continue;
      final m = _messages[p.index];
      if (m.from == myId) continue;
      if (m.seq > maxSeq) maxSeq = m.seq;
    }

    if (maxSeq > _maxVisibleSeq) {
      _maxVisibleSeq = maxSeq;
      _scheduleRead();
    }
  }

  String _myId() {
    return switch (ref.read(authProvider).value) {
      AuthAuthenticated(:final clientId) => clientId,
      _ => '',
    };
  }

  bool _isDeepSeekChat() {
    final members = widget.membersJson ?? '';
    return members.toLowerCase().split(',').contains('deepseek');
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    Map<String, dynamic>? replyTo;
    final r = _replyTo;
    if (r != null) {
      replyTo = {
        'seq': r.seq,
        'from': r.from,
        'preview': previewText(r.payload),
      };
    }
    _controller.clear();
    _replyTo = null;
    _focusNode.requestFocus();
    await ref.read(outboxProvider.notifier).send(
          chatId: widget.chatId,
          payload: text,
          replyTo: replyTo,
        );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Очистить чат?'),
        content: const Text(
          'История сообщений будет удалена на этом устройстве. '
          'У собеседника история останется.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Очистить'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final db = ref.read(databaseProvider);
    if (db == null) return;
    await db.clearChatMessages(widget.chatId);

    if (_isDeepSeekChat()) {
      ref.read(wsClientProvider).sendMsg(
            chatId: widget.chatId,
            clientMsgId: const Uuid().v4(),
            payload: '/reset',
          );
    }
  }

  void _scrollToBottom(int length) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.isAttached) return;
      final last = length - 1;
      if (last >= 0) {
        _scrollController.scrollTo(
          index: last,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _scrollToSeq(int seq) {
    final idx = _messages.indexWhere((m) => m.seq == seq);
    if (idx < 0) return;
    _scrollController.scrollTo(
      index: idx,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  void _scheduleRead() {
    _readDebounce?.cancel();
    _readDebounce = Timer(const Duration(milliseconds: 300), () async {
      if (!mounted || _maxVisibleSeq <= 0) return;
      final seq = _maxVisibleSeq;
      ref.read(wsClientProvider).sendRead(
            chatId: widget.chatId,
            upTo: seq,
          );
      final db = ref.read(databaseProvider);
      final myId = _myId();
      if (db != null && myId.isNotEmpty) {
        await db.upsertReadHwm(ReadHwmCompanion.insert(
          chatId: widget.chatId,
          reader: myId,
          upTo: seq,
          readTs: Value(DateTime.now().millisecondsSinceEpoch),
        ));
      }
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

  Widget _buildMessageText(String text, bool isDark) {
    final baseStyle = TextStyle(
      color: isDark ? _darkMsgText : null,
      fontSize: 24,
    );
    final linkStyle = baseStyle.copyWith(
      color: isDark ? _darkCheck : Colors.blue,
      decoration: TextDecoration.underline,
    );

    final spans = <InlineSpan>[];
    var last = 0;
    for (final match in _urlRegex.allMatches(text)) {
      if (match.start > last) {
        spans.add(TextSpan(
          text: text.substring(last, match.start),
          style: baseStyle,
        ));
      }
      final url = match.group(0)!;
      spans.add(TextSpan(
        text: url,
        style: linkStyle,
        recognizer: _LinkRecognizer(url),
      ));
      last = match.end;
    }
    if (last < text.length) {
      spans.add(TextSpan(text: text.substring(last), style: baseStyle));
    }

    return Text.rich(TextSpan(children: spans));
  }

  Future<void> _showMessageMenu(
    BuildContext context,
    Message m,
    Offset globalPos,
  ) async {
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final result = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(globalPos.dx, globalPos.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      items: [
        const PopupMenuItem<String>(
          value: 'reply',
          child: Row(
            children: [
              Icon(Icons.reply),
              SizedBox(width: 8),
              Text('Ответить', style: TextStyle(fontSize: 20)),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'copy',
          child: Row(
            children: [
              Icon(Icons.copy),
              SizedBox(width: 8),
              Text('Копировать', style: TextStyle(fontSize: 20)),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'forward',
          child: Row(
            children: [
              Icon(Icons.forward),
              SizedBox(width: 8),
              Text('Переслать', style: TextStyle(fontSize: 20)),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'reaction',
          child: Row(
            children: [
              Icon(Icons.emoji_emotions_outlined),
              SizedBox(width: 8),
              Text('Реакция', style: TextStyle(fontSize: 20)),
            ],
          ),
        ),
      ],
    );
    if (!mounted) return;
    if (result == 'reply') {
      setState(() => _replyTo = m);
      _focusNode.requestFocus();
    } else if (result == 'copy') {
      await Clipboard.setData(ClipboardData(text: m.payload));
    } else if (result == 'forward') {
      await _showForwardSheet(m);
    } else if (result == 'reaction') {
      await _showReactionSheet(m);
    }
  }

  Future<void> _showForwardSheet(Message m) async {
    final chatsAsync = ref.read(chatsProvider);
    final chats = chatsAsync.value ?? const <Chat>[];

    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        if (chats.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Нет чатов', style: TextStyle(fontSize: 20)),
          );
        }
        return ListView.builder(
          itemCount: chats.length,
          itemBuilder: (c, i) {
            final chat = chats[i];
            final myId = _myId();
            final opponent = chat.membersJson
                .split(',')
                .firstWhere((p) => p.isNotEmpty && p != myId,
                    orElse: () => chat.chatId);
            return ListTile(
              leading: const Icon(Icons.chat),
              title: Text(opponent, style: const TextStyle(fontSize: 20)),
              onTap: () {
                Navigator.pop(ctx);
                _forwardTo(chat.chatId, m);
              },
            );
          },
        );
      },
    );
  }

  Future<void> _forwardTo(String targetChatId, Message m) async {
    await ref.read(outboxProvider.notifier).send(
          chatId: targetChatId,
          payload: m.payload,
          forwardedFrom: {
            'chat_id': m.chatId,
            'from': m.from,
            'seq': m.seq,
          },
        );
  }

  Future<void> _showReactionSheet(Message m) async {
    final recent = ref.read(recentReactionsProvider);
    final myId = _myId();
    final reactions = ref.read(reactionsProvider(widget.chatId)).value ??
        const <Reaction>[];
    String? current;
    for (final r in reactions) {
      if (r.seq == m.seq && r.userId == myId) {
        current = r.emoji;
      }
    }

    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            return Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final e in recent)
                        _reactionButton(
                          e,
                          selected: e == current,
                          onTap: () {
                            _toggleReaction(m, e, current);
                            Navigator.pop(ctx);
                          },
                        ),
                      IconButton(
                        icon: const Icon(Icons.add_reaction_outlined),
                        onPressed: () => setSheet(() {}),
                        tooltip: 'Ещё',
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 320,
                    child: EmojiPicker(
                      onEmojiSelected: (category, emoji) {
                        _toggleReaction(m, emoji.emoji, current);
                        Navigator.pop(ctx);
                      },
                      config: const Config(
                        height: 256,
                        checkPlatformCompatibility: true,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _reactionButton(String emoji,
      {required bool selected, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.blue.withValues(alpha: 0.2) : null,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? Colors.blue : Colors.grey.withValues(alpha: 0.3),
          ),
        ),
        child: Text(emoji, style: const TextStyle(fontSize: 24)),
      ),
    );
  }

  Future<void> _toggleReaction(Message m, String emoji, String? current) async {
    final ws = ref.read(wsClientProvider);
    final myId = _myId();
    final db = ref.read(databaseProvider);
    if (myId.isEmpty) return;

    final newEmoji = current == emoji ? null : emoji;

    ws.sendReaction(chatId: widget.chatId, seq: m.seq, emoji: newEmoji);
    if (db != null) {
      await db.upsertReaction(
        chatId: widget.chatId,
        seq: m.seq,
        userId: myId,
        emoji: newEmoji ?? '',
      );
    }
    if (newEmoji != null) {
      await ref.read(recentReactionsProvider.notifier).push(newEmoji);
    }
  }

  Map<String, dynamic>? _parseReply(Message m) {
    if (m.replyToJson == null) return null;
    try {
      return jsonDecode(m.replyToJson!) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic>? _parseForwarded(Message m) {
    if (m.forwardedFromJson == null) return null;
    try {
      return jsonDecode(m.forwardedFromJson!) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Widget _replyBlock(
    Map<String, dynamic> reply,
    bool isDark,
    void Function(int seq) onTap,
  ) {
    final from = (reply['from'] as String?) ?? '?';
    final preview = (reply['preview'] as String?) ?? '';
    final seq = (reply['seq'] as int?) ?? 0;
    final color = isDark ? _darkTime : Colors.black54;

    return GestureDetector(
      onTap: seq > 0 ? () => onTap(seq) : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: color, width: 3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              from,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              preview,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _forwardedBlock(Map<String, dynamic> fwd, bool isDark) {
    final from = (fwd['from'] as String?) ?? '?';
    final color = isDark ? _darkTime : Colors.black54;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: color, width: 3),
        ),
      ),
      child: Text(
        'Переслано из $from',
        style: TextStyle(
          color: color,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _reactionsRow(List<Reaction> list, bool isDark) {
    if (list.isEmpty) return const SizedBox.shrink();
    final counts = <String, int>{};
    for (final r in list) {
      counts[r.emoji] = (counts[r.emoji] ?? 0) + 1;
    }
    final myId = _myId();
    final myEmoji = list
        .where((r) => r.userId == myId)
        .map((r) => r.emoji)
        .firstOrNull;

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 4,
        children: [
          for (final e in counts.entries)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isDark
                    ? (e.key == myEmoji
                        ? _darkReactionOwn
                        : _darkReactionOther)
                    : (e.key == myEmoji
                        ? Colors.blue.withValues(alpha: 0.2)
                        : Colors.black12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: e.key == myEmoji
                      ? Colors.blue
                      : Colors.grey.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                '${e.key} ${e.value}',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? _darkMsgText : null,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final messagesAsync = ref.watch(messagesProvider(widget.chatId));
    final reactionsAsync = ref.watch(reactionsProvider(widget.chatId));
    final reactions = reactionsAsync.value ?? const <Reaction>[];

    messagesAsync.whenData((list) {
      if (list.length > _messages.length) {
        _messages = list;
        if (_didInitialScroll) {
          _scrollToBottom(list.length);
        }
      } else {
        _messages = list;
      }
    });

    final reactionsBySeq = <int, List<Reaction>>{};
    for (final r in reactions) {
      reactionsBySeq.putIfAbsent(r.seq, () => []).add(r);
    }

    final myId = _myId();
    final opponentId = widget.opponentId;
    final online = opponentId != null
        ? (ref.watch(presenceProvider)[opponentId] ?? false)
        : false;

    final title = widget.title ?? widget.chatId;

    return Scaffold(
      backgroundColor: isDark ? _darkBg : null,
      appBar: AppBar(
        backgroundColor: isDark ? _darkBg : null,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: const TextStyle(fontSize: 28)),
            if (online) ...[
              const SizedBox(width: 6),
              const OnlineDot(),
            ],
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Очистить чат',
            onPressed: () => _confirmClear(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Ошибка: $e')),
              data: (list) {
                if (list.isEmpty) {
                  return const Center(child: Text('Нет сообщений'));
                }
                return ScrollablePositionedList.builder(
                  key: ValueKey(widget.chatId),
                  itemScrollController: _scrollController,
                  itemPositionsListener: _positionsListener,
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final m = list[i];
                    final isMine = m.from == myId;
                    final time = _formatTime(m.clientTs);
                    final reply = _parseReply(m);
                    final forwarded = _parseForwarded(m);
                    final msgReactions = reactionsBySeq[m.seq] ?? const [];

                    final content = Column(
                      crossAxisAlignment: isMine
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        if (forwarded != null)
                          _forwardedBlock(forwarded, isDark),
                        if (reply != null)
                          _replyBlock(reply, isDark, _scrollToSeq),
                        _buildMessageText(m.payload, isDark),
                        if (msgReactions.isNotEmpty)
                          _reactionsRow(msgReactions, isDark),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isMine ? time : '${m.from}, $time',
                              style: TextStyle(
                                color: isDark ? _darkTime : null,
                                fontSize: 20,
                              ),
                            ),
                            if (isMine) ...[
                              const SizedBox(width: 4),
                              Icon(
                                _statusIcon(m.status),
                                size: 28,
                                color: isDark ? _darkCheck : null,
                              ),
                            ],
                          ],
                        ),
                      ],
                    );

                    final bubble = Container(
                      padding: EdgeInsets.all(isDark ? 15 : 20),
                      decoration: BoxDecoration(
                        color: isDark ? _darkMsgBg : null,
                        borderRadius: BorderRadius.circular(12),
                        border: isDark
                            ? null
                            : Border.all(color: Colors.black12),
                      ),
                      child: content,
                    );

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onLongPress: () {
                        final box = context.findRenderObject() as RenderBox?;
                        final pos = box != null
                            ? box.localToGlobal(Offset.zero)
                            : Offset.zero;
                        _showMessageMenu(context, m, pos);
                      },
                      onSecondaryTapDown: (d) =>
                          _showMessageMenu(context, m, d.globalPosition),
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: isMine ? 100 : 8,
                          right: isMine ? 8 : 100,
                          top: 4,
                          bottom: 4,
                        ),
                        child: Align(
                          alignment: isMine
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: bubble,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          if (_replyTo != null)
            Container(
              color: isDark ? _darkMsgBg : Colors.black12,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'В ответ ${_replyTo!.from}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? _darkMsgText : null,
                          ),
                        ),
                        Text(
                          previewText(_replyTo!.payload),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            color: isDark ? _darkTime : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _replyTo = null),
                  ),
                ],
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
                      style: TextStyle(
                        color: isDark ? _darkMsgText : null,
                        fontSize: 20,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Сообщение',
                        hintStyle: const TextStyle(fontSize: 20),
                        filled: isDark,
                        fillColor: isDark ? _darkInputBg : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: isDark
                              ? BorderSide.none
                              : const BorderSide(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    icon: const Icon(Icons.send, size: 32),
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

class _LinkRecognizer extends TapGestureRecognizer {
  _LinkRecognizer(String url) {
    onTap = () async {
      final uri = Uri.tryParse(url);
      if (uri == null) return;
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    };
  }
}
