import 'dart:ui' show Offset, Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:messenger_client/window_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Тесты чтения сохранённого состояния окна и его валидации.
///
/// Регрессия: раньше размер читался как frame (`Window.size`), а применялся как
/// клиентская область (`Window.setSize`), из-за чего окно на каждом запуске
/// вырастало на высоту заголовка.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WindowStateManager.sanitizeSize', () {
    test('корректный размер проходит', () {
      expect(WindowStateManager.sanitizeSize(900, 500), const Size(900, 500));
    });

    test('неполный размер отбрасывается', () {
      expect(WindowStateManager.sanitizeSize(900, null), isNull);
      expect(WindowStateManager.sanitizeSize(null, 500), isNull);
    });

    test('нули, отрицательные и бесконечность отбрасываются', () {
      expect(WindowStateManager.sanitizeSize(0, 500), isNull);
      expect(WindowStateManager.sanitizeSize(900, -10), isNull);
      expect(WindowStateManager.sanitizeSize(double.infinity, 500), isNull);
      expect(WindowStateManager.sanitizeSize(900, double.nan), isNull);
    });

    test('размер меньше минимального отбрасывается', () {
      expect(WindowStateManager.sanitizeSize(100, 100), isNull);
      expect(
        WindowStateManager.sanitizeSize(
          WindowStateManager.minSize.width,
          WindowStateManager.minSize.height,
        ),
        WindowStateManager.minSize,
      );
    });
  });

  group('WindowStateManager.sanitizePosition', () {
    test('координаты проходят как Offset', () {
      expect(
        WindowStateManager.sanitizePosition(100, 36),
        const Offset(100, 36),
      );
    });

    test('иконочный -32768 и бесконечность отбрасываются', () {
      expect(WindowStateManager.sanitizePosition(-32768, -32768), isNull);
      expect(WindowStateManager.sanitizePosition(double.infinity, 0), isNull);
    });
  });

  group('WindowStateManager.getSavedState', () {
    test(
      'пустое хранилище: дефолтный размер, без позиции, не развёрнуто',
      () async {
        SharedPreferences.setMockInitialValues({});
        final state = await WindowStateManager.getSavedState();
        expect(state.size, WindowStateManager.defaultSize);
        expect(state.position, isNull);
        expect(state.maximized, isFalse);
      },
    );

    test('новый формат: размер, позиция и maximize', () async {
      SharedPreferences.setMockInitialValues({
        'window_content_width': 1111.0,
        'window_content_height': 777.0,
        'window_position_x': 20.0,
        'window_position_y': 36.0,
        'window_maximized': true,
      });
      final state = await WindowStateManager.getSavedState();
      expect(state.size, const Size(1111, 777));
      expect(state.position, const Offset(20, 36));
      expect(state.maximized, isTrue);
    });

    test('старый формат используется как fallback', () async {
      SharedPreferences.setMockInitialValues({
        'window_width': 800.0,
        'window_height': 600.0,
      });
      final state = await WindowStateManager.getSavedState();
      expect(state.size, const Size(800, 600));
    });

    test('новый формат приоритетнее старого', () async {
      SharedPreferences.setMockInitialValues({
        'window_content_width': 1111.0,
        'window_content_height': 777.0,
        'window_width': 800.0,
        'window_height': 600.0,
      });
      final state = await WindowStateManager.getSavedState();
      expect(state.size, const Size(1111, 777));
    });

    test('мусор в настройках откатывается к дефолту', () async {
      SharedPreferences.setMockInitialValues({
        'window_content_width': 0.0,
        'window_content_height': 0.0,
        'window_position_x': -32768.0,
        'window_position_y': -32768.0,
      });
      final state = await WindowStateManager.getSavedState();
      expect(state.size, WindowStateManager.defaultSize);
      expect(state.position, isNull);
    });
  });
}
