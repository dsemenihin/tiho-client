import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/chat_list_screen.dart';
import 'screens/login_screen.dart';
import 'window_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final window = WindowManager.instance.getCurrent();
  if (window != null) {
    final size = await WindowStateManager.getSavedSize();
    window.setSize(size.toNative(), false);
    final state = WindowStateManager(window);
    state.attach();
  }

  runApp(const ProviderScope(child: MessengerApp()));
}

class MessengerApp extends ConsumerWidget {
  const MessengerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final themeMode = ref.watch(themeProvider);
    final clientId = switch (auth.value) {
      AuthAuthenticated(:final clientId) => clientId,
      _ => null,
    };
    final title = clientId != null ? 'Messenger — $clientId' : 'Messenger';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final window = WindowManager.instance.getCurrent();
      if (window != null) {
        window.title = title;
      }
    });

    return MaterialApp(
      title: title,
      themeMode: themeMode,
      theme: _lightTheme(),
      darkTheme: _darkTheme(),
      home: const _ScaledTheme(child: _Root()),
    );
  }

  ThemeData _lightTheme() {
    return ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true);
  }

  ThemeData _darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF282E33),
      colorScheme: const ColorScheme.dark(
        surface: Color(0xFF282E33),
        primary: Color(0xFF40E6C5),
      ),
    );
  }
}

/// Применяет удвоение шрифтов внутри MaterialApp, где textTheme уже
/// имеет конкретные fontSize (иначе apply падает на null).
class _ScaledTheme extends StatelessWidget {
  const _ScaledTheme({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(fontSizeFactor: 2.0),
      ),
      child: child,
    );
  }
}

class _Root extends ConsumerWidget {
  const _Root();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    return auth.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => const LoginScreen(),
      data: (state) => switch (state) {
        AuthAuthenticated() => const ChatListScreen(),
        AuthUnauthenticated() => const LoginScreen(),
      },
    );
  }
}
