import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:video_thumbnail/video_thumbnail.dart';

/// Путь к кэшированному превью видео: рядом с файлом, суффикс `.thumb.jpg`.
String thumbPathFor(String videoPath) => '$videoPath.thumb.jpg';

/// Возвращает путь к JPEG-превью видео, генерируя его при первом вызове.
///
/// - Android/iOS — через пакет `video_thumbnail`;
/// - Linux — через системный `ffmpeg` (если его нет, вернёт null);
/// - прочие платформы — null.
///
/// Ошибки не пробрасываются: при неудаче возвращается null,
/// и UI показывает обычную иконку.
Future<String?> ensureVideoThumb(String videoPath) async {
  final thumb = thumbPathFor(videoPath);
  // Уже сгенерировано ранее — отдаём из кэша.
  if (File(thumb).existsSync()) return thumb;
  if (!File(videoPath).existsSync()) return null;

  try {
    if (Platform.isAndroid || Platform.isIOS) {
      final out = await VideoThumbnail.thumbnailFile(
        video: videoPath,
        thumbnailPath: p.dirname(videoPath),
        imageFormat: ImageFormat.JPEG,
        maxWidth: 128,
        quality: 70,
      );
      if (out == null) return null;
      // Пакет пишет во временный файл — переносим в кэш рядом с видео.
      final f = File(out);
      if (!f.existsSync()) return null;
      if (p.equals(out, thumb)) return thumb;
      await f.copy(thumb);
      return thumb;
    }

    if (Platform.isLinux) {
      // Кадр на 1-й секунде (первый кадр часто чёрный), ширина 128 px.
      final r = await Process.run('ffmpeg', [
        '-y',
        '-ss',
        '1',
        '-i',
        videoPath,
        '-frames:v',
        '1',
        '-vf',
        'scale=128:-1',
        thumb,
      ]);
      if (r.exitCode == 0 && File(thumb).existsSync()) return thumb;
      debugPrint('ffmpeg thumb failed (${r.exitCode}): ${r.stderr}');
    }
  } catch (e) {
    debugPrint('ensureVideoThumb error: $e');
  }
  return null;
}
