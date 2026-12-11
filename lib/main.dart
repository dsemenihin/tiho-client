import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:libsignal/libsignal.dart';
import 'package:window_manager/window_manager.dart';

import 'providers/auth_provider.dart';
import 'providers/font_scale_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/chat_list_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/login_screen.dart';
import 'screens/superseded_screen.dart';

import 'widgets/in_app_banner.dart';
import 'window_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Инициализация libsignal (Signal Protocol) — до любого шифрования.
  // Повторные вызовы безопасны (no-op).
  await LibSignal.init();

  final window = WindowManager.instance.getCurrent();
  if (window != null) {
    final saved = await WindowStateManager.getSavedState();
    // Размер восстанавливаем как клиентскую область (setSize), позицию — как
    // frame-координаты окна. Асимметрия важна: см. комментарий в window_state.dart.
    window.setSize(saved.size.toNative(), false);
    final state = WindowStateManager(window);
    state.attach();
    // Позиция и maximize применяются только к показанному окну.
    unawaited(
      state.applyAfterShown(
        position: saved.position,
        maximized: saved.maximized,
      ),
    );
  }

  runApp(const ProviderScope(child: MessengerApp()));
}

class MessengerApp extends ConsumerWidget {
  const MessengerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final themeMode = ref.watch(themeProvider);
    final fontScale = ref.watch(fontScaleProvider);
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
      // Ключ нужен, чтобы показывать баннер в Overlay поверх всех роутов.
      navigatorKey: navigatorKey,
      // Наблюдатель роутов: ChatScreen по нему понимает, виден он или перекрыт.
      navigatorObservers: [routeObserver],
      themeMode: themeMode,
      theme: _lightTheme(),
      darkTheme: _darkTheme(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(fontScale.factor)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const _Root(),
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

class _Root extends ConsumerWidget {
  const _Root();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    // Баннер рисуем в Overlay навигатора: `_Root` — это `home` MaterialApp,
    // а ChatScreen открывается через Navigator.push и перекрывает его целиком.
    // Поэтому Stack внутри `_Root` баннер поверх чата показать не может.
    ref.listen<BannerData?>(notificationProvider, (prev, next) {
      _BannerOverlay.instance.show(next);
    });

    return auth.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => const LoginScreen(),
      data: (state) => switch (state) {
        AuthAuthenticated() => const ChatListScreen(),
        AuthUnauthenticated() => const LoginScreen(),
        AuthSuperseded() => const SupersededScreen(),
      },
    );
  }
}

/// Показывает баннер в Overlay навигатора (поверх всех роутов).
class _BannerOverlay {
  _BannerOverlay._();

  static final _BannerOverlay instance = _BannerOverlay._();

  OverlayEntry? _entry;

  /// Актуальные данные баннера. `OverlayEntry.builder` замыкает это поле,
  /// поэтому при обновлении баннера (например, когда из БД подтянулось
  /// название группы) достаточно поменять `_data` и вызвать `markNeedsBuild`.
  BannerData? _data;

  void show(BannerData? data) {
    final overlay = navigatorKey.currentState?.overlay;
    if (overlay == null) return;

    // Баннер скрыли (таймер или тап) — убираем запись из Overlay.
    if (data == null) {
      _entry?.remove();
      _entry = null;
      _data = null;
      return;
    }

    // Баннер уже висит — обновляем данные и перестраиваем содержимое.
    if (_entry != null) {
      _data = data;
      _entry!.markNeedsBuild();
      return;
    }

    _data = data;
    _entry = OverlayEntry(
      builder: (_) {
        // Берём актуальные данные из поля, а не из замыкания: баннер может
        // обновиться (название группы из БД) уже после первого показа.
        final d = _data;
        if (d == null) return const SizedBox.shrink();
        return Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: InAppBanner(
              data: d,
              onTap: () {
                // Открываем чат поверх текущего экрана и скрываем баннер.
                _BannerOverlay.instance.show(null);
                navigatorKey.currentState?.push(
                  MaterialPageRoute<void>(
                    builder: (_) => ChatScreen(
                      chatId: d.chatId,
                      // Участники из баннера: для группы шапка покажет
                      // название и число участников.
                      membersJson: d.membersJson,
                      // Для личного чата — сразу имя собеседника в шапке.
                      opponentId: d.groupName == null ? d.from : null,
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
    overlay.insert(_entry!);
  }
}
