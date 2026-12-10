import 'package:drift/drift.dart';
import 'package:libsignal/libsignal.dart';

import 'database.dart';

/// Ключ адреса для таблиц: `'${name}:${deviceId}'`.
String _addressKey(ProtocolAddress address) =>
    '${address.name()}:${address.deviceId()}';

/// Канонический вид distributionId (UUID): lowercase, с дефисами.
/// Нужен, чтобы не было коллизий в составном ключе sender keys.
String canonicalDistributionId(String id) => id.toLowerCase();

// ---------- SessionStore ----------

/// Сессии Double Ratchet в SQLCipher. Хранит только сериализованные байты.
class DbSessionStore implements SessionStore {
  DbSessionStore(this._db);

  final AppDatabase _db;

  @override
  Future<SessionRecord?> loadSession(ProtocolAddress address) async {
    final row = await (_db.select(
      _db.signalSessions,
    )..where((t) => t.address.equals(_addressKey(address)))).getSingleOrNull();
    if (row == null) return null;
    return SessionRecord.deserialize(bytes: row.record);
  }

  @override
  Future<void> storeSession(
    ProtocolAddress address,
    SessionRecord record,
  ) async {
    await _db
        .into(_db.signalSessions)
        .insertOnConflictUpdate(
          SignalSessionsCompanion.insert(
            address: _addressKey(address),
            record: record.serialize(),
          ),
        );
  }

  @override
  Future<bool> containsSession(ProtocolAddress address) async {
    final row = await (_db.select(
      _db.signalSessions,
    )..where((t) => t.address.equals(_addressKey(address)))).getSingleOrNull();
    return row != null;
  }

  @override
  Future<void> deleteSession(ProtocolAddress address) async {
    await (_db.delete(
      _db.signalSessions,
    )..where((t) => t.address.equals(_addressKey(address)))).go();
  }

  @override
  Future<void> deleteAllSessions(String name) async {
    // Адреса хранятся как 'name:deviceId' — ищем по префиксу 'name:'.
    await (_db.delete(
      _db.signalSessions,
    )..where((t) => t.address.like('$name:%'))).go();
  }

  @override
  Future<List<int>> getSubDeviceSessions(String name) async {
    final rows = await (_db.select(
      _db.signalSessions,
    )..where((t) => t.address.like('$name:%'))).get();
    final prefix = '$name:';
    return rows
        .map((r) => int.tryParse(r.address.substring(prefix.length)))
        .whereType<int>()
        .toList();
  }
}

// ---------- IdentityKeyStore ----------

/// Своя identity-пара + TOFU-доверие к ключам собеседников.
class DbIdentityKeyStore implements IdentityKeyStore {
  DbIdentityKeyStore(this._db);

  final AppDatabase _db;

