import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Метаданные превью ссылки (то, что показываем в карточке).
class LinkPreview {
  const LinkPreview({
    required this.url,
    this.title,
    this.description,
    this.imagePath,
    this.siteName,
  });

  /// Исходный URL (после редиректов — итоговый).
  final String url;
  final String? title;
  final String? description;

  /// Путь к локально сохранённой картинке (og:image), если удалось скачать.
  final String? imagePath;
  final String? siteName;

  Map<String, dynamic> toJson() => {
    'url': url,
    'title': title,
    'description': description,
    'imagePath': imagePath,
    'siteName': siteName,
  };

  static LinkPreview? fromJson(Map<String, dynamic> j) {
    final url = j['url'];
    if (url is! String || url.isEmpty) return null;
    return LinkPreview(
      url: url,
      title: j['title'] as String?,
      description: j['description'] as String?,
      imagePath: j['imagePath'] as String?,
      siteName: j['siteName'] as String?,
    );
  }
}

/// Локальное хранилище превью ссылок:
/// - белый список доменов (превью грузим только для них);
/// - бессрочный кэш метаданных по URL.
///
/// Куки для TestCookie здесь НЕ хранятся — они живут в памяти процесса
/// (см. `LinkPreviewService`). Перспектива: перенести их в
/// `flutter_secure_storage`, чтобы TestCookie переживал перезапуск клиента.
class LinkPreviewStore {
  LinkPreviewStore(this._prefs);

  final SharedPreferences _prefs;

  static const _kDomains = 'link_preview_domains';
  static const _kCache = 'link_preview_cache';
  static const _kAllowAll = 'link_preview_allow_all';

  // ---------- Белый список доменов ----------

  /// Домены в нормализованном виде (нижний регистр, без схемы и пути).
  List<String> domains() {
    final raw = _prefs.getStringList(_kDomains) ?? const <String>[];
    return raw.map(normalizeDomain).where((d) => d.isNotEmpty).toList();
  }

  /// Приводит домен к виду `example.com`: без схемы, пути, порта и `www.`.
  static String normalizeDomain(String input) {
    var s = input.trim().toLowerCase();
    if (s.isEmpty) return '';
    // Отрезаем схему, если передали целый URL.
    final schemeIdx = s.indexOf('://');
    if (schemeIdx >= 0) s = s.substring(schemeIdx + 3);
    // Отрезаем путь/параметры/якорь.
    for (final sep in ['/', '?', '#']) {
      final i = s.indexOf(sep);
      if (i >= 0) s = s.substring(0, i);
    }
    // Отрезаем порт.
    final colon = s.indexOf(':');
    if (colon >= 0) s = s.substring(0, colon);
    // Отрезаем учётные данные (user:pass@host).
    final at = s.lastIndexOf('@');
    if (at >= 0) s = s.substring(at + 1);
    if (s.startsWith('www.')) s = s.substring(4);
    return s;
  }

  /// Режим «разрешить все домены» (переключатель в настройках).
  /// По умолчанию выключен: превью грузим только для доменов из списка.
  bool get allowAll => _prefs.getBool(_kAllowAll) ?? false;

  /// Включает/выключает режим «разрешить все домены».
  Future<void> setAllowAll(bool value) async {
    await _prefs.setBool(_kAllowAll, value);
  }

  /// Проверяет, разрешён ли домен: точное совпадение или поддомен.
  /// `m.example.com` разрешён, если в списке есть `example.com`.
  /// Если включён режим «разрешить все домены» — разрешено всё.
  bool isAllowed(String host) {
    final h = normalizeDomain(host);
    if (h.isEmpty) return false;
    if (allowAll) return true;
    for (final d in domains()) {
      if (h == d || h.endsWith('.$d')) return true;
    }
    return false;
  }

  /// Добавляет домен в белый список. Возвращает true, если список изменился.
  Future<bool> addDomain(String input) async {
    final d = normalizeDomain(input);
    if (d.isEmpty) return false;
    final list = domains();
    if (list.contains(d)) return false;
    list.add(d);
    await _prefs.setStringList(_kDomains, list);
    return true;
  }

  /// Удаляет домен из белого списка.
  Future<void> removeDomain(String input) async {
    final d = normalizeDomain(input);
    final list = domains()..remove(d);
    await _prefs.setStringList(_kDomains, list);
  }

  // ---------- Кэш метаданных ----------

  Map<String, dynamic> _readCache() {
    final raw = _prefs.getString(_kCache);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // Битый кэш — начинаем заново.
    }
    return {};
  }

  /// Возвращает закэшированное превью по URL (или null).
  LinkPreview? get(String url) {
    final entry = _readCache()[url];
    if (entry is Map<String, dynamic>) return LinkPreview.fromJson(entry);
    return null;
  }

  /// Сохраняет превью в кэш (бессрочно).
  Future<void> put(LinkPreview preview) async {
    final cache = _readCache();
    cache[preview.url] = preview.toJson();
    await _prefs.setString(_kCache, jsonEncode(cache));
  }

  /// Удаляет из кэша одну запись по URL.
  /// Возвращает путь к картинке (если был) — файл удаляет вызывающий код.
  Future<String?> removePreview(String url) async {
    final cache = _readCache();
    final entry = cache.remove(url);
    if (entry == null) return null;
    await _prefs.setString(_kCache, jsonEncode(cache));
    if (entry is Map<String, dynamic>) {
      return entry['imagePath'] as String?;
    }
    return null;
  }

  /// Полностью очищает кэш метаданных (картинки удаляет вызывающий код).
  Future<void> clearCache() async {
    await _prefs.remove(_kCache);
  }

  /// Все записи кэша (нужно для удаления файлов картинок).
  List<LinkPreview> allCached() {
    final cache = _readCache();
    final out = <LinkPreview>[];
    for (final v in cache.values) {
      if (v is Map<String, dynamic>) {
        final p = LinkPreview.fromJson(v);
        if (p != null) out.add(p);
      }
    }
    return out;
  }
}
