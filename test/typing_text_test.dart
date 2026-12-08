import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:messenger_client/widgets/typing_text.dart';

/// Тесты анимированного троеточия индикатора набора.
void main() {
  /// Хост как в приложении: MaterialApp + MediaQuery (нужен виджету для
  /// чтения настройки «уменьшить движение»).
  Widget host(String text, {bool reduceMotion = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(400, 800),
        disableAnimations: reduceMotion,
      ),
      child: Scaffold(
        body: Center(child: TypingText(text: text)),
      ),
    ),
  );

  testWidgets('точки растут 1→2→3 и идут по кругу', (tester) async {
    await tester.pumpWidget(host('печатает…'));

    expect(find.text('печатает.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('печатает..'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('печатает...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('печатает.'), findsOneWidget);

    // Гасим периодический таймер через dispose до конца теста.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('текст без многоточия не анимируется', (tester) async {
    await tester.pumpWidget(host('в сети'));

    expect(find.text('в сети'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('в сети'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('«уменьшить движение» отключает анимацию', (tester) async {
    await tester.pumpWidget(host('печатает…', reduceMotion: true));

    expect(find.text('печатает…'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('печатает…'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}
