import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database.dart';
import 'link_preview_store.dart';
import 'video_thumb.dart';

/// Срок хранения истории сообщений (настройка в «Настройки → История»).
enum HistoryRetention {
  day('День', Duration(days: 1)),
  week('Неделя', Duration(days: 7)),
  month('Месяц', Duration(days: 30)),
  year('Год', Duration(days: 365)),
  forever('Вечно', null);

  const HistoryRetention(this.label, this.duration);

  /// Подпись для UI.
  final String label;

  /// Срок хранения (null — хранить бессрочно).
  final Duration? duration;

  /// Ключ для SharedPreferences.
  String get key => name;

  /// Разбор ключа из настроек (неизвестное значение → [year]).
  static HistoryRetention fromKey(String? key) {
    for (final r in HistoryRetention.values) {
      if (r.name == key) return r;
    }
    return HistoryRetention.year;
  }
}

/// Сервис локальной истории: срок хранения, автоочистка, удаление
/// сообщений/медиа/превью и подсчёт занятого места.
///
/// Сервер не участвует: история живёт только в локальной SQLite,
/// поэтому «удалить историю» = удалить строки и связанные файлы.
class HistoryService {
  HistoryService(this._db, this._prefs);

  final AppDatabase _db;
  final SharedPreferences _prefs;

  static const _kRetention = 'history_retention';

  // ---------- Настройка срока ----------

  /// Текущий срок хранения (по умолчанию — год).
  HistoryRetention get retention =>
      HistoryRetention.fromKey(_prefs.getString(_kRetention));

  /// Сохраняет срок хранения.
  Future<void> setRetention(HistoryRetention value) async {
    await _prefs.setString(_kRetention, value.key);
  }

  // ---------- Очистка ----------

  /// Удаляет сообщения старше [cutoff] вместе с осиротевшими медиа
  /// и превью ссылок. Возвращает число удалённых сообщений.
  Future<int> purgeOlderThan(DateTime cutoff) async {
    final removed = await _db.deleteMessagesOlderThan(
      cutoff.millisecondsSinceEpoch,
    );
    if (removed == 0) return 0;
    await _cleanupOrphanMedia();
    await _cleanupOrphanPreviews();
    return removed;
  }

  /// Чистит историю по текущей настройке срока.
  /// При «Вечно» ничего не делает.
  Future<int> purgeByRetention() async {
    final d = retention.duration;
    if (d == null) return 0;
    return purgeOlderThan(DateTime.now().subtract(d));
  }

  /// Удаляет всю историю: сообщения, медиафайлы и превью ссылок.
  /// Возвращает число удалённых сообщений.
  Future<int> deleteAllHistory() async {
    final removed = await _db.deleteAllMessages();
    await _deleteAllMediaFiles();
    await _deleteAllPreviews();
    return removed;
  }

  /// Удаляет только медиафайлы (сообщения остаются, но теряют вложение:
  /// путь сбрасывается, статус — `none`, UI предложит скачать заново).
  /// Возвращает число удалённых файлов.
  Future<int> deleteAllMedia() async {
    final deleted = await _deleteAllMediaFiles();
    await _db.clearMediaPaths();
    return deleted;
  }

  // ---------- Размеры ----------

  /// Суммарный размер локальных медиафайлов (в байтах).
  Future<int> mediaSizeBytes() async {
    var total = 0;
    for (final path in await _db.allMediaPaths()) {
      total += await _fileSize(path);
      total += await _fileSize(thumbPathFor(path));
    }
    return total;
  }

  /// Суммарный размер картинок превью ссылок (в байтах).
  Future<int> previewSizeBytes() async {
    try {
      final dir = await _previewDir();
      if (dir == null || !await dir.exists()) return 0;
      var total = 0;
      await for (final e in dir.list()) {
        if (e is File) total += await e.length();
      }
      return total;
    } catch (_) {
      return 0;
    }
  }

  /// Общий размер медиа + превью (в байтах).
  Future<int> totalSizeBytes() async =>
      await mediaSizeBytes() + await previewSizeBytes();

  // ---------- Внутреннее ----------

  /// Удаляет файлы медиа, на которые больше не ссылается ни одно сообщение.
  Future<void> _cleanupOrphanMedia() async {
    final live = (await _db.allMediaPaths()).toSet();
    final dir = await _mediaRoot();
    if (dir == null || !await dir.exists()) return;
    await for (final e in dir.list(recursive: true)) {
      if (e is! File) continue;
      // Файл «живой», если на него ссылается сообщение или это его превью.
      final path = e.path;
      final isThumb = path.endsWith('.thumb.jpg');
      final base = isThumb ? path.substring(0, path.length - 10) : path;
      if (live.contains(base)) continue;
      try {
        await e.delete();
      } catch (_) {
        // Не смогли удалить один файл — продолжаем с остальными.
      }
    }
  }

  /// Удаляет превью ссылок, URL которых больше нет ни в одном сообщении.
  Future<void> _cleanupOrphanPreviews() async {
    final texts = await _db.allMessageTexts();
    final urls = <String>{};
    for (final t in texts) {
      urls.addAll(_extractUrls(t));
    }
    final store = LinkPreviewStore(_prefs);
    for (final preview in store.allCached()) {
      if (urls.contains(preview.url)) continue;
      await store.removePreview(preview.url);
      await _deleteFile(preview.imagePath);
    }
  }

  /// Удаляет все файлы медиа (включая превью видео). Возвращает число файлов.
  Future<int> _deleteAllMediaFiles() async {
    var deleted = 0;
    final dir = await _mediaRoot();
    if (dir != null && await dir.exists()) {
      await for (final e in dir.list(recursive: true)) {
        if (e is! File) continue;
        try {
          await e.delete();
          deleted++;
        } catch (_) {
          // Пропускаем файл, который не удалось удалить.
        }
      }
    }
    return deleted;
  }

  /// Удаляет все картинки превью и очищает кэш метаданных.
  Future<void> _deleteAllPreviews() async {
    try {
      final dir = await _previewDir();
      if (dir != null && await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {
      // Не критично.
    }
    await LinkPreviewStore(_prefs).clearCache();
  }

  /// Корень каталога медиа: `<documents>/media`.
  /// null — если каталог недоступен (например, нет плагина в тестах).
  Future<Directory?> _mediaRoot() async {
    try {
      final base = await getApplicationDocumentsDirectory();
      return Directory(p.join(base.path, 'media'));
    } catch (_) {
      return null;
    }
  }

  /// Каталог картинок превью ссылок (как в `LinkPreviewService`).
  /// null — если каталог недоступен.
  Future<Directory?> _previewDir() async {
    try {
      final base = await getApplicationSupportDirectory();
      return Directory(p.join(base.path, 'link_previews'));
    } catch (_) {
      return null;
    }
  }

  Future<int> _fileSize(String path) async {
    try {
      final f = File(path);
      if (!await f.exists()) return 0;
      return await f.length();
    } catch (_) {
      return 0;
    }
  }

  Future<void> _deleteFile(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // Не критично.
    }
  }

  /// Простое извлечение http(s)-ссылок из текста сообщения.
  static List<String> _extractUrls(String text) {
    final re = RegExp(r'https?://[^\s<>"]+');
    return re.allMatches(text).map((m) => m.group(0)!).toList();
  }
}
