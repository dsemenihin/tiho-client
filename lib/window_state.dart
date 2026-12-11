import 'dart:async';
import 'dart:ui' show Offset, Size;

import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

/// Ключи v2: размер клиентской области окна (без рамки и заголовка).
///
/// ВАЖНО: `Window.size`/`bounds` в nativeapi — это frame (контент + рамка),
/// а `Window.setSize`/`contentSize` — клиентская область. Раньше размер
/// читали через `size`, а восстанавливали через `setSize`, из-за чего окно
/// на каждом запуске вырастало на высоту заголовка (~41 px на X11).
const String _kContentWidthKey = 'window_content_width';
const String _kContentHeightKey = 'window_content_height';
const String _kPositionXKey = 'window_position_x';
const String _kPositionYKey = 'window_position_y';
const String _kMaximizedKey = 'window_maximized';

/// Ключи v1: размер frame. Читаются как разовый fallback для старых настроек.
const String _kLegacyWidthKey = 'window_width';
const String _kLegacyHeightKey = 'window_height';

/// Сохранённое состояние окна.
class SavedWindowState {
  const SavedWindowState({
    required this.size,
    required this.position,
    required this.maximized,
  });

  /// Размер клиентской области.
  final Size size;

  /// Позиция frame (левый верхний угол с учётом рамки).
  /// null — позицию не сохраняли, окно ставит оконный менеджер.
  final Offset? position;

  /// Было ли окно развёрнуто на весь экран.
  final bool maximized;
}

/// Сохраняет и восстанавливает размер, позицию и состояние окна.
///
/// Геометрия пишется по событиям окна (с задержкой), поэтому переживает и
/// закрытие крестиком, и аварийное завершение процесса.
class WindowStateManager {
  static const Size defaultSize = Size(1000, 700);

  /// Нижняя граница: окно не должно восстанавливаться «в точку».
  static const Size minSize = Size(320, 240);

  /// Задержка перед записью геометрии: при перетаскивании и ресайзе события
  /// идут потоком, лишние записи в prefs не нужны.
  static const Duration _saveDelay = Duration(milliseconds: 400);

  /// Сколько ждём показа окна, прежде чем применить позицию без него.
  static const Duration _shownTimeout = Duration(milliseconds: 1500);

  /// Проверяет размер из настроек; мусор (0, отрицательные, бесконечность)
  /// отбрасывает.
  static Size? sanitizeSize(double? width, double? height) {
    if (width == null || height == null) return null;
    if (!width.isFinite || !height.isFinite) return null;
    if (width < minSize.width || height < minSize.height) return null;
    return Size(width, height);
  }

  /// Проверяет позицию из настроек: отбрасывает мусор и «иконочные» значения
  /// вроде -32768, которые оконные менеджеры отдают для свёрнутых окон.
  static Offset? sanitizePosition(double? x, double? y) {
    if (x == null || y == null) return null;
    if (!x.isFinite || !y.isFinite) return null;
    const limit = 30000.0;
    if (x.abs() > limit || y.abs() > limit) return null;
    return Offset(x, y);
  }

  /// Читает сохранённое состояние окна.
  static Future<SavedWindowState> getSavedState() async {
    final prefs = await SharedPreferences.getInstance();
    final size =
        sanitizeSize(
          prefs.getDouble(_kContentWidthKey),
          prefs.getDouble(_kContentHeightKey),
        ) ??
        // Старый формат (frame) — применяем как есть один раз, дальнейшие
        // запуски уже используют новые ключи.
        sanitizeSize(
          prefs.getDouble(_kLegacyWidthKey),
          prefs.getDouble(_kLegacyHeightKey),
        ) ??
        defaultSize;
    final position = sanitizePosition(
      prefs.getDouble(_kPositionXKey),
      prefs.getDouble(_kPositionYKey),
    );
    return SavedWindowState(
      size: size,
      position: position,
      maximized: prefs.getBool(_kMaximizedKey) ?? false,
    );
  }

