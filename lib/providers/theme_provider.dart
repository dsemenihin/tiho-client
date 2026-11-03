import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kThemeKey = 'dark_theme';

class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    // Асинхронная загрузка из prefs — обновит state после.
    _load();
    return ThemeMode.light;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dark = prefs.getBool(_kThemeKey) ?? false;
      state = dark ? ThemeMode.dark : ThemeMode.light;
    } catch (_) {}
  }

  Future<void> setDark(bool dark) async {
    state = dark ? ThemeMode.dark : ThemeMode.light;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kThemeKey, dark);
    } catch (_) {}
  }

  Future<void> toggle() async {
    await setDark(state != ThemeMode.dark);
  }

  bool get isDark => state == ThemeMode.dark;
}

final themeProvider =
    NotifierProvider<ThemeNotifier, ThemeMode>(ThemeNotifier.new);
