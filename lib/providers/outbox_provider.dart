import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/database.dart';
import 'auth_provider.dart';
import 'data_providers.dart';

class OutboxNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> send({
    required String chatId,
    required String payload,
    Map<String, dynamic>? replyTo,
    Map<String, dynamic>? forwardedFrom,
    Map<String, dynamic>? media,
    String? mediaLocalPath,
  }) async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final ws = ref.read(wsClientProvider);
    final clientMsgId = const Uuid().v4();
    final clientTs = DateTime.now().millisecondsSinceEpoch;
    final myId = _myClientId();
    final replyToJson = replyTo != null ? jsonEncode(replyTo) : null;
    final forwardedJson =
        forwardedFrom != null ? jsonEncode(forwardedFrom) : null;
    final mediaJson = media != null ? jsonEncode(media) : null;

    final tempSeq = -DateTime.now().microsecondsSinceEpoch;

    await db.into(db.messages).insert(MessagesCompanion.insert(
          chatId: chatId,
          seq: tempSeq,
          clientMsgId: clientMsgId,
          from: myId,
          payload: payload,
          enc: const Value('none'),
          status: const Value('pending'),
          clientTs: Value(clientTs),
          replyToJson: Value(replyToJson),
          forwardedFromJson: Value(forwardedJson),
          mediaJson: Value(mediaJson),
          mediaLocalPath: Value(mediaLocalPath),
          mediaStatus: Value(media != null ? 'downloaded' : 'none'),
        ));

    await db.enqueueOutbox(OutboxCompanion.insert(
      clientMsgId: clientMsgId,
      chatId: chatId,
      payload: payload,
      clientTs: clientTs,
      replyToJson: Value(replyToJson),
      forwardedFromJson: Value(forwardedJson),
      mediaJson: Value(mediaJson),
      mediaLocalPath: Value(mediaLocalPath),
    ));

    final ok = ws.sendMsg(
      chatId: chatId,
      clientMsgId: clientMsgId,
      payload: payload,
      replyTo: replyTo,
      forwardedFrom: forwardedFrom,
      media: media,
    );
    if (!ok) {
      await db.updateMessageStatusByClientMsgId(clientMsgId, 'queued');
    }
  }

  /// Отмена недоставленного сообщения (PROTOCOL.md §4.5).
  ///
  /// Если сообщение ещё не ушло на сервер (WS недоступен) — удаляем
  /// локально без запроса. Иначе шлём msg_cancel; удаление произойдёт
  /// по кадру msg_cancel_result (cancelled / not_found).
  Future<void> cancel({
    required String chatId,
    required String clientMsgId,
  }) async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final ws = ref.read(wsClientProvider);

    final ok = ws.sendMsgCancel(chatId: chatId, clientMsgId: clientMsgId);
    if (!ok) {
      // На сервер сообщение не попадало — чистим локально.
      await db.deleteMessageByClientMsgId(clientMsgId);
      await db.removeOutbox(clientMsgId);
    }
  }

  Future<void> resendAll() async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final ws = ref.read(wsClientProvider);
    if (!ws.isConnected) return;

    final pending = await db.pendingOutbox();
    for (final row in pending) {
      Map<String, dynamic>? replyTo;
      if (row.replyToJson != null) {
        try {
          replyTo = jsonDecode(row.replyToJson!) as Map<String, dynamic>;
        } catch (_) {}
      }
      Map<String, dynamic>? forwardedFrom;
      if (row.forwardedFromJson != null) {
        try {
          forwardedFrom =
              jsonDecode(row.forwardedFromJson!) as Map<String, dynamic>;
        } catch (_) {}
      }
      Map<String, dynamic>? media;
      if (row.mediaJson != null) {
        try {
          media = jsonDecode(row.mediaJson!) as Map<String, dynamic>;
        } catch (_) {}
      }
      final ok = ws.sendMsg(
        chatId: row.chatId,
        clientMsgId: row.clientMsgId,
        payload: row.payload,
        replyTo: replyTo,
        forwardedFrom: forwardedFrom,
        media: media,
      );
      if (!ok) break;
      await db.incrementAttempts(row.clientMsgId);
    }
  }

  String _myClientId() {
    final auth = ref.read(authProvider);
    return switch (auth.value) {
      AuthAuthenticated(:final clientId) => clientId,
      _ => '',
    };
  }
}

final outboxProvider =
    NotifierProvider<OutboxNotifier, void>(OutboxNotifier.new);
