import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kSmileysKey = 'smileys_enabled';

/// Включена ли автозамена текстовых смайлов на эмодзи при отправке
/// (переключатель в настройках). По умолчанию включена.
class SmileysEnabledNotifier extends Notifier<bool> {
  @override
  bool build() {
    // Асинхронная загрузка из prefs — обновит state после.
    _load();
    return true;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = prefs.getBool(_kSmileysKey) ?? true;
    } catch (_) {}
  }

  Future<void> set(bool enabled) async {
    state = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kSmileysKey, enabled);
    } catch (_) {}
  }
}

final smileysEnabledProvider = NotifierProvider<SmileysEnabledNotifier, bool>(
  SmileysEnabledNotifier.new,
);
