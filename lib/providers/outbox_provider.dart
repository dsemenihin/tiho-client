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
  }) async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final ws = ref.read(wsClientProvider);
    final clientMsgId = const Uuid().v4();
    final clientTs = DateTime.now().millisecondsSinceEpoch;
    final myId = _myClientId();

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
        ));

    await db.enqueueOutbox(OutboxCompanion.insert(
      clientMsgId: clientMsgId,
      chatId: chatId,
      payload: payload,
      clientTs: clientTs,
    ));

    final ok = ws.sendMsg(
      chatId: chatId,
      clientMsgId: clientMsgId,
      payload: payload,
    );
    if (!ok) {
      await db.updateMessageStatusByClientMsgId(clientMsgId, 'queued');
    }
  }

  /// Повторно отправить всё, что накопилось в outbox (сервер был мёртв).
  /// Вызывается после auth_ok (реконнект). Сервер дедуплицирует по
  /// client_msg_id (seen), так что повтор безопасен.
  Future<void> resendAll() async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final ws = ref.read(wsClientProvider);
    if (!ws.isConnected) return;

    final pending = await db.pendingOutbox();
    for (final row in pending) {
      final ok = ws.sendMsg(
        chatId: row.chatId,
        clientMsgId: row.clientMsgId,
        payload: row.payload,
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
