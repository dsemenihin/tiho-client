import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

class Chats extends Table {
  TextColumn get chatId => text()();
  TextColumn get membersJson => text()();
  IntColumn get lastSeq => integer().withDefault(const Constant(0))();
  // Название группы (для 1:1 пусто) — из auth_ok.chats[].title и кадра group.
  TextColumn get title => text().withDefault(const Constant(''))();
  // Версия аватарки группы (sha256) — из auth_ok.chats[].avatar_version.
  TextColumn get avatarVersion => text().withDefault(const Constant(''))();
  // Последняя непустая версия аватарки группы. Нужна как fallback, когда
  // сервер прислал пустую версию (потеря данных): показываем старую картинку
  // из кэша вместо заглушки. Пустая версия с сервера это поле НЕ затирает.
  TextColumn get lastKnownAvatarVersion =>
      text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {chatId};
}

class Messages extends Table {
  TextColumn get chatId => text()();
  IntColumn get seq => integer()();
  TextColumn get clientMsgId => text()();
  TextColumn get from => text()();
  TextColumn get payload => text()();
  TextColumn get enc => text().withDefault(const Constant('none'))();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get clientTs => integer().withDefault(const Constant(0))();
  IntColumn get serverTs => integer().withDefault(const Constant(0))();
  TextColumn get replyToJson => text().nullable()();
  TextColumn get forwardedFromJson => text().nullable()();
  TextColumn get mediaJson => text().nullable()();
  TextColumn get mediaLocalPath => text().nullable()();
  TextColumn get mediaStatus => text().withDefault(const Constant('none'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {chatId, seq};
}

class Outbox extends Table {
  TextColumn get clientMsgId => text()();
  TextColumn get chatId => text()();
  TextColumn get payload => text()();
  IntColumn get clientTs => integer()();
  TextColumn get replyToJson => text().nullable()();
  TextColumn get forwardedFromJson => text().nullable()();
  TextColumn get mediaJson => text().nullable()();
  TextColumn get mediaLocalPath => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get attempts => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {clientMsgId};
}

class ReadHwm extends Table {
  TextColumn get chatId => text()();
  TextColumn get reader => text()();
  IntColumn get upTo => integer()();
  IntColumn get readTs => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {chatId, reader};
}

class Reactions extends Table {
  TextColumn get chatId => text()();
  IntColumn get seq => integer()();
  TextColumn get userId => text()();
  TextColumn get emoji => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {chatId, seq, userId};
}

/// Профили пользователей (имя + версия аватарки).
/// Источник — сервер: `auth_ok.profiles` и кадр `profile`.
class Profiles extends Table {
  TextColumn get clientId => text()();
  TextColumn get displayName => text().withDefault(const Constant(''))();
  TextColumn get avatarVersion => text().withDefault(const Constant(''))();
  // Последняя непустая версия аватарки (fallback при пустой версии с сервера).
  TextColumn get lastKnownAvatarVersion =>
      text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {clientId};
}

@DriftDatabase(tables: [Chats, Messages, Outbox, ReadHwm, Reactions, Profiles])
class AppDatabase extends _$AppDatabase {
  AppDatabase(this.clientId) : super(_openConnection(clientId));

  final String clientId;

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => destructiveFallback;

  // ---------- Chats ----------

  /// Один чат по id (или null, если его ещё нет в БД).
  Future<Chat?> getChat(String chatId) {
    return (select(chats)..where((t) => t.chatId.equals(chatId)))
        .getSingleOrNull();
  }

  Future<void> upsertChat(
    String chatId,
    List<String> members,
    int lastSeq, {
    String title = '',
    String avatarVersion = '',
    String lastKnownAvatarVersion = '',
  }) {
    return into(chats).insertOnConflictUpdate(
      ChatsCompanion.insert(
        chatId: chatId,
        membersJson: members.join(','),
        lastSeq: Value(lastSeq),
        title: Value(title),
        avatarVersion: Value(avatarVersion),
        lastKnownAvatarVersion: Value(lastKnownAvatarVersion),
      ),
    );
  }

  /// Обновляет название и/или версию аватарки группы (кадр `group`).
  /// Пустая строка означает «не менять» — чтобы не затирать данные.
  Future<void> updateChatMeta(
    String chatId, {
    String? title,
    String? avatarVersion,
    String? lastKnownAvatarVersion,
  }) {
    final companion = ChatsCompanion(
      title: title == null ? const Value.absent() : Value(title),
      avatarVersion: avatarVersion == null
          ? const Value.absent()
          : Value(avatarVersion),
      lastKnownAvatarVersion: lastKnownAvatarVersion == null
          ? const Value.absent()
          : Value(lastKnownAvatarVersion),
    );
    return (update(chats)..where((t) => t.chatId.equals(chatId))).write(
      companion,
    );
  }

  Future<void> updateChatLastSeq(String chatId, int lastSeq) {
    return (update(chats)..where((t) => t.chatId.equals(chatId))).write(
      ChatsCompanion(lastSeq: Value(lastSeq)),
    );
  }

  /// Список чатов, отсортированный по времени последнего сообщения
  /// (свежие сверху). Время берём по serverTs, если он есть, иначе clientTs.
  /// Чаты без сообщений оказываются в конце (NULL при DESC).
  Stream<List<Chat>> watchChats() {
    // Время последнего сообщения: serverTs, при нуле — clientTs.
    final lastTs = coalesce<int>([
      messages.serverTs,
      messages.clientTs,
    ]).max();
    final query = select(chats).join([
      leftOuterJoin(messages, messages.chatId.equalsExp(chats.chatId)),
    ])
      ..groupBy([chats.chatId])
      ..orderBy([
        OrderingTerm.desc(lastTs),
        OrderingTerm.asc(chats.chatId),
      ]);
    return query.watch().map(
          (rows) => rows.map((r) => r.readTable(chats)).toList(),
        );
  }

  // ---------- Messages ----------

  Future<bool> insertMessageIfAbsent(MessagesCompanion msg) async {
    final rows = await into(
      messages,
    ).insert(msg, mode: InsertMode.insertOrIgnore);
    return rows > 0;
  }

  Stream<List<Message>> watchMessages(String chatId) {
    return (select(messages)
          ..where((t) => t.chatId.equals(chatId))
          ..orderBy([
            (t) => OrderingTerm.asc(t.clientTs),
            (t) => OrderingTerm.asc(t.seq),
          ]))
        .watch();
  }

  Stream<Map<String, Message>> watchLastMessages() {
    final query = select(messages)
      ..orderBy([
        (t) => OrderingTerm.desc(t.clientTs),
        (t) => OrderingTerm.desc(t.seq),
      ]);
    return query.watch().map((all) {
      final out = <String, Message>{};
      for (final m in all) {
        out.putIfAbsent(m.chatId, () => m);
      }
      return out;
    });
  }

  Future<void> updateMessageStatus(String chatId, int seq, String status) {
    return (update(messages)
          ..where((t) => t.chatId.equals(chatId) & t.seq.equals(seq)))
        .write(MessagesCompanion(status: Value(status)));
  }

  Future<void> updateMessageStatusByClientMsgId(
    String clientMsgId,
    String status,
  ) {
    return (update(messages)..where((t) => t.clientMsgId.equals(clientMsgId)))
        .write(MessagesCompanion(status: Value(status)));
  }

  Future<void> updateMessageAfterResult({
    required String clientMsgId,
    required int seq,
    required String status,
  }) async {
    await (update(messages)..where((t) => t.clientMsgId.equals(clientMsgId)))
        .write(MessagesCompanion(seq: Value(seq), status: Value(status)));
  }

  /// Помечает «прочитанными» только СВОИ сообщения (from == me)
  /// с seq <= upTo. Чужие сообщения не трогаем: ✓✓ ставится
  /// только на собственные сообщения (PROTOCOL.md §6.3).
  Future<void> markOwnMessagesRead(String chatId, String me, int upTo) async {
    await (update(messages)..where(
          (t) =>
              t.chatId.equals(chatId) &
              t.from.equals(me) &
              t.seq.isSmallerOrEqualValue(upTo) &
              t.status.isNotValue('read'),
        ))
        .write(const MessagesCompanion(status: Value('read')));
  }

  /// Удаляет сообщение по client_msg_id (отмена недоставленного).
  Future<void> deleteMessageByClientMsgId(String clientMsgId) async {
    await (delete(messages)..where((t) => t.clientMsgId.equals(clientMsgId)))
        .go();
  }

  Future<void> clearChatMessages(String chatId) async {
    await (delete(messages)..where((t) => t.chatId.equals(chatId))).go();
    await (delete(outbox)..where((t) => t.chatId.equals(chatId))).go();
    await (delete(reactions)..where((t) => t.chatId.equals(chatId))).go();
  }

  // ---------- Outbox ----------

  Future<void> enqueueOutbox(OutboxCompanion row) =>
      into(outbox).insertOnConflictUpdate(row);

  Future<List<OutboxData>> pendingOutbox() =>
      (select(outbox)..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();

  Future<void> removeOutbox(String clientMsgId) =>
      (delete(outbox)..where((t) => t.clientMsgId.equals(clientMsgId))).go();

  Future<void> incrementAttempts(String clientMsgId) async {
    await customUpdate(
      'UPDATE outbox SET attempts = attempts + 1 WHERE client_msg_id = ?',
      variables: [Variable.withString(clientMsgId)],
      updates: {outbox},
    );
  }

  // ---------- ReadHWM ----------

  Future<void> upsertReadHwm(ReadHwmCompanion row) =>
      into(readHwm).insertOnConflictUpdate(row);

  Stream<List<ReadHwmData>> watchReadHwm(String chatId) {
    return (select(readHwm)..where((t) => t.chatId.equals(chatId))).watch();
  }

  /// Количество непрочитанных сообщений по каждому чату.
  ///
  /// Непрочитанное — чужое сообщение (`from != myId`) с `seq` больше моего
  /// `read_hwm.up_to` в этом чате. Считаем одним запросом с GROUP BY:
  /// вызывается при входе в список чатов и при возврате из чата.
  Future<Map<String, int>> unreadCounts(String myId) async {
    final rows = await customSelect(
      '''
      SELECT m.chat_id AS chat_id, COUNT(*) AS cnt
      FROM messages m
      LEFT JOIN read_hwm h
        ON h.chat_id = m.chat_id AND h.reader = ?
      WHERE m."from" != ?
        AND m.seq > COALESCE(h.up_to, 0)
      GROUP BY m.chat_id
      ''',
      variables: [Variable.withString(myId), Variable.withString(myId)],
      readsFrom: {messages, readHwm},
    ).get();

    final out = <String, int>{};
    for (final row in rows) {
      out[row.read<String>('chat_id')] = row.read<int>('cnt');
    }
    return out;
  }

  // ---------- Profiles ----------

  /// Сохраняет профиль пользователя (имя + версия аватарки).
  Future<void> upsertProfile({
    required String clientId,
    required String displayName,
    required String avatarVersion,
    String lastKnownAvatarVersion = '',
  }) {
    return into(profiles).insertOnConflictUpdate(
      ProfilesCompanion.insert(
        clientId: clientId,
        displayName: Value(displayName),
        avatarVersion: Value(avatarVersion),
        lastKnownAvatarVersion: Value(lastKnownAvatarVersion),
      ),
    );
  }

  /// Поток всех известных профилей: client_id → профиль.
  Stream<Map<String, Profile>> watchProfiles() {
    return select(profiles).watch().map(
          (rows) => {for (final r in rows) r.clientId: r},
        );
  }

  // ---------- Reactions ----------

  Future<void> upsertReaction({
    required String chatId,
    required int seq,
    required String userId,
    required String emoji,
  }) async {
    if (emoji.isEmpty) {
      await (delete(reactions)..where(
            (t) =>
                t.chatId.equals(chatId) &
                t.seq.equals(seq) &
                t.userId.equals(userId),
          ))
          .go();
      return;
    }
    await into(reactions).insertOnConflictUpdate(
      ReactionsCompanion.insert(
        chatId: chatId,
        seq: seq,
        userId: userId,
        emoji: emoji,
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Stream<List<Reaction>> watchReactions(String chatId) {
    return (select(reactions)..where((t) => t.chatId.equals(chatId))).watch();
  }

  // ---------- Media ----------

  Future<void> updateMessageMedia({
    required String chatId,
    required int seq,
    String? mediaJson,
    String? mediaLocalPath,
    String? mediaStatus,
  }) async {
    final comp = MessagesCompanion(
      mediaJson: mediaJson != null ? Value(mediaJson) : const Value.absent(),
      mediaLocalPath: mediaLocalPath != null
          ? Value(mediaLocalPath)
          : const Value.absent(),
      mediaStatus: mediaStatus != null
          ? Value(mediaStatus)
          : const Value.absent(),
    );
    await (update(
      messages,
    )..where((t) => t.chatId.equals(chatId) & t.seq.equals(seq))).write(comp);
  }

  Future<void> updateMessageMediaByClientMsgId({
    required String clientMsgId,
    String? mediaLocalPath,
    String? mediaStatus,
  }) async {
    final comp = MessagesCompanion(
      mediaLocalPath: mediaLocalPath != null
          ? Value(mediaLocalPath)
          : const Value.absent(),
      mediaStatus: mediaStatus != null
          ? Value(mediaStatus)
          : const Value.absent(),
    );
    await (update(
      messages,
    )..where((t) => t.clientMsgId.equals(clientMsgId))).write(comp);
  }
}

LazyDatabase _openConnection(String clientId) {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'messenger_$clientId.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
