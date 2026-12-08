import 'dart:async';

import 'package:flutter/material.dart';

/// Текст индикатора набора с анимацией троеточия: «печатает.» → «печатает..»
/// → «печатает...» → снова одна точка, по кругу.
///
/// Анимируется только хвост «…»: сама подпись («печатает…», «Боб печатает…»,
/// «Несколько печатают…») приходит из `typingLabel()`. Если текст не
/// заканчивается многоточием, виджет рисует его как обычный [Text].
/// При системной настройке «уменьшить движение» анимация отключается.
class TypingText extends StatefulWidget {
  const TypingText({
    super.key,
    required this.text,
    this.style,
    this.interval = const Duration(milliseconds: 400),
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
  });

  /// Полная подпись, обычно из `typingLabel()` (заканчивается на «…»).
  final String text;
  final TextStyle? style;

  /// Период смены количества точек (1 → 2 → 3 → 1).
  final Duration interval;

  final int? maxLines;
  final TextOverflow overflow;

  @override
  State<TypingText> createState() => _TypingTextState();
}

class _TypingTextState extends State<TypingText> {
  Timer? _timer;
  int _dots = 1;

  /// Значение системной настройки «уменьшить движение»; null — ещё не читали
  /// (MediaQuery нельзя трогать в initState, поэтому первый запуск таймера —
  /// в didChangeDependencies).
  bool? _reduceMotion;

  /// Подпись без хвостового многоточия или null, если анимировать нечего.
  String? get _prefix {
    final t = widget.text;
    return t.endsWith('…') ? t.substring(0, t.length - 1) : null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (_reduceMotion != reduce) {
      _reduceMotion = reduce;
      _restartTimer();
    }
  }

  @override
  void didUpdateWidget(TypingText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text || old.interval != widget.interval) {
      _restartTimer();
    }
  }

  /// Перезапускает цикл с одной точки (после смены текста/настройки).
  void _restartTimer() {
    _timer?.cancel();
    _timer = null;
    _dots = 1;
    if (_prefix == null || (_reduceMotion ?? false)) return;
    _timer = Timer.periodic(widget.interval, (_) {
      if (!mounted) return;
      setState(() => _dots = _dots % 3 + 1);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prefix = _prefix;
    // При «уменьшить движение» оставляем исходный текст с «…».
    final animate = prefix != null && !(_reduceMotion ?? false);
    final text = animate ? '$prefix${'.' * _dots}' : widget.text;
    return Text(
      text,
      style: widget.style,
      maxLines: widget.maxLines,
      overflow: widget.overflow,
    );
  }
}
