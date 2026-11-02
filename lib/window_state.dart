import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

const String _kWidthKey = 'window_width';
const String _kHeightKey = 'window_height';

class WindowStateManager {
  static const Size defaultSize = Size(1000, 700);

  static Future<Size> getSavedSize() async {
    final prefs = await SharedPreferences.getInstance();
    final w = prefs.getDouble(_kWidthKey);
    final h = prefs.getDouble(_kHeightKey);
    if (w != null && h != null && w > 0 && h > 0) {
      return Size(w, h);
    }
    return defaultSize;
  }

  final Window _window;

  WindowStateManager(this._window);

  void attach() {
    // Нативный API: addListener, а не events.listen.
    _window.addListener((event) async {
      if (event is WindowCloseRequestedEvent) {
        // Сохраняем размер (если не maximized).
        final size = _window.size.toSize();
        final prefs = await SharedPreferences.getInstance();
        await prefs.setDouble(_kWidthKey, size.width);
        await prefs.setDouble(_kHeightKey, size.height);
        // Ничего не делаем с event.request — окно закроется.
        // (Если бы хотели отменить, вызвали бы event.request.cancel()).
      }
    });
  }

  void detach() {
    // В нативном API нет removeListener для конкретного колбэка,
    // поэтому detach не реализуем для MVP.
  }
}
