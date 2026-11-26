import 'package:drift/drift.dart' show Value;
import 'package:drift/drift.dart' as d;
import 'package:drift/native.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:messenger_client/data/database.dart';


/// Тесты `raiseReadHwm`: серверный снимок read_hwm при `auth_ok`
/// не должен откатывать локальный прогресс чтения вниз.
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

  /// Читает текущий up_to для пары (chat, reader).
  Future<int?> upToOf(String chatId, String reader) async {
    final row = await (db.select(db.readHwm)..where(
          (t) => t.chatId.equals(chatId) & t.reader.equals(reader),
        ))
        .getSingleOrNull();

    return row?.upTo;
  }

  test('серверный 0 не откатывает локальный 50', () async {
    await db.upsertReadHwm(
      ReadHwmCompanion.insert(chatId: 'c1', reader: 'me', upTo: 50),
    );

    await db.raiseReadHwm(chatId: 'c1', reader: 'me', upTo: 0);

    expect(await upToOf('c1', 'me'), 50);
  });

  test('серверный 70 поднимает локальный 50', () async {
    await db.upsertReadHwm(
      ReadHwmCompanion.insert(chatId: 'c1', reader: 'me', upTo: 50),
    );

    await db.raiseReadHwm(chatId: 'c1', reader: 'me', upTo: 70, readTs: 123);

    expect(await upToOf('c1', 'me'), 70);
  });

  test('равное значение не меняет запись', () async {
    await db.upsertReadHwm(
      ReadHwmCompanion.insert(
        chatId: 'c1',
        reader: 'me',
        upTo: 50,
        readTs: const Value(111),
      ),
    );

    await db.raiseReadHwm(chatId: 'c1', reader: 'me', upTo: 50, readTs: 999);

    final row = await (db.select(db.readHwm)..where(
          (t) => t.chatId.equals('c1') & t.reader.equals('me'),
        ))
        .getSingle();
    expect(row.upTo, 50);
    // readTs тоже не перезаписан: значение не «поднималось».
    expect(row.readTs, 111);
  });

  test('записи нет — создаётся из серверного значения', () async {
    await db.raiseReadHwm(chatId: 'c2', reader: 'me', upTo: 30, readTs: 5);

    expect(await upToOf('c2', 'me'), 30);
  });

  test('другой reader не затрагивается', () async {
    await db.upsertReadHwm(
      ReadHwmCompanion.insert(chatId: 'c1', reader: 'peer', upTo: 80),
    );

    await db.raiseReadHwm(chatId: 'c1', reader: 'me', upTo: 10);

    expect(await upToOf('c1', 'peer'), 80);
    expect(await upToOf('c1', 'me'), 10);
  });
}
