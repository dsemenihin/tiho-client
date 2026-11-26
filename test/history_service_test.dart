import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:messenger_client/data/database.dart';
import 'package:messenger_client/services/history_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Тесты логики очистки истории на in-memory SQLite.
///
/// Файловые операции (медиа/превью) здесь не проверяем: они требуют
/// платформенных каналов path_provider. Проверяем то, что живёт в БД:
/// удаление по сроку, удаление всего, сброс путей медиа.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  setUp(() {
    // In-memory SQLite: тесты не трогают файловую систему.
    db = AppDatabase.forTesting(NativeDatabase.memory());
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await db.close();
  });

  /// Вставляет сообщение с заданным временем (мс от эпохи).
  Future<void> insertMsg({
    required String chatId,
    required int seq,
    required int ts,
    String clientMsgId = '',
    String? mediaPath,
  }) {
    return db.insertMessageIfAbsent(
      MessagesCompanion.insert(
        chatId: chatId,
        seq: seq,
        clientMsgId: clientMsgId.isEmpty ? 'cm-$chatId-$seq' : clientMsgId,
        from: 'me',
        payload: 'text $seq',
        clientTs: Value(ts),
        serverTs: Value(ts),
        mediaLocalPath: Value(mediaPath),
        mediaStatus: Value(mediaPath != null ? 'ready' : 'none'),
      ),
    );
  }

  Future<int> countMessages() async {
    final rows = await db.select(db.messages).get();
    return rows.length;
  }

  group('HistoryRetention', () {
    test('fromKey: известные ключи и fallback', () {
      expect(HistoryRetention.fromKey('day'), HistoryRetention.day);
      expect(HistoryRetention.fromKey('forever'), HistoryRetention.forever);
      expect(HistoryRetention.fromKey('nonsense'), HistoryRetention.year);
      expect(HistoryRetention.fromKey(null), HistoryRetention.year);
    });

    test('forever не имеет срока', () {
      expect(HistoryRetention.forever.duration, isNull);
      expect(HistoryRetention.day.duration, const Duration(days: 1));
    });
  });

  group('purgeOlderThan', () {
    test('удаляет только старые сообщения', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      final old = now - const Duration(days: 40).inMilliseconds;
      await insertMsg(chatId: 'c1', seq: 1, ts: old);
      await insertMsg(chatId: 'c1', seq: 2, ts: now);

      final svc = HistoryService(db, await SharedPreferences.getInstance());
      final removed = await svc.purgeOlderThan(
        DateTime.now().subtract(const Duration(days: 30)),
      );

      expect(removed, 1);
      expect(await countMessages(), 1);
    });

    test('ничего не удаляет, если всё свежее', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await insertMsg(chatId: 'c1', seq: 1, ts: now);

      final svc = HistoryService(db, await SharedPreferences.getInstance());
      final removed = await svc.purgeOlderThan(
        DateTime.now().subtract(const Duration(days: 30)),
      );

      expect(removed, 0);
      expect(await countMessages(), 1);
    });
  });

  group('purgeByRetention', () {
    test('forever — ничего не удаляет', () async {
      final old = DateTime.now()
          .subtract(const Duration(days: 400))
          .millisecondsSinceEpoch;
      await insertMsg(chatId: 'c1', seq: 1, ts: old);

      final prefs = await SharedPreferences.getInstance();
      final svc = HistoryService(db, prefs);
      await svc.setRetention(HistoryRetention.forever);

      expect(await svc.purgeByRetention(), 0);
      expect(await countMessages(), 1);
    });

    test('day — удаляет сообщения старше суток', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      final old = now - const Duration(days: 2).inMilliseconds;
      await insertMsg(chatId: 'c1', seq: 1, ts: old);
      await insertMsg(chatId: 'c1', seq: 2, ts: now);

      final prefs = await SharedPreferences.getInstance();
      final svc = HistoryService(db, prefs);
      await svc.setRetention(HistoryRetention.day);

      expect(await svc.purgeByRetention(), 1);
      expect(await countMessages(), 1);
    });
  });

  group('deleteAllHistory', () {
    test('удаляет все сообщения и возвращает их число', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await insertMsg(chatId: 'c1', seq: 1, ts: now);
      await insertMsg(chatId: 'c2', seq: 1, ts: now);

      final svc = HistoryService(db, await SharedPreferences.getInstance());
      final removed = await svc.deleteAllHistory();

      expect(removed, 2);
      expect(await countMessages(), 0);
    });
  });

  group('deleteAllMedia', () {
    test('сбрасывает пути медиа, сообщения остаются', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await insertMsg(
        chatId: 'c1',
        seq: 1,
        ts: now,
        mediaPath: '/tmp/does-not-exist.jpg',
      );

      final svc = HistoryService(db, await SharedPreferences.getInstance());
      await svc.deleteAllMedia();

      final rows = await db.select(db.messages).get();
      expect(rows.length, 1);
      expect(rows.first.mediaLocalPath, isNull);
      expect(rows.first.mediaStatus, 'none');
    });
  });
}
