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

    expect(find.byType(CircularProgressIndicator), findsNothing,
        reason: 'still loading after 3s');
    expect(find.text('Messenger'), findsWidgets);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Войти'), findsOneWidget);
  });
}
