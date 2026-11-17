import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'link_preview_store.dart';

/// Сервис загрузки превью ссылок.
///
/// Принципы:
/// - ходим только по доменам из белого списка (проверяется каждый хост
///   в цепочке редиректов);
/// - представляемся как `TelegramBot (like TwitterBot)` — многие сайты
///   отдают ботам лёгкую страницу с готовыми OG-тегами;
/// - читаем только начало ответа (до `</head>` или 16 KB), тело не качаем;
/// - куки держим в памяти процесса (TestCookie проходим один раз за сессию).
///   Перспектива: перенести в `flutter_secure_storage`, чтобы куки
///   переживали перезапуск клиента.
class LinkPreviewService {
  LinkPreviewService(this._store);

  final LinkPreviewStore _store;

  /// UA как у Telegram — сайты отдают ботам упрощённую OG-разметку.
  static const _userAgent = 'TelegramBot (like TwitterBot)';

  /// Сколько байт максимум читаем из ответа (страховка от бесконечных страниц).
  static const _maxBytes = 512 * 1024;

  /// Сколько байт читаем для поиска OG-тегов (они всегда в <head>).
  static const _headBytes = 16 * 1024;

  static const _maxRedirects = 4;
  static const _timeout = Duration(seconds: 8);

  /// Куки по хостам: host -> {name: value}. Живут только в памяти.
  final Map<String, Map<String, String>> _cookies = {};

  /// In-memory кэш на сессию, чтобы не читать диск на каждый скролл.
  final Map<String, LinkPreview?> _memory = {};

  /// Очередь запросов: не более одного запроса на хост одновременно.
  final Map<String, Completer<void>> _hostLocks = {};

