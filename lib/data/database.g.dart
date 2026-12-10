// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ChatsTable extends Chats with TableInfo<$ChatsTable, Chat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _chatIdMeta = const VerificationMeta('chatId');
  @override
  late final GeneratedColumn<String> chatId = GeneratedColumn<String>(
    'chat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _membersJsonMeta = const VerificationMeta(
    'membersJson',
  );
  @override
  late final GeneratedColumn<String> membersJson = GeneratedColumn<String>(
    'members_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSeqMeta = const VerificationMeta(
    'lastSeq',
  );
  @override
  late final GeneratedColumn<int> lastSeq = GeneratedColumn<int>(
    'last_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _avatarVersionMeta = const VerificationMeta(
    'avatarVersion',
  );
  @override
  late final GeneratedColumn<String> avatarVersion = GeneratedColumn<String>(
    'avatar_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lastKnownAvatarVersionMeta =
      const VerificationMeta('lastKnownAvatarVersion');
  @override
  late final GeneratedColumn<String> lastKnownAvatarVersion =
      GeneratedColumn<String>(
        'last_known_avatar_version',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  @override
  List<GeneratedColumn> get $columns => [
    chatId,
    membersJson,
    lastSeq,
    title,
    avatarVersion,
    lastKnownAvatarVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chats';
  @override
  VerificationContext validateIntegrity(
    Insertable<Chat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('chat_id')) {
      context.handle(
        _chatIdMeta,
        chatId.isAcceptableOrUnknown(data['chat_id']!, _chatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chatIdMeta);
    }
    if (data.containsKey('members_json')) {
      context.handle(
        _membersJsonMeta,
        membersJson.isAcceptableOrUnknown(
          data['members_json']!,
          _membersJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_membersJsonMeta);
    }
    if (data.containsKey('last_seq')) {
      context.handle(
        _lastSeqMeta,
        lastSeq.isAcceptableOrUnknown(data['last_seq']!, _lastSeqMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('avatar_version')) {
      context.handle(
        _avatarVersionMeta,
        avatarVersion.isAcceptableOrUnknown(
          data['avatar_version']!,
          _avatarVersionMeta,
        ),
      );
    }
    if (data.containsKey('last_known_avatar_version')) {
      context.handle(
        _lastKnownAvatarVersionMeta,
        lastKnownAvatarVersion.isAcceptableOrUnknown(
          data['last_known_avatar_version']!,
          _lastKnownAvatarVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {chatId};
  @override
  Chat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Chat(
      chatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_id'],
      )!,
      membersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}members_json'],
      )!,
      lastSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_seq'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      avatarVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_version'],
      )!,
      lastKnownAvatarVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_known_avatar_version'],
      )!,
    );
  }

  @override
  $ChatsTable createAlias(String alias) {
    return $ChatsTable(attachedDatabase, alias);
  }
}

class Chat extends DataClass implements Insertable<Chat> {
  final String chatId;
  final String membersJson;
  final int lastSeq;
  final String title;
  final String avatarVersion;
  final String lastKnownAvatarVersion;
  const Chat({
    required this.chatId,
    required this.membersJson,
    required this.lastSeq,
    required this.title,
    required this.avatarVersion,
    required this.lastKnownAvatarVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['chat_id'] = Variable<String>(chatId);
    map['members_json'] = Variable<String>(membersJson);
    map['last_seq'] = Variable<int>(lastSeq);
    map['title'] = Variable<String>(title);
    map['avatar_version'] = Variable<String>(avatarVersion);
    map['last_known_avatar_version'] = Variable<String>(lastKnownAvatarVersion);
    return map;
  }

  ChatsCompanion toCompanion(bool nullToAbsent) {
    return ChatsCompanion(
      chatId: Value(chatId),
      membersJson: Value(membersJson),
      lastSeq: Value(lastSeq),
      title: Value(title),
      avatarVersion: Value(avatarVersion),
      lastKnownAvatarVersion: Value(lastKnownAvatarVersion),
    );
  }

  factory Chat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Chat(
      chatId: serializer.fromJson<String>(json['chatId']),
      membersJson: serializer.fromJson<String>(json['membersJson']),
      lastSeq: serializer.fromJson<int>(json['lastSeq']),
      title: serializer.fromJson<String>(json['title']),
      avatarVersion: serializer.fromJson<String>(json['avatarVersion']),
      lastKnownAvatarVersion: serializer.fromJson<String>(
        json['lastKnownAvatarVersion'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'chatId': serializer.toJson<String>(chatId),
      'membersJson': serializer.toJson<String>(membersJson),
      'lastSeq': serializer.toJson<int>(lastSeq),
      'title': serializer.toJson<String>(title),
      'avatarVersion': serializer.toJson<String>(avatarVersion),
      'lastKnownAvatarVersion': serializer.toJson<String>(
        lastKnownAvatarVersion,
      ),
    };
  }

  Chat copyWith({
    String? chatId,
    String? membersJson,
    int? lastSeq,
    String? title,
    String? avatarVersion,
    String? lastKnownAvatarVersion,
  }) => Chat(
    chatId: chatId ?? this.chatId,
    membersJson: membersJson ?? this.membersJson,
    lastSeq: lastSeq ?? this.lastSeq,
    title: title ?? this.title,
    avatarVersion: avatarVersion ?? this.avatarVersion,
    lastKnownAvatarVersion:
        lastKnownAvatarVersion ?? this.lastKnownAvatarVersion,
  );
  Chat copyWithCompanion(ChatsCompanion data) {
    return Chat(
      chatId: data.chatId.present ? data.chatId.value : this.chatId,
      membersJson: data.membersJson.present
          ? data.membersJson.value
          : this.membersJson,
      lastSeq: data.lastSeq.present ? data.lastSeq.value : this.lastSeq,
      title: data.title.present ? data.title.value : this.title,
      avatarVersion: data.avatarVersion.present
          ? data.avatarVersion.value
          : this.avatarVersion,
      lastKnownAvatarVersion: data.lastKnownAvatarVersion.present
          ? data.lastKnownAvatarVersion.value
          : this.lastKnownAvatarVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Chat(')
          ..write('chatId: $chatId, ')
          ..write('membersJson: $membersJson, ')
          ..write('lastSeq: $lastSeq, ')
          ..write('title: $title, ')
          ..write('avatarVersion: $avatarVersion, ')
          ..write('lastKnownAvatarVersion: $lastKnownAvatarVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    chatId,
    membersJson,
    lastSeq,
    title,
    avatarVersion,
    lastKnownAvatarVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Chat &&
          other.chatId == this.chatId &&
          other.membersJson == this.membersJson &&
          other.lastSeq == this.lastSeq &&
          other.title == this.title &&
          other.avatarVersion == this.avatarVersion &&
          other.lastKnownAvatarVersion == this.lastKnownAvatarVersion);
}

class ChatsCompanion extends UpdateCompanion<Chat> {
  final Value<String> chatId;
  final Value<String> membersJson;
  final Value<int> lastSeq;
  final Value<String> title;
  final Value<String> avatarVersion;
  final Value<String> lastKnownAvatarVersion;
  final Value<int> rowid;
  const ChatsCompanion({
    this.chatId = const Value.absent(),
    this.membersJson = const Value.absent(),
    this.lastSeq = const Value.absent(),
    this.title = const Value.absent(),
    this.avatarVersion = const Value.absent(),
    this.lastKnownAvatarVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChatsCompanion.insert({
    required String chatId,
    required String membersJson,
    this.lastSeq = const Value.absent(),
    this.title = const Value.absent(),
    this.avatarVersion = const Value.absent(),
    this.lastKnownAvatarVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : chatId = Value(chatId),
       membersJson = Value(membersJson);
  static Insertable<Chat> custom({
    Expression<String>? chatId,
    Expression<String>? membersJson,
    Expression<int>? lastSeq,
    Expression<String>? title,
    Expression<String>? avatarVersion,
    Expression<String>? lastKnownAvatarVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (chatId != null) 'chat_id': chatId,
      if (membersJson != null) 'members_json': membersJson,
      if (lastSeq != null) 'last_seq': lastSeq,
      if (title != null) 'title': title,
      if (avatarVersion != null) 'avatar_version': avatarVersion,
      if (lastKnownAvatarVersion != null)
        'last_known_avatar_version': lastKnownAvatarVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChatsCompanion copyWith({
    Value<String>? chatId,
    Value<String>? membersJson,
    Value<int>? lastSeq,
    Value<String>? title,
    Value<String>? avatarVersion,
    Value<String>? lastKnownAvatarVersion,
    Value<int>? rowid,
  }) {
    return ChatsCompanion(
      chatId: chatId ?? this.chatId,
      membersJson: membersJson ?? this.membersJson,
      lastSeq: lastSeq ?? this.lastSeq,
      title: title ?? this.title,
      avatarVersion: avatarVersion ?? this.avatarVersion,
      lastKnownAvatarVersion:
          lastKnownAvatarVersion ?? this.lastKnownAvatarVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (chatId.present) {
      map['chat_id'] = Variable<String>(chatId.value);
    }
    if (membersJson.present) {
      map['members_json'] = Variable<String>(membersJson.value);
    }
    if (lastSeq.present) {
      map['last_seq'] = Variable<int>(lastSeq.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (avatarVersion.present) {
      map['avatar_version'] = Variable<String>(avatarVersion.value);
    }
    if (lastKnownAvatarVersion.present) {
      map['last_known_avatar_version'] = Variable<String>(
        lastKnownAvatarVersion.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatsCompanion(')
          ..write('chatId: $chatId, ')
          ..write('membersJson: $membersJson, ')
          ..write('lastSeq: $lastSeq, ')
          ..write('title: $title, ')
          ..write('avatarVersion: $avatarVersion, ')
          ..write('lastKnownAvatarVersion: $lastKnownAvatarVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MessagesTable extends Messages with TableInfo<$MessagesTable, Message> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _chatIdMeta = const VerificationMeta('chatId');
  @override
  late final GeneratedColumn<String> chatId = GeneratedColumn<String>(
    'chat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientMsgIdMeta = const VerificationMeta(
    'clientMsgId',
  );
  @override
  late final GeneratedColumn<String> clientMsgId = GeneratedColumn<String>(
    'client_msg_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromMeta = const VerificationMeta('from');
  @override
  late final GeneratedColumn<String> from = GeneratedColumn<String>(
    'from',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _encMeta = const VerificationMeta('enc');
  @override
  late final GeneratedColumn<String> enc = GeneratedColumn<String>(
    'enc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _clientTsMeta = const VerificationMeta(
    'clientTs',
  );
  @override
  late final GeneratedColumn<int> clientTs = GeneratedColumn<int>(
    'client_ts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _serverTsMeta = const VerificationMeta(
    'serverTs',
  );
  @override
  late final GeneratedColumn<int> serverTs = GeneratedColumn<int>(
    'server_ts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _replyToJsonMeta = const VerificationMeta(
    'replyToJson',
  );
  @override
  late final GeneratedColumn<String> replyToJson = GeneratedColumn<String>(
    'reply_to_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _forwardedFromJsonMeta = const VerificationMeta(
    'forwardedFromJson',
  );
  @override
  late final GeneratedColumn<String> forwardedFromJson =
      GeneratedColumn<String>(
        'forwarded_from_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _mediaJsonMeta = const VerificationMeta(
    'mediaJson',
  );
  @override
  late final GeneratedColumn<String> mediaJson = GeneratedColumn<String>(
    'media_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaLocalPathMeta = const VerificationMeta(
    'mediaLocalPath',
  );
  @override
  late final GeneratedColumn<String> mediaLocalPath = GeneratedColumn<String>(
    'media_local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaStatusMeta = const VerificationMeta(
    'mediaStatus',
  );
  @override
  late final GeneratedColumn<String> mediaStatus = GeneratedColumn<String>(
    'media_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    chatId,
    seq,
    clientMsgId,
    from,
    payload,
    enc,
    status,
    clientTs,
    serverTs,
    replyToJson,
    forwardedFromJson,
    mediaJson,
    mediaLocalPath,
    mediaStatus,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<Message> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('chat_id')) {
      context.handle(
        _chatIdMeta,
        chatId.isAcceptableOrUnknown(data['chat_id']!, _chatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chatIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('client_msg_id')) {
      context.handle(
        _clientMsgIdMeta,
        clientMsgId.isAcceptableOrUnknown(
          data['client_msg_id']!,
          _clientMsgIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientMsgIdMeta);
    }
    if (data.containsKey('from')) {
      context.handle(
        _fromMeta,
        from.isAcceptableOrUnknown(data['from']!, _fromMeta),
      );
    } else if (isInserting) {
      context.missing(_fromMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('enc')) {
      context.handle(
        _encMeta,
        enc.isAcceptableOrUnknown(data['enc']!, _encMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('client_ts')) {
      context.handle(
        _clientTsMeta,
        clientTs.isAcceptableOrUnknown(data['client_ts']!, _clientTsMeta),
      );
    }
    if (data.containsKey('server_ts')) {
      context.handle(
        _serverTsMeta,
        serverTs.isAcceptableOrUnknown(data['server_ts']!, _serverTsMeta),
      );
    }
    if (data.containsKey('reply_to_json')) {
      context.handle(
        _replyToJsonMeta,
        replyToJson.isAcceptableOrUnknown(
          data['reply_to_json']!,
          _replyToJsonMeta,
        ),
      );
    }
    if (data.containsKey('forwarded_from_json')) {
      context.handle(
        _forwardedFromJsonMeta,
        forwardedFromJson.isAcceptableOrUnknown(
          data['forwarded_from_json']!,
          _forwardedFromJsonMeta,
        ),
      );
    }
    if (data.containsKey('media_json')) {
      context.handle(
        _mediaJsonMeta,
        mediaJson.isAcceptableOrUnknown(data['media_json']!, _mediaJsonMeta),
      );
    }
    if (data.containsKey('media_local_path')) {
      context.handle(
        _mediaLocalPathMeta,
        mediaLocalPath.isAcceptableOrUnknown(
          data['media_local_path']!,
          _mediaLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('media_status')) {
      context.handle(
        _mediaStatusMeta,
        mediaStatus.isAcceptableOrUnknown(
          data['media_status']!,
          _mediaStatusMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {chatId, seq};
  @override
  Message map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Message(
      chatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      clientMsgId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_msg_id'],
      )!,
      from: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      enc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}enc'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      clientTs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_ts'],
      )!,
      serverTs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_ts'],
      )!,
      replyToJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reply_to_json'],
      ),
      forwardedFromJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}forwarded_from_json'],
      ),
      mediaJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_json'],
      ),
      mediaLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_local_path'],
      ),
      mediaStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MessagesTable createAlias(String alias) {
    return $MessagesTable(attachedDatabase, alias);
  }
}

class Message extends DataClass implements Insertable<Message> {
  final String chatId;
  final int seq;
  final String clientMsgId;
  final String from;
  final String payload;
  final String enc;
  final String status;
  final int clientTs;
  final int serverTs;
  final String? replyToJson;
  final String? forwardedFromJson;
  final String? mediaJson;
  final String? mediaLocalPath;
  final String mediaStatus;
  final DateTime createdAt;
  const Message({
    required this.chatId,
    required this.seq,
    required this.clientMsgId,
    required this.from,
    required this.payload,
    required this.enc,
    required this.status,
    required this.clientTs,
    required this.serverTs,
    this.replyToJson,
    this.forwardedFromJson,
    this.mediaJson,
    this.mediaLocalPath,
    required this.mediaStatus,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['chat_id'] = Variable<String>(chatId);
    map['seq'] = Variable<int>(seq);
    map['client_msg_id'] = Variable<String>(clientMsgId);
    map['from'] = Variable<String>(from);
    map['payload'] = Variable<String>(payload);
    map['enc'] = Variable<String>(enc);
    map['status'] = Variable<String>(status);
    map['client_ts'] = Variable<int>(clientTs);
    map['server_ts'] = Variable<int>(serverTs);
    if (!nullToAbsent || replyToJson != null) {
      map['reply_to_json'] = Variable<String>(replyToJson);
    }
    if (!nullToAbsent || forwardedFromJson != null) {
      map['forwarded_from_json'] = Variable<String>(forwardedFromJson);
    }
    if (!nullToAbsent || mediaJson != null) {
      map['media_json'] = Variable<String>(mediaJson);
    }
    if (!nullToAbsent || mediaLocalPath != null) {
      map['media_local_path'] = Variable<String>(mediaLocalPath);
    }
    map['media_status'] = Variable<String>(mediaStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MessagesCompanion toCompanion(bool nullToAbsent) {
    return MessagesCompanion(
      chatId: Value(chatId),
      seq: Value(seq),
      clientMsgId: Value(clientMsgId),
      from: Value(from),
      payload: Value(payload),
      enc: Value(enc),
      status: Value(status),
      clientTs: Value(clientTs),
      serverTs: Value(serverTs),
      replyToJson: replyToJson == null && nullToAbsent
          ? const Value.absent()
          : Value(replyToJson),
      forwardedFromJson: forwardedFromJson == null && nullToAbsent
          ? const Value.absent()
          : Value(forwardedFromJson),
      mediaJson: mediaJson == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaJson),
      mediaLocalPath: mediaLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaLocalPath),
      mediaStatus: Value(mediaStatus),
      createdAt: Value(createdAt),
    );
  }

  factory Message.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Message(
      chatId: serializer.fromJson<String>(json['chatId']),
      seq: serializer.fromJson<int>(json['seq']),
      clientMsgId: serializer.fromJson<String>(json['clientMsgId']),
      from: serializer.fromJson<String>(json['from']),
      payload: serializer.fromJson<String>(json['payload']),
      enc: serializer.fromJson<String>(json['enc']),
      status: serializer.fromJson<String>(json['status']),
      clientTs: serializer.fromJson<int>(json['clientTs']),
      serverTs: serializer.fromJson<int>(json['serverTs']),
      replyToJson: serializer.fromJson<String?>(json['replyToJson']),
      forwardedFromJson: serializer.fromJson<String?>(
        json['forwardedFromJson'],
      ),
      mediaJson: serializer.fromJson<String?>(json['mediaJson']),
      mediaLocalPath: serializer.fromJson<String?>(json['mediaLocalPath']),
      mediaStatus: serializer.fromJson<String>(json['mediaStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'chatId': serializer.toJson<String>(chatId),
      'seq': serializer.toJson<int>(seq),
      'clientMsgId': serializer.toJson<String>(clientMsgId),
      'from': serializer.toJson<String>(from),
      'payload': serializer.toJson<String>(payload),
      'enc': serializer.toJson<String>(enc),
      'status': serializer.toJson<String>(status),
      'clientTs': serializer.toJson<int>(clientTs),
      'serverTs': serializer.toJson<int>(serverTs),
      'replyToJson': serializer.toJson<String?>(replyToJson),
      'forwardedFromJson': serializer.toJson<String?>(forwardedFromJson),
      'mediaJson': serializer.toJson<String?>(mediaJson),
      'mediaLocalPath': serializer.toJson<String?>(mediaLocalPath),
      'mediaStatus': serializer.toJson<String>(mediaStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Message copyWith({
    String? chatId,
    int? seq,
    String? clientMsgId,
    String? from,
    String? payload,
    String? enc,
    String? status,
    int? clientTs,
    int? serverTs,
    Value<String?> replyToJson = const Value.absent(),
    Value<String?> forwardedFromJson = const Value.absent(),
    Value<String?> mediaJson = const Value.absent(),
    Value<String?> mediaLocalPath = const Value.absent(),
    String? mediaStatus,
    DateTime? createdAt,
  }) => Message(
    chatId: chatId ?? this.chatId,
    seq: seq ?? this.seq,
    clientMsgId: clientMsgId ?? this.clientMsgId,
    from: from ?? this.from,
    payload: payload ?? this.payload,
    enc: enc ?? this.enc,
    status: status ?? this.status,
    clientTs: clientTs ?? this.clientTs,
    serverTs: serverTs ?? this.serverTs,
    replyToJson: replyToJson.present ? replyToJson.value : this.replyToJson,
    forwardedFromJson: forwardedFromJson.present
        ? forwardedFromJson.value
        : this.forwardedFromJson,
    mediaJson: mediaJson.present ? mediaJson.value : this.mediaJson,
    mediaLocalPath: mediaLocalPath.present
        ? mediaLocalPath.value
        : this.mediaLocalPath,
    mediaStatus: mediaStatus ?? this.mediaStatus,
    createdAt: createdAt ?? this.createdAt,
  );
  Message copyWithCompanion(MessagesCompanion data) {
    return Message(
      chatId: data.chatId.present ? data.chatId.value : this.chatId,
      seq: data.seq.present ? data.seq.value : this.seq,
      clientMsgId: data.clientMsgId.present
          ? data.clientMsgId.value
          : this.clientMsgId,
      from: data.from.present ? data.from.value : this.from,
      payload: data.payload.present ? data.payload.value : this.payload,
      enc: data.enc.present ? data.enc.value : this.enc,
      status: data.status.present ? data.status.value : this.status,
      clientTs: data.clientTs.present ? data.clientTs.value : this.clientTs,
      serverTs: data.serverTs.present ? data.serverTs.value : this.serverTs,
      replyToJson: data.replyToJson.present
          ? data.replyToJson.value
          : this.replyToJson,
      forwardedFromJson: data.forwardedFromJson.present
          ? data.forwardedFromJson.value
          : this.forwardedFromJson,
      mediaJson: data.mediaJson.present ? data.mediaJson.value : this.mediaJson,
      mediaLocalPath: data.mediaLocalPath.present
          ? data.mediaLocalPath.value
          : this.mediaLocalPath,
      mediaStatus: data.mediaStatus.present
          ? data.mediaStatus.value
          : this.mediaStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Message(')
          ..write('chatId: $chatId, ')
          ..write('seq: $seq, ')
          ..write('clientMsgId: $clientMsgId, ')
          ..write('from: $from, ')
          ..write('payload: $payload, ')
          ..write('enc: $enc, ')
          ..write('status: $status, ')
          ..write('clientTs: $clientTs, ')
          ..write('serverTs: $serverTs, ')
          ..write('replyToJson: $replyToJson, ')
          ..write('forwardedFromJson: $forwardedFromJson, ')
          ..write('mediaJson: $mediaJson, ')
          ..write('mediaLocalPath: $mediaLocalPath, ')
          ..write('mediaStatus: $mediaStatus, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    chatId,
    seq,
    clientMsgId,
    from,
    payload,
    enc,
    status,
    clientTs,
    serverTs,
    replyToJson,
    forwardedFromJson,
    mediaJson,
    mediaLocalPath,
    mediaStatus,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Message &&
          other.chatId == this.chatId &&
          other.seq == this.seq &&
          other.clientMsgId == this.clientMsgId &&
          other.from == this.from &&
          other.payload == this.payload &&
          other.enc == this.enc &&
          other.status == this.status &&
          other.clientTs == this.clientTs &&
          other.serverTs == this.serverTs &&
          other.replyToJson == this.replyToJson &&
          other.forwardedFromJson == this.forwardedFromJson &&
          other.mediaJson == this.mediaJson &&
          other.mediaLocalPath == this.mediaLocalPath &&
          other.mediaStatus == this.mediaStatus &&
          other.createdAt == this.createdAt);
}

class MessagesCompanion extends UpdateCompanion<Message> {
  final Value<String> chatId;
  final Value<int> seq;
  final Value<String> clientMsgId;
  final Value<String> from;
  final Value<String> payload;
  final Value<String> enc;
  final Value<String> status;
  final Value<int> clientTs;
  final Value<int> serverTs;
  final Value<String?> replyToJson;
  final Value<String?> forwardedFromJson;
  final Value<String?> mediaJson;
  final Value<String?> mediaLocalPath;
  final Value<String> mediaStatus;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MessagesCompanion({
    this.chatId = const Value.absent(),
    this.seq = const Value.absent(),
    this.clientMsgId = const Value.absent(),
    this.from = const Value.absent(),
    this.payload = const Value.absent(),
    this.enc = const Value.absent(),
    this.status = const Value.absent(),
    this.clientTs = const Value.absent(),
    this.serverTs = const Value.absent(),
    this.replyToJson = const Value.absent(),
    this.forwardedFromJson = const Value.absent(),
    this.mediaJson = const Value.absent(),
    this.mediaLocalPath = const Value.absent(),
    this.mediaStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessagesCompanion.insert({
    required String chatId,
    required int seq,
    required String clientMsgId,
    required String from,
    required String payload,
    this.enc = const Value.absent(),
    this.status = const Value.absent(),
    this.clientTs = const Value.absent(),
    this.serverTs = const Value.absent(),
    this.replyToJson = const Value.absent(),
    this.forwardedFromJson = const Value.absent(),
    this.mediaJson = const Value.absent(),
    this.mediaLocalPath = const Value.absent(),
    this.mediaStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : chatId = Value(chatId),
       seq = Value(seq),
       clientMsgId = Value(clientMsgId),
       from = Value(from),
       payload = Value(payload);
  static Insertable<Message> custom({
    Expression<String>? chatId,
    Expression<int>? seq,
    Expression<String>? clientMsgId,
    Expression<String>? from,
    Expression<String>? payload,
    Expression<String>? enc,
    Expression<String>? status,
    Expression<int>? clientTs,
    Expression<int>? serverTs,
    Expression<String>? replyToJson,
    Expression<String>? forwardedFromJson,
    Expression<String>? mediaJson,
    Expression<String>? mediaLocalPath,
    Expression<String>? mediaStatus,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (chatId != null) 'chat_id': chatId,
      if (seq != null) 'seq': seq,
      if (clientMsgId != null) 'client_msg_id': clientMsgId,
      if (from != null) 'from': from,
      if (payload != null) 'payload': payload,
      if (enc != null) 'enc': enc,
      if (status != null) 'status': status,
      if (clientTs != null) 'client_ts': clientTs,
      if (serverTs != null) 'server_ts': serverTs,
      if (replyToJson != null) 'reply_to_json': replyToJson,
      if (forwardedFromJson != null) 'forwarded_from_json': forwardedFromJson,
      if (mediaJson != null) 'media_json': mediaJson,
      if (mediaLocalPath != null) 'media_local_path': mediaLocalPath,
      if (mediaStatus != null) 'media_status': mediaStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessagesCompanion copyWith({
    Value<String>? chatId,
    Value<int>? seq,
    Value<String>? clientMsgId,
    Value<String>? from,
    Value<String>? payload,
    Value<String>? enc,
    Value<String>? status,
    Value<int>? clientTs,
    Value<int>? serverTs,
    Value<String?>? replyToJson,
    Value<String?>? forwardedFromJson,
    Value<String?>? mediaJson,
    Value<String?>? mediaLocalPath,
    Value<String>? mediaStatus,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MessagesCompanion(
      chatId: chatId ?? this.chatId,
      seq: seq ?? this.seq,
      clientMsgId: clientMsgId ?? this.clientMsgId,
      from: from ?? this.from,
      payload: payload ?? this.payload,
      enc: enc ?? this.enc,
      status: status ?? this.status,
      clientTs: clientTs ?? this.clientTs,
      serverTs: serverTs ?? this.serverTs,
      replyToJson: replyToJson ?? this.replyToJson,
      forwardedFromJson: forwardedFromJson ?? this.forwardedFromJson,
      mediaJson: mediaJson ?? this.mediaJson,
      mediaLocalPath: mediaLocalPath ?? this.mediaLocalPath,
      mediaStatus: mediaStatus ?? this.mediaStatus,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (chatId.present) {
      map['chat_id'] = Variable<String>(chatId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (clientMsgId.present) {
      map['client_msg_id'] = Variable<String>(clientMsgId.value);
    }
    if (from.present) {
      map['from'] = Variable<String>(from.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (enc.present) {
      map['enc'] = Variable<String>(enc.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (clientTs.present) {
      map['client_ts'] = Variable<int>(clientTs.value);
    }
    if (serverTs.present) {
      map['server_ts'] = Variable<int>(serverTs.value);
    }
    if (replyToJson.present) {
      map['reply_to_json'] = Variable<String>(replyToJson.value);
    }
    if (forwardedFromJson.present) {
      map['forwarded_from_json'] = Variable<String>(forwardedFromJson.value);
    }
    if (mediaJson.present) {
      map['media_json'] = Variable<String>(mediaJson.value);
    }
    if (mediaLocalPath.present) {
      map['media_local_path'] = Variable<String>(mediaLocalPath.value);
    }
    if (mediaStatus.present) {
      map['media_status'] = Variable<String>(mediaStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessagesCompanion(')
          ..write('chatId: $chatId, ')
          ..write('seq: $seq, ')
          ..write('clientMsgId: $clientMsgId, ')
          ..write('from: $from, ')
          ..write('payload: $payload, ')
          ..write('enc: $enc, ')
          ..write('status: $status, ')
          ..write('clientTs: $clientTs, ')
          ..write('serverTs: $serverTs, ')
          ..write('replyToJson: $replyToJson, ')
          ..write('forwardedFromJson: $forwardedFromJson, ')
          ..write('mediaJson: $mediaJson, ')
          ..write('mediaLocalPath: $mediaLocalPath, ')
          ..write('mediaStatus: $mediaStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _clientMsgIdMeta = const VerificationMeta(
    'clientMsgId',
  );
  @override
  late final GeneratedColumn<String> clientMsgId = GeneratedColumn<String>(
    'client_msg_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chatIdMeta = const VerificationMeta('chatId');
  @override
  late final GeneratedColumn<String> chatId = GeneratedColumn<String>(
    'chat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientTsMeta = const VerificationMeta(
    'clientTs',
  );
  @override
  late final GeneratedColumn<int> clientTs = GeneratedColumn<int>(
    'client_ts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _replyToJsonMeta = const VerificationMeta(
    'replyToJson',
  );
  @override
  late final GeneratedColumn<String> replyToJson = GeneratedColumn<String>(
    'reply_to_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _forwardedFromJsonMeta = const VerificationMeta(
    'forwardedFromJson',
  );
  @override
  late final GeneratedColumn<String> forwardedFromJson =
      GeneratedColumn<String>(
        'forwarded_from_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _mediaJsonMeta = const VerificationMeta(
    'mediaJson',
  );
  @override
  late final GeneratedColumn<String> mediaJson = GeneratedColumn<String>(
    'media_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaLocalPathMeta = const VerificationMeta(
    'mediaLocalPath',
  );
  @override
  late final GeneratedColumn<String> mediaLocalPath = GeneratedColumn<String>(
    'media_local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    clientMsgId,
    chatId,
    payload,
    clientTs,
    replyToJson,
    forwardedFromJson,
    mediaJson,
    mediaLocalPath,
    createdAt,
    attempts,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_msg_id')) {
      context.handle(
        _clientMsgIdMeta,
        clientMsgId.isAcceptableOrUnknown(
          data['client_msg_id']!,
          _clientMsgIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientMsgIdMeta);
    }
    if (data.containsKey('chat_id')) {
      context.handle(
        _chatIdMeta,
        chatId.isAcceptableOrUnknown(data['chat_id']!, _chatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chatIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('client_ts')) {
      context.handle(
        _clientTsMeta,
        clientTs.isAcceptableOrUnknown(data['client_ts']!, _clientTsMeta),
      );
    } else if (isInserting) {
      context.missing(_clientTsMeta);
    }
    if (data.containsKey('reply_to_json')) {
      context.handle(
        _replyToJsonMeta,
        replyToJson.isAcceptableOrUnknown(
          data['reply_to_json']!,
          _replyToJsonMeta,
        ),
      );
    }
    if (data.containsKey('forwarded_from_json')) {
      context.handle(
        _forwardedFromJsonMeta,
        forwardedFromJson.isAcceptableOrUnknown(
          data['forwarded_from_json']!,
          _forwardedFromJsonMeta,
        ),
      );
    }
    if (data.containsKey('media_json')) {
      context.handle(
        _mediaJsonMeta,
        mediaJson.isAcceptableOrUnknown(data['media_json']!, _mediaJsonMeta),
      );
    }
    if (data.containsKey('media_local_path')) {
      context.handle(
        _mediaLocalPathMeta,
        mediaLocalPath.isAcceptableOrUnknown(
          data['media_local_path']!,
          _mediaLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientMsgId};
  @override
  OutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxData(
      clientMsgId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_msg_id'],
      )!,
      chatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      clientTs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_ts'],
      )!,
      replyToJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reply_to_json'],
      ),
      forwardedFromJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}forwarded_from_json'],
      ),
      mediaJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_json'],
      ),
      mediaLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_local_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxData extends DataClass implements Insertable<OutboxData> {
  final String clientMsgId;
  final String chatId;
  final String payload;
  final int clientTs;
  final String? replyToJson;
  final String? forwardedFromJson;
  final String? mediaJson;
  final String? mediaLocalPath;
  final DateTime createdAt;
  final int attempts;
  const OutboxData({
    required this.clientMsgId,
    required this.chatId,
    required this.payload,
    required this.clientTs,
    this.replyToJson,
    this.forwardedFromJson,
    this.mediaJson,
    this.mediaLocalPath,
    required this.createdAt,
    required this.attempts,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_msg_id'] = Variable<String>(clientMsgId);
    map['chat_id'] = Variable<String>(chatId);
    map['payload'] = Variable<String>(payload);
    map['client_ts'] = Variable<int>(clientTs);
    if (!nullToAbsent || replyToJson != null) {
      map['reply_to_json'] = Variable<String>(replyToJson);
    }
    if (!nullToAbsent || forwardedFromJson != null) {
      map['forwarded_from_json'] = Variable<String>(forwardedFromJson);
    }
    if (!nullToAbsent || mediaJson != null) {
      map['media_json'] = Variable<String>(mediaJson);
    }
    if (!nullToAbsent || mediaLocalPath != null) {
      map['media_local_path'] = Variable<String>(mediaLocalPath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['attempts'] = Variable<int>(attempts);
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      clientMsgId: Value(clientMsgId),
      chatId: Value(chatId),
      payload: Value(payload),
      clientTs: Value(clientTs),
      replyToJson: replyToJson == null && nullToAbsent
          ? const Value.absent()
          : Value(replyToJson),
      forwardedFromJson: forwardedFromJson == null && nullToAbsent
          ? const Value.absent()
          : Value(forwardedFromJson),
      mediaJson: mediaJson == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaJson),
      mediaLocalPath: mediaLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaLocalPath),
      createdAt: Value(createdAt),
      attempts: Value(attempts),
    );
  }

  factory OutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxData(
      clientMsgId: serializer.fromJson<String>(json['clientMsgId']),
      chatId: serializer.fromJson<String>(json['chatId']),
      payload: serializer.fromJson<String>(json['payload']),
      clientTs: serializer.fromJson<int>(json['clientTs']),
      replyToJson: serializer.fromJson<String?>(json['replyToJson']),
      forwardedFromJson: serializer.fromJson<String?>(
        json['forwardedFromJson'],
      ),
      mediaJson: serializer.fromJson<String?>(json['mediaJson']),
      mediaLocalPath: serializer.fromJson<String?>(json['mediaLocalPath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientMsgId': serializer.toJson<String>(clientMsgId),
      'chatId': serializer.toJson<String>(chatId),
      'payload': serializer.toJson<String>(payload),
      'clientTs': serializer.toJson<int>(clientTs),
      'replyToJson': serializer.toJson<String?>(replyToJson),
      'forwardedFromJson': serializer.toJson<String?>(forwardedFromJson),
      'mediaJson': serializer.toJson<String?>(mediaJson),
      'mediaLocalPath': serializer.toJson<String?>(mediaLocalPath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'attempts': serializer.toJson<int>(attempts),
    };
  }

  OutboxData copyWith({
    String? clientMsgId,
    String? chatId,
    String? payload,
    int? clientTs,
    Value<String?> replyToJson = const Value.absent(),
    Value<String?> forwardedFromJson = const Value.absent(),
    Value<String?> mediaJson = const Value.absent(),
    Value<String?> mediaLocalPath = const Value.absent(),
    DateTime? createdAt,
    int? attempts,
  }) => OutboxData(
    clientMsgId: clientMsgId ?? this.clientMsgId,
    chatId: chatId ?? this.chatId,
    payload: payload ?? this.payload,
    clientTs: clientTs ?? this.clientTs,
    replyToJson: replyToJson.present ? replyToJson.value : this.replyToJson,
    forwardedFromJson: forwardedFromJson.present
        ? forwardedFromJson.value
        : this.forwardedFromJson,
    mediaJson: mediaJson.present ? mediaJson.value : this.mediaJson,
    mediaLocalPath: mediaLocalPath.present
        ? mediaLocalPath.value
        : this.mediaLocalPath,
    createdAt: createdAt ?? this.createdAt,
    attempts: attempts ?? this.attempts,
  );
  OutboxData copyWithCompanion(OutboxCompanion data) {
    return OutboxData(
      clientMsgId: data.clientMsgId.present
          ? data.clientMsgId.value
          : this.clientMsgId,
      chatId: data.chatId.present ? data.chatId.value : this.chatId,
      payload: data.payload.present ? data.payload.value : this.payload,
      clientTs: data.clientTs.present ? data.clientTs.value : this.clientTs,
      replyToJson: data.replyToJson.present
          ? data.replyToJson.value
          : this.replyToJson,
      forwardedFromJson: data.forwardedFromJson.present
          ? data.forwardedFromJson.value
          : this.forwardedFromJson,
      mediaJson: data.mediaJson.present ? data.mediaJson.value : this.mediaJson,
      mediaLocalPath: data.mediaLocalPath.present
          ? data.mediaLocalPath.value
          : this.mediaLocalPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxData(')
          ..write('clientMsgId: $clientMsgId, ')
          ..write('chatId: $chatId, ')
          ..write('payload: $payload, ')
          ..write('clientTs: $clientTs, ')
          ..write('replyToJson: $replyToJson, ')
          ..write('forwardedFromJson: $forwardedFromJson, ')
          ..write('mediaJson: $mediaJson, ')
          ..write('mediaLocalPath: $mediaLocalPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    clientMsgId,
    chatId,
    payload,
    clientTs,
    replyToJson,
    forwardedFromJson,
    mediaJson,
    mediaLocalPath,
    createdAt,
    attempts,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxData &&
          other.clientMsgId == this.clientMsgId &&
          other.chatId == this.chatId &&
          other.payload == this.payload &&
          other.clientTs == this.clientTs &&
          other.replyToJson == this.replyToJson &&
          other.forwardedFromJson == this.forwardedFromJson &&
          other.mediaJson == this.mediaJson &&
          other.mediaLocalPath == this.mediaLocalPath &&
          other.createdAt == this.createdAt &&
          other.attempts == this.attempts);
}

class OutboxCompanion extends UpdateCompanion<OutboxData> {
  final Value<String> clientMsgId;
  final Value<String> chatId;
  final Value<String> payload;
  final Value<int> clientTs;
  final Value<String?> replyToJson;
  final Value<String?> forwardedFromJson;
  final Value<String?> mediaJson;
  final Value<String?> mediaLocalPath;
  final Value<DateTime> createdAt;
  final Value<int> attempts;
  final Value<int> rowid;
  const OutboxCompanion({
    this.clientMsgId = const Value.absent(),
    this.chatId = const Value.absent(),
    this.payload = const Value.absent(),
    this.clientTs = const Value.absent(),
    this.replyToJson = const Value.absent(),
    this.forwardedFromJson = const Value.absent(),
    this.mediaJson = const Value.absent(),
    this.mediaLocalPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxCompanion.insert({
    required String clientMsgId,
    required String chatId,
    required String payload,
    required int clientTs,
    this.replyToJson = const Value.absent(),
    this.forwardedFromJson = const Value.absent(),
    this.mediaJson = const Value.absent(),
    this.mediaLocalPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientMsgId = Value(clientMsgId),
       chatId = Value(chatId),
       payload = Value(payload),
       clientTs = Value(clientTs);
  static Insertable<OutboxData> custom({
    Expression<String>? clientMsgId,
    Expression<String>? chatId,
    Expression<String>? payload,
    Expression<int>? clientTs,
    Expression<String>? replyToJson,
    Expression<String>? forwardedFromJson,
    Expression<String>? mediaJson,
    Expression<String>? mediaLocalPath,
    Expression<DateTime>? createdAt,
    Expression<int>? attempts,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientMsgId != null) 'client_msg_id': clientMsgId,
      if (chatId != null) 'chat_id': chatId,
      if (payload != null) 'payload': payload,
      if (clientTs != null) 'client_ts': clientTs,
      if (replyToJson != null) 'reply_to_json': replyToJson,
      if (forwardedFromJson != null) 'forwarded_from_json': forwardedFromJson,
      if (mediaJson != null) 'media_json': mediaJson,
      if (mediaLocalPath != null) 'media_local_path': mediaLocalPath,
      if (createdAt != null) 'created_at': createdAt,
      if (attempts != null) 'attempts': attempts,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxCompanion copyWith({
    Value<String>? clientMsgId,
    Value<String>? chatId,
    Value<String>? payload,
    Value<int>? clientTs,
    Value<String?>? replyToJson,
    Value<String?>? forwardedFromJson,
    Value<String?>? mediaJson,
    Value<String?>? mediaLocalPath,
    Value<DateTime>? createdAt,
    Value<int>? attempts,
    Value<int>? rowid,
  }) {
    return OutboxCompanion(
      clientMsgId: clientMsgId ?? this.clientMsgId,
      chatId: chatId ?? this.chatId,
      payload: payload ?? this.payload,
      clientTs: clientTs ?? this.clientTs,
      replyToJson: replyToJson ?? this.replyToJson,
      forwardedFromJson: forwardedFromJson ?? this.forwardedFromJson,
      mediaJson: mediaJson ?? this.mediaJson,
      mediaLocalPath: mediaLocalPath ?? this.mediaLocalPath,
      createdAt: createdAt ?? this.createdAt,
      attempts: attempts ?? this.attempts,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientMsgId.present) {
      map['client_msg_id'] = Variable<String>(clientMsgId.value);
    }
    if (chatId.present) {
      map['chat_id'] = Variable<String>(chatId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (clientTs.present) {
      map['client_ts'] = Variable<int>(clientTs.value);
    }
    if (replyToJson.present) {
      map['reply_to_json'] = Variable<String>(replyToJson.value);
    }
    if (forwardedFromJson.present) {
      map['forwarded_from_json'] = Variable<String>(forwardedFromJson.value);
    }
    if (mediaJson.present) {
      map['media_json'] = Variable<String>(mediaJson.value);
    }
    if (mediaLocalPath.present) {
      map['media_local_path'] = Variable<String>(mediaLocalPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('clientMsgId: $clientMsgId, ')
          ..write('chatId: $chatId, ')
          ..write('payload: $payload, ')
          ..write('clientTs: $clientTs, ')
          ..write('replyToJson: $replyToJson, ')
          ..write('forwardedFromJson: $forwardedFromJson, ')
          ..write('mediaJson: $mediaJson, ')
          ..write('mediaLocalPath: $mediaLocalPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadHwmTable extends ReadHwm with TableInfo<$ReadHwmTable, ReadHwmData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadHwmTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _chatIdMeta = const VerificationMeta('chatId');
  @override
  late final GeneratedColumn<String> chatId = GeneratedColumn<String>(
    'chat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readerMeta = const VerificationMeta('reader');
  @override
  late final GeneratedColumn<String> reader = GeneratedColumn<String>(
    'reader',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _upToMeta = const VerificationMeta('upTo');
  @override
  late final GeneratedColumn<int> upTo = GeneratedColumn<int>(
    'up_to',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readTsMeta = const VerificationMeta('readTs');
  @override
  late final GeneratedColumn<int> readTs = GeneratedColumn<int>(
    'read_ts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [chatId, reader, upTo, readTs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'read_hwm';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadHwmData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('chat_id')) {
      context.handle(
        _chatIdMeta,
        chatId.isAcceptableOrUnknown(data['chat_id']!, _chatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chatIdMeta);
    }
    if (data.containsKey('reader')) {
      context.handle(
        _readerMeta,
        reader.isAcceptableOrUnknown(data['reader']!, _readerMeta),
      );
    } else if (isInserting) {
      context.missing(_readerMeta);
    }
    if (data.containsKey('up_to')) {
      context.handle(
        _upToMeta,
        upTo.isAcceptableOrUnknown(data['up_to']!, _upToMeta),
      );
    } else if (isInserting) {
      context.missing(_upToMeta);
    }
    if (data.containsKey('read_ts')) {
      context.handle(
        _readTsMeta,
        readTs.isAcceptableOrUnknown(data['read_ts']!, _readTsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {chatId, reader};
  @override
  ReadHwmData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadHwmData(
      chatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_id'],
      )!,
      reader: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reader'],
      )!,
      upTo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}up_to'],
      )!,
      readTs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}read_ts'],
      )!,
    );
  }

  @override
  $ReadHwmTable createAlias(String alias) {
    return $ReadHwmTable(attachedDatabase, alias);
  }
}

class ReadHwmData extends DataClass implements Insertable<ReadHwmData> {
  final String chatId;
  final String reader;
  final int upTo;
  final int readTs;
  const ReadHwmData({
    required this.chatId,
    required this.reader,
    required this.upTo,
    required this.readTs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['chat_id'] = Variable<String>(chatId);
    map['reader'] = Variable<String>(reader);
    map['up_to'] = Variable<int>(upTo);
    map['read_ts'] = Variable<int>(readTs);
    return map;
  }

  ReadHwmCompanion toCompanion(bool nullToAbsent) {
    return ReadHwmCompanion(
      chatId: Value(chatId),
      reader: Value(reader),
      upTo: Value(upTo),
      readTs: Value(readTs),
    );
  }

  factory ReadHwmData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadHwmData(
      chatId: serializer.fromJson<String>(json['chatId']),
      reader: serializer.fromJson<String>(json['reader']),
      upTo: serializer.fromJson<int>(json['upTo']),
      readTs: serializer.fromJson<int>(json['readTs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'chatId': serializer.toJson<String>(chatId),
      'reader': serializer.toJson<String>(reader),
      'upTo': serializer.toJson<int>(upTo),
      'readTs': serializer.toJson<int>(readTs),
    };
  }

  ReadHwmData copyWith({
    String? chatId,
    String? reader,
    int? upTo,
    int? readTs,
  }) => ReadHwmData(
    chatId: chatId ?? this.chatId,
    reader: reader ?? this.reader,
    upTo: upTo ?? this.upTo,
    readTs: readTs ?? this.readTs,
  );
  ReadHwmData copyWithCompanion(ReadHwmCompanion data) {
    return ReadHwmData(
      chatId: data.chatId.present ? data.chatId.value : this.chatId,
      reader: data.reader.present ? data.reader.value : this.reader,
      upTo: data.upTo.present ? data.upTo.value : this.upTo,
      readTs: data.readTs.present ? data.readTs.value : this.readTs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadHwmData(')
          ..write('chatId: $chatId, ')
          ..write('reader: $reader, ')
          ..write('upTo: $upTo, ')
          ..write('readTs: $readTs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(chatId, reader, upTo, readTs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadHwmData &&
          other.chatId == this.chatId &&
          other.reader == this.reader &&
          other.upTo == this.upTo &&
          other.readTs == this.readTs);
}

class ReadHwmCompanion extends UpdateCompanion<ReadHwmData> {
  final Value<String> chatId;
  final Value<String> reader;
  final Value<int> upTo;
  final Value<int> readTs;
  final Value<int> rowid;
  const ReadHwmCompanion({
    this.chatId = const Value.absent(),
    this.reader = const Value.absent(),
    this.upTo = const Value.absent(),
    this.readTs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadHwmCompanion.insert({
    required String chatId,
    required String reader,
    required int upTo,
    this.readTs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : chatId = Value(chatId),
       reader = Value(reader),
       upTo = Value(upTo);
  static Insertable<ReadHwmData> custom({
    Expression<String>? chatId,
    Expression<String>? reader,
    Expression<int>? upTo,
    Expression<int>? readTs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (chatId != null) 'chat_id': chatId,
      if (reader != null) 'reader': reader,
      if (upTo != null) 'up_to': upTo,
      if (readTs != null) 'read_ts': readTs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadHwmCompanion copyWith({
    Value<String>? chatId,
    Value<String>? reader,
    Value<int>? upTo,
    Value<int>? readTs,
    Value<int>? rowid,
  }) {
    return ReadHwmCompanion(
      chatId: chatId ?? this.chatId,
      reader: reader ?? this.reader,
      upTo: upTo ?? this.upTo,
      readTs: readTs ?? this.readTs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (chatId.present) {
      map['chat_id'] = Variable<String>(chatId.value);
    }
    if (reader.present) {
      map['reader'] = Variable<String>(reader.value);
    }
    if (upTo.present) {
      map['up_to'] = Variable<int>(upTo.value);
    }
    if (readTs.present) {
      map['read_ts'] = Variable<int>(readTs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadHwmCompanion(')
          ..write('chatId: $chatId, ')
          ..write('reader: $reader, ')
          ..write('upTo: $upTo, ')
          ..write('readTs: $readTs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReactionsTable extends Reactions
    with TableInfo<$ReactionsTable, Reaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _chatIdMeta = const VerificationMeta('chatId');
  @override
  late final GeneratedColumn<String> chatId = GeneratedColumn<String>(
    'chat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [chatId, seq, userId, emoji, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('chat_id')) {
      context.handle(
        _chatIdMeta,
        chatId.isAcceptableOrUnknown(data['chat_id']!, _chatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chatIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    } else if (isInserting) {
      context.missing(_emojiMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {chatId, seq, userId};
  @override
  Reaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reaction(
      chatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReactionsTable createAlias(String alias) {
    return $ReactionsTable(attachedDatabase, alias);
  }
}

class Reaction extends DataClass implements Insertable<Reaction> {
  final String chatId;
  final int seq;
  final String userId;
  final String emoji;
  final DateTime updatedAt;
  const Reaction({
    required this.chatId,
    required this.seq,
    required this.userId,
    required this.emoji,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['chat_id'] = Variable<String>(chatId);
    map['seq'] = Variable<int>(seq);
    map['user_id'] = Variable<String>(userId);
    map['emoji'] = Variable<String>(emoji);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReactionsCompanion toCompanion(bool nullToAbsent) {
    return ReactionsCompanion(
      chatId: Value(chatId),
      seq: Value(seq),
      userId: Value(userId),
      emoji: Value(emoji),
      updatedAt: Value(updatedAt),
    );
  }

  factory Reaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reaction(
      chatId: serializer.fromJson<String>(json['chatId']),
      seq: serializer.fromJson<int>(json['seq']),
      userId: serializer.fromJson<String>(json['userId']),
      emoji: serializer.fromJson<String>(json['emoji']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'chatId': serializer.toJson<String>(chatId),
      'seq': serializer.toJson<int>(seq),
      'userId': serializer.toJson<String>(userId),
      'emoji': serializer.toJson<String>(emoji),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Reaction copyWith({
    String? chatId,
    int? seq,
    String? userId,
    String? emoji,
    DateTime? updatedAt,
  }) => Reaction(
    chatId: chatId ?? this.chatId,
    seq: seq ?? this.seq,
    userId: userId ?? this.userId,
    emoji: emoji ?? this.emoji,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Reaction copyWithCompanion(ReactionsCompanion data) {
    return Reaction(
      chatId: data.chatId.present ? data.chatId.value : this.chatId,
      seq: data.seq.present ? data.seq.value : this.seq,
      userId: data.userId.present ? data.userId.value : this.userId,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reaction(')
          ..write('chatId: $chatId, ')
          ..write('seq: $seq, ')
          ..write('userId: $userId, ')
          ..write('emoji: $emoji, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(chatId, seq, userId, emoji, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reaction &&
          other.chatId == this.chatId &&
          other.seq == this.seq &&
          other.userId == this.userId &&
          other.emoji == this.emoji &&
          other.updatedAt == this.updatedAt);
}

class ReactionsCompanion extends UpdateCompanion<Reaction> {
  final Value<String> chatId;
  final Value<int> seq;
  final Value<String> userId;
  final Value<String> emoji;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ReactionsCompanion({
    this.chatId = const Value.absent(),
    this.seq = const Value.absent(),
    this.userId = const Value.absent(),
    this.emoji = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReactionsCompanion.insert({
    required String chatId,
    required int seq,
    required String userId,
    required String emoji,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : chatId = Value(chatId),
       seq = Value(seq),
       userId = Value(userId),
       emoji = Value(emoji);
  static Insertable<Reaction> custom({
    Expression<String>? chatId,
    Expression<int>? seq,
    Expression<String>? userId,
    Expression<String>? emoji,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (chatId != null) 'chat_id': chatId,
      if (seq != null) 'seq': seq,
      if (userId != null) 'user_id': userId,
      if (emoji != null) 'emoji': emoji,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReactionsCompanion copyWith({
    Value<String>? chatId,
    Value<int>? seq,
    Value<String>? userId,
    Value<String>? emoji,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ReactionsCompanion(
      chatId: chatId ?? this.chatId,
      seq: seq ?? this.seq,
      userId: userId ?? this.userId,
      emoji: emoji ?? this.emoji,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (chatId.present) {
      map['chat_id'] = Variable<String>(chatId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReactionsCompanion(')
          ..write('chatId: $chatId, ')
          ..write('seq: $seq, ')
          ..write('userId: $userId, ')
          ..write('emoji: $emoji, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProfilesTable extends Profiles with TableInfo<$ProfilesTable, Profile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _avatarVersionMeta = const VerificationMeta(
    'avatarVersion',
  );
  @override
  late final GeneratedColumn<String> avatarVersion = GeneratedColumn<String>(
    'avatar_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lastKnownAvatarVersionMeta =
      const VerificationMeta('lastKnownAvatarVersion');
  @override
  late final GeneratedColumn<String> lastKnownAvatarVersion =
      GeneratedColumn<String>(
        'last_known_avatar_version',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  @override
  List<GeneratedColumn> get $columns => [
    clientId,
    displayName,
    avatarVersion,
    lastKnownAvatarVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Profile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('avatar_version')) {
      context.handle(
        _avatarVersionMeta,
        avatarVersion.isAcceptableOrUnknown(
          data['avatar_version']!,
          _avatarVersionMeta,
        ),
      );
    }
    if (data.containsKey('last_known_avatar_version')) {
      context.handle(
        _lastKnownAvatarVersionMeta,
        lastKnownAvatarVersion.isAcceptableOrUnknown(
          data['last_known_avatar_version']!,
          _lastKnownAvatarVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientId};
  @override
  Profile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Profile(
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      avatarVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_version'],
      )!,
      lastKnownAvatarVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_known_avatar_version'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class Profile extends DataClass implements Insertable<Profile> {
  final String clientId;
  final String displayName;
  final String avatarVersion;
  final String lastKnownAvatarVersion;
  const Profile({
    required this.clientId,
    required this.displayName,
    required this.avatarVersion,
    required this.lastKnownAvatarVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_id'] = Variable<String>(clientId);
    map['display_name'] = Variable<String>(displayName);
    map['avatar_version'] = Variable<String>(avatarVersion);
    map['last_known_avatar_version'] = Variable<String>(lastKnownAvatarVersion);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      clientId: Value(clientId),
      displayName: Value(displayName),
      avatarVersion: Value(avatarVersion),
      lastKnownAvatarVersion: Value(lastKnownAvatarVersion),
    );
  }

  factory Profile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Profile(
      clientId: serializer.fromJson<String>(json['clientId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      avatarVersion: serializer.fromJson<String>(json['avatarVersion']),
      lastKnownAvatarVersion: serializer.fromJson<String>(
        json['lastKnownAvatarVersion'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientId': serializer.toJson<String>(clientId),
      'displayName': serializer.toJson<String>(displayName),
      'avatarVersion': serializer.toJson<String>(avatarVersion),
      'lastKnownAvatarVersion': serializer.toJson<String>(
        lastKnownAvatarVersion,
      ),
    };
  }

  Profile copyWith({
    String? clientId,
    String? displayName,
    String? avatarVersion,
    String? lastKnownAvatarVersion,
  }) => Profile(
    clientId: clientId ?? this.clientId,
    displayName: displayName ?? this.displayName,
    avatarVersion: avatarVersion ?? this.avatarVersion,
    lastKnownAvatarVersion:
        lastKnownAvatarVersion ?? this.lastKnownAvatarVersion,
  );
  Profile copyWithCompanion(ProfilesCompanion data) {
    return Profile(
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      avatarVersion: data.avatarVersion.present
          ? data.avatarVersion.value
          : this.avatarVersion,
      lastKnownAvatarVersion: data.lastKnownAvatarVersion.present
          ? data.lastKnownAvatarVersion.value
          : this.lastKnownAvatarVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Profile(')
          ..write('clientId: $clientId, ')
          ..write('displayName: $displayName, ')
          ..write('avatarVersion: $avatarVersion, ')
          ..write('lastKnownAvatarVersion: $lastKnownAvatarVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(clientId, displayName, avatarVersion, lastKnownAvatarVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Profile &&
          other.clientId == this.clientId &&
          other.displayName == this.displayName &&
          other.avatarVersion == this.avatarVersion &&
          other.lastKnownAvatarVersion == this.lastKnownAvatarVersion);
}

class ProfilesCompanion extends UpdateCompanion<Profile> {
  final Value<String> clientId;
  final Value<String> displayName;
  final Value<String> avatarVersion;
  final Value<String> lastKnownAvatarVersion;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.clientId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarVersion = const Value.absent(),
    this.lastKnownAvatarVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required String clientId,
    this.displayName = const Value.absent(),
    this.avatarVersion = const Value.absent(),
    this.lastKnownAvatarVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientId = Value(clientId);
  static Insertable<Profile> custom({
    Expression<String>? clientId,
    Expression<String>? displayName,
    Expression<String>? avatarVersion,
    Expression<String>? lastKnownAvatarVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientId != null) 'client_id': clientId,
      if (displayName != null) 'display_name': displayName,
      if (avatarVersion != null) 'avatar_version': avatarVersion,
      if (lastKnownAvatarVersion != null)
        'last_known_avatar_version': lastKnownAvatarVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<String>? clientId,
    Value<String>? displayName,
    Value<String>? avatarVersion,
    Value<String>? lastKnownAvatarVersion,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      clientId: clientId ?? this.clientId,
      displayName: displayName ?? this.displayName,
      avatarVersion: avatarVersion ?? this.avatarVersion,
      lastKnownAvatarVersion:
          lastKnownAvatarVersion ?? this.lastKnownAvatarVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatarVersion.present) {
      map['avatar_version'] = Variable<String>(avatarVersion.value);
    }
    if (lastKnownAvatarVersion.present) {
      map['last_known_avatar_version'] = Variable<String>(
        lastKnownAvatarVersion.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('clientId: $clientId, ')
          ..write('displayName: $displayName, ')
          ..write('avatarVersion: $avatarVersion, ')
          ..write('lastKnownAvatarVersion: $lastKnownAvatarVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SignalLocalIdentityRowsTable extends SignalLocalIdentityRows
    with TableInfo<$SignalLocalIdentityRowsTable, SignalLocalIdentityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignalLocalIdentityRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _identityKeyPairMeta = const VerificationMeta(
    'identityKeyPair',
  );
  @override
  late final GeneratedColumn<Uint8List> identityKeyPair =
      GeneratedColumn<Uint8List>(
        'identity_key_pair',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _registrationIdMeta = const VerificationMeta(
    'registrationId',
  );
  @override
  late final GeneratedColumn<int> registrationId = GeneratedColumn<int>(
    'registration_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, identityKeyPair, registrationId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signal_identity';
  @override
  VerificationContext validateIntegrity(
    Insertable<SignalLocalIdentityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('identity_key_pair')) {
      context.handle(
        _identityKeyPairMeta,
        identityKeyPair.isAcceptableOrUnknown(
          data['identity_key_pair']!,
          _identityKeyPairMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_identityKeyPairMeta);
    }
    if (data.containsKey('registration_id')) {
      context.handle(
        _registrationIdMeta,
        registrationId.isAcceptableOrUnknown(
          data['registration_id']!,
          _registrationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_registrationIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SignalLocalIdentityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignalLocalIdentityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      identityKeyPair: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}identity_key_pair'],
      )!,
      registrationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}registration_id'],
      )!,
    );
  }

  @override
  $SignalLocalIdentityRowsTable createAlias(String alias) {
    return $SignalLocalIdentityRowsTable(attachedDatabase, alias);
  }
}

class SignalLocalIdentityRow extends DataClass
    implements Insertable<SignalLocalIdentityRow> {
  final int id;
  final Uint8List identityKeyPair;
  final int registrationId;
  const SignalLocalIdentityRow({
    required this.id,
    required this.identityKeyPair,
    required this.registrationId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['identity_key_pair'] = Variable<Uint8List>(identityKeyPair);
    map['registration_id'] = Variable<int>(registrationId);
    return map;
  }

  SignalLocalIdentityRowsCompanion toCompanion(bool nullToAbsent) {
    return SignalLocalIdentityRowsCompanion(
      id: Value(id),
      identityKeyPair: Value(identityKeyPair),
      registrationId: Value(registrationId),
    );
  }

  factory SignalLocalIdentityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignalLocalIdentityRow(
      id: serializer.fromJson<int>(json['id']),
      identityKeyPair: serializer.fromJson<Uint8List>(json['identityKeyPair']),
      registrationId: serializer.fromJson<int>(json['registrationId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'identityKeyPair': serializer.toJson<Uint8List>(identityKeyPair),
      'registrationId': serializer.toJson<int>(registrationId),
    };
  }

  SignalLocalIdentityRow copyWith({
    int? id,
    Uint8List? identityKeyPair,
    int? registrationId,
  }) => SignalLocalIdentityRow(
    id: id ?? this.id,
    identityKeyPair: identityKeyPair ?? this.identityKeyPair,
    registrationId: registrationId ?? this.registrationId,
  );
  SignalLocalIdentityRow copyWithCompanion(
    SignalLocalIdentityRowsCompanion data,
  ) {
    return SignalLocalIdentityRow(
      id: data.id.present ? data.id.value : this.id,
      identityKeyPair: data.identityKeyPair.present
          ? data.identityKeyPair.value
          : this.identityKeyPair,
      registrationId: data.registrationId.present
          ? data.registrationId.value
          : this.registrationId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignalLocalIdentityRow(')
          ..write('id: $id, ')
          ..write('identityKeyPair: $identityKeyPair, ')
          ..write('registrationId: $registrationId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, $driftBlobEquality.hash(identityKeyPair), registrationId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignalLocalIdentityRow &&
          other.id == this.id &&
          $driftBlobEquality.equals(
            other.identityKeyPair,
            this.identityKeyPair,
          ) &&
          other.registrationId == this.registrationId);
}

class SignalLocalIdentityRowsCompanion
    extends UpdateCompanion<SignalLocalIdentityRow> {
  final Value<int> id;
  final Value<Uint8List> identityKeyPair;
  final Value<int> registrationId;
  const SignalLocalIdentityRowsCompanion({
    this.id = const Value.absent(),
    this.identityKeyPair = const Value.absent(),
    this.registrationId = const Value.absent(),
  });
  SignalLocalIdentityRowsCompanion.insert({
    this.id = const Value.absent(),
    required Uint8List identityKeyPair,
    required int registrationId,
  }) : identityKeyPair = Value(identityKeyPair),
       registrationId = Value(registrationId);
  static Insertable<SignalLocalIdentityRow> custom({
    Expression<int>? id,
    Expression<Uint8List>? identityKeyPair,
    Expression<int>? registrationId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (identityKeyPair != null) 'identity_key_pair': identityKeyPair,
      if (registrationId != null) 'registration_id': registrationId,
    });
  }

  SignalLocalIdentityRowsCompanion copyWith({
    Value<int>? id,
    Value<Uint8List>? identityKeyPair,
    Value<int>? registrationId,
  }) {
    return SignalLocalIdentityRowsCompanion(
      id: id ?? this.id,
      identityKeyPair: identityKeyPair ?? this.identityKeyPair,
      registrationId: registrationId ?? this.registrationId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (identityKeyPair.present) {
      map['identity_key_pair'] = Variable<Uint8List>(identityKeyPair.value);
    }
    if (registrationId.present) {
      map['registration_id'] = Variable<int>(registrationId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignalLocalIdentityRowsCompanion(')
          ..write('id: $id, ')
          ..write('identityKeyPair: $identityKeyPair, ')
          ..write('registrationId: $registrationId')
          ..write(')'))
        .toString();
  }
}

class $SignalSessionsTable extends SignalSessions
    with TableInfo<$SignalSessionsTable, SignalSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignalSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordMeta = const VerificationMeta('record');
  @override
  late final GeneratedColumn<Uint8List> record = GeneratedColumn<Uint8List>(
    'record',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [address, record];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signal_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SignalSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    } else if (isInserting) {
      context.missing(_addressMeta);
    }
    if (data.containsKey('record')) {
      context.handle(
        _recordMeta,
        record.isAcceptableOrUnknown(data['record']!, _recordMeta),
      );
    } else if (isInserting) {
      context.missing(_recordMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {address};
  @override
  SignalSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignalSession(
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      )!,
      record: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}record'],
      )!,
    );
  }

  @override
  $SignalSessionsTable createAlias(String alias) {
    return $SignalSessionsTable(attachedDatabase, alias);
  }
}

class SignalSession extends DataClass implements Insertable<SignalSession> {
  final String address;
  final Uint8List record;
  const SignalSession({required this.address, required this.record});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['address'] = Variable<String>(address);
    map['record'] = Variable<Uint8List>(record);
    return map;
  }

  SignalSessionsCompanion toCompanion(bool nullToAbsent) {
    return SignalSessionsCompanion(
      address: Value(address),
      record: Value(record),
    );
  }

  factory SignalSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignalSession(
      address: serializer.fromJson<String>(json['address']),
      record: serializer.fromJson<Uint8List>(json['record']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'address': serializer.toJson<String>(address),
      'record': serializer.toJson<Uint8List>(record),
    };
  }

  SignalSession copyWith({String? address, Uint8List? record}) => SignalSession(
    address: address ?? this.address,
    record: record ?? this.record,
  );
  SignalSession copyWithCompanion(SignalSessionsCompanion data) {
    return SignalSession(
      address: data.address.present ? data.address.value : this.address,
      record: data.record.present ? data.record.value : this.record,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignalSession(')
          ..write('address: $address, ')
          ..write('record: $record')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(address, $driftBlobEquality.hash(record));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignalSession &&
          other.address == this.address &&
          $driftBlobEquality.equals(other.record, this.record));
}

class SignalSessionsCompanion extends UpdateCompanion<SignalSession> {
  final Value<String> address;
  final Value<Uint8List> record;
  final Value<int> rowid;
  const SignalSessionsCompanion({
    this.address = const Value.absent(),
    this.record = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SignalSessionsCompanion.insert({
    required String address,
    required Uint8List record,
    this.rowid = const Value.absent(),
  }) : address = Value(address),
       record = Value(record);
  static Insertable<SignalSession> custom({
    Expression<String>? address,
    Expression<Uint8List>? record,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (address != null) 'address': address,
      if (record != null) 'record': record,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SignalSessionsCompanion copyWith({
    Value<String>? address,
    Value<Uint8List>? record,
    Value<int>? rowid,
  }) {
    return SignalSessionsCompanion(
      address: address ?? this.address,
      record: record ?? this.record,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (record.present) {
      map['record'] = Variable<Uint8List>(record.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignalSessionsCompanion(')
          ..write('address: $address, ')
          ..write('record: $record, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SignalPreKeysTable extends SignalPreKeys
    with TableInfo<$SignalPreKeysTable, SignalPreKey> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignalPreKeysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _preKeyIdMeta = const VerificationMeta(
    'preKeyId',
  );
  @override
  late final GeneratedColumn<int> preKeyId = GeneratedColumn<int>(
    'pre_key_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordMeta = const VerificationMeta('record');
  @override
  late final GeneratedColumn<Uint8List> record = GeneratedColumn<Uint8List>(
    'record',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [preKeyId, record];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signal_pre_keys';
  @override
  VerificationContext validateIntegrity(
    Insertable<SignalPreKey> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pre_key_id')) {
      context.handle(
        _preKeyIdMeta,
        preKeyId.isAcceptableOrUnknown(data['pre_key_id']!, _preKeyIdMeta),
      );
    }
    if (data.containsKey('record')) {
      context.handle(
        _recordMeta,
        record.isAcceptableOrUnknown(data['record']!, _recordMeta),
      );
    } else if (isInserting) {
      context.missing(_recordMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {preKeyId};
  @override
  SignalPreKey map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignalPreKey(
      preKeyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pre_key_id'],
      )!,
      record: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}record'],
      )!,
    );
  }

  @override
  $SignalPreKeysTable createAlias(String alias) {
    return $SignalPreKeysTable(attachedDatabase, alias);
  }
}

class SignalPreKey extends DataClass implements Insertable<SignalPreKey> {
  final int preKeyId;
  final Uint8List record;
  const SignalPreKey({required this.preKeyId, required this.record});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pre_key_id'] = Variable<int>(preKeyId);
    map['record'] = Variable<Uint8List>(record);
    return map;
  }

  SignalPreKeysCompanion toCompanion(bool nullToAbsent) {
    return SignalPreKeysCompanion(
      preKeyId: Value(preKeyId),
      record: Value(record),
    );
  }

  factory SignalPreKey.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignalPreKey(
      preKeyId: serializer.fromJson<int>(json['preKeyId']),
      record: serializer.fromJson<Uint8List>(json['record']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'preKeyId': serializer.toJson<int>(preKeyId),
      'record': serializer.toJson<Uint8List>(record),
    };
  }

  SignalPreKey copyWith({int? preKeyId, Uint8List? record}) => SignalPreKey(
    preKeyId: preKeyId ?? this.preKeyId,
    record: record ?? this.record,
  );
  SignalPreKey copyWithCompanion(SignalPreKeysCompanion data) {
    return SignalPreKey(
      preKeyId: data.preKeyId.present ? data.preKeyId.value : this.preKeyId,
      record: data.record.present ? data.record.value : this.record,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignalPreKey(')
          ..write('preKeyId: $preKeyId, ')
          ..write('record: $record')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(preKeyId, $driftBlobEquality.hash(record));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignalPreKey &&
          other.preKeyId == this.preKeyId &&
          $driftBlobEquality.equals(other.record, this.record));
}

class SignalPreKeysCompanion extends UpdateCompanion<SignalPreKey> {
  final Value<int> preKeyId;
  final Value<Uint8List> record;
  const SignalPreKeysCompanion({
    this.preKeyId = const Value.absent(),
    this.record = const Value.absent(),
  });
  SignalPreKeysCompanion.insert({
    this.preKeyId = const Value.absent(),
    required Uint8List record,
  }) : record = Value(record);
  static Insertable<SignalPreKey> custom({
    Expression<int>? preKeyId,
    Expression<Uint8List>? record,
  }) {
    return RawValuesInsertable({
      if (preKeyId != null) 'pre_key_id': preKeyId,
      if (record != null) 'record': record,
    });
  }

  SignalPreKeysCompanion copyWith({
    Value<int>? preKeyId,
    Value<Uint8List>? record,
  }) {
    return SignalPreKeysCompanion(
      preKeyId: preKeyId ?? this.preKeyId,
      record: record ?? this.record,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (preKeyId.present) {
      map['pre_key_id'] = Variable<int>(preKeyId.value);
    }
    if (record.present) {
      map['record'] = Variable<Uint8List>(record.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignalPreKeysCompanion(')
          ..write('preKeyId: $preKeyId, ')
          ..write('record: $record')
          ..write(')'))
        .toString();
  }
}

class $SignalSignedPreKeysTable extends SignalSignedPreKeys
    with TableInfo<$SignalSignedPreKeysTable, SignalSignedPreKey> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignalSignedPreKeysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _signedPreKeyIdMeta = const VerificationMeta(
    'signedPreKeyId',
  );
  @override
  late final GeneratedColumn<int> signedPreKeyId = GeneratedColumn<int>(
    'signed_pre_key_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordMeta = const VerificationMeta('record');
  @override
  late final GeneratedColumn<Uint8List> record = GeneratedColumn<Uint8List>(
    'record',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [signedPreKeyId, record];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signal_signed_pre_keys';
  @override
  VerificationContext validateIntegrity(
    Insertable<SignalSignedPreKey> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('signed_pre_key_id')) {
      context.handle(
        _signedPreKeyIdMeta,
        signedPreKeyId.isAcceptableOrUnknown(
          data['signed_pre_key_id']!,
          _signedPreKeyIdMeta,
        ),
      );
    }
    if (data.containsKey('record')) {
      context.handle(
        _recordMeta,
        record.isAcceptableOrUnknown(data['record']!, _recordMeta),
      );
    } else if (isInserting) {
      context.missing(_recordMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {signedPreKeyId};
  @override
  SignalSignedPreKey map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignalSignedPreKey(
      signedPreKeyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}signed_pre_key_id'],
      )!,
      record: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}record'],
      )!,
    );
  }

  @override
  $SignalSignedPreKeysTable createAlias(String alias) {
    return $SignalSignedPreKeysTable(attachedDatabase, alias);
  }
}

class SignalSignedPreKey extends DataClass
    implements Insertable<SignalSignedPreKey> {
  final int signedPreKeyId;
  final Uint8List record;
  const SignalSignedPreKey({
    required this.signedPreKeyId,
    required this.record,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['signed_pre_key_id'] = Variable<int>(signedPreKeyId);
    map['record'] = Variable<Uint8List>(record);
    return map;
  }

  SignalSignedPreKeysCompanion toCompanion(bool nullToAbsent) {
    return SignalSignedPreKeysCompanion(
      signedPreKeyId: Value(signedPreKeyId),
      record: Value(record),
    );
  }

  factory SignalSignedPreKey.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignalSignedPreKey(
      signedPreKeyId: serializer.fromJson<int>(json['signedPreKeyId']),
      record: serializer.fromJson<Uint8List>(json['record']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'signedPreKeyId': serializer.toJson<int>(signedPreKeyId),
      'record': serializer.toJson<Uint8List>(record),
    };
  }

  SignalSignedPreKey copyWith({int? signedPreKeyId, Uint8List? record}) =>
      SignalSignedPreKey(
        signedPreKeyId: signedPreKeyId ?? this.signedPreKeyId,
        record: record ?? this.record,
      );
  SignalSignedPreKey copyWithCompanion(SignalSignedPreKeysCompanion data) {
    return SignalSignedPreKey(
      signedPreKeyId: data.signedPreKeyId.present
          ? data.signedPreKeyId.value
          : this.signedPreKeyId,
      record: data.record.present ? data.record.value : this.record,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignalSignedPreKey(')
          ..write('signedPreKeyId: $signedPreKeyId, ')
          ..write('record: $record')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(signedPreKeyId, $driftBlobEquality.hash(record));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignalSignedPreKey &&
          other.signedPreKeyId == this.signedPreKeyId &&
          $driftBlobEquality.equals(other.record, this.record));
}

class SignalSignedPreKeysCompanion extends UpdateCompanion<SignalSignedPreKey> {
  final Value<int> signedPreKeyId;
  final Value<Uint8List> record;
  const SignalSignedPreKeysCompanion({
    this.signedPreKeyId = const Value.absent(),
    this.record = const Value.absent(),
  });
  SignalSignedPreKeysCompanion.insert({
    this.signedPreKeyId = const Value.absent(),
    required Uint8List record,
  }) : record = Value(record);
  static Insertable<SignalSignedPreKey> custom({
    Expression<int>? signedPreKeyId,
    Expression<Uint8List>? record,
  }) {
    return RawValuesInsertable({
      if (signedPreKeyId != null) 'signed_pre_key_id': signedPreKeyId,
      if (record != null) 'record': record,
    });
  }

  SignalSignedPreKeysCompanion copyWith({
    Value<int>? signedPreKeyId,
    Value<Uint8List>? record,
  }) {
    return SignalSignedPreKeysCompanion(
      signedPreKeyId: signedPreKeyId ?? this.signedPreKeyId,
      record: record ?? this.record,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (signedPreKeyId.present) {
      map['signed_pre_key_id'] = Variable<int>(signedPreKeyId.value);
    }
    if (record.present) {
      map['record'] = Variable<Uint8List>(record.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignalSignedPreKeysCompanion(')
          ..write('signedPreKeyId: $signedPreKeyId, ')
          ..write('record: $record')
          ..write(')'))
        .toString();
  }
}

class $SignalKyberPreKeysTable extends SignalKyberPreKeys
    with TableInfo<$SignalKyberPreKeysTable, SignalKyberPreKey> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignalKyberPreKeysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kyberPreKeyIdMeta = const VerificationMeta(
    'kyberPreKeyId',
  );
  @override
  late final GeneratedColumn<int> kyberPreKeyId = GeneratedColumn<int>(
    'kyber_pre_key_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordMeta = const VerificationMeta('record');
  @override
  late final GeneratedColumn<Uint8List> record = GeneratedColumn<Uint8List>(
    'record',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kyberPreKeyId, record];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signal_kyber_pre_keys';
  @override
  VerificationContext validateIntegrity(
    Insertable<SignalKyberPreKey> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kyber_pre_key_id')) {
      context.handle(
        _kyberPreKeyIdMeta,
        kyberPreKeyId.isAcceptableOrUnknown(
          data['kyber_pre_key_id']!,
          _kyberPreKeyIdMeta,
        ),
      );
    }
    if (data.containsKey('record')) {
      context.handle(
        _recordMeta,
        record.isAcceptableOrUnknown(data['record']!, _recordMeta),
      );
    } else if (isInserting) {
      context.missing(_recordMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kyberPreKeyId};
  @override
  SignalKyberPreKey map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignalKyberPreKey(
      kyberPreKeyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kyber_pre_key_id'],
      )!,
      record: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}record'],
      )!,
    );
  }

  @override
  $SignalKyberPreKeysTable createAlias(String alias) {
    return $SignalKyberPreKeysTable(attachedDatabase, alias);
  }
}

class SignalKyberPreKey extends DataClass
    implements Insertable<SignalKyberPreKey> {
  final int kyberPreKeyId;
  final Uint8List record;
  const SignalKyberPreKey({required this.kyberPreKeyId, required this.record});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kyber_pre_key_id'] = Variable<int>(kyberPreKeyId);
    map['record'] = Variable<Uint8List>(record);
    return map;
  }

  SignalKyberPreKeysCompanion toCompanion(bool nullToAbsent) {
    return SignalKyberPreKeysCompanion(
      kyberPreKeyId: Value(kyberPreKeyId),
      record: Value(record),
    );
  }

  factory SignalKyberPreKey.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignalKyberPreKey(
      kyberPreKeyId: serializer.fromJson<int>(json['kyberPreKeyId']),
      record: serializer.fromJson<Uint8List>(json['record']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kyberPreKeyId': serializer.toJson<int>(kyberPreKeyId),
      'record': serializer.toJson<Uint8List>(record),
    };
  }

  SignalKyberPreKey copyWith({int? kyberPreKeyId, Uint8List? record}) =>
      SignalKyberPreKey(
        kyberPreKeyId: kyberPreKeyId ?? this.kyberPreKeyId,
        record: record ?? this.record,
      );
  SignalKyberPreKey copyWithCompanion(SignalKyberPreKeysCompanion data) {
    return SignalKyberPreKey(
      kyberPreKeyId: data.kyberPreKeyId.present
          ? data.kyberPreKeyId.value
          : this.kyberPreKeyId,
      record: data.record.present ? data.record.value : this.record,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignalKyberPreKey(')
          ..write('kyberPreKeyId: $kyberPreKeyId, ')
          ..write('record: $record')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(kyberPreKeyId, $driftBlobEquality.hash(record));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignalKyberPreKey &&
          other.kyberPreKeyId == this.kyberPreKeyId &&
          $driftBlobEquality.equals(other.record, this.record));
}

class SignalKyberPreKeysCompanion extends UpdateCompanion<SignalKyberPreKey> {
  final Value<int> kyberPreKeyId;
  final Value<Uint8List> record;
  const SignalKyberPreKeysCompanion({
    this.kyberPreKeyId = const Value.absent(),
    this.record = const Value.absent(),
  });
  SignalKyberPreKeysCompanion.insert({
    this.kyberPreKeyId = const Value.absent(),
    required Uint8List record,
  }) : record = Value(record);
  static Insertable<SignalKyberPreKey> custom({
    Expression<int>? kyberPreKeyId,
    Expression<Uint8List>? record,
  }) {
    return RawValuesInsertable({
      if (kyberPreKeyId != null) 'kyber_pre_key_id': kyberPreKeyId,
      if (record != null) 'record': record,
    });
  }

  SignalKyberPreKeysCompanion copyWith({
    Value<int>? kyberPreKeyId,
    Value<Uint8List>? record,
  }) {
    return SignalKyberPreKeysCompanion(
      kyberPreKeyId: kyberPreKeyId ?? this.kyberPreKeyId,
      record: record ?? this.record,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kyberPreKeyId.present) {
      map['kyber_pre_key_id'] = Variable<int>(kyberPreKeyId.value);
    }
    if (record.present) {
      map['record'] = Variable<Uint8List>(record.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignalKyberPreKeysCompanion(')
          ..write('kyberPreKeyId: $kyberPreKeyId, ')
          ..write('record: $record')
          ..write(')'))
        .toString();
  }
}

class $SignalKyberTriplesTable extends SignalKyberTriples
    with TableInfo<$SignalKyberTriplesTable, SignalKyberTriple> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignalKyberTriplesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kyberPreKeyIdMeta = const VerificationMeta(
    'kyberPreKeyId',
  );
  @override
  late final GeneratedColumn<int> kyberPreKeyId = GeneratedColumn<int>(
    'kyber_pre_key_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _signedPreKeyIdMeta = const VerificationMeta(
    'signedPreKeyId',
  );
  @override
  late final GeneratedColumn<int> signedPreKeyId = GeneratedColumn<int>(
    'signed_pre_key_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseKeyMeta = const VerificationMeta(
    'baseKey',
  );
  @override
  late final GeneratedColumn<Uint8List> baseKey = GeneratedColumn<Uint8List>(
    'base_key',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    kyberPreKeyId,
    signedPreKeyId,
    baseKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signal_kyber_triples';
  @override
  VerificationContext validateIntegrity(
    Insertable<SignalKyberTriple> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kyber_pre_key_id')) {
      context.handle(
        _kyberPreKeyIdMeta,
        kyberPreKeyId.isAcceptableOrUnknown(
          data['kyber_pre_key_id']!,
          _kyberPreKeyIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_kyberPreKeyIdMeta);
    }
    if (data.containsKey('signed_pre_key_id')) {
      context.handle(
        _signedPreKeyIdMeta,
        signedPreKeyId.isAcceptableOrUnknown(
          data['signed_pre_key_id']!,
          _signedPreKeyIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_signedPreKeyIdMeta);
    }
    if (data.containsKey('base_key')) {
      context.handle(
        _baseKeyMeta,
        baseKey.isAcceptableOrUnknown(data['base_key']!, _baseKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_baseKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {
    kyberPreKeyId,
    signedPreKeyId,
    baseKey,
  };
  @override
  SignalKyberTriple map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignalKyberTriple(
      kyberPreKeyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kyber_pre_key_id'],
      )!,
      signedPreKeyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}signed_pre_key_id'],
      )!,
      baseKey: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}base_key'],
      )!,
    );
  }

  @override
  $SignalKyberTriplesTable createAlias(String alias) {
    return $SignalKyberTriplesTable(attachedDatabase, alias);
  }
}

class SignalKyberTriple extends DataClass
    implements Insertable<SignalKyberTriple> {
  final int kyberPreKeyId;
  final int signedPreKeyId;
  final Uint8List baseKey;
  const SignalKyberTriple({
    required this.kyberPreKeyId,
    required this.signedPreKeyId,
    required this.baseKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kyber_pre_key_id'] = Variable<int>(kyberPreKeyId);
    map['signed_pre_key_id'] = Variable<int>(signedPreKeyId);
    map['base_key'] = Variable<Uint8List>(baseKey);
    return map;
  }

  SignalKyberTriplesCompanion toCompanion(bool nullToAbsent) {
    return SignalKyberTriplesCompanion(
      kyberPreKeyId: Value(kyberPreKeyId),
      signedPreKeyId: Value(signedPreKeyId),
      baseKey: Value(baseKey),
    );
  }

  factory SignalKyberTriple.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignalKyberTriple(
      kyberPreKeyId: serializer.fromJson<int>(json['kyberPreKeyId']),
      signedPreKeyId: serializer.fromJson<int>(json['signedPreKeyId']),
      baseKey: serializer.fromJson<Uint8List>(json['baseKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kyberPreKeyId': serializer.toJson<int>(kyberPreKeyId),
      'signedPreKeyId': serializer.toJson<int>(signedPreKeyId),
      'baseKey': serializer.toJson<Uint8List>(baseKey),
    };
  }

  SignalKyberTriple copyWith({
    int? kyberPreKeyId,
    int? signedPreKeyId,
    Uint8List? baseKey,
  }) => SignalKyberTriple(
    kyberPreKeyId: kyberPreKeyId ?? this.kyberPreKeyId,
    signedPreKeyId: signedPreKeyId ?? this.signedPreKeyId,
    baseKey: baseKey ?? this.baseKey,
  );
  SignalKyberTriple copyWithCompanion(SignalKyberTriplesCompanion data) {
    return SignalKyberTriple(
      kyberPreKeyId: data.kyberPreKeyId.present
          ? data.kyberPreKeyId.value
          : this.kyberPreKeyId,
      signedPreKeyId: data.signedPreKeyId.present
          ? data.signedPreKeyId.value
          : this.signedPreKeyId,
      baseKey: data.baseKey.present ? data.baseKey.value : this.baseKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignalKyberTriple(')
          ..write('kyberPreKeyId: $kyberPreKeyId, ')
          ..write('signedPreKeyId: $signedPreKeyId, ')
          ..write('baseKey: $baseKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    kyberPreKeyId,
    signedPreKeyId,
    $driftBlobEquality.hash(baseKey),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignalKyberTriple &&
          other.kyberPreKeyId == this.kyberPreKeyId &&
          other.signedPreKeyId == this.signedPreKeyId &&
          $driftBlobEquality.equals(other.baseKey, this.baseKey));
}

class SignalKyberTriplesCompanion extends UpdateCompanion<SignalKyberTriple> {
  final Value<int> kyberPreKeyId;
  final Value<int> signedPreKeyId;
  final Value<Uint8List> baseKey;
  final Value<int> rowid;
  const SignalKyberTriplesCompanion({
    this.kyberPreKeyId = const Value.absent(),
    this.signedPreKeyId = const Value.absent(),
    this.baseKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SignalKyberTriplesCompanion.insert({
    required int kyberPreKeyId,
    required int signedPreKeyId,
    required Uint8List baseKey,
    this.rowid = const Value.absent(),
  }) : kyberPreKeyId = Value(kyberPreKeyId),
       signedPreKeyId = Value(signedPreKeyId),
       baseKey = Value(baseKey);
  static Insertable<SignalKyberTriple> custom({
    Expression<int>? kyberPreKeyId,
    Expression<int>? signedPreKeyId,
    Expression<Uint8List>? baseKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kyberPreKeyId != null) 'kyber_pre_key_id': kyberPreKeyId,
      if (signedPreKeyId != null) 'signed_pre_key_id': signedPreKeyId,
      if (baseKey != null) 'base_key': baseKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SignalKyberTriplesCompanion copyWith({
    Value<int>? kyberPreKeyId,
    Value<int>? signedPreKeyId,
    Value<Uint8List>? baseKey,
    Value<int>? rowid,
  }) {
    return SignalKyberTriplesCompanion(
      kyberPreKeyId: kyberPreKeyId ?? this.kyberPreKeyId,
      signedPreKeyId: signedPreKeyId ?? this.signedPreKeyId,
      baseKey: baseKey ?? this.baseKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kyberPreKeyId.present) {
      map['kyber_pre_key_id'] = Variable<int>(kyberPreKeyId.value);
    }
    if (signedPreKeyId.present) {
      map['signed_pre_key_id'] = Variable<int>(signedPreKeyId.value);
    }
    if (baseKey.present) {
      map['base_key'] = Variable<Uint8List>(baseKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignalKyberTriplesCompanion(')
          ..write('kyberPreKeyId: $kyberPreKeyId, ')
          ..write('signedPreKeyId: $signedPreKeyId, ')
          ..write('baseKey: $baseKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SignalIdentitiesTable extends SignalIdentities
    with TableInfo<$SignalIdentitiesTable, SignalIdentity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignalIdentitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _identityKeyMeta = const VerificationMeta(
    'identityKey',
  );
  @override
  late final GeneratedColumn<Uint8List> identityKey =
      GeneratedColumn<Uint8List>(
        'identity_key',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [address, identityKey];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signal_identities';
  @override
  VerificationContext validateIntegrity(
    Insertable<SignalIdentity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    } else if (isInserting) {
      context.missing(_addressMeta);
    }
    if (data.containsKey('identity_key')) {
      context.handle(
        _identityKeyMeta,
        identityKey.isAcceptableOrUnknown(
          data['identity_key']!,
          _identityKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_identityKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {address};
  @override
  SignalIdentity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignalIdentity(
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      )!,
      identityKey: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}identity_key'],
      )!,
    );
  }

  @override
  $SignalIdentitiesTable createAlias(String alias) {
    return $SignalIdentitiesTable(attachedDatabase, alias);
  }
}

class SignalIdentity extends DataClass implements Insertable<SignalIdentity> {
  final String address;
  final Uint8List identityKey;
  const SignalIdentity({required this.address, required this.identityKey});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['address'] = Variable<String>(address);
    map['identity_key'] = Variable<Uint8List>(identityKey);
    return map;
  }

  SignalIdentitiesCompanion toCompanion(bool nullToAbsent) {
    return SignalIdentitiesCompanion(
      address: Value(address),
      identityKey: Value(identityKey),
    );
  }

  factory SignalIdentity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignalIdentity(
      address: serializer.fromJson<String>(json['address']),
      identityKey: serializer.fromJson<Uint8List>(json['identityKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'address': serializer.toJson<String>(address),
      'identityKey': serializer.toJson<Uint8List>(identityKey),
    };
  }

  SignalIdentity copyWith({String? address, Uint8List? identityKey}) =>
      SignalIdentity(
        address: address ?? this.address,
        identityKey: identityKey ?? this.identityKey,
      );
  SignalIdentity copyWithCompanion(SignalIdentitiesCompanion data) {
    return SignalIdentity(
      address: data.address.present ? data.address.value : this.address,
      identityKey: data.identityKey.present
          ? data.identityKey.value
          : this.identityKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignalIdentity(')
          ..write('address: $address, ')
          ..write('identityKey: $identityKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(address, $driftBlobEquality.hash(identityKey));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignalIdentity &&
          other.address == this.address &&
          $driftBlobEquality.equals(other.identityKey, this.identityKey));
}

class SignalIdentitiesCompanion extends UpdateCompanion<SignalIdentity> {
  final Value<String> address;
  final Value<Uint8List> identityKey;
  final Value<int> rowid;
  const SignalIdentitiesCompanion({
    this.address = const Value.absent(),
    this.identityKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SignalIdentitiesCompanion.insert({
    required String address,
    required Uint8List identityKey,
    this.rowid = const Value.absent(),
  }) : address = Value(address),
       identityKey = Value(identityKey);
  static Insertable<SignalIdentity> custom({
    Expression<String>? address,
    Expression<Uint8List>? identityKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (address != null) 'address': address,
      if (identityKey != null) 'identity_key': identityKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SignalIdentitiesCompanion copyWith({
    Value<String>? address,
    Value<Uint8List>? identityKey,
    Value<int>? rowid,
  }) {
    return SignalIdentitiesCompanion(
      address: address ?? this.address,
      identityKey: identityKey ?? this.identityKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (identityKey.present) {
      map['identity_key'] = Variable<Uint8List>(identityKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignalIdentitiesCompanion(')
          ..write('address: $address, ')
          ..write('identityKey: $identityKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SignalSenderKeysTable extends SignalSenderKeys
    with TableInfo<$SignalSenderKeysTable, SignalSenderKey> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignalSenderKeysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
    'sender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<int> deviceId = GeneratedColumn<int>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distributionIdMeta = const VerificationMeta(
    'distributionId',
  );
  @override
  late final GeneratedColumn<String> distributionId = GeneratedColumn<String>(
    'distribution_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordMeta = const VerificationMeta('record');
  @override
  late final GeneratedColumn<Uint8List> record = GeneratedColumn<Uint8List>(
    'record',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sender,
    deviceId,
    distributionId,
    record,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signal_sender_keys';
  @override
  VerificationContext validateIntegrity(
    Insertable<SignalSenderKey> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sender')) {
      context.handle(
        _senderMeta,
        sender.isAcceptableOrUnknown(data['sender']!, _senderMeta),
      );
    } else if (isInserting) {
      context.missing(_senderMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('distribution_id')) {
      context.handle(
        _distributionIdMeta,
        distributionId.isAcceptableOrUnknown(
          data['distribution_id']!,
          _distributionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distributionIdMeta);
    }
    if (data.containsKey('record')) {
      context.handle(
        _recordMeta,
        record.isAcceptableOrUnknown(data['record']!, _recordMeta),
      );
    } else if (isInserting) {
      context.missing(_recordMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sender, deviceId, distributionId};
  @override
  SignalSenderKey map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignalSenderKey(
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}device_id'],
      )!,
      distributionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}distribution_id'],
      )!,
      record: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}record'],
      )!,
    );
  }

  @override
  $SignalSenderKeysTable createAlias(String alias) {
    return $SignalSenderKeysTable(attachedDatabase, alias);
  }
}

class SignalSenderKey extends DataClass implements Insertable<SignalSenderKey> {
  final String sender;
  final int deviceId;
  final String distributionId;
  final Uint8List record;
  const SignalSenderKey({
    required this.sender,
    required this.deviceId,
    required this.distributionId,
    required this.record,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sender'] = Variable<String>(sender);
    map['device_id'] = Variable<int>(deviceId);
    map['distribution_id'] = Variable<String>(distributionId);
    map['record'] = Variable<Uint8List>(record);
    return map;
  }

  SignalSenderKeysCompanion toCompanion(bool nullToAbsent) {
    return SignalSenderKeysCompanion(
      sender: Value(sender),
      deviceId: Value(deviceId),
      distributionId: Value(distributionId),
      record: Value(record),
    );
  }

  factory SignalSenderKey.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignalSenderKey(
      sender: serializer.fromJson<String>(json['sender']),
      deviceId: serializer.fromJson<int>(json['deviceId']),
      distributionId: serializer.fromJson<String>(json['distributionId']),
      record: serializer.fromJson<Uint8List>(json['record']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sender': serializer.toJson<String>(sender),
      'deviceId': serializer.toJson<int>(deviceId),
      'distributionId': serializer.toJson<String>(distributionId),
      'record': serializer.toJson<Uint8List>(record),
    };
  }

  SignalSenderKey copyWith({
    String? sender,
    int? deviceId,
    String? distributionId,
    Uint8List? record,
  }) => SignalSenderKey(
    sender: sender ?? this.sender,
    deviceId: deviceId ?? this.deviceId,
    distributionId: distributionId ?? this.distributionId,
    record: record ?? this.record,
  );
  SignalSenderKey copyWithCompanion(SignalSenderKeysCompanion data) {
    return SignalSenderKey(
      sender: data.sender.present ? data.sender.value : this.sender,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      distributionId: data.distributionId.present
          ? data.distributionId.value
          : this.distributionId,
      record: data.record.present ? data.record.value : this.record,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignalSenderKey(')
          ..write('sender: $sender, ')
          ..write('deviceId: $deviceId, ')
          ..write('distributionId: $distributionId, ')
          ..write('record: $record')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sender,
    deviceId,
    distributionId,
    $driftBlobEquality.hash(record),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignalSenderKey &&
          other.sender == this.sender &&
          other.deviceId == this.deviceId &&
          other.distributionId == this.distributionId &&
          $driftBlobEquality.equals(other.record, this.record));
}

class SignalSenderKeysCompanion extends UpdateCompanion<SignalSenderKey> {
  final Value<String> sender;
  final Value<int> deviceId;
  final Value<String> distributionId;
  final Value<Uint8List> record;
  final Value<int> rowid;
  const SignalSenderKeysCompanion({
    this.sender = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.distributionId = const Value.absent(),
    this.record = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SignalSenderKeysCompanion.insert({
    required String sender,
    required int deviceId,
    required String distributionId,
    required Uint8List record,
    this.rowid = const Value.absent(),
  }) : sender = Value(sender),
       deviceId = Value(deviceId),
       distributionId = Value(distributionId),
       record = Value(record);
  static Insertable<SignalSenderKey> custom({
    Expression<String>? sender,
    Expression<int>? deviceId,
    Expression<String>? distributionId,
    Expression<Uint8List>? record,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sender != null) 'sender': sender,
      if (deviceId != null) 'device_id': deviceId,
      if (distributionId != null) 'distribution_id': distributionId,
      if (record != null) 'record': record,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SignalSenderKeysCompanion copyWith({
    Value<String>? sender,
    Value<int>? deviceId,
    Value<String>? distributionId,
    Value<Uint8List>? record,
    Value<int>? rowid,
  }) {
    return SignalSenderKeysCompanion(
      sender: sender ?? this.sender,
      deviceId: deviceId ?? this.deviceId,
      distributionId: distributionId ?? this.distributionId,
      record: record ?? this.record,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<int>(deviceId.value);
    }
    if (distributionId.present) {
      map['distribution_id'] = Variable<String>(distributionId.value);
    }
    if (record.present) {
      map['record'] = Variable<Uint8List>(record.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignalSenderKeysCompanion(')
          ..write('sender: $sender, ')
          ..write('deviceId: $deviceId, ')
          ..write('distributionId: $distributionId, ')
          ..write('record: $record, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SignalSkdmCacheTable extends SignalSkdmCache
    with TableInfo<$SignalSkdmCacheTable, SignalSkdmCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignalSkdmCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _distributionIdMeta = const VerificationMeta(
    'distributionId',
  );
  @override
  late final GeneratedColumn<String> distributionId = GeneratedColumn<String>(
    'distribution_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skdmMeta = const VerificationMeta('skdm');
  @override
  late final GeneratedColumn<Uint8List> skdm = GeneratedColumn<Uint8List>(
    'skdm',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [distributionId, skdm];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signal_skdm_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<SignalSkdmCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('distribution_id')) {
      context.handle(
        _distributionIdMeta,
        distributionId.isAcceptableOrUnknown(
          data['distribution_id']!,
          _distributionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distributionIdMeta);
    }
    if (data.containsKey('skdm')) {
      context.handle(
        _skdmMeta,
        skdm.isAcceptableOrUnknown(data['skdm']!, _skdmMeta),
      );
    } else if (isInserting) {
      context.missing(_skdmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {distributionId};
  @override
  SignalSkdmCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignalSkdmCacheData(
      distributionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}distribution_id'],
      )!,
      skdm: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}skdm'],
      )!,
    );
  }

  @override
  $SignalSkdmCacheTable createAlias(String alias) {
    return $SignalSkdmCacheTable(attachedDatabase, alias);
  }
}

class SignalSkdmCacheData extends DataClass
    implements Insertable<SignalSkdmCacheData> {
  final String distributionId;
  final Uint8List skdm;
  const SignalSkdmCacheData({required this.distributionId, required this.skdm});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['distribution_id'] = Variable<String>(distributionId);
    map['skdm'] = Variable<Uint8List>(skdm);
    return map;
  }

  SignalSkdmCacheCompanion toCompanion(bool nullToAbsent) {
    return SignalSkdmCacheCompanion(
      distributionId: Value(distributionId),
      skdm: Value(skdm),
    );
  }

  factory SignalSkdmCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignalSkdmCacheData(
      distributionId: serializer.fromJson<String>(json['distributionId']),
      skdm: serializer.fromJson<Uint8List>(json['skdm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'distributionId': serializer.toJson<String>(distributionId),
      'skdm': serializer.toJson<Uint8List>(skdm),
    };
  }

  SignalSkdmCacheData copyWith({String? distributionId, Uint8List? skdm}) =>
      SignalSkdmCacheData(
        distributionId: distributionId ?? this.distributionId,
        skdm: skdm ?? this.skdm,
      );
  SignalSkdmCacheData copyWithCompanion(SignalSkdmCacheCompanion data) {
    return SignalSkdmCacheData(
      distributionId: data.distributionId.present
          ? data.distributionId.value
          : this.distributionId,
      skdm: data.skdm.present ? data.skdm.value : this.skdm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignalSkdmCacheData(')
          ..write('distributionId: $distributionId, ')
          ..write('skdm: $skdm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(distributionId, $driftBlobEquality.hash(skdm));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignalSkdmCacheData &&
          other.distributionId == this.distributionId &&
          $driftBlobEquality.equals(other.skdm, this.skdm));
}

class SignalSkdmCacheCompanion extends UpdateCompanion<SignalSkdmCacheData> {
  final Value<String> distributionId;
  final Value<Uint8List> skdm;
  final Value<int> rowid;
  const SignalSkdmCacheCompanion({
    this.distributionId = const Value.absent(),
    this.skdm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SignalSkdmCacheCompanion.insert({
    required String distributionId,
    required Uint8List skdm,
    this.rowid = const Value.absent(),
  }) : distributionId = Value(distributionId),
       skdm = Value(skdm);
  static Insertable<SignalSkdmCacheData> custom({
    Expression<String>? distributionId,
    Expression<Uint8List>? skdm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (distributionId != null) 'distribution_id': distributionId,
      if (skdm != null) 'skdm': skdm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SignalSkdmCacheCompanion copyWith({
    Value<String>? distributionId,
    Value<Uint8List>? skdm,
    Value<int>? rowid,
  }) {
    return SignalSkdmCacheCompanion(
      distributionId: distributionId ?? this.distributionId,
      skdm: skdm ?? this.skdm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (distributionId.present) {
      map['distribution_id'] = Variable<String>(distributionId.value);
    }
    if (skdm.present) {
      map['skdm'] = Variable<Uint8List>(skdm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignalSkdmCacheCompanion(')
          ..write('distributionId: $distributionId, ')
          ..write('skdm: $skdm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ChatsTable chats = $ChatsTable(this);
  late final $MessagesTable messages = $MessagesTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $ReadHwmTable readHwm = $ReadHwmTable(this);
  late final $ReactionsTable reactions = $ReactionsTable(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $SignalLocalIdentityRowsTable signalLocalIdentityRows =
      $SignalLocalIdentityRowsTable(this);
  late final $SignalSessionsTable signalSessions = $SignalSessionsTable(this);
  late final $SignalPreKeysTable signalPreKeys = $SignalPreKeysTable(this);
  late final $SignalSignedPreKeysTable signalSignedPreKeys =
      $SignalSignedPreKeysTable(this);
  late final $SignalKyberPreKeysTable signalKyberPreKeys =
      $SignalKyberPreKeysTable(this);
  late final $SignalKyberTriplesTable signalKyberTriples =
      $SignalKyberTriplesTable(this);
  late final $SignalIdentitiesTable signalIdentities = $SignalIdentitiesTable(
    this,
  );
  late final $SignalSenderKeysTable signalSenderKeys = $SignalSenderKeysTable(
    this,
  );
  late final $SignalSkdmCacheTable signalSkdmCache = $SignalSkdmCacheTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    chats,
    messages,
    outbox,
    readHwm,
    reactions,
    profiles,
    signalLocalIdentityRows,
    signalSessions,
    signalPreKeys,
    signalSignedPreKeys,
    signalKyberPreKeys,
    signalKyberTriples,
    signalIdentities,
    signalSenderKeys,
    signalSkdmCache,
  ];
}

typedef $$ChatsTableCreateCompanionBuilder =
    ChatsCompanion Function({
      required String chatId,
      required String membersJson,
      Value<int> lastSeq,
      Value<String> title,
      Value<String> avatarVersion,
      Value<String> lastKnownAvatarVersion,
      Value<int> rowid,
    });
typedef $$ChatsTableUpdateCompanionBuilder =
    ChatsCompanion Function({
      Value<String> chatId,
      Value<String> membersJson,
      Value<int> lastSeq,
      Value<String> title,
      Value<String> avatarVersion,
      Value<String> lastKnownAvatarVersion,
      Value<int> rowid,
    });

class $$ChatsTableFilterComposer extends Composer<_$AppDatabase, $ChatsTable> {
  $$ChatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chatId => $composableBuilder(
    column: $table.chatId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get membersJson => $composableBuilder(
    column: $table.membersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSeq => $composableBuilder(
    column: $table.lastSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarVersion => $composableBuilder(
    column: $table.avatarVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastKnownAvatarVersion => $composableBuilder(
    column: $table.lastKnownAvatarVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChatsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatsTable> {
  $$ChatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chatId => $composableBuilder(
    column: $table.chatId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get membersJson => $composableBuilder(
    column: $table.membersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSeq => $composableBuilder(
    column: $table.lastSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarVersion => $composableBuilder(
    column: $table.avatarVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastKnownAvatarVersion => $composableBuilder(
    column: $table.lastKnownAvatarVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChatsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatsTable> {
  $$ChatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chatId =>
      $composableBuilder(column: $table.chatId, builder: (column) => column);

  GeneratedColumn<String> get membersJson => $composableBuilder(
    column: $table.membersJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSeq =>
      $composableBuilder(column: $table.lastSeq, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get avatarVersion => $composableBuilder(
    column: $table.avatarVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastKnownAvatarVersion => $composableBuilder(
    column: $table.lastKnownAvatarVersion,
    builder: (column) => column,
  );
}

class $$ChatsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatsTable,
          Chat,
          $$ChatsTableFilterComposer,
          $$ChatsTableOrderingComposer,
          $$ChatsTableAnnotationComposer,
          $$ChatsTableCreateCompanionBuilder,
          $$ChatsTableUpdateCompanionBuilder,
          (Chat, BaseReferences<_$AppDatabase, $ChatsTable, Chat>),
          Chat,
          PrefetchHooks Function()
        > {
  $$ChatsTableTableManager(_$AppDatabase db, $ChatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> chatId = const Value.absent(),
                Value<String> membersJson = const Value.absent(),
                Value<int> lastSeq = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> avatarVersion = const Value.absent(),
                Value<String> lastKnownAvatarVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatsCompanion(
                chatId: chatId,
                membersJson: membersJson,
                lastSeq: lastSeq,
                title: title,
                avatarVersion: avatarVersion,
                lastKnownAvatarVersion: lastKnownAvatarVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String chatId,
                required String membersJson,
                Value<int> lastSeq = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> avatarVersion = const Value.absent(),
                Value<String> lastKnownAvatarVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatsCompanion.insert(
                chatId: chatId,
                membersJson: membersJson,
                lastSeq: lastSeq,
                title: title,
                avatarVersion: avatarVersion,
                lastKnownAvatarVersion: lastKnownAvatarVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChatsTable, Chat>(table),
                  BaseReferences<_$AppDatabase, $ChatsTable, Chat>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChatsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatsTable,
      Chat,
      $$ChatsTableFilterComposer,
      $$ChatsTableOrderingComposer,
      $$ChatsTableAnnotationComposer,
      $$ChatsTableCreateCompanionBuilder,
      $$ChatsTableUpdateCompanionBuilder,
      (Chat, BaseReferences<_$AppDatabase, $ChatsTable, Chat>),
      Chat,
      PrefetchHooks Function()
    >;
typedef $$MessagesTableCreateCompanionBuilder =
    MessagesCompanion Function({
      required String chatId,
      required int seq,
      required String clientMsgId,
      required String from,
      required String payload,
      Value<String> enc,
      Value<String> status,
      Value<int> clientTs,
      Value<int> serverTs,
      Value<String?> replyToJson,
      Value<String?> forwardedFromJson,
      Value<String?> mediaJson,
      Value<String?> mediaLocalPath,
      Value<String> mediaStatus,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$MessagesTableUpdateCompanionBuilder =
    MessagesCompanion Function({
      Value<String> chatId,
      Value<int> seq,
      Value<String> clientMsgId,
      Value<String> from,
      Value<String> payload,
      Value<String> enc,
      Value<String> status,
      Value<int> clientTs,
      Value<int> serverTs,
      Value<String?> replyToJson,
      Value<String?> forwardedFromJson,
      Value<String?> mediaJson,
      Value<String?> mediaLocalPath,
      Value<String> mediaStatus,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$MessagesTableFilterComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chatId => $composableBuilder(
    column: $table.chatId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientMsgId => $composableBuilder(
    column: $table.clientMsgId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get from => $composableBuilder(
    column: $table.from,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get enc => $composableBuilder(
    column: $table.enc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientTs => $composableBuilder(
    column: $table.clientTs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverTs => $composableBuilder(
    column: $table.serverTs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get replyToJson => $composableBuilder(
    column: $table.replyToJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get forwardedFromJson => $composableBuilder(
    column: $table.forwardedFromJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaJson => $composableBuilder(
    column: $table.mediaJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaLocalPath => $composableBuilder(
    column: $table.mediaLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaStatus => $composableBuilder(
    column: $table.mediaStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chatId => $composableBuilder(
    column: $table.chatId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientMsgId => $composableBuilder(
    column: $table.clientMsgId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get from => $composableBuilder(
    column: $table.from,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get enc => $composableBuilder(
    column: $table.enc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientTs => $composableBuilder(
    column: $table.clientTs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverTs => $composableBuilder(
    column: $table.serverTs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get replyToJson => $composableBuilder(
    column: $table.replyToJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get forwardedFromJson => $composableBuilder(
    column: $table.forwardedFromJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaJson => $composableBuilder(
    column: $table.mediaJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaLocalPath => $composableBuilder(
    column: $table.mediaLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaStatus => $composableBuilder(
    column: $table.mediaStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chatId =>
      $composableBuilder(column: $table.chatId, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get clientMsgId => $composableBuilder(
    column: $table.clientMsgId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get from =>
      $composableBuilder(column: $table.from, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get enc =>
      $composableBuilder(column: $table.enc, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get clientTs =>
      $composableBuilder(column: $table.clientTs, builder: (column) => column);

  GeneratedColumn<int> get serverTs =>
      $composableBuilder(column: $table.serverTs, builder: (column) => column);

  GeneratedColumn<String> get replyToJson => $composableBuilder(
    column: $table.replyToJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get forwardedFromJson => $composableBuilder(
    column: $table.forwardedFromJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mediaJson =>
      $composableBuilder(column: $table.mediaJson, builder: (column) => column);

  GeneratedColumn<String> get mediaLocalPath => $composableBuilder(
    column: $table.mediaLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mediaStatus => $composableBuilder(
    column: $table.mediaStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessagesTable,
          Message,
          $$MessagesTableFilterComposer,
          $$MessagesTableOrderingComposer,
          $$MessagesTableAnnotationComposer,
          $$MessagesTableCreateCompanionBuilder,
          $$MessagesTableUpdateCompanionBuilder,
          (Message, BaseReferences<_$AppDatabase, $MessagesTable, Message>),
          Message,
          PrefetchHooks Function()
        > {
  $$MessagesTableTableManager(_$AppDatabase db, $MessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> chatId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<String> clientMsgId = const Value.absent(),
                Value<String> from = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> enc = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> clientTs = const Value.absent(),
                Value<int> serverTs = const Value.absent(),
                Value<String?> replyToJson = const Value.absent(),
                Value<String?> forwardedFromJson = const Value.absent(),
                Value<String?> mediaJson = const Value.absent(),
                Value<String?> mediaLocalPath = const Value.absent(),
                Value<String> mediaStatus = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion(
                chatId: chatId,
                seq: seq,
                clientMsgId: clientMsgId,
                from: from,
                payload: payload,
                enc: enc,
                status: status,
                clientTs: clientTs,
                serverTs: serverTs,
                replyToJson: replyToJson,
                forwardedFromJson: forwardedFromJson,
                mediaJson: mediaJson,
                mediaLocalPath: mediaLocalPath,
                mediaStatus: mediaStatus,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String chatId,
                required int seq,
                required String clientMsgId,
                required String from,
                required String payload,
                Value<String> enc = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> clientTs = const Value.absent(),
                Value<int> serverTs = const Value.absent(),
                Value<String?> replyToJson = const Value.absent(),
                Value<String?> forwardedFromJson = const Value.absent(),
                Value<String?> mediaJson = const Value.absent(),
                Value<String?> mediaLocalPath = const Value.absent(),
                Value<String> mediaStatus = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion.insert(
                chatId: chatId,
                seq: seq,
                clientMsgId: clientMsgId,
                from: from,
                payload: payload,
                enc: enc,
                status: status,
                clientTs: clientTs,
                serverTs: serverTs,
                replyToJson: replyToJson,
                forwardedFromJson: forwardedFromJson,
                mediaJson: mediaJson,
                mediaLocalPath: mediaLocalPath,
                mediaStatus: mediaStatus,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MessagesTable, Message>(table),
                  BaseReferences<_$AppDatabase, $MessagesTable, Message>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessagesTable,
      Message,
      $$MessagesTableFilterComposer,
      $$MessagesTableOrderingComposer,
      $$MessagesTableAnnotationComposer,
      $$MessagesTableCreateCompanionBuilder,
      $$MessagesTableUpdateCompanionBuilder,
      (Message, BaseReferences<_$AppDatabase, $MessagesTable, Message>),
      Message,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder =
    OutboxCompanion Function({
      required String clientMsgId,
      required String chatId,
      required String payload,
      required int clientTs,
      Value<String?> replyToJson,
      Value<String?> forwardedFromJson,
      Value<String?> mediaJson,
      Value<String?> mediaLocalPath,
      Value<DateTime> createdAt,
      Value<int> attempts,
      Value<int> rowid,
    });
typedef $$OutboxTableUpdateCompanionBuilder =
    OutboxCompanion Function({
      Value<String> clientMsgId,
      Value<String> chatId,
      Value<String> payload,
      Value<int> clientTs,
      Value<String?> replyToJson,
      Value<String?> forwardedFromJson,
      Value<String?> mediaJson,
      Value<String?> mediaLocalPath,
      Value<DateTime> createdAt,
      Value<int> attempts,
      Value<int> rowid,
    });

class $$OutboxTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientMsgId => $composableBuilder(
    column: $table.clientMsgId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chatId => $composableBuilder(
    column: $table.chatId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientTs => $composableBuilder(
    column: $table.clientTs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get replyToJson => $composableBuilder(
    column: $table.replyToJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get forwardedFromJson => $composableBuilder(
    column: $table.forwardedFromJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaJson => $composableBuilder(
    column: $table.mediaJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaLocalPath => $composableBuilder(
    column: $table.mediaLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientMsgId => $composableBuilder(
    column: $table.clientMsgId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chatId => $composableBuilder(
    column: $table.chatId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientTs => $composableBuilder(
    column: $table.clientTs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get replyToJson => $composableBuilder(
    column: $table.replyToJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get forwardedFromJson => $composableBuilder(
    column: $table.forwardedFromJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaJson => $composableBuilder(
    column: $table.mediaJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaLocalPath => $composableBuilder(
    column: $table.mediaLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientMsgId => $composableBuilder(
    column: $table.clientMsgId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chatId =>
      $composableBuilder(column: $table.chatId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get clientTs =>
      $composableBuilder(column: $table.clientTs, builder: (column) => column);

  GeneratedColumn<String> get replyToJson => $composableBuilder(
    column: $table.replyToJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get forwardedFromJson => $composableBuilder(
    column: $table.forwardedFromJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mediaJson =>
      $composableBuilder(column: $table.mediaJson, builder: (column) => column);

  GeneratedColumn<String> get mediaLocalPath => $composableBuilder(
    column: $table.mediaLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxTable,
          OutboxData,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxData, BaseReferences<_$AppDatabase, $OutboxTable, OutboxData>),
          OutboxData,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$AppDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> clientMsgId = const Value.absent(),
                Value<String> chatId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> clientTs = const Value.absent(),
                Value<String?> replyToJson = const Value.absent(),
                Value<String?> forwardedFromJson = const Value.absent(),
                Value<String?> mediaJson = const Value.absent(),
                Value<String?> mediaLocalPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxCompanion(
                clientMsgId: clientMsgId,
                chatId: chatId,
                payload: payload,
                clientTs: clientTs,
                replyToJson: replyToJson,
                forwardedFromJson: forwardedFromJson,
                mediaJson: mediaJson,
                mediaLocalPath: mediaLocalPath,
                createdAt: createdAt,
                attempts: attempts,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String clientMsgId,
                required String chatId,
                required String payload,
                required int clientTs,
                Value<String?> replyToJson = const Value.absent(),
                Value<String?> forwardedFromJson = const Value.absent(),
                Value<String?> mediaJson = const Value.absent(),
                Value<String?> mediaLocalPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxCompanion.insert(
                clientMsgId: clientMsgId,
                chatId: chatId,
                payload: payload,
                clientTs: clientTs,
                replyToJson: replyToJson,
                forwardedFromJson: forwardedFromJson,
                mediaJson: mediaJson,
                mediaLocalPath: mediaLocalPath,
                createdAt: createdAt,
                attempts: attempts,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, OutboxData>(table),
                  BaseReferences<_$AppDatabase, $OutboxTable, OutboxData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxTable,
      OutboxData,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxData, BaseReferences<_$AppDatabase, $OutboxTable, OutboxData>),
      OutboxData,
      PrefetchHooks Function()
    >;
typedef $$ReadHwmTableCreateCompanionBuilder =
    ReadHwmCompanion Function({
      required String chatId,
      required String reader,
      required int upTo,
      Value<int> readTs,
      Value<int> rowid,
    });
typedef $$ReadHwmTableUpdateCompanionBuilder =
    ReadHwmCompanion Function({
      Value<String> chatId,
      Value<String> reader,
      Value<int> upTo,
      Value<int> readTs,
      Value<int> rowid,
    });

class $$ReadHwmTableFilterComposer
    extends Composer<_$AppDatabase, $ReadHwmTable> {
  $$ReadHwmTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chatId => $composableBuilder(
    column: $table.chatId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reader => $composableBuilder(
    column: $table.reader,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get upTo => $composableBuilder(
    column: $table.upTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readTs => $composableBuilder(
    column: $table.readTs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadHwmTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadHwmTable> {
  $$ReadHwmTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chatId => $composableBuilder(
    column: $table.chatId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reader => $composableBuilder(
    column: $table.reader,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get upTo => $composableBuilder(
    column: $table.upTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readTs => $composableBuilder(
    column: $table.readTs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadHwmTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadHwmTable> {
  $$ReadHwmTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chatId =>
      $composableBuilder(column: $table.chatId, builder: (column) => column);

  GeneratedColumn<String> get reader =>
      $composableBuilder(column: $table.reader, builder: (column) => column);

  GeneratedColumn<int> get upTo =>
      $composableBuilder(column: $table.upTo, builder: (column) => column);

  GeneratedColumn<int> get readTs =>
      $composableBuilder(column: $table.readTs, builder: (column) => column);
}

class $$ReadHwmTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadHwmTable,
          ReadHwmData,
          $$ReadHwmTableFilterComposer,
          $$ReadHwmTableOrderingComposer,
          $$ReadHwmTableAnnotationComposer,
          $$ReadHwmTableCreateCompanionBuilder,
          $$ReadHwmTableUpdateCompanionBuilder,
          (
            ReadHwmData,
            BaseReferences<_$AppDatabase, $ReadHwmTable, ReadHwmData>,
          ),
          ReadHwmData,
          PrefetchHooks Function()
        > {
  $$ReadHwmTableTableManager(_$AppDatabase db, $ReadHwmTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadHwmTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadHwmTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadHwmTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> chatId = const Value.absent(),
                Value<String> reader = const Value.absent(),
                Value<int> upTo = const Value.absent(),
                Value<int> readTs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadHwmCompanion(
                chatId: chatId,
                reader: reader,
                upTo: upTo,
                readTs: readTs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String chatId,
                required String reader,
                required int upTo,
                Value<int> readTs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadHwmCompanion.insert(
                chatId: chatId,
                reader: reader,
                upTo: upTo,
                readTs: readTs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadHwmTable, ReadHwmData>(table),
                  BaseReferences<_$AppDatabase, $ReadHwmTable, ReadHwmData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadHwmTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadHwmTable,
      ReadHwmData,
      $$ReadHwmTableFilterComposer,
      $$ReadHwmTableOrderingComposer,
      $$ReadHwmTableAnnotationComposer,
      $$ReadHwmTableCreateCompanionBuilder,
      $$ReadHwmTableUpdateCompanionBuilder,
      (ReadHwmData, BaseReferences<_$AppDatabase, $ReadHwmTable, ReadHwmData>),
      ReadHwmData,
      PrefetchHooks Function()
    >;
typedef $$ReactionsTableCreateCompanionBuilder =
    ReactionsCompanion Function({
      required String chatId,
      required int seq,
      required String userId,
      required String emoji,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$ReactionsTableUpdateCompanionBuilder =
    ReactionsCompanion Function({
      Value<String> chatId,
      Value<int> seq,
      Value<String> userId,
      Value<String> emoji,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ReactionsTableFilterComposer
    extends Composer<_$AppDatabase, $ReactionsTable> {
  $$ReactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chatId => $composableBuilder(
    column: $table.chatId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReactionsTable> {
  $$ReactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chatId => $composableBuilder(
    column: $table.chatId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReactionsTable> {
  $$ReactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chatId =>
      $composableBuilder(column: $table.chatId, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ReactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReactionsTable,
          Reaction,
          $$ReactionsTableFilterComposer,
          $$ReactionsTableOrderingComposer,
          $$ReactionsTableAnnotationComposer,
          $$ReactionsTableCreateCompanionBuilder,
          $$ReactionsTableUpdateCompanionBuilder,
          (Reaction, BaseReferences<_$AppDatabase, $ReactionsTable, Reaction>),
          Reaction,
          PrefetchHooks Function()
        > {
  $$ReactionsTableTableManager(_$AppDatabase db, $ReactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> chatId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReactionsCompanion(
                chatId: chatId,
                seq: seq,
                userId: userId,
                emoji: emoji,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String chatId,
                required int seq,
                required String userId,
                required String emoji,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReactionsCompanion.insert(
                chatId: chatId,
                seq: seq,
                userId: userId,
                emoji: emoji,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReactionsTable, Reaction>(table),
                  BaseReferences<_$AppDatabase, $ReactionsTable, Reaction>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReactionsTable,
      Reaction,
      $$ReactionsTableFilterComposer,
      $$ReactionsTableOrderingComposer,
      $$ReactionsTableAnnotationComposer,
      $$ReactionsTableCreateCompanionBuilder,
      $$ReactionsTableUpdateCompanionBuilder,
      (Reaction, BaseReferences<_$AppDatabase, $ReactionsTable, Reaction>),
      Reaction,
      PrefetchHooks Function()
    >;
typedef $$ProfilesTableCreateCompanionBuilder =
    ProfilesCompanion Function({
      required String clientId,
      Value<String> displayName,
      Value<String> avatarVersion,
      Value<String> lastKnownAvatarVersion,
      Value<int> rowid,
    });
typedef $$ProfilesTableUpdateCompanionBuilder =
    ProfilesCompanion Function({
      Value<String> clientId,
      Value<String> displayName,
      Value<String> avatarVersion,
      Value<String> lastKnownAvatarVersion,
      Value<int> rowid,
    });

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarVersion => $composableBuilder(
    column: $table.avatarVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastKnownAvatarVersion => $composableBuilder(
    column: $table.lastKnownAvatarVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarVersion => $composableBuilder(
    column: $table.avatarVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastKnownAvatarVersion => $composableBuilder(
    column: $table.lastKnownAvatarVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarVersion => $composableBuilder(
    column: $table.avatarVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastKnownAvatarVersion => $composableBuilder(
    column: $table.lastKnownAvatarVersion,
    builder: (column) => column,
  );
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTable,
          Profile,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (Profile, BaseReferences<_$AppDatabase, $ProfilesTable, Profile>),
          Profile,
          PrefetchHooks Function()
        > {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> clientId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> avatarVersion = const Value.absent(),
                Value<String> lastKnownAvatarVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion(
                clientId: clientId,
                displayName: displayName,
                avatarVersion: avatarVersion,
                lastKnownAvatarVersion: lastKnownAvatarVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String clientId,
                Value<String> displayName = const Value.absent(),
                Value<String> avatarVersion = const Value.absent(),
                Value<String> lastKnownAvatarVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion.insert(
                clientId: clientId,
                displayName: displayName,
                avatarVersion: avatarVersion,
                lastKnownAvatarVersion: lastKnownAvatarVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, Profile>(table),
                  BaseReferences<_$AppDatabase, $ProfilesTable, Profile>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTable,
      Profile,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (Profile, BaseReferences<_$AppDatabase, $ProfilesTable, Profile>),
      Profile,
      PrefetchHooks Function()
    >;
typedef $$SignalLocalIdentityRowsTableCreateCompanionBuilder =
    SignalLocalIdentityRowsCompanion Function({
      Value<int> id,
      required Uint8List identityKeyPair,
      required int registrationId,
    });
typedef $$SignalLocalIdentityRowsTableUpdateCompanionBuilder =
    SignalLocalIdentityRowsCompanion Function({
      Value<int> id,
      Value<Uint8List> identityKeyPair,
      Value<int> registrationId,
    });

class $$SignalLocalIdentityRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SignalLocalIdentityRowsTable> {
  $$SignalLocalIdentityRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get identityKeyPair => $composableBuilder(
    column: $table.identityKeyPair,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get registrationId => $composableBuilder(
    column: $table.registrationId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SignalLocalIdentityRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SignalLocalIdentityRowsTable> {
  $$SignalLocalIdentityRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get identityKeyPair => $composableBuilder(
    column: $table.identityKeyPair,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get registrationId => $composableBuilder(
    column: $table.registrationId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SignalLocalIdentityRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SignalLocalIdentityRowsTable> {
  $$SignalLocalIdentityRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<Uint8List> get identityKeyPair => $composableBuilder(
    column: $table.identityKeyPair,
    builder: (column) => column,
  );

  GeneratedColumn<int> get registrationId => $composableBuilder(
    column: $table.registrationId,
    builder: (column) => column,
  );
}

class $$SignalLocalIdentityRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SignalLocalIdentityRowsTable,
          SignalLocalIdentityRow,
          $$SignalLocalIdentityRowsTableFilterComposer,
          $$SignalLocalIdentityRowsTableOrderingComposer,
          $$SignalLocalIdentityRowsTableAnnotationComposer,
          $$SignalLocalIdentityRowsTableCreateCompanionBuilder,
          $$SignalLocalIdentityRowsTableUpdateCompanionBuilder,
          (
            SignalLocalIdentityRow,
            BaseReferences<
              _$AppDatabase,
              $SignalLocalIdentityRowsTable,
              SignalLocalIdentityRow
            >,
          ),
          SignalLocalIdentityRow,
          PrefetchHooks Function()
        > {
  $$SignalLocalIdentityRowsTableTableManager(
    _$AppDatabase db,
    $SignalLocalIdentityRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SignalLocalIdentityRowsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$SignalLocalIdentityRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SignalLocalIdentityRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<Uint8List> identityKeyPair = const Value.absent(),
                Value<int> registrationId = const Value.absent(),
              }) => SignalLocalIdentityRowsCompanion(
                id: id,
                identityKeyPair: identityKeyPair,
                registrationId: registrationId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required Uint8List identityKeyPair,
                required int registrationId,
              }) => SignalLocalIdentityRowsCompanion.insert(
                id: id,
                identityKeyPair: identityKeyPair,
                registrationId: registrationId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $SignalLocalIdentityRowsTable,
                    SignalLocalIdentityRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SignalLocalIdentityRowsTable,
                    SignalLocalIdentityRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SignalLocalIdentityRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SignalLocalIdentityRowsTable,
      SignalLocalIdentityRow,
      $$SignalLocalIdentityRowsTableFilterComposer,
      $$SignalLocalIdentityRowsTableOrderingComposer,
      $$SignalLocalIdentityRowsTableAnnotationComposer,
      $$SignalLocalIdentityRowsTableCreateCompanionBuilder,
      $$SignalLocalIdentityRowsTableUpdateCompanionBuilder,
      (
        SignalLocalIdentityRow,
        BaseReferences<
          _$AppDatabase,
          $SignalLocalIdentityRowsTable,
          SignalLocalIdentityRow
        >,
      ),
      SignalLocalIdentityRow,
      PrefetchHooks Function()
    >;
typedef $$SignalSessionsTableCreateCompanionBuilder =
    SignalSessionsCompanion Function({
      required String address,
      required Uint8List record,
      Value<int> rowid,
    });
typedef $$SignalSessionsTableUpdateCompanionBuilder =
    SignalSessionsCompanion Function({
      Value<String> address,
      Value<Uint8List> record,
      Value<int> rowid,
    });

class $$SignalSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SignalSessionsTable> {
  $$SignalSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get record => $composableBuilder(
    column: $table.record,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SignalSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SignalSessionsTable> {
  $$SignalSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get record => $composableBuilder(
    column: $table.record,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SignalSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SignalSessionsTable> {
  $$SignalSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<Uint8List> get record =>
      $composableBuilder(column: $table.record, builder: (column) => column);
}

class $$SignalSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SignalSessionsTable,
          SignalSession,
          $$SignalSessionsTableFilterComposer,
          $$SignalSessionsTableOrderingComposer,
          $$SignalSessionsTableAnnotationComposer,
          $$SignalSessionsTableCreateCompanionBuilder,
          $$SignalSessionsTableUpdateCompanionBuilder,
          (
            SignalSession,
            BaseReferences<_$AppDatabase, $SignalSessionsTable, SignalSession>,
          ),
          SignalSession,
          PrefetchHooks Function()
        > {
  $$SignalSessionsTableTableManager(
    _$AppDatabase db,
    $SignalSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SignalSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SignalSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SignalSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> address = const Value.absent(),
                Value<Uint8List> record = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SignalSessionsCompanion(
                address: address,
                record: record,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String address,
                required Uint8List record,
                Value<int> rowid = const Value.absent(),
              }) => SignalSessionsCompanion.insert(
                address: address,
                record: record,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SignalSessionsTable, SignalSession>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SignalSessionsTable,
                    SignalSession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SignalSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SignalSessionsTable,
      SignalSession,
      $$SignalSessionsTableFilterComposer,
      $$SignalSessionsTableOrderingComposer,
      $$SignalSessionsTableAnnotationComposer,
      $$SignalSessionsTableCreateCompanionBuilder,
      $$SignalSessionsTableUpdateCompanionBuilder,
      (
        SignalSession,
        BaseReferences<_$AppDatabase, $SignalSessionsTable, SignalSession>,
      ),
      SignalSession,
      PrefetchHooks Function()
    >;
typedef $$SignalPreKeysTableCreateCompanionBuilder =
    SignalPreKeysCompanion Function({
      Value<int> preKeyId,
      required Uint8List record,
    });
typedef $$SignalPreKeysTableUpdateCompanionBuilder =
    SignalPreKeysCompanion Function({
      Value<int> preKeyId,
      Value<Uint8List> record,
    });

class $$SignalPreKeysTableFilterComposer
    extends Composer<_$AppDatabase, $SignalPreKeysTable> {
  $$SignalPreKeysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get preKeyId => $composableBuilder(
    column: $table.preKeyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get record => $composableBuilder(
    column: $table.record,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SignalPreKeysTableOrderingComposer
    extends Composer<_$AppDatabase, $SignalPreKeysTable> {
  $$SignalPreKeysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get preKeyId => $composableBuilder(
    column: $table.preKeyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get record => $composableBuilder(
    column: $table.record,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SignalPreKeysTableAnnotationComposer
    extends Composer<_$AppDatabase, $SignalPreKeysTable> {
  $$SignalPreKeysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get preKeyId =>
      $composableBuilder(column: $table.preKeyId, builder: (column) => column);

  GeneratedColumn<Uint8List> get record =>
      $composableBuilder(column: $table.record, builder: (column) => column);
}

class $$SignalPreKeysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SignalPreKeysTable,
          SignalPreKey,
          $$SignalPreKeysTableFilterComposer,
          $$SignalPreKeysTableOrderingComposer,
          $$SignalPreKeysTableAnnotationComposer,
          $$SignalPreKeysTableCreateCompanionBuilder,
          $$SignalPreKeysTableUpdateCompanionBuilder,
          (
            SignalPreKey,
            BaseReferences<_$AppDatabase, $SignalPreKeysTable, SignalPreKey>,
          ),
          SignalPreKey,
          PrefetchHooks Function()
        > {
  $$SignalPreKeysTableTableManager(_$AppDatabase db, $SignalPreKeysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SignalPreKeysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SignalPreKeysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SignalPreKeysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> preKeyId = const Value.absent(),
                Value<Uint8List> record = const Value.absent(),
              }) => SignalPreKeysCompanion(preKeyId: preKeyId, record: record),
          createCompanionCallback:
              ({
                Value<int> preKeyId = const Value.absent(),
                required Uint8List record,
              }) => SignalPreKeysCompanion.insert(
                preKeyId: preKeyId,
                record: record,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SignalPreKeysTable, SignalPreKey>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SignalPreKeysTable,
                    SignalPreKey
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SignalPreKeysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SignalPreKeysTable,
      SignalPreKey,
      $$SignalPreKeysTableFilterComposer,
      $$SignalPreKeysTableOrderingComposer,
      $$SignalPreKeysTableAnnotationComposer,
      $$SignalPreKeysTableCreateCompanionBuilder,
      $$SignalPreKeysTableUpdateCompanionBuilder,
      (
        SignalPreKey,
        BaseReferences<_$AppDatabase, $SignalPreKeysTable, SignalPreKey>,
      ),
      SignalPreKey,
      PrefetchHooks Function()
    >;
typedef $$SignalSignedPreKeysTableCreateCompanionBuilder =
    SignalSignedPreKeysCompanion Function({
      Value<int> signedPreKeyId,
      required Uint8List record,
    });
typedef $$SignalSignedPreKeysTableUpdateCompanionBuilder =
    SignalSignedPreKeysCompanion Function({
      Value<int> signedPreKeyId,
      Value<Uint8List> record,
    });

class $$SignalSignedPreKeysTableFilterComposer
    extends Composer<_$AppDatabase, $SignalSignedPreKeysTable> {
  $$SignalSignedPreKeysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get signedPreKeyId => $composableBuilder(
    column: $table.signedPreKeyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get record => $composableBuilder(
    column: $table.record,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SignalSignedPreKeysTableOrderingComposer
    extends Composer<_$AppDatabase, $SignalSignedPreKeysTable> {
  $$SignalSignedPreKeysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get signedPreKeyId => $composableBuilder(
    column: $table.signedPreKeyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get record => $composableBuilder(
    column: $table.record,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SignalSignedPreKeysTableAnnotationComposer
    extends Composer<_$AppDatabase, $SignalSignedPreKeysTable> {
  $$SignalSignedPreKeysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get signedPreKeyId => $composableBuilder(
    column: $table.signedPreKeyId,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get record =>
      $composableBuilder(column: $table.record, builder: (column) => column);
}

class $$SignalSignedPreKeysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SignalSignedPreKeysTable,
          SignalSignedPreKey,
          $$SignalSignedPreKeysTableFilterComposer,
          $$SignalSignedPreKeysTableOrderingComposer,
          $$SignalSignedPreKeysTableAnnotationComposer,
          $$SignalSignedPreKeysTableCreateCompanionBuilder,
          $$SignalSignedPreKeysTableUpdateCompanionBuilder,
          (
            SignalSignedPreKey,
            BaseReferences<
              _$AppDatabase,
              $SignalSignedPreKeysTable,
              SignalSignedPreKey
            >,
          ),
          SignalSignedPreKey,
          PrefetchHooks Function()
        > {
  $$SignalSignedPreKeysTableTableManager(
    _$AppDatabase db,
    $SignalSignedPreKeysTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SignalSignedPreKeysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SignalSignedPreKeysTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SignalSignedPreKeysTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> signedPreKeyId = const Value.absent(),
                Value<Uint8List> record = const Value.absent(),
              }) => SignalSignedPreKeysCompanion(
                signedPreKeyId: signedPreKeyId,
                record: record,
              ),
          createCompanionCallback:
              ({
                Value<int> signedPreKeyId = const Value.absent(),
                required Uint8List record,
              }) => SignalSignedPreKeysCompanion.insert(
                signedPreKeyId: signedPreKeyId,
                record: record,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SignalSignedPreKeysTable, SignalSignedPreKey>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SignalSignedPreKeysTable,
                    SignalSignedPreKey
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SignalSignedPreKeysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SignalSignedPreKeysTable,
      SignalSignedPreKey,
      $$SignalSignedPreKeysTableFilterComposer,
      $$SignalSignedPreKeysTableOrderingComposer,
      $$SignalSignedPreKeysTableAnnotationComposer,
      $$SignalSignedPreKeysTableCreateCompanionBuilder,
      $$SignalSignedPreKeysTableUpdateCompanionBuilder,
      (
        SignalSignedPreKey,
        BaseReferences<
          _$AppDatabase,
          $SignalSignedPreKeysTable,
          SignalSignedPreKey
        >,
      ),
      SignalSignedPreKey,
      PrefetchHooks Function()
    >;
typedef $$SignalKyberPreKeysTableCreateCompanionBuilder =
    SignalKyberPreKeysCompanion Function({
      Value<int> kyberPreKeyId,
      required Uint8List record,
    });
typedef $$SignalKyberPreKeysTableUpdateCompanionBuilder =
    SignalKyberPreKeysCompanion Function({
      Value<int> kyberPreKeyId,
      Value<Uint8List> record,
    });

class $$SignalKyberPreKeysTableFilterComposer
    extends Composer<_$AppDatabase, $SignalKyberPreKeysTable> {
  $$SignalKyberPreKeysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get kyberPreKeyId => $composableBuilder(
    column: $table.kyberPreKeyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get record => $composableBuilder(
    column: $table.record,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SignalKyberPreKeysTableOrderingComposer
    extends Composer<_$AppDatabase, $SignalKyberPreKeysTable> {
  $$SignalKyberPreKeysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get kyberPreKeyId => $composableBuilder(
    column: $table.kyberPreKeyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get record => $composableBuilder(
    column: $table.record,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SignalKyberPreKeysTableAnnotationComposer
    extends Composer<_$AppDatabase, $SignalKyberPreKeysTable> {
  $$SignalKyberPreKeysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get kyberPreKeyId => $composableBuilder(
    column: $table.kyberPreKeyId,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get record =>
      $composableBuilder(column: $table.record, builder: (column) => column);
}

class $$SignalKyberPreKeysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SignalKyberPreKeysTable,
          SignalKyberPreKey,
          $$SignalKyberPreKeysTableFilterComposer,
          $$SignalKyberPreKeysTableOrderingComposer,
          $$SignalKyberPreKeysTableAnnotationComposer,
          $$SignalKyberPreKeysTableCreateCompanionBuilder,
          $$SignalKyberPreKeysTableUpdateCompanionBuilder,
          (
            SignalKyberPreKey,
            BaseReferences<
              _$AppDatabase,
              $SignalKyberPreKeysTable,
              SignalKyberPreKey
            >,
          ),
          SignalKyberPreKey,
          PrefetchHooks Function()
        > {
  $$SignalKyberPreKeysTableTableManager(
    _$AppDatabase db,
    $SignalKyberPreKeysTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SignalKyberPreKeysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SignalKyberPreKeysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SignalKyberPreKeysTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> kyberPreKeyId = const Value.absent(),
                Value<Uint8List> record = const Value.absent(),
              }) => SignalKyberPreKeysCompanion(
                kyberPreKeyId: kyberPreKeyId,
                record: record,
              ),
          createCompanionCallback:
              ({
                Value<int> kyberPreKeyId = const Value.absent(),
                required Uint8List record,
              }) => SignalKyberPreKeysCompanion.insert(
                kyberPreKeyId: kyberPreKeyId,
                record: record,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SignalKyberPreKeysTable, SignalKyberPreKey>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SignalKyberPreKeysTable,
                    SignalKyberPreKey
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SignalKyberPreKeysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SignalKyberPreKeysTable,
      SignalKyberPreKey,
      $$SignalKyberPreKeysTableFilterComposer,
      $$SignalKyberPreKeysTableOrderingComposer,
      $$SignalKyberPreKeysTableAnnotationComposer,
      $$SignalKyberPreKeysTableCreateCompanionBuilder,
      $$SignalKyberPreKeysTableUpdateCompanionBuilder,
      (
        SignalKyberPreKey,
        BaseReferences<
          _$AppDatabase,
          $SignalKyberPreKeysTable,
          SignalKyberPreKey
        >,
      ),
      SignalKyberPreKey,
      PrefetchHooks Function()
    >;
typedef $$SignalKyberTriplesTableCreateCompanionBuilder =
    SignalKyberTriplesCompanion Function({
      required int kyberPreKeyId,
      required int signedPreKeyId,
      required Uint8List baseKey,
      Value<int> rowid,
    });
typedef $$SignalKyberTriplesTableUpdateCompanionBuilder =
    SignalKyberTriplesCompanion Function({
      Value<int> kyberPreKeyId,
      Value<int> signedPreKeyId,
      Value<Uint8List> baseKey,
      Value<int> rowid,
    });

class $$SignalKyberTriplesTableFilterComposer
    extends Composer<_$AppDatabase, $SignalKyberTriplesTable> {
  $$SignalKyberTriplesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get kyberPreKeyId => $composableBuilder(
    column: $table.kyberPreKeyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get signedPreKeyId => $composableBuilder(
    column: $table.signedPreKeyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get baseKey => $composableBuilder(
    column: $table.baseKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SignalKyberTriplesTableOrderingComposer
    extends Composer<_$AppDatabase, $SignalKyberTriplesTable> {
  $$SignalKyberTriplesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get kyberPreKeyId => $composableBuilder(
    column: $table.kyberPreKeyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get signedPreKeyId => $composableBuilder(
    column: $table.signedPreKeyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get baseKey => $composableBuilder(
    column: $table.baseKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SignalKyberTriplesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SignalKyberTriplesTable> {
  $$SignalKyberTriplesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get kyberPreKeyId => $composableBuilder(
    column: $table.kyberPreKeyId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get signedPreKeyId => $composableBuilder(
    column: $table.signedPreKeyId,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get baseKey =>
      $composableBuilder(column: $table.baseKey, builder: (column) => column);
}

class $$SignalKyberTriplesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SignalKyberTriplesTable,
          SignalKyberTriple,
          $$SignalKyberTriplesTableFilterComposer,
          $$SignalKyberTriplesTableOrderingComposer,
          $$SignalKyberTriplesTableAnnotationComposer,
          $$SignalKyberTriplesTableCreateCompanionBuilder,
          $$SignalKyberTriplesTableUpdateCompanionBuilder,
          (
            SignalKyberTriple,
            BaseReferences<
              _$AppDatabase,
              $SignalKyberTriplesTable,
              SignalKyberTriple
            >,
          ),
          SignalKyberTriple,
          PrefetchHooks Function()
        > {
  $$SignalKyberTriplesTableTableManager(
    _$AppDatabase db,
    $SignalKyberTriplesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SignalKyberTriplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SignalKyberTriplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SignalKyberTriplesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> kyberPreKeyId = const Value.absent(),
                Value<int> signedPreKeyId = const Value.absent(),
                Value<Uint8List> baseKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SignalKyberTriplesCompanion(
                kyberPreKeyId: kyberPreKeyId,
                signedPreKeyId: signedPreKeyId,
                baseKey: baseKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int kyberPreKeyId,
                required int signedPreKeyId,
                required Uint8List baseKey,
                Value<int> rowid = const Value.absent(),
              }) => SignalKyberTriplesCompanion.insert(
                kyberPreKeyId: kyberPreKeyId,
                signedPreKeyId: signedPreKeyId,
                baseKey: baseKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SignalKyberTriplesTable, SignalKyberTriple>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SignalKyberTriplesTable,
                    SignalKyberTriple
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SignalKyberTriplesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SignalKyberTriplesTable,
      SignalKyberTriple,
      $$SignalKyberTriplesTableFilterComposer,
      $$SignalKyberTriplesTableOrderingComposer,
      $$SignalKyberTriplesTableAnnotationComposer,
      $$SignalKyberTriplesTableCreateCompanionBuilder,
      $$SignalKyberTriplesTableUpdateCompanionBuilder,
      (
        SignalKyberTriple,
        BaseReferences<
          _$AppDatabase,
          $SignalKyberTriplesTable,
          SignalKyberTriple
        >,
      ),
      SignalKyberTriple,
      PrefetchHooks Function()
    >;
typedef $$SignalIdentitiesTableCreateCompanionBuilder =
    SignalIdentitiesCompanion Function({
      required String address,
      required Uint8List identityKey,
      Value<int> rowid,
    });
typedef $$SignalIdentitiesTableUpdateCompanionBuilder =
    SignalIdentitiesCompanion Function({
      Value<String> address,
      Value<Uint8List> identityKey,
      Value<int> rowid,
    });

class $$SignalIdentitiesTableFilterComposer
    extends Composer<_$AppDatabase, $SignalIdentitiesTable> {
  $$SignalIdentitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get identityKey => $composableBuilder(
    column: $table.identityKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SignalIdentitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $SignalIdentitiesTable> {
  $$SignalIdentitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get identityKey => $composableBuilder(
    column: $table.identityKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SignalIdentitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SignalIdentitiesTable> {
  $$SignalIdentitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<Uint8List> get identityKey => $composableBuilder(
    column: $table.identityKey,
    builder: (column) => column,
  );
}

class $$SignalIdentitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SignalIdentitiesTable,
          SignalIdentity,
          $$SignalIdentitiesTableFilterComposer,
          $$SignalIdentitiesTableOrderingComposer,
          $$SignalIdentitiesTableAnnotationComposer,
          $$SignalIdentitiesTableCreateCompanionBuilder,
          $$SignalIdentitiesTableUpdateCompanionBuilder,
          (
            SignalIdentity,
            BaseReferences<
              _$AppDatabase,
              $SignalIdentitiesTable,
              SignalIdentity
            >,
          ),
          SignalIdentity,
          PrefetchHooks Function()
        > {
  $$SignalIdentitiesTableTableManager(
    _$AppDatabase db,
    $SignalIdentitiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SignalIdentitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SignalIdentitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SignalIdentitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> address = const Value.absent(),
                Value<Uint8List> identityKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SignalIdentitiesCompanion(
                address: address,
                identityKey: identityKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String address,
                required Uint8List identityKey,
                Value<int> rowid = const Value.absent(),
              }) => SignalIdentitiesCompanion.insert(
                address: address,
                identityKey: identityKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SignalIdentitiesTable, SignalIdentity>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SignalIdentitiesTable,
                    SignalIdentity
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SignalIdentitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SignalIdentitiesTable,
      SignalIdentity,
      $$SignalIdentitiesTableFilterComposer,
      $$SignalIdentitiesTableOrderingComposer,
      $$SignalIdentitiesTableAnnotationComposer,
      $$SignalIdentitiesTableCreateCompanionBuilder,
      $$SignalIdentitiesTableUpdateCompanionBuilder,
      (
        SignalIdentity,
        BaseReferences<_$AppDatabase, $SignalIdentitiesTable, SignalIdentity>,
      ),
      SignalIdentity,
      PrefetchHooks Function()
    >;
typedef $$SignalSenderKeysTableCreateCompanionBuilder =
    SignalSenderKeysCompanion Function({
      required String sender,
      required int deviceId,
      required String distributionId,
      required Uint8List record,
      Value<int> rowid,
    });
typedef $$SignalSenderKeysTableUpdateCompanionBuilder =
    SignalSenderKeysCompanion Function({
      Value<String> sender,
      Value<int> deviceId,
      Value<String> distributionId,
      Value<Uint8List> record,
      Value<int> rowid,
    });

class $$SignalSenderKeysTableFilterComposer
    extends Composer<_$AppDatabase, $SignalSenderKeysTable> {
  $$SignalSenderKeysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get distributionId => $composableBuilder(
    column: $table.distributionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get record => $composableBuilder(
    column: $table.record,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SignalSenderKeysTableOrderingComposer
    extends Composer<_$AppDatabase, $SignalSenderKeysTable> {
  $$SignalSenderKeysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get distributionId => $composableBuilder(
    column: $table.distributionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get record => $composableBuilder(
    column: $table.record,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SignalSenderKeysTableAnnotationComposer
    extends Composer<_$AppDatabase, $SignalSenderKeysTable> {
  $$SignalSenderKeysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<int> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get distributionId => $composableBuilder(
    column: $table.distributionId,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get record =>
      $composableBuilder(column: $table.record, builder: (column) => column);
}

class $$SignalSenderKeysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SignalSenderKeysTable,
          SignalSenderKey,
          $$SignalSenderKeysTableFilterComposer,
          $$SignalSenderKeysTableOrderingComposer,
          $$SignalSenderKeysTableAnnotationComposer,
          $$SignalSenderKeysTableCreateCompanionBuilder,
          $$SignalSenderKeysTableUpdateCompanionBuilder,
          (
            SignalSenderKey,
            BaseReferences<
              _$AppDatabase,
              $SignalSenderKeysTable,
              SignalSenderKey
            >,
          ),
          SignalSenderKey,
          PrefetchHooks Function()
        > {
  $$SignalSenderKeysTableTableManager(
    _$AppDatabase db,
    $SignalSenderKeysTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SignalSenderKeysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SignalSenderKeysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SignalSenderKeysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sender = const Value.absent(),
                Value<int> deviceId = const Value.absent(),
                Value<String> distributionId = const Value.absent(),
                Value<Uint8List> record = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SignalSenderKeysCompanion(
                sender: sender,
                deviceId: deviceId,
                distributionId: distributionId,
                record: record,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sender,
                required int deviceId,
                required String distributionId,
                required Uint8List record,
                Value<int> rowid = const Value.absent(),
              }) => SignalSenderKeysCompanion.insert(
                sender: sender,
                deviceId: deviceId,
                distributionId: distributionId,
                record: record,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SignalSenderKeysTable, SignalSenderKey>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SignalSenderKeysTable,
                    SignalSenderKey
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SignalSenderKeysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SignalSenderKeysTable,
      SignalSenderKey,
      $$SignalSenderKeysTableFilterComposer,
      $$SignalSenderKeysTableOrderingComposer,
      $$SignalSenderKeysTableAnnotationComposer,
      $$SignalSenderKeysTableCreateCompanionBuilder,
      $$SignalSenderKeysTableUpdateCompanionBuilder,
      (
        SignalSenderKey,
        BaseReferences<_$AppDatabase, $SignalSenderKeysTable, SignalSenderKey>,
      ),
      SignalSenderKey,
      PrefetchHooks Function()
    >;
typedef $$SignalSkdmCacheTableCreateCompanionBuilder =
    SignalSkdmCacheCompanion Function({
      required String distributionId,
      required Uint8List skdm,
      Value<int> rowid,
    });
typedef $$SignalSkdmCacheTableUpdateCompanionBuilder =
    SignalSkdmCacheCompanion Function({
      Value<String> distributionId,
      Value<Uint8List> skdm,
      Value<int> rowid,
    });

class $$SignalSkdmCacheTableFilterComposer
    extends Composer<_$AppDatabase, $SignalSkdmCacheTable> {
  $$SignalSkdmCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get distributionId => $composableBuilder(
    column: $table.distributionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get skdm => $composableBuilder(
    column: $table.skdm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SignalSkdmCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $SignalSkdmCacheTable> {
  $$SignalSkdmCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get distributionId => $composableBuilder(
    column: $table.distributionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get skdm => $composableBuilder(
    column: $table.skdm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SignalSkdmCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $SignalSkdmCacheTable> {
  $$SignalSkdmCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get distributionId => $composableBuilder(
    column: $table.distributionId,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get skdm =>
      $composableBuilder(column: $table.skdm, builder: (column) => column);
}

class $$SignalSkdmCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SignalSkdmCacheTable,
          SignalSkdmCacheData,
          $$SignalSkdmCacheTableFilterComposer,
          $$SignalSkdmCacheTableOrderingComposer,
          $$SignalSkdmCacheTableAnnotationComposer,
          $$SignalSkdmCacheTableCreateCompanionBuilder,
          $$SignalSkdmCacheTableUpdateCompanionBuilder,
          (
            SignalSkdmCacheData,
            BaseReferences<
              _$AppDatabase,
              $SignalSkdmCacheTable,
              SignalSkdmCacheData
            >,
          ),
          SignalSkdmCacheData,
          PrefetchHooks Function()
        > {
  $$SignalSkdmCacheTableTableManager(
    _$AppDatabase db,
    $SignalSkdmCacheTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SignalSkdmCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SignalSkdmCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SignalSkdmCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> distributionId = const Value.absent(),
                Value<Uint8List> skdm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SignalSkdmCacheCompanion(
                distributionId: distributionId,
                skdm: skdm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String distributionId,
                required Uint8List skdm,
                Value<int> rowid = const Value.absent(),
              }) => SignalSkdmCacheCompanion.insert(
                distributionId: distributionId,
                skdm: skdm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SignalSkdmCacheTable, SignalSkdmCacheData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SignalSkdmCacheTable,
                    SignalSkdmCacheData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SignalSkdmCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SignalSkdmCacheTable,
      SignalSkdmCacheData,
      $$SignalSkdmCacheTableFilterComposer,
      $$SignalSkdmCacheTableOrderingComposer,
      $$SignalSkdmCacheTableAnnotationComposer,
      $$SignalSkdmCacheTableCreateCompanionBuilder,
      $$SignalSkdmCacheTableUpdateCompanionBuilder,
      (
        SignalSkdmCacheData,
        BaseReferences<
          _$AppDatabase,
          $SignalSkdmCacheTable,
          SignalSkdmCacheData
        >,
      ),
      SignalSkdmCacheData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ChatsTableTableManager get chats =>
      $$ChatsTableTableManager(_db, _db.chats);
  $$MessagesTableTableManager get messages =>
      $$MessagesTableTableManager(_db, _db.messages);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$ReadHwmTableTableManager get readHwm =>
      $$ReadHwmTableTableManager(_db, _db.readHwm);
  $$ReactionsTableTableManager get reactions =>
      $$ReactionsTableTableManager(_db, _db.reactions);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$SignalLocalIdentityRowsTableTableManager get signalLocalIdentityRows =>
      $$SignalLocalIdentityRowsTableTableManager(
        _db,
        _db.signalLocalIdentityRows,
      );
  $$SignalSessionsTableTableManager get signalSessions =>
      $$SignalSessionsTableTableManager(_db, _db.signalSessions);
  $$SignalPreKeysTableTableManager get signalPreKeys =>
      $$SignalPreKeysTableTableManager(_db, _db.signalPreKeys);
  $$SignalSignedPreKeysTableTableManager get signalSignedPreKeys =>
      $$SignalSignedPreKeysTableTableManager(_db, _db.signalSignedPreKeys);
  $$SignalKyberPreKeysTableTableManager get signalKyberPreKeys =>
      $$SignalKyberPreKeysTableTableManager(_db, _db.signalKyberPreKeys);
  $$SignalKyberTriplesTableTableManager get signalKyberTriples =>
      $$SignalKyberTriplesTableTableManager(_db, _db.signalKyberTriples);
  $$SignalIdentitiesTableTableManager get signalIdentities =>
      $$SignalIdentitiesTableTableManager(_db, _db.signalIdentities);
  $$SignalSenderKeysTableTableManager get signalSenderKeys =>
      $$SignalSenderKeysTableTableManager(_db, _db.signalSenderKeys);
  $$SignalSkdmCacheTableTableManager get signalSkdmCache =>
      $$SignalSkdmCacheTableTableManager(_db, _db.signalSkdmCache);
}