  final Window _window;

  /// Окно уже показано (пришло событие создания/фокуса). До этого оконный
  /// менеджер игнорирует перемещение и размещает окно сам.
  final Completer<void> _shown = Completer<void>();

  Timer? _saveTimer;

  /// Когда можно записывать геометрию: до применения сохранённой позиции
  /// окно может стоять в (0,0), такие значения сохранять нельзя.
  bool _geometryReady = false;

  /// Состояние развёрнутости ведём по событиям, а не по `isMaximized`:
  /// на Linux nativeapi читает состояние внутреннего GdkWindow и может
  /// отдавать неверный флаг (проверено на LXQt/X11).
  bool _maximized = false;
  bool _fullScreen = false;

  WindowStateManager(this._window);

  void attach() {
    // Нативный API: addListener, а не events.listen.
    _window.addListener(_onEvent);
  }

  void detach() {
    _saveTimer?.cancel();
    // В нативном API нет removeListener для конкретного колбэка,
    // поэтому detach не реализуем для MVP.
  }

  /// Восстанавливает позицию и maximize после показа окна.
  Future<void> applyAfterShown({
    Offset? position,
    bool maximized = false,
  }) async {
    await Future.any([_shown.future, Future<void>.delayed(_shownTimeout)]);
    if (position != null) {
      // Оконный менеджер игнорирует перемещение, пока окно не показано,
      // поэтому применяем и проверяем результат (до 5 попыток).
      for (var attempt = 0; attempt < 5; attempt++) {
        _window.position = position.toNative();
        await Future<void>.delayed(const Duration(milliseconds: 100));
        if ((_window.position.toOffset() - position).distance < 2) break;
      }
    }
    // Геометрию пишем только если окно реально показалось: иначе position
    // вернёт (0,0) до map, и сохранённая позиция затрётся.
    _geometryReady = _shown.isCompleted;
    if (maximized) {
      _maximized = true;
      _window.maximize();
    }
  }

  void _onEvent(WindowEvent event) {
    if (!_shown.isCompleted &&
        (event is WindowCreatedEvent || event is WindowFocusedEvent)) {
      _shown.complete();
    }
    if (event is WindowMaximizedEvent) {
      _maximized = true;
      _scheduleSave();
    } else if (event is WindowRestoredEvent) {
      _maximized = false;
      _scheduleSave();
    } else if (event is WindowEnteredFullScreenEvent) {
      _fullScreen = true;
    } else if (event is WindowExitedFullScreenEvent) {
      _fullScreen = false;
      _scheduleSave();
    } else if (event is WindowResizedEvent || event is WindowMovedEvent) {
      _scheduleSave();
    } else if (event is WindowCloseRequestedEvent) {
      // Закрытие: окно закроется само, важно успеть записать состояние.
      // (Если бы хотели отменить закрытие — event.request.cancel().)
      _saveTimer?.cancel();
      unawaited(_save());
    }
  }

  void _scheduleSave() {
    if (!_geometryReady) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(_saveDelay, () => unawaited(_save()));
  }

  Future<void> _save() async {
    // До показа окна геометрия недостоверна — ничего не пишем.
    if (!_geometryReady) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kMaximizedKey, _maximized);
    // Геометрию развёрнутого/полноэкранного окна не сохраняем: в prefs уже
    // лежат размер и позиция, к которым окно вернётся после восстановления.
    if (_maximized || _fullScreen) return;
    final size = _window.contentSize.toSize();
    if (size.width < minSize.width || size.height < minSize.height) return;
    final position = _window.position.toOffset();
    await prefs.setDouble(_kContentWidthKey, size.width);
    await prefs.setDouble(_kContentHeightKey, size.height);
    await prefs.setDouble(_kPositionXKey, position.dx);
    await prefs.setDouble(_kPositionYKey, position.dy);
  }
}
