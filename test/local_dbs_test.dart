import 'package:flutter_test/flutter_test.dart';

import 'package:messenger_client/services/local_dbs.dart';
import 'package:messenger_client/services/server_config.dart';

void main() {
  test('dbFileName — общий формат имени базы для логина и database.dart', () {
    expect(dbFileName('alice'), 'messenger_alice.sqlite');
    expect(
      dbFileName('alice@localhost_8080'),
      'messenger_alice@localhost_8080.sqlite',
    );
  });

  test(
    'LocalDbInfo.sizeText форматирует размер только для найденного файла',
    () {
      const missing = LocalDbInfo(dbKey: 'k', fileName: 'f');
      expect(missing.sizeText, '');

      const bytes = LocalDbInfo(
        dbKey: 'k',
        fileName: 'f',
        exists: true,
        sizeBytes: 900,
      );
      expect(bytes.sizeText, '900 Б');

      const kb = LocalDbInfo(
        dbKey: 'k',
        fileName: 'f',
        exists: true,
        sizeBytes: 850 * 1024,
      );
      expect(kb.sizeText, '850 КБ');

      const mb = LocalDbInfo(
        dbKey: 'k',
        fileName: 'f',
        exists: true,
        sizeBytes: 1258291,
      );
      expect(mb.sizeText, '1,2 МБ');
    },
  );

  test('localDbInfo не бросает без платформенного канала', () async {
    final info = await localDbInfo('alice');
    expect(info.fileName, 'messenger_alice.sqlite');
    expect(info.exists, isFalse);
  });
}
