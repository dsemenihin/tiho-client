import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:open_filex/open_filex.dart';

/// Открывает файл системным приложением.
///
/// На Linux `open_filex` использует `xdg-open`, который в LXQt без
/// настроенных ассоциаций MIME падает с «no method available».
/// Поэтому сначала пробуем `gio open` (работает через GIO-ассоциации),
/// и только при неудаче — `OpenFilex`.
Future<void> openExternal(String path) async {
  if (Platform.isLinux) {
    try {
      final r = await Process.run('gio', ['open', path]);
      if (r.exitCode == 0) return;
      debugPrint('gio open failed (${r.exitCode}): ${r.stderr}');
    } catch (e) {
      debugPrint('gio open error: $e');
    }
  }
  final result = await OpenFilex.open(path);
  if (result.type != ResultType.done) {
    debugPrint('OpenFilex error: ${result.message}');
  }
}
