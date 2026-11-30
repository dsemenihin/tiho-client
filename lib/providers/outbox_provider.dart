import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:libsignal/libsignal.dart';
import 'package:uuid/uuid.dart';

import '../data/database.dart';
import '../services/signal_service.dart';
import 'auth_provider.dart';
import 'data_providers.dart';
import 'untrusted_provider.dart';

/// Результат подготовки исходящего сообщения к отправке.
/// [payload] — то, что уходит в кадр `msg` (для E2E — шифротекст).
/// [enc] — тип шифрования в кадре (`none` / `signal`).
/// [waitingKeys] — true, если нет сессии и bundle собеседника недоступен:
/// сообщение остаётся в outbox и уйдёт после получения ключей.
class _Prepared {
  _Prepared(
    this.payload,
    this.enc, {
    this.waitingKeys = false,
    this.untrusted = false,
  });
  final String payload;
  final String enc;
  final bool waitingKeys;

  /// true — identity key собеседника изменился (TOFU). Сообщение не
  /// отправляется, пока пользователь не подтвердит новый ключ.
  final bool untrusted;
}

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

    // В БД храним открытый текст (для поиска/превью). Тип шифрования
    // фиксируем в поле enc: signal — 1:1 с E2E, none — группы/служебные.
    final isE2E = await _isE2EChat(chatId);

    await db.into(db.messages).insert(MessagesCompanion.insert(
          chatId: chatId,
          seq: tempSeq,
          clientMsgId: clientMsgId,
          from: myId,
          payload: payload,
          enc: Value(isE2E ? kEncSignal : kEncNone),
          status: const Value('pending'),
          clientTs: Value(clientTs),
          replyToJson: Value(replyToJson),
          forwardedFromJson: Value(forwardedJson),
          mediaJson: Value(mediaJson),
          mediaLocalPath: Value(mediaLocalPath),
          mediaStatus: Value(media != null ? 'downloaded' : 'none'),
        ));

    // В outbox храним открытый текст: шифруем в момент отправки
    // (сессия может появиться позже, если сейчас ждём ключи).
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

    final prepared = await _prepare(chatId, payload);
    if (prepared.waitingKeys) {
      // Нет ключей собеседника — оставляем в outbox, помечаем статус.
      await db.updateMessageStatusByClientMsgId(clientMsgId, 'waiting_keys');
      return;
    }
    if (prepared.untrusted) {
      // Ключ собеседника изменился — ждём подтверждения пользователя.
      await db.updateMessageStatusByClientMsgId(
        clientMsgId,
        'untrusted_identity',
      );
      // Помечаем собеседника: UI покажет диалог TOFU (fingerprint
      // подтянется в диалоге заново).
      final opp = await _opponentId(chatId);
      if (opp != null) {
        ref.read(pendingUntrustedProvider.notifier).mark(opp, '');
      }
      return;
    }

    final ok = ws.sendMsg(
      chatId: chatId,
      clientMsgId: clientMsgId,
      payload: prepared.payload,
      enc: prepared.enc,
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

      // Шифруем в момент отправки (в outbox лежит открытый текст).
      final prepared = await _prepare(row.chatId, row.payload);
      if (prepared.waitingKeys) {
        // Ключей всё ещё нет — оставляем в outbox, попробуем позже.
        await db.updateMessageStatusByClientMsgId(
          row.clientMsgId,
          'waiting_keys',
        );
        continue;
      }
      if (prepared.untrusted) {
        // Ключ изменился — ждём подтверждения, не отправляем.
        await db.updateMessageStatusByClientMsgId(
          row.clientMsgId,
          'untrusted_identity',
        );
        final opp = await _opponentId(row.chatId);
        if (opp != null) {
          ref.read(pendingUntrustedProvider.notifier).mark(opp, '');
        }
        continue;
      }

      final ok = ws.sendMsg(
        chatId: row.chatId,
        clientMsgId: row.clientMsgId,
        payload: prepared.payload,
        enc: prepared.enc,
        replyTo: replyTo,
        forwardedFrom: forwardedFrom,
        media: media,
      );
      if (!ok) break;
      await db.incrementAttempts(row.clientMsgId);
    }
  }

  /// Готовит payload к отправке: для 1:1 — шифрует (E2E), для групп —
  /// оставляет открытым. Если сессии нет и bundle недоступен — просит
  /// ключи у собеседника и возвращает waitingKeys=true.
  Future<_Prepared> _prepare(String chatId, String plaintext) async {
    final signal = ref.read(signalServiceProvider);
    if (signal == null) return _Prepared(plaintext, kEncNone);

    final opponent = await _opponentId(chatId);
    if (opponent == null) {
      // Группа или не удалось определить собеседника — без E2E.
      return _Prepared(plaintext, kEncNone);
    }

    final remote = ProtocolAddress(name: opponent, deviceId: 1);
    final hasSession = await signal.hasSession(remote);

    PreKeyBundle? bundle;
    if (!hasSession) {
      final token = _token();
      if (token != null) {
        bundle = await signal.fetchBundle(token: token, userId: opponent);
      }
      if (bundle == null) {
        // Ключей нет — просим собеседника опубликовать bundle.
        ref.read(wsClientProvider).sendKeyRequest(to: opponent);
        return _Prepared(plaintext, kEncSignal, waitingKeys: true);
      }
    }

    try {
      final cipher = await signal.encryptToPayload(
        remote,
        Uint8List.fromList(utf8.encode(plaintext)),
        remoteBundle: bundle,
      );
      return _Prepared(cipher, kEncSignal);
    } on UntrustedIdentityError {
      // Ключ собеседника изменился — блокируем отправку до подтверждения.
      return _Prepared(plaintext, kEncSignal, untrusted: true);
    } catch (_) {
      // Шифрование не удалось — не отправляем открытым текстом в 1:1,
      // оставляем в outbox до следующей попытки.
      return _Prepared(plaintext, kEncSignal, waitingKeys: true);
    }
  }

  /// true, если чат 1:1 (ровно 2 участника) — для него включаем E2E.
  Future<bool> _isE2EChat(String chatId) async {
    final opponent = await _opponentId(chatId);
    return opponent != null;
  }

  /// Собеседник в 1:1-чате (единственный участник, кроме меня).
  /// null — если это группа или собеседника определить не удалось.
  Future<String?> _opponentId(String chatId) async {
    final db = ref.read(databaseProvider);
    if (db == null) return null;
    final chat = await db.getChat(chatId);
    if (chat == null) return null;
    final members = chat.membersJson
        .split(',')
        .where((p) => p.isNotEmpty)
        .toList();
    if (members.length != 2) return null; // группа
    final me = _myClientId();
    for (final m in members) {
      if (m != me) return m;
    }
    return null;
  }

  String? _token() {
    // Токен нужен для HTTP /keys. Берём из auth-нотифаера через рефлексию
    // состояния: он хранится в secure storage, но для запроса достаточно
    // того, что мы уже авторизованы (WS подключён).
    return ref.read(authTokenProvider);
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
