import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:messenger_client/data/database.dart';

/// Тесты жёсткого сброса по `key_request` (Шаг 12.2).
///
/// Корень «мёртвой петли» был в том, что клиент при каждом `key_request`
/// пытался снова расшифровать входящие, ключи которых потеряны навсегда
/// (бот без персистентности). `markPendingKeyAsLost` переводит их в
/// `signal_error`: история сохраняется, но повторных попыток больше нет.
/// `allChats` нужен для принудительной рассылки SKDM по всем группам.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  setUp(() {
    // In-memory SQLite: тесты не трогают файловую систему.
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> insertMessage({
    required String chatId,
    required int seq,
    required String from,
    required String enc,
  }) {
    return db
        .into(db.messages)
        .insert(
          MessagesCompanion.insert(
            chatId: chatId,
            seq: seq,
            clientMsgId: '$chatId-$seq',
            from: from,
            payload: 'raw',
            enc: Value(enc),
          ),
        );
  }

  Future<String?> encOf(String chatId, int seq) async {
    final row =
        await (db.select(db.messages)
              ..where((t) => t.chatId.equals(chatId) & t.seq.equals(seq)))
            .getSingleOrNull();
    return row?.enc;
  }

  test(
    'markPendingKeyAsLost помечает только pending_key этого отправителя',
    () async {
      await insertMessage(
        chatId: 'g1',
        seq: 1,
        from: 'DeepSeek',
        enc: 'pending_key',
      );
      await insertMessage(
        chatId: 'g1',
        seq: 2,
        from: 'DeepSeek',
        enc: 'pending_key',
      );
      await insertMessage(
        chatId: 'g1',
        seq: 3,
        from: 'alice',
        enc: 'pending_key',
      );
      await insertMessage(
        chatId: 'g1',
        seq: 4,
        from: 'DeepSeek',
        enc: 'signal',
      );

      final marked = await db.markPendingKeyAsLost('DeepSeek');

      expect(marked, 2);
      expect(await encOf('g1', 1), 'signal_error');
      expect(await encOf('g1', 2), 'signal_error');
      // Чужого отправителя и уже расшифрованное не трогаем.
      expect(await encOf('g1', 3), 'pending_key');
      expect(await encOf('g1', 4), 'signal');
    },
  );

  test(
    'markPendingKeyAsLost не трогает группы (кадр ещё восстановим)',
    () async {
      // Реальный баг: участник с чистой БД не мог прочитать ПЕРВОЕ сообщение в
      // grp:trio — `key_request` от собеседника переводил его в signal_error
      // раньше, чем приходил SKDM, и `_retryPendingKey` это сообщение уже не
      // выбирал. В группе ждать ключ осмысленно, в 1:1 — нет.
      await insertMessage(
        chatId: 'grp:trio',
        seq: 1,
        from: 'carol',
        enc: 'pending_key',
      );
      await insertMessage(
        chatId: 'dm:alice,carol',
        seq: 2,
        from: 'carol',
        enc: 'pending_key',
      );

      final marked = await db.markPendingKeyAsLost('carol');

      expect(marked, 1);
      expect(await encOf('grp:trio', 1), 'pending_key');
      expect(await encOf('dm:alice,carol', 2), 'signal_error');
    },
  );

  test(
    'для бота группы тоже помечаются (ключи потеряны безвозвратно)',
    () async {
      await insertMessage(
        chatId: 'grp:trio',
        seq: 1,
        from: 'DeepSeek',
        enc: 'pending_key',
      );

      final marked = await db.markPendingKeyAsLost(
        'DeepSeek',
        includeGroups: true,
      );

      expect(marked, 1);
      expect(await encOf('grp:trio', 1), 'signal_error');
    },
  );

  test('markPendingKeyAsLost без совпадений возвращает 0', () async {
    await insertMessage(chatId: 'g1', seq: 1, from: 'alice', enc: 'signal');

    expect(await db.markPendingKeyAsLost('DeepSeek'), 0);
    expect(await encOf('g1', 1), 'signal');
  });

  test('pendingKeyMessages: includeSignalError добавляет потерянные', () async {
    await insertMessage(
      chatId: 'grp:trio',
      seq: 1,
      from: 'carol',
      enc: 'pending_key',
    );
    await insertMessage(
      chatId: 'grp:trio',
      seq: 2,
      from: 'carol',
      enc: 'signal_error',
    );
    await insertMessage(
      chatId: 'grp:trio',
      seq: 3,
      from: 'carol',
      enc: 'signal',
    );
    await insertMessage(
      chatId: 'grp:trio',
      seq: 4,
      from: 'bob',
      enc: 'signal_error',
    );

    // По умолчанию — только pending_key нужного отправителя.
    var rows = await db.pendingKeyMessages('grp:trio', from: 'carol');
    expect(rows.map((m) => m.seq), [1]);

    // В группе берём и signal_error: пришедший SKDM даёт второй шанс
    // (например, кадр был ошибочно принят за 1:1 и помечен потерянным).
    rows = await db.pendingKeyMessages(
      'grp:trio',
      from: 'carol',
      includeSignalError: true,
    );
    expect(rows.map((m) => m.seq), [1, 2]);
  });

  test('allChats возвращает все чаты', () async {
    await db.upsertChat('g1', ['alice', 'bob', 'DeepSeek'], 0);
    await db.upsertChat('dm:alice,bob', ['alice', 'bob'], 0);

    final chats = await db.allChats();

    expect(chats.map((c) => c.chatId).toSet(), {'g1', 'dm:alice,bob'});
  });
}
