import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:messenger_client/main.dart';

void main() {
  testWidgets('login screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MessengerApp()));

    // Даём build() реальное время на таймаут secureStorage (2 сек).
    await tester.runAsync(() async {
      await Future.delayed(const Duration(seconds: 3));
    });
    await tester.pump();

    expect(
      find.byType(CircularProgressIndicator),
      findsNothing,
      reason: 'still loading after 3s',
    );
    expect(find.text('Messenger'), findsWidgets);
    // Два поля: адрес сервера и токен.
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('Адрес сервера'), findsOneWidget);
    expect(find.text('Токен'), findsOneWidget);
    // Переключатель профиля локальной базы.
    expect(find.text('Общий'), findsOneWidget);
    expect(find.text('Свой'), findsOneWidget);
    expect(find.text('Войти'), findsOneWidget);
  });
}
