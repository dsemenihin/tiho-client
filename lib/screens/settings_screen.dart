import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/font_scale_provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final isDark = theme == ThemeMode.dark;
    final fontScale = ref.watch(fontScaleProvider);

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
          const Divider(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text('Размер шрифта', style: TextStyle(fontSize: 28)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<FontScale>(
              segments: const [
                ButtonSegment(value: FontScale.small, label: Text('Мелкий')),
                ButtonSegment(value: FontScale.medium, label: Text('Обычный')),
                ButtonSegment(value: FontScale.large, label: Text('Крупный')),
              ],
              selected: {fontScale},
              onSelectionChanged: (s) {
                ref.read(fontScaleProvider.notifier).set(s.first);
              },
            ),
          ),
        ],
      ),
    );
  }
}
