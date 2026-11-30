import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:messenger_client/data/db_crypto.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

/// Инвариант 5: локальная БД зашифрована SQLCipher.
///
/// Тест работает с настоящим файлом на диске: создаёт БД с ключом,
/// затем пытается открыть её (а) без ключа и (б) с неверным ключом.
/// Оба варианта обязаны упасть.
void main() {
  late Directory tmp;
  late String dbPath;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('db_crypto_test');
    dbPath = p.join(tmp.path, 'enc.sqlite');
  });

  tearDown(() {
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  test('SQLCipher активен (cipher_version не пуст)', () {
    final db = sqlite3.open(dbPath);
    addTearDown(db.close);
    final version = requireCipherVersion(db);
    expect(version, isNotEmpty);
  });

  test('файл БД нечитаем без пароля и с неверным паролем', () {
    const key =
        '00112233445566778899aabbccddeeff'
        '00112233445566778899aabbccddeeff';

    // 1. Создаём зашифрованную БД и пишем данные.
    final db = sqlite3.open(dbPath);
    applyCipherSetup(db, key);
    requireCipherVersion(db);
    verifyCipherKey(db);
    db.execute('CREATE TABLE secret (v TEXT);');
    db.execute("INSERT INTO secret VALUES ('top-secret-payload');");
    db.close();

    // 2. Файл на диске не содержит открытого текста.
    final raw = File(dbPath).readAsBytesSync();
    final asLatin1 = String.fromCharCodes(raw);
    expect(asLatin1.contains('top-secret-payload'), isFalse);
    expect(asLatin1.contains('CREATE TABLE'), isFalse);
    // Заголовок SQLCipher — не «SQLite format 3».
    expect(asLatin1.startsWith('SQLite format 3'), isFalse);

    // 3. Открытие без ключа падает.
    final noKey = sqlite3.open(dbPath);
    expect(
      () => noKey.select('SELECT count(*) FROM sqlite_master;'),
      throwsA(isA<SqliteException>()),
    );
    noKey.close();

    // 4. Открытие с неверным ключом тоже падает.
    //    PRAGMA key сам по себе не проверяет ключ — ошибка вылезет
    //    на первом же обращении к данным, поэтому ловим её здесь.
    final wrongKey = sqlite3.open(dbPath);
    expect(
      () => applyCipherSetup(
        wrongKey,
        'ffffffffffffffffffffffffffffffff'
        'ffffffffffffffffffffffffffffffff',
      ),
      throwsA(isA<SqliteException>()),
    );
    wrongKey.close();

    // 5. С правильным ключом данные читаются.
    final ok = sqlite3.open(dbPath);
    applyCipherSetup(ok, key);
    final rows = ok.select('SELECT v FROM secret;');
    expect(rows.first['v'], 'top-secret-payload');
    ok.close();
  });

  test('synchronous = FULL включён', () {
    final db = sqlite3.open(dbPath);
    addTearDown(db.close);
    applyCipherSetup(db, '00' * 32);
    final rows = db.select('PRAGMA synchronous;');
    // 2 == FULL
    expect(rows.first.values.first, 2);
  });
}
