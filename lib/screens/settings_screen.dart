import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final isDark = theme == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки', style: TextStyle(fontSize: 28)),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Тёмная тема', style: TextStyle(fontSize: 28)),
            value: isDark,
            onChanged: (v) => ref.read(themeProvider.notifier).setDark(v),
          ),
        ],
      ),
    );
  }
}
