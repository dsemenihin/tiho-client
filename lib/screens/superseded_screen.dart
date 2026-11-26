import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';

/// Экран «вы вошли на другом устройстве».
///
/// Сервер держит одно соединение на пользователя: при входе со второго
/// устройства старое закрывается кодом 4409. Автоматически переподключаться
/// нельзя — иначе устройства будут бесконечно выбивать друг друга.
/// Пользователь сам решает: подключиться снова (вытеснив другое устройство)
/// или выйти.
class SupersededScreen extends ConsumerWidget {
  const SupersededScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.devices_other,
                  size: 64,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Вы вошли на другом устройстве',
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Сессия на этом устройстве была завершена, потому что '
                  'выполнен вход с другого устройства. Одновременная работа '
                  'на нескольких устройствах пока не поддерживается.',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () =>
                        ref.read(authProvider.notifier).reconnect(),
                    child: const Text('Подключиться снова'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => ref.read(authProvider.notifier).logout(),
                    child: const Text('Выйти'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
