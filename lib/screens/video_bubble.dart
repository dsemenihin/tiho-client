import 'dart:async';
import 'dart:io';

import 'package:chewie/chewie.dart';
// Внутренние (не экспортируемые) виджеты Chewie: кнопка play и нотифаер
// скрытия контролов. Используем их, чтобы не дублировать код.
// ignore: implementation_imports
import 'package:chewie/src/center_play_button.dart';
// ignore: implementation_imports
import 'package:chewie/src/notifiers/player_notifier.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../services/open_external.dart';
import '../services/video_thumb.dart';

class VideoBubble extends StatefulWidget {
  const VideoBubble({super.key, required this.path});
  final String path;

  @override
  State<VideoBubble> createState() => _VideoBubbleState();
}

class _VideoBubbleState extends State<VideoBubble> {
  VideoPlayerController? _vp;
  ChewieController? _chewie;
  // true, если встроенный плеер недоступен (например, на Linux нет video_player)
  bool _failed = false;
  // Путь к сгенерированному превью (для Linux-ветки).
  String? _thumb;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final vp = VideoPlayerController.file(File(widget.path));
      await vp.initialize();
      if (!mounted) {
        vp.dispose();
        return;
      }
      final chewie = ChewieController(
        videoPlayerController: vp,
        autoPlay: false,
        looping: false,
        aspectRatio: vp.value.aspectRatio == 0 ? 16 / 9 : vp.value.aspectRatio,
        // Свои контролы: play по центру, «Полный экран» справа от play,
        // без кнопок перемотки; снизу — прогресс-бар и время.
        customControls: const _BubbleControls(),
      );
      setState(() {
        _vp = vp;
        _chewie = chewie;
      });
    } catch (e) {
      // На Linux у video_player нет реализации — показываем кнопку
      // «Открыть во внешнем плеере» вместо бесконечного спиннера.
      debugPrint('VIDEO INIT ERROR: $e');
      if (mounted) setState(() => _failed = true);
      // Плеер недоступен — готовим кадр-превью для кнопки «Открыть в плеере».
      final t = await ensureVideoThumb(widget.path);
      if (mounted && t != null) setState(() => _thumb = t);
    }
  }

  @override
  void dispose() {
    _chewie?.dispose();
    _vp?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      final thumb = _thumb;
      final hasThumb = thumb != null && File(thumb).existsSync();
      return InkWell(
        onTap: () => openExternal(widget.path),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Превью 48×48 вместо иконки play (если кадр уже готов).
              if (hasThumb)
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(
                          File(thumb),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) =>
                              const Icon(Icons.play_circle_outline),
                        ),
                        const Center(
                          child: Icon(
                            Icons.play_circle_fill,
                            size: 24,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                const Icon(Icons.play_circle_outline),
              const SizedBox(width: 6),
              const Text('Открыть в плеере', style: TextStyle(fontSize: 18)),
            ],
          ),
        ),
      );
    }
    if (_chewie == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 320),
        child: AspectRatio(
          aspectRatio: _vp!.value.aspectRatio == 0
              ? 16 / 9
              : _vp!.value.aspectRatio,
          child: Chewie(controller: _chewie!),
        ),
      ),
    );
  }
}

/// Лёгкий перетаскиваемый прогресс-бар.
///
/// В отличие от `MaterialVideoProgressBar` из chewie не подписывается на
/// `VideoPlayerController` через `setState` — перерисовывается только сам
/// индикатор через `ValueListenableBuilder` + `CustomPaint`.
class _BubbleProgressBar extends StatefulWidget {
  const _BubbleProgressBar({
    required this.controller,
    this.onDragStart,
    this.onDragUpdate,
    this.onDragEnd,
  });

  final VideoPlayerController controller;
  final VoidCallback? onDragStart;
  final VoidCallback? onDragUpdate;
  final VoidCallback? onDragEnd;

  @override
  State<_BubbleProgressBar> createState() => _BubbleProgressBarState();
}

class _BubbleProgressBarState extends State<_BubbleProgressBar> {
  // Позиция пальца при перетаскивании (null — не тащим).
  double? _dragFraction;
  bool _wasPlaying = false;

