import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'providers/auth_provider.dart';
import 'screens/chat_list_screen.dart';
import 'screens/login_screen.dart';
import 'window_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final window = WindowManager.instance.getCurrent();
  if (window == null) {
    runApp(const ProviderScope(child: MessengerApp()));
    return;
  }

  final size = await WindowStateManager.getSavedSize();
  // Нативный API: setSize(размер в nativeapi Size, animate)
  window.setSize(size.toNative(), false);

  final state = WindowStateManager(window);
  state.attach();

  runApp(const ProviderScope(child: MessengerApp()));
}

class MessengerApp extends ConsumerWidget {
  const MessengerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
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
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const _Root(),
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
