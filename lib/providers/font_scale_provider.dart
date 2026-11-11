import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kFontScaleKey = 'font_scale';

enum FontScale { small, medium, large }

extension FontScaleX on FontScale {
  double get factor {
    switch (this) {
      case FontScale.small:
        return 0.85;
      case FontScale.medium:
        return 1.0;
      case FontScale.large:
        return 1.15;
    }
  }

  String get label {
    switch (this) {
      case FontScale.small:
        return 'Мелкий';
      case FontScale.medium:
        return 'Обычный';
      case FontScale.large:
        return 'Крупный';
    }
  }
}

class FontScaleNotifier extends Notifier<FontScale> {
  @override
  FontScale build() {
    _load();
    return FontScale.medium;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString(_kFontScaleKey);
      if (name != null) {
        state = FontScale.values.firstWhere(
          (e) => e.name == name,
          orElse: () => FontScale.medium,
        );
      }
    } catch (_) {}
  }

  Future<void> set(FontScale scale) async {
    state = scale;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kFontScaleKey, scale.name);
    } catch (_) {}
  }
}

final fontScaleProvider =
    NotifierProvider<FontScaleNotifier, FontScale>(FontScaleNotifier.new);