  double _fractionAt(Offset globalPosition) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || box.size.width <= 0) return 0;
    final local = box.globalToLocal(globalPosition);
    return (local.dx / box.size.width).clamp(0.0, 1.0);
  }

  void _seekTo(double fraction) {
    final duration = widget.controller.value.duration;
    if (duration.inMilliseconds <= 0) return;
    widget.controller.seekTo(duration * fraction);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (d) {
        if (!widget.controller.value.isInitialized) return;
        _wasPlaying = widget.controller.value.isPlaying;
        if (_wasPlaying) widget.controller.pause();
        setState(() => _dragFraction = _fractionAt(d.globalPosition));
        widget.onDragStart?.call();
      },
      onHorizontalDragUpdate: (d) {
        if (!widget.controller.value.isInitialized) return;
        setState(() => _dragFraction = _fractionAt(d.globalPosition));
        widget.onDragUpdate?.call();
      },
      onHorizontalDragEnd: (_) {
        final f = _dragFraction;
        if (f != null) _seekTo(f);
        if (_wasPlaying) widget.controller.play();
        setState(() => _dragFraction = null);
        widget.onDragEnd?.call();
      },
      onTapDown: (d) {
        if (!widget.controller.value.isInitialized) return;
        _seekTo(_fractionAt(d.globalPosition));
      },
      child: SizedBox(
        height: 24,
        child: ValueListenableBuilder<VideoPlayerValue>(
          valueListenable: widget.controller,
          builder: (context, value, _) {
            final duration = value.duration.inMilliseconds;
            final played = _dragFraction ??
                (duration <= 0
                    ? 0.0
                    : (value.position.inMilliseconds / duration)
                        .clamp(0.0, 1.0));
            final buffered = duration <= 0
                ? 0.0
                : (value.buffered
                        .map((r) => r.end.inMilliseconds)
                        .fold<int>(0, (a, b) => a > b ? a : b) /
                    duration)
                    .clamp(0.0, 1.0);
            return CustomPaint(
              painter: _ProgressPainter(
                played: played,
                buffered: buffered,
                showHandle: _dragFraction != null,
              ),
              child: const SizedBox.expand(),
            );
          },
        ),
      ),
    );
  }
}

/// Отрисовка прогресс-бара: фон, буфер, проигранная часть и «ручка».
class _ProgressPainter extends CustomPainter {
  _ProgressPainter({
    required this.played,
    required this.buffered,
    required this.showHandle,
  });

  final double played;
  final double buffered;
  final bool showHandle;

  @override
  void paint(Canvas canvas, Size size) {
    const barHeight = 3.0;
    final cy = size.height / 2;
    final rect = Rect.fromLTWH(0, cy - barHeight / 2, size.width, barHeight);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(2));

    final bg = Paint()..color = Colors.white24;
    canvas.drawRRect(rrect, bg);

