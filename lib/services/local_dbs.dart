import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'server_config.dart';

/// Сведения о локальной базе: имя файла и его состояние на диске.
///
/// Экран логина показывает это до входа, чтобы профиль выбирали осознанно:
/// «общий» — файл не зависит от сервера, «профиль сервера» — свой файл на
/// каждый `host:port`.
class LocalDbInfo {
  const LocalDbInfo({
    required this.dbKey,
    required this.fileName,
    this.exists = false,
    this.sizeBytes = 0,
    this.modified,
  });

  /// Ключ базы (`clientId` или `clientId@host_port`).
  final String dbKey;

  /// Имя файла в каталоге документов.
  final String fileName;

  /// Файл уже существует (в него войдут с прежней историей).
  final bool exists;

  final int sizeBytes;

  /// Дата последнего изменения файла.
  final DateTime? modified;

  /// Размер для UI: `850 КБ`, `1,2 МБ`. Пустая строка, если файла нет.
  String get sizeText {
    if (!exists) return '';
    const kb = 1024;
    if (sizeBytes < kb) return '$sizeBytes Б';
    if (sizeBytes < kb * kb) return '${(sizeBytes / kb).round()} КБ';
    final mb = (sizeBytes / (kb * kb)).toStringAsFixed(1).replaceAll('.', ',');
    return '$mb МБ';
  }
}

/// Проверяет файл базы для [dbKey] в каталоге документов.
///
/// Ошибки файловой системы не пробрасываем: если каталог недоступен,
/// считаем, что файла нет, — вход всё равно должен работать.
Future<LocalDbInfo> localDbInfo(String dbKey) async {
  final fileName = dbFileName(dbKey);
  try {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, fileName));
    final stat = await file.stat();
    if (stat.type != FileSystemEntityType.file) {
      return LocalDbInfo(dbKey: dbKey, fileName: fileName);
    }
    return LocalDbInfo(
      dbKey: dbKey,
      fileName: fileName,
      exists: true,
      sizeBytes: stat.size,
      modified: stat.modified,
    );
  } catch (_) {
    return LocalDbInfo(dbKey: dbKey, fileName: fileName);
  }
}
