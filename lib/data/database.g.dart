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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ChatsTable chats = $ChatsTable(this);
  late final $MessagesTable messages = $MessagesTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $ReadHwmTable readHwm = $ReadHwmTable(this);
  late final $ReactionsTable reactions = $ReactionsTable(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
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
}