    final buf = Paint()..color = Colors.white38;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, rect.top, size.width * buffered, barHeight),
        const Radius.circular(2),
      ),
      buf,
    );

    final fg = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, rect.top, size.width * played, barHeight),
        const Radius.circular(2),
      ),
      fg,
    );

    if (showHandle) {
      canvas.drawCircle(
        Offset(size.width * played, cy),
        6,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(_ProgressPainter old) =>
      old.played != played ||
      old.buffered != buffered ||
      old.showHandle != showHandle;
}

/// Минималистичные контролы плеера в стиле мессенджера.
///
/// Отличия от стандартных контролов Chewie:
/// - нет кнопок перемотки ±10 с по бокам от play;
/// - справа от play — кнопка «Полный экран»;
/// - снизу — перетаскиваемый прогресс-бар и время.
class _BubbleControls extends StatefulWidget {
  const _BubbleControls();

  @override
  State<_BubbleControls> createState() => _BubbleControlsState();
}

class _BubbleControlsState extends State<_BubbleControls> {
  late PlayerNotifier _notifier;
  late VideoPlayerController _controller;
  ChewieController? _chewieController;

  Timer? _hideTimer;
  bool _dragging = false;
  // Пока пользователь ни разу не запускал видео, контролы не прячем —
  // иначе баббл выглядит как обычное фото.
  bool _started = false;

  ChewieController get _chewie => _chewieController!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final oldController = _chewieController;
    _chewieController = ChewieController.of(context);
    _controller = _chewie.videoPlayerController;

    if (oldController != _chewieController) {
      _notifier = Provider.of<PlayerNotifier>(context, listen: false);
      // До первого play контролы видны и таймер автоскрытия не запускаем.
      _notifier.hideStuff = false;
      if (_started) _restartHideTimer();
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  // ВАЖНО: не подписываемся на VideoPlayerController и не вызываем setState
  // на каждый тик плеера — это перестраивало весь стек контролов и тормозило
  // воспроизведение на Android. Прогресс/время/play обновляются точечно
  // через ValueListenableBuilder ниже.

  void _restartHideTimer() {
    _hideTimer?.cancel();
    // Пока видео не запускали — не скрываем контролы.
    if (!_started) return;
    final duration = _chewie.hideControlsTimer.isNegative
        ? ChewieController.defaultHideControlsTimer
        : _chewie.hideControlsTimer;
    _hideTimer = Timer(duration, () {
      if (!mounted) return;
      // PlayerNotifier сам уведомит Consumer в chewie — setState не нужен.
      _notifier.hideStuff = true;
    });
  }

  void _showControls() {
    _notifier.hideStuff = false;
    _restartHideTimer();
  }

  void _togglePlay() {
    if (_controller.value.isPlaying) {
      _controller.pause();
      _hideTimer?.cancel();
      _notifier.hideStuff = false;
    } else {
      _started = true;
      _controller.play();
      _showControls();
    }
  }

  void _toggleFullScreen() {
    _hideTimer?.cancel();
    // Нельзя вызывать setState перед toggleFullScreen(): ChewieState.didUpdateWidget
    // сбрасывает controller._isFullScreen из своего _isFullScreen, и переключение
    // «съедается» — роут полноэкранного режима не пушится.
    _notifier.hideStuff = true;
    _chewie.toggleFullScreen();
  }

  // Форматирование времени mm:ss (или h:mm:ss для длинных видео).
  String _format(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    // Слушаем только PlayerNotifier (скрытие контролов) — редкие события.
    return Consumer<PlayerNotifier>(
      builder: (context, notifier, _) {
        final showPlay = !_dragging && !notifier.hideStuff;

        return GestureDetector(
          // Тап по фону: показать/скрыть контролы (без перемотки).
          onTap: () {
            if (notifier.hideStuff) {
              _showControls();
            } else {
              notifier.hideStuff = true;
            }
          },
          child: Stack(
            children: [
              // Пока видео не запускали — постоянная иконка play поверх кадра,
              // чтобы баббл не выглядел как фото.
              ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: _controller,
                builder: (context, value, _) {
                  if (_started || value.isPlaying) {
                    return const SizedBox.shrink();
                  }
                  return Center(
                    child: IgnorePointer(
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.black45,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(10),
                        child: const Icon(
                          Icons.play_arrow,
                          size: 32,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                },
              ),
              // Центральная зона: play + «Полный экран» справа от него.
              // Перестраивается только при смене isPlaying/isFinished.
              Center(
                child: ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: _controller,
                  builder: (context, value, _) {
                    final isFinished = value.position >= value.duration &&
                        value.duration.inSeconds > 0;
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CenterPlayButton(
                          backgroundColor: Colors.black54,
                          iconColor: Colors.white,
                          isFinished: isFinished,
                          isPlaying: value.isPlaying,
                          // До первого play центральную кнопку не показываем —
                          // вместо неё постоянная иконка play выше.
                          show: showPlay && _started,
                          onPressed: _togglePlay,
                        ),
                        if (_chewie.allowFullScreen)
                          AnimatedOpacity(
                            opacity: showPlay ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 300),
                            child: IconButton(
                              iconSize: 26,
                              padding: const EdgeInsets.all(8),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black54,
                              ),
                              icon: Icon(
                                _chewie.isFullScreen
                                    ? Icons.fullscreen_exit
                                    : Icons.fullscreen,
                                color: Colors.white,
                              ),
                              onPressed: _toggleFullScreen,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              // Нижняя панель: прогресс-бар и время.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedOpacity(
                  opacity: notifier.hideStuff ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black54],
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          // Свой лёгкий прогресс-бар: MaterialVideoProgressBar
                          // из chewie подписывается на контроллер и делает
                          // setState на каждый тик — это и тормозило видео.
                          child: _BubbleProgressBar(
                            controller: _controller,
                            onDragStart: () {
                              _hideTimer?.cancel();
                              setState(() => _dragging = true);
                            },
                            onDragUpdate: () => _hideTimer?.cancel(),
                            onDragEnd: () {
                              setState(() => _dragging = false);
                              _restartHideTimer();
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Время обновляется отдельно — не трогает остальной стек.
                        ValueListenableBuilder<VideoPlayerValue>(
                          valueListenable: _controller,
                          builder: (context, value, _) => Text(
                            '${_format(value.position)} / '
                            '${_format(value.duration)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