  /// Возвращает превью для URL или null, если домен не разрешён / не удалось.
  Future<LinkPreview?> fetch(String url) async {
    if (_memory.containsKey(url)) return _memory[url];

    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      _memory[url] = null;
      return null;
    }
    // Разрешаем только http/https.
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      _memory[url] = null;
      return null;
    }
    // Домен должен быть в белом списке.
    if (!_store.isAllowed(uri.host)) {
      _memory[url] = null;
      return null;
    }

    // Сначала смотрим бессрочный кэш на диске.
    final cached = _store.get(url);
    if (cached != null) {
      _memory[url] = cached;
      return cached;
    }

    final preview = await _load(url, uri);
    _memory[url] = preview;
    if (preview != null) await _store.put(preview);
    return preview;
  }

  /// Загружает страницу и разбирает OG-теги.
  Future<LinkPreview?> _load(String url, Uri uri) async {
    try {
      final html = await _getHtml(uri);
      if (html == null) return null;

      final title = _meta(html, 'og:title') ?? _titleTag(html);
      final description =
          _meta(html, 'og:description') ?? _meta(html, 'description');
      final siteName = _meta(html, 'og:site_name');
      final imageUrl = _meta(html, 'og:image');

      // Картинку качаем отдельно; CDN-хосты не проверяем по белому списку —
      // доверяем контенту сайта.
      String? imagePath;
      if (imageUrl != null && imageUrl.isNotEmpty) {
        final abs = _resolveUrl(uri, imageUrl);
        if (abs != null) imagePath = await _downloadImage(abs);
      }

      // Если вообще ничего не нашли — превью не показываем.
      if ((title == null || title.isEmpty) &&
          (description == null || description.isEmpty) &&
          imagePath == null) {
        return null;
      }

      return LinkPreview(
        url: url,
        title: title,
        description: description,
        imagePath: imagePath,
        siteName: siteName,
      );
    } catch (_) {
      return null;
    }
  }

  /// GET страницы с ручной обработкой редиректов и кук.
  /// Возвращает начало HTML (до </head> или 16 KB) или null.
  Future<String?> _getHtml(Uri start) async {
    var current = start;
    final client = http.Client();

    try {
      for (var hop = 0; hop <= _maxRedirects; hop++) {
        // Каждый хост в цепочке должен быть разрешён.
        if (!_store.isAllowed(current.host)) return null;

        // Ждём, пока освободится хост (не более 1 запроса на хост).
        await _acquireHost(current.host);
        http.StreamedResponse resp;
        try {
          resp = await _send(client, current);
        } finally {
          _releaseHost(current.host);
        }

        // Сохраняем куки из ответа (нужно для TestCookie).
        _storeCookies(current.host, resp.headers['set-cookie']);

        // Редирект — идём на следующий адрес.
        if (_isRedirect(resp.statusCode)) {
          final loc = resp.headers['location'];
          await resp.stream.drain<void>();
          if (loc == null) return null;
          final next = _resolveUrl(current, loc);
          if (next == null) return null;
          current = next;
          continue;
        }

        // 403/503 — возможно, TestCookie: повторяем один раз с куками.
        if ((resp.statusCode == 403 || resp.statusCode == 503) &&
            _cookies.containsKey(current.host)) {
          await resp.stream.drain<void>();
          final retry = await _send(client, current);
          _storeCookies(current.host, retry.headers['set-cookie']);
          if (retry.statusCode >= 200 && retry.statusCode < 300) {
            return await _readHead(retry);
          }
          await retry.stream.drain<void>();
          return null;
        }

        if (resp.statusCode < 200 || resp.statusCode >= 300) {
          await resp.stream.drain<void>();
          return null;
        }

        return await _readHead(resp);
      }
      return null;
    } finally {
      client.close();
    }
  }

  /// Отправляет запрос с нужными заголовками и куками хоста.
  Future<http.StreamedResponse> _send(http.Client client, Uri uri) {
    final req = http.Request('GET', uri)
      ..followRedirects = false
      ..headers['User-Agent'] = _userAgent
      ..headers['Accept'] = 'text/html,application/xhtml+xml'
      ..headers['Accept-Language'] = 'ru,en;q=0.9';
    final jar = _cookies[uri.host];
    if (jar != null && jar.isNotEmpty) {
      req.headers['Cookie'] = jar.entries
          .map((e) => '${e.key}=${e.value}')
          .join('; ');
    }
    return client.send(req).timeout(_timeout);
  }

  /// Читает начало ответа: до `</head>` или 16 KB, но не более 512 KB.
  Future<String> _readHead(http.StreamedResponse resp) async {
    final buf = <int>[];
    await for (final chunk in resp.stream) {
      buf.addAll(chunk);
      if (buf.length >= _maxBytes) break;
      // Как только нашли </head> — дальше не читаем.
      if (buf.length >= _headBytes) break;
      final s = latin1.decode(buf).toLowerCase();
      if (s.contains('</head>')) break;
    }
    return _decodeHtml(buf, resp.headers['content-type']);
  }

  /// Декодирует HTML с учётом кодировки страницы.
  ///
  /// Порядок: charset из `Content-Type` → `<meta charset>` / `<meta http-equiv>`
  /// в первых байтах → UTF-8. Многие русские сайты (vkvideo.ru, старые
  /// движки) отдают windows-1251, и без этого получаются «кракозябры».
  String _decodeHtml(List<int> bytes, String? contentType) {
    var charset = _charsetFromContentType(contentType);
    if (charset == null) {
      // Смотрим только ASCII-часть: теги в начале файла всегда однобайтовые.
      final head = latin1.decode(
        bytes.length > 4096 ? bytes.sublist(0, 4096) : bytes,
      );
      final m = RegExp(
        r'''charset\s*=\s*["']?([\w-]+)''',
        caseSensitive: false,
      ).firstMatch(head);
      charset = m?.group(1)?.toLowerCase();
    }

    switch (charset) {
      case 'windows-1251':
      case 'cp1251':
      case 'win-1251':
        return _decodeWindows1251(bytes);
      case 'koi8-r':
        return _decodeKoi8r(bytes);
      case 'iso-8859-1':
      case 'latin1':
        return latin1.decode(bytes);
      default:
        // UTF-8 (в т.ч. неизвестная кодировка — пробуем UTF-8).
        return utf8.decode(bytes, allowMalformed: true);
    }
  }

  /// Достаёт charset из заголовка `Content-Type`.
  String? _charsetFromContentType(String? contentType) {
    if (contentType == null) return null;
    final m = RegExp(
      r'''charset\s*=\s*["']?([\w-]+)''',
      caseSensitive: false,
    ).firstMatch(contentType);
    return m?.group(1)?.toLowerCase();
  }

  /// Декодирует windows-1251 вручную (в Dart нет встроенного кодека).
  ///
  /// Байты 0x00–0x7F совпадают с ASCII; 0xC0–0xFF — буквы А–я по порядку;
  /// остальное берём из таблицы спецсимволов.
  String _decodeWindows1251(List<int> bytes) {
    final sb = StringBuffer();
    for (final b in bytes) {
      if (b < 0x80) {
        sb.writeCharCode(b);
      } else if (b >= 0xC0) {
        // 0xC0 = 'А' (U+0410), 0xFF = 'я' (U+044F).
        sb.writeCharCode(0x0410 + (b - 0xC0));
      } else {
        sb.write(_cp1251High[b - 0x80]);
      }
    }
    return sb.toString();
  }

  /// Декодирует KOI8-R (используется на некоторых старых сайтах).
  String _decodeKoi8r(List<int> bytes) {
    final sb = StringBuffer();
    for (final b in bytes) {
      if (b < 0x80) {
        sb.writeCharCode(b);
      } else {
        sb.write(_koi8rHigh[b - 0x80]);
      }
    }
    return sb.toString();
  }

  /// Таблица windows-1251 для байтов 0x80–0xBF.
  static const List<String> _cp1251High = [
    'Ђ', 'Ѓ', '‚', 'ѓ', '„', '…', '†', '‡', // 80–87
    '€', '‰', 'Љ', '‹', 'Њ', 'Ќ', 'Ћ', 'Џ', // 88–8F
    'ђ', '‘', '’', '“', '”', '•', '–', '—', // 90–97
    '\u0098', '™', 'љ', '›', 'њ', 'ќ', 'ћ', 'џ', // 98–9F
    '\u00A0', 'Ў', 'ў', 'Ј', '¤', 'Ґ', '¦', '§', // A0–A7
    'Ё', '©', 'Є', '«', '¬', '\u00AD', '®', 'Ї', // A8–AF
    '°', '±', 'І', 'і', 'ґ', 'µ', '¶', '·', // B0–B7
    'ё', '№', 'є', '»', 'ј', 'Ѕ', 'ѕ', 'ї', // B8–BF
  ];

  /// Таблица KOI8-R для байтов 0x80–0xFF.
  static const List<String> _koi8rHigh = [
    '─', '│', '┌', '┐', '└', '┘', '├', '┤', // 80–87
    '┬', '┴', '┼', '▀', '▄', '█', '▌', '▐', // 88–8F
    '░', '▒', '▓', '⌠', '■', '∙', '√', '≈', // 90–97
    '≤', '≥', ' ', '⌡', '°', '²', '·', '÷', // 98–9F
    '═', '║', '╒', 'ё', '╓', '╔', '╕', '╖', // A0–A7
    '╗', '╘', '╙', '╚', '╛', '╜', '╝', '╞', // A8–AF
    '╟', '╠', '╡', 'Ё', '╢', '╣', '╤', '╥', // B0–B7
    '╦', '╧', '╨', '╩', '╪', '╫', '╬', '©', // B8–BF
    'ю', 'а', 'б', 'ц', 'д', 'е', 'ф', 'г', // C0–C7
    'х', 'и', 'й', 'к', 'л', 'м', 'н', 'о', // C8–CF
    'п', 'я', 'р', 'с', 'т', 'у', 'ж', 'в', // D0–D7
    'ь', 'ы', 'з', 'ш', 'э', 'щ', 'ч', 'ъ', // D8–DF
    'Ю', 'А', 'Б', 'Ц', 'Д', 'Е', 'Ф', 'Г', // E0–E7
    'Х', 'И', 'Й', 'К', 'Л', 'М', 'Н', 'О', // E8–EF
    'П', 'Я', 'Р', 'С', 'Т', 'У', 'Ж', 'В', // F0–F7
    'Ь', 'Ы', 'З', 'Ш', 'Э', 'Щ', 'Ч', 'Ъ', // F8–FF
  ];

  /// Скачивает og:image в локальный файл. Возвращает путь или null.
  Future<String?> _downloadImage(Uri imageUri) async {
    if (imageUri.scheme != 'http' && imageUri.scheme != 'https') return null;
    try {
      final client = http.Client();
      try {
        final req = http.Request('GET', imageUri)
          ..followRedirects = true
          ..headers['User-Agent'] = _userAgent;
        final resp = await client.send(req).timeout(_timeout);
        if (resp.statusCode < 200 || resp.statusCode >= 300) return null;

        final bytes = <int>[];
        await for (final chunk in resp.stream) {
          bytes.addAll(chunk);
          if (bytes.length >= _maxBytes) break;
        }
        if (bytes.isEmpty) return null;

        final dir = await _previewDir();
        final name = sha1.convert(utf8.encode(imageUri.toString())).toString();
        final file = File(p.join(dir.path, '$name.img'));
        await file.writeAsBytes(bytes, flush: true);
        return file.path;
      } finally {
        client.close();
      }
    } catch (_) {
      return null;
    }
  }

  /// Каталог для картинок превью.
  Future<Directory> _previewDir() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, 'link_previews'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// Забывает превью по URL: сбрасывает in-memory кэш и запись на диске.
  /// Возвращает путь к картинке (если был) — файл удаляет вызывающий код.
  Future<String?> forget(String url) async {
    _memory.remove(url);
    return _store.removePreview(url);
  }

  /// Удаляет один файл картинки превью (по пути из `LinkPreview.imagePath`).
  Future<void> removeImage(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // Не критично: файл удалится при полной очистке кэша.
    }
  }

  /// Удаляет все скачанные картинки превью.
  Future<void> clearImages() async {
    _memory.clear();
    try {
      final dir = await _previewDir();
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {
      // Не критично: файлы удалятся при следующей очистке.
    }
  }

  // ---------- Вспомогательное ----------

  bool _isRedirect(int code) =>
      code == 301 || code == 302 || code == 303 || code == 307 || code == 308;

  /// Разбирает Set-Cookie и складывает пары name=value в jar хоста.
  void _storeCookies(String host, String? setCookie) {
    if (setCookie == null || setCookie.isEmpty) return;
    final jar = _cookies.putIfAbsent(host, () => {});
    // Несколько кук могут прийти через запятую (упрощённо режем по ';').
    for (final part in setCookie.split(',')) {
      final pair = part.split(';').first.trim();
      final eq = pair.indexOf('=');
      if (eq <= 0) continue;
      final name = pair.substring(0, eq).trim();
      final value = pair.substring(eq + 1).trim();
      if (name.isEmpty) continue;
      jar[name] = value;
    }
  }

  /// Собирает абсолютный URL из базового и относительного.
  Uri? _resolveUrl(Uri base, String ref) {
    try {
      return base.resolve(ref.trim());
    } catch (_) {
      return null;
    }
  }

  /// Достаёт содержимое `<meta property="og:xxx" content="...">`.
  String? _meta(String html, String key) {
    // Ищем meta с property=key (порядок атрибутов может быть любым).
    final re = RegExp(
      '<meta\\s+[^>]*?(?:property|name)\\s*=\\s*["\']'
      '${RegExp.escape(key)}'
      '["\'][^>]*>',
      caseSensitive: false,
    );
    final m = re.firstMatch(html);
    if (m == null) return null;
    final tag = m.group(0)!;
    final contentRe = RegExp(
      'content\\s*=\\s*["\']([^"\']*)["\']',
      caseSensitive: false,
    );
    final c = contentRe.firstMatch(tag);
    return c == null ? null : _decodeEntities(c.group(1)!.trim());
  }

  /// Достаёт `<title>...</title>`.
  String? _titleTag(String html) {
    final m = RegExp(
      r'<title[^>]*>([\s\S]*?)</title>',
      caseSensitive: false,
    ).firstMatch(html);
    return m == null ? null : _decodeEntities(m.group(1)!.trim());
  }

  /// Раскодирует базовые HTML-сущности.
  String _decodeEntities(String s) {
    return s
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&nbsp;', ' ');
  }

  /// Захватывает «замок» хоста: не более одного запроса на хост одновременно.
  Future<void> _acquireHost(String host) async {
    final prev = _hostLocks[host];
    final completer = Completer<void>();
    _hostLocks[host] = completer;
    if (prev != null) await prev.future;
  }

  /// Освобождает «замок» хоста.
  void _releaseHost(String host) {
    final f = _hostLocks.remove(host);
    if (f != null && !f.isCompleted) f.complete();
  }
}