  @override
  Future<IdentityKeyPair> getIdentityKeyPair() async {
    final row = await (_db.select(
      _db.signalLocalIdentityRows,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    if (row == null) {
      throw StateError('Signal identity key pair не инициализирован');
    }
    return IdentityKeyPair.deserialize(bytes: row.identityKeyPair);
  }

  @override
  Future<int> getLocalRegistrationId() async {
    final row = await (_db.select(
      _db.signalLocalIdentityRows,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    if (row == null) {
      throw StateError('Signal registrationId не инициализирован');
    }
    return row.registrationId;
  }

  /// Сохраняет публичный ключ собеседника.
  /// Возвращает true, если ключ новый или изменился.
  @override
  Future<bool> saveIdentity(
    ProtocolAddress address,
    PublicKey identityKey,
  ) async {
    final key = _addressKey(address);
    final row = await (_db.select(
      _db.signalIdentities,
    )..where((t) => t.address.equals(key))).getSingleOrNull();

    final newBytes = identityKey.serialize();
    if (row == null) {
      await _db
          .into(_db.signalIdentities)
          .insertOnConflictUpdate(
            SignalIdentitiesCompanion.insert(
              address: key,
              identityKey: newBytes,
            ),
          );
      return true; // новый ключ
    }

    // Сравниваем материал ключа (FRB-типы сравниваются по ссылке).
    final existing = PublicKey.deserialize(bytes: row.identityKey);
    if (!existing.equals(other: identityKey)) {
      await (_db.update(_db.signalIdentities)
            ..where((t) => t.address.equals(key)))
          .write(SignalIdentitiesCompanion(identityKey: Value(newBytes)));
      return true; // ключ изменился
    }
    return false; // тот же ключ
  }

  @override
  Future<PublicKey?> getIdentity(ProtocolAddress address) async {
    final row = await (_db.select(
      _db.signalIdentities,
    )..where((t) => t.address.equals(_addressKey(address)))).getSingleOrNull();
    if (row == null) return null;
    return PublicKey.deserialize(bytes: row.identityKey);
  }

  /// TOFU: нет сохранённого ключа — доверяем; есть — только при совпадении.
  @override
  Future<bool> isTrustedIdentity(
    ProtocolAddress address,
    PublicKey identityKey,
    Direction direction,
  ) async {
    final existing = await getIdentity(address);
    if (existing == null) return true;
    return existing.equals(other: identityKey);
  }
}

// ---------- PreKeyStore ----------

/// Одноразовые pre-keys в SQLCipher.
class DbPreKeyStore implements PreKeyStore {
  DbPreKeyStore(this._db);

  final AppDatabase _db;

  @override
  Future<PreKeyRecord?> loadPreKey(int preKeyId) async {
    final row = await (_db.select(
      _db.signalPreKeys,
    )..where((t) => t.preKeyId.equals(preKeyId))).getSingleOrNull();
    if (row == null) return null;
    return PreKeyRecord.deserialize(bytes: row.record);
  }

  @override
  Future<void> storePreKey(int preKeyId, PreKeyRecord record) async {
    await _db
        .into(_db.signalPreKeys)
        .insertOnConflictUpdate(
          SignalPreKeysCompanion.insert(
            preKeyId: Value(preKeyId),
            record: record.serialize(),
          ),
        );
  }

  @override
  Future<bool> containsPreKey(int preKeyId) async {
    final row = await (_db.select(
      _db.signalPreKeys,
    )..where((t) => t.preKeyId.equals(preKeyId))).getSingleOrNull();
    return row != null;
  }

  @override
  Future<void> removePreKey(int preKeyId) async {
    await (_db.delete(
      _db.signalPreKeys,
    )..where((t) => t.preKeyId.equals(preKeyId))).go();
  }

  @override
  Future<List<int>> getAllPreKeyIds() async {
    final rows = await _db.select(_db.signalPreKeys).get();
    return rows.map((r) => r.preKeyId).toList();
  }
}

// ---------- SignedPreKeyStore ----------

/// Подписанные pre-keys в SQLCipher.
class DbSignedPreKeyStore implements SignedPreKeyStore {
  DbSignedPreKeyStore(this._db);

  final AppDatabase _db;

  @override
  Future<SignedPreKeyRecord?> loadSignedPreKey(int signedPreKeyId) async {
    final row = await (_db.select(
      _db.signalSignedPreKeys,
    )..where((t) => t.signedPreKeyId.equals(signedPreKeyId))).getSingleOrNull();
    if (row == null) return null;
    return SignedPreKeyRecord.deserialize(bytes: row.record);
  }

  @override
  Future<void> storeSignedPreKey(
    int signedPreKeyId,
    SignedPreKeyRecord record,
  ) async {
    await _db
        .into(_db.signalSignedPreKeys)
        .insertOnConflictUpdate(
          SignalSignedPreKeysCompanion.insert(
            signedPreKeyId: Value(signedPreKeyId),
            record: record.serialize(),
          ),
        );
  }

  @override
  Future<bool> containsSignedPreKey(int signedPreKeyId) async {
    final row = await (_db.select(
      _db.signalSignedPreKeys,
    )..where((t) => t.signedPreKeyId.equals(signedPreKeyId))).getSingleOrNull();
    return row != null;
  }

  @override
  Future<void> removeSignedPreKey(int signedPreKeyId) async {
    await (_db.delete(
      _db.signalSignedPreKeys,
    )..where((t) => t.signedPreKeyId.equals(signedPreKeyId))).go();
  }

  @override
  Future<List<int>> getAllSignedPreKeyIds() async {
    final rows = await _db.select(_db.signalSignedPreKeys).get();
    return rows.map((r) => r.signedPreKeyId).toList();
  }
}

// ---------- KyberPreKeyStore ----------

/// Kyber (PQXDH) pre-keys в SQLCipher.
class DbKyberPreKeyStore implements KyberPreKeyStore {
  DbKyberPreKeyStore(this._db);

  final AppDatabase _db;

  @override
  Future<KyberPreKeyRecord?> loadKyberPreKey(int kyberPreKeyId) async {
    final row = await (_db.select(
      _db.signalKyberPreKeys,
    )..where((t) => t.kyberPreKeyId.equals(kyberPreKeyId))).getSingleOrNull();
    if (row == null) return null;
    // Ключ отдаём ВСЕГДА, даже если он уже участвовал в PQXDH: это
    // last-resort режим (как у libsignal, когда одноразовые ключи кончились).
    // Сервер хранит bundle как статичный blob и не «выдаёт» ключи по одному,
    // поэтому одноразовость приводила к тому, что второй PreKey-кадр
    // (SKDM у соседа, новое устройство) расшифровать было НЕЧЕМ, пока мы не
    // переопубликуем bundle — а переопубликация троттлится. Защита от
    // повтора того же сообщения живёт в markKyberPreKeyUsed (тройки).
    return KyberPreKeyRecord.deserialize(bytes: row.record);
  }

  @override
  Future<void> storeKyberPreKey(
    int kyberPreKeyId,
    KyberPreKeyRecord record,
  ) async {
    await _db
        .into(_db.signalKyberPreKeys)
        .insertOnConflictUpdate(
          SignalKyberPreKeysCompanion.insert(
            kyberPreKeyId: Value(kyberPreKeyId),
            record: record.serialize(),
          ),
        );
  }

  @override
  Future<bool> containsKyberPreKey(int kyberPreKeyId) async {
    final row = await (_db.select(
      _db.signalKyberPreKeys,
    )..where((t) => t.kyberPreKeyId.equals(kyberPreKeyId))).getSingleOrNull();
    return row != null;
  }

  /// Отмечает PQXDH-соглашение `(kyber, signed, base)` как израсходованное.
  ///
  /// Ключ НЕ выводится из эксплуатации (last-resort): libsignal может
  /// переиспользовать его для новых собеседников. Возвращаем true только для
  /// НОВОЙ тройки; повтор той же тройки = replay того же PreKey-сообщения —
  /// false, и libsignal откажет в расшифровке (`invalidMessage`), ничего не
  /// записав. Запись durable: SQLite фиксирует INSERT до возврата (SQLCipher,
  /// synchronous=FULL).
  @override
  Future<bool> markKyberPreKeyUsed(
    int kyberPreKeyId,
    int signedPreKeyId,
    PublicKey baseKey,
  ) {
    return _db.registerKyberTriple(
      kyberPreKeyId: kyberPreKeyId,
      signedPreKeyId: signedPreKeyId,
      baseKey: Uint8List.fromList(baseKey.serialize()),
    );
  }

  @override
  Future<void> removeKyberPreKey(int kyberPreKeyId) async {
    await (_db.delete(
      _db.signalKyberPreKeys,
    )..where((t) => t.kyberPreKeyId.equals(kyberPreKeyId))).go();
  }

  @override
  Future<List<int>> getAllKyberPreKeyIds() async {
    final rows = await _db.select(_db.signalKyberPreKeys).get();
    return rows.map((r) => r.kyberPreKeyId).toList();
  }
}

// ---------- SenderKeyStore ----------

/// Sender keys для групп в SQLCipher.
class DbSenderKeyStore implements SenderKeyStore {
  DbSenderKeyStore(this._db);

  final AppDatabase _db;

  @override
  Future<Uint8List?> loadSenderKey(SenderKeyName senderKeyName) async {
    final row =
        await (_db.select(_db.signalSenderKeys)..where(
              (t) =>
                  t.sender.equals(senderKeyName.sender.name()) &
                  t.deviceId.equals(senderKeyName.sender.deviceId()) &
                  t.distributionId.equals(
                    canonicalDistributionId(senderKeyName.distributionId),
                  ),
            ))
            .getSingleOrNull();
    if (row == null) return null;
    return Uint8List.fromList(row.record);
  }

  @override
  Future<void> storeSenderKey(
    SenderKeyName senderKeyName,
    Uint8List record,
  ) async {
    await _db
        .into(_db.signalSenderKeys)
        .insertOnConflictUpdate(
          SignalSenderKeysCompanion.insert(
            sender: senderKeyName.sender.name(),
            deviceId: senderKeyName.sender.deviceId(),
            distributionId: canonicalDistributionId(
              senderKeyName.distributionId,
            ),
            record: record,
          ),
        );
  }

  /// Удаляет sender key (при ротации/сбросе ключа группы).
  Future<void> deleteSenderKey(SenderKeyName senderKeyName) async {
    await (_db.delete(_db.signalSenderKeys)..where(
          (t) =>
              t.sender.equals(senderKeyName.sender.name()) &
              t.deviceId.equals(senderKeyName.sender.deviceId()) &
              t.distributionId.equals(
                canonicalDistributionId(senderKeyName.distributionId),
              ),
        ))
        .go();
  }

  /// Удаляет ВСЕ sender keys (при получении key_request от собеседника,
  /// потерявшего ключи, например после рестарта бота). Следующая отправка
  /// в группу пересоздаст ключ и разошлёт новый SKDM.
  Future<void> deleteAllSenderKeys() async {
    await _db.delete(_db.signalSenderKeys).go();
  }
}

// ---------- Инициализация identity ----------

/// Гарантирует наличие своей identity-пары и registrationId.
/// Если записи нет — генерирует и сохраняет. Возвращает identity-пару.
Future<IdentityKeyPair> ensureSignalIdentity(AppDatabase db) async {
  final row = await (db.select(
    db.signalLocalIdentityRows,
  )..where((t) => t.id.equals(1))).getSingleOrNull();
  if (row != null) {
    return IdentityKeyPair.deserialize(bytes: row.identityKeyPair);
  }

  final pair = IdentityKeyPair.generate();
  // registrationId — 14-битное число (1..16383), как в Signal.
  final registrationId = 1 + (DateTime.now().microsecondsSinceEpoch % 16383);
  await db
      .into(db.signalLocalIdentityRows)
      .insertOnConflictUpdate(
        SignalLocalIdentityRowsCompanion.insert(
          id: const Value(1),
          identityKeyPair: pair.serialize(),
          registrationId: registrationId,
        ),
      );
  return pair;
}
