import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const String _kHttpBase = String.fromEnvironment(
  'HTTP_URL',
  defaultValue: 'http://127.0.0.1:8080',
);

/// Ключ шифрования медиафайла (гибридная схема, модуль 4).
///
/// Генерируется случайно на отправителе, шифрует файл через AES-GCM.
/// Передаётся получателю ВНУТРИ E2E-сообщения (в `media` map), сервер
/// его никогда не видит. `key` и `nonce` — base64.
class MediaKey {
  const MediaKey({required this.key, required this.nonce});
  final String key; // base64, 32 байта (AES-256)
  final String nonce; // base64, 12 байт (GCM IV)

  Map<String, dynamic> toJson() => {'key': key, 'nonce': nonce};

  static MediaKey? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final k = json['key'];
    final n = json['nonce'];
    if (k is! String || n is! String || k.isEmpty || n.isEmpty) return null;
    return MediaKey(key: k, nonce: n);
  }
}

/// Результат шифрования файла: шифротекст + ключ для передачи.
class EncryptedMedia {
  const EncryptedMedia({required this.cipherBytes, required this.mediaKey});
  final Uint8List cipherBytes;
  final MediaKey mediaKey;
}

/// Запись кэша отправленных файлов: под каким `blob_id` и с каким ключом
/// файл уже успешно загружался в текущей сессии приложения.
class CachedMediaUpload {
  const CachedMediaUpload({
    required this.blobId,
    required this.mediaKey,
    required this.size,
  });

  final String blobId;
  final MediaKey mediaKey;
  final int size;
}

/// LRU-кэш «уже отправленных файлов» — только в памяти процесса.
///
/// Нужен для дедупа «для себя»: повторная отправка того же файла (в другой
/// чат или в тот же) переиспользует ключ/nonce прошлой отправки. Тогда
/// шифротекст воспроизводится бит-в-бит, и сервер не создаёт вторую копию
/// blob'а. Ключи живут только до перезапуска приложения и на диск не
/// пишутся — на диске они и так есть в `mediaJson` сообщений.
class MediaUploadCache {
  MediaUploadCache({this.capacity = 64});

  /// Сколько последних файлов помним.
  final int capacity;

  // LinkedHashMap хранит порядок вставки: get/put переставляют запись в
  // конец, поэтому первая запись — самая давняя (её и вытесняем).
  final LinkedHashMap<String, CachedMediaUpload> _items =
      LinkedHashMap<String, CachedMediaUpload>();

  int get length => _items.length;

  /// Найти отправку по sha256 оригинала (заодно помечает её «свежей»).
  CachedMediaUpload? get(String sha) {
    final item = _items.remove(sha);
    if (item == null) return null;
    _items[sha] = item;
    return item;
  }

  /// Запомнить отправку; вытесняет самую давнюю запись сверх [capacity].
  void put(String sha, CachedMediaUpload item) {
    _items.remove(sha);
    _items[sha] = item;
    while (_items.length > capacity) {
      _items.remove(_items.keys.first);
    }
  }

  /// Забыть файл (например, blob на сервере заменён чужим шифрованием).
  void remove(String sha) => _items.remove(sha);

  /// Полная очистка (выход из аккаунта).
  void clear() => _items.clear();
}

/// Уникальный `blob_id` для копии, которую нельзя дедуплицировать: по
/// sha оригинала на сервере уже лежит blob, зашифрованный чужим ключом,
/// поэтому грузим копию под производным id (уникальным для шифротекста).
String deriveBlobId(String sha, String nonce) =>
    sha256.convert(utf8.encode('$sha:$nonce')).toString();

class MediaService {
  MediaService({required this.token, String? baseUrl})
    : _base = baseUrl ?? _kHttpBase;

  final String token;

  /// Базовый HTTP-адрес сервера (по умолчанию — из `--dart-define HTTP_URL`).
  /// Параметр нужен тестам, чтобы поднять локальный мок-сервер.
  final String _base;

  // AES-GCM 256 бит: сам генерирует nonce и проверяет MAC (тег).
  static final AesGcm _aesGcm = AesGcm.with256bits();

  /// Кэш отправленных файлов — дедуп «для себя» в рамках процесса.
  ///
  /// Статический: MediaService создаётся заново на каждую отправку, а кэш
  /// должен переживать пересоздание сервиса. Чистится при выходе из аккаунта.
  static final MediaUploadCache uploadCache = MediaUploadCache();

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $token',
      };

  /// SHA-256 файла (hex).
  Future<String> sha256OfFile(File file) async {
    final bytes = await file.readAsBytes();
    return sha256.convert(bytes).toString();
  }

  /// SHA-256 произвольных байт (hex).
  String sha256OfBytes(List<int> bytes) => sha256.convert(bytes).toString();

  /// Зашифровать файл AES-GCM.
  ///
  /// Если передан [reuse] — ключ прошлой отправки того же файла, шифрование
  /// детерминировано: одинаковый plaintext + key + nonce дают одинаковый
  /// шифротекст. Это нужно для серверного дедупа, иначе повторная отправка
  /// того же файла получит 409 (конфликт шифротекста при том же `blob_id`).
  Future<EncryptedMedia> encryptFile(File file, {MediaKey? reuse}) async {
    final plain = await file.readAsBytes();
    final secretKey = reuse == null
        ? await _aesGcm.newSecretKey()
        : SecretKey(base64Decode(reuse.key));
    // При повторе nonce тоже берём прежний — иначе шифротекст не совпадёт.
    final secretBox = await _aesGcm.encrypt(
      plain,
      secretKey: secretKey,
      nonce: reuse == null ? null : base64Decode(reuse.nonce),
    );
    // Склеиваем cipherText + mac в один blob: получателю нужен только он.
    final cipherBytes = Uint8List.fromList([
      ...secretBox.cipherText,
      ...secretBox.mac.bytes,
    ]);
    final keyBytes = await secretKey.extractBytes();
    final mediaKey = MediaKey(
      key: base64Encode(keyBytes),
      nonce: base64Encode(secretBox.nonce),
    );
    return EncryptedMedia(cipherBytes: cipherBytes, mediaKey: mediaKey);
  }

  /// Расшифровать blob (cipherText + mac) ключом из E2E-сообщения.
  ///
  /// Бросает [SecretBoxAuthenticationError], если файл повреждён или ключ
  /// неверный — вызывающий должен показать ошибку, а не «битый» файл.
  Future<Uint8List> decryptBytes(
    List<int> cipherBytes,
    MediaKey mediaKey,
  ) async {
    final keyBytes = base64Decode(mediaKey.key);
    final nonce = base64Decode(mediaKey.nonce);
    // Последние 16 байт — MAC (тег аутентификации GCM).
    const macLen = 16;
    if (cipherBytes.length < macLen) {
      throw const FormatException('cipher too short');
    }
    final cipherText = cipherBytes.sublist(0, cipherBytes.length - macLen);
    final mac = Mac(cipherBytes.sublist(cipherBytes.length - macLen));
    final secretBox = SecretBox(
      cipherText,
      nonce: nonce,
      mac: mac,
    );
    final secretKey = SecretKey(keyBytes);
    final plain = await _aesGcm.decrypt(secretBox, secretKey: secretKey);
    return Uint8List.fromList(plain);
  }

  /// HEAD /media/{sha} — есть ли на сервере.
  Future<bool> exists(String sha) async {
    try {
      final resp = await http.head(
        Uri.parse('$_base/media/$sha'),
        headers: _headers,
      );
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// POST /media/{sha}/touch — reset TTL (только владелец).
  Future<bool> touch(String sha) async {
    try {
      final resp = await http.post(
        Uri.parse('$_base/media/$sha/touch'),
        headers: _headers,
      );
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// POST /media?sha256={blobId}&blob_sha256={blobSha} — upload шифротекста.
  ///
  /// `blobId` — идентификатор blob (sha256 оригинала либо производный id,
  /// если дедуп по оригиналу невозможен), `blobSha` — sha256 тела
  /// (шифротекста), сервер проверяет по нему целостность.
  ///
  /// Возвращает HTTP-статус: 200 — успех (в т.ч. дедуп), 409 — под этим
  /// `blobId` уже лежит blob с другим шифротекстом, 0 — сетевая ошибка.
  Future<int> upload(String blobId, List<int> cipherBytes) async {
    try {
      final blobSha = sha256OfBytes(cipherBytes);
      final resp = await http.post(
        Uri.parse('$_base/media?sha256=$blobId&blob_sha256=$blobSha'),
        headers: {
          ..._headers,
          'Content-Type': 'application/octet-stream',
        },
        body: cipherBytes,
      );
      return resp.statusCode;
    } catch (_) {
      return 0;
    }
  }

  /// Зашифровать файл и загрузить шифротекст на сервер.
  ///
  /// Возвращает `media` map для E2E-сообщения:
  /// `{blob_id, key, nonce, size, mime, filename}` — ключ/nonce уходят
  /// получателю внутри зашифрованного сообщения, сервер их не видит.
  /// null — если загрузка не удалась.
  ///
  /// Дедуп «для себя»: если этот файл уже отправляли в текущей сессии,
  /// переиспользуем прежний ключ и `blob_id`. Тогда сервер либо не тратит
  /// место (обнаруживает тот же шифротекст), либо мы вообще не грузим файл
  /// повторно, если blob ещё жив.
  Future<Map<String, dynamic>?> uploadEncrypted({
    required File file,
    required String mime,
    String? filename,
  }) async {
    final sha = await sha256OfFile(file); // sha256 оригинала — ключ дедупа

    final cached = uploadCache.get(sha);
    if (cached != null) {
      // Blob ещё на сервере — переиспользуем без повторной загрузки.
      if (await exists(cached.blobId)) {
        return _mediaMap(
          blobId: cached.blobId,
          mediaKey: cached.mediaKey,
          size: cached.size,
          mime: mime,
          filename: filename,
        );
      }
      // Blob истёк по TTL — перезаливаем с прежним ключом: шифротекст
      // совпадёт бит-в-бит, сервер запишет тот же blob под тем же id.
      final again = await encryptFile(file, reuse: cached.mediaKey);
      final status = await upload(cached.blobId, again.cipherBytes);
      if (status == 200) {
        uploadCache.put(
          sha,
          CachedMediaUpload(
            blobId: cached.blobId,
            mediaKey: cached.mediaKey,
            size: again.cipherBytes.length,
          ),
        );
        return _mediaMap(
          blobId: cached.blobId,
          mediaKey: cached.mediaKey,
          size: again.cipherBytes.length,
          mime: mime,
          filename: filename,
        );
      }
      // 409 — по этому sha лежит чужое шифрование, кэш неактуален.
      // Прочие ошибки (сеть/5xx) кэш не трогают: blob мог остаться жив.
      if (status != 409) return null;
      uploadCache.remove(sha);
    }

    final enc = await encryptFile(file);
    var blobId = sha;
    var status = await upload(blobId, enc.cipherBytes);
    if (status == 409) {
      // Ключа от чужого blob'а у нас нет (E2E), поэтому грузим копию под
      // производным id — он уникален для этого шифротекста и не конфликтует.
      blobId = deriveBlobId(sha, enc.mediaKey.nonce);
      status = await upload(blobId, enc.cipherBytes);
    }
    if (status != 200) return null;

    uploadCache.put(
      sha,
      CachedMediaUpload(
        blobId: blobId,
        mediaKey: enc.mediaKey,
        size: enc.cipherBytes.length,
      ),
    );
    return _mediaMap(
      blobId: blobId,
      mediaKey: enc.mediaKey,
      size: enc.cipherBytes.length,
      mime: mime,
      filename: filename,
    );
  }

  /// Собрать `media` map для E2E-сообщения.
  Map<String, dynamic> _mediaMap({
    required String blobId,
    required MediaKey mediaKey,
    required int size,
    required String mime,
    String? filename,
  }) => {
    'blob_id': blobId,
    'key': mediaKey.key,
    'nonce': mediaKey.nonce,
    'size': size,
    'mime': mime,
    if (filename != null) 'filename': filename,
  };

  /// GET /media/{blobId} — скачать шифротекст (сырые байты) с сервера.
  Future<Uint8List?> downloadCipher(String blobId) async {
    try {
      final resp = await http.get(
        Uri.parse('$_base/media/$blobId'),
        headers: _headers,
      );
      if (resp.statusCode != 200) return null;
      return resp.bodyBytes;
    } catch (_) {
      return null;
    }
  }

  /// Скачать шифротекст и расшифровать ключом из E2E-сообщения.
  ///
  /// Возвращает открытые байты файла или null при ошибке сети/расшифровки.
  Future<Uint8List?> downloadDecrypted({
    required String blobId,
    required MediaKey mediaKey,
  }) async {
    final cipher = await downloadCipher(blobId);
    if (cipher == null) return null;
    try {
      return await decryptBytes(cipher, mediaKey);
    } catch (_) {
      // Повреждённый файл или неверный ключ — не отдаём «битые» данные.
      return null;
    }
  }

  /// Скачать, расшифровать и сохранить открытый файл локально.
  ///
  /// Если файл уже есть в кэше — возвращает путь без сети. Имя файла —
  /// `blobId + ext` (blobId = sha256 оригинала, стабилен).
  Future<String?> ensureDownloaded({
    required String blobId,
    required MediaKey mediaKey,
    required String chatId,
    required String ext,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final local = File(p.join(dir.path, 'media', chatId, '$blobId$ext'));
    if (await local.exists()) return local.path;
    final plain = await downloadDecrypted(blobId: blobId, mediaKey: mediaKey);
    if (plain == null) return null;
    await local.parent.create(recursive: true);
    await local.writeAsBytes(plain);
    return local.path;
  }
}

/// Расширение по mime.
String extFromMime(String mime) {
  switch (mime) {
    case 'image/jpeg':
      return '.jpg';
    case 'image/png':
      return '.png';
    case 'image/gif':
      return '.gif';
    case 'image/webp':
      return '.webp';
    case 'video/mp4':
      return '.mp4';
    case 'application/pdf':
      return '.pdf';
    default:
      return '.bin';
  }
}

String mimeFromPath(String path) {
  final ext = p.extension(path).toLowerCase();
  switch (ext) {
    case '.jpg':
    case '.jpeg':
      return 'image/jpeg';
    case '.png':
      return 'image/png';
    case '.gif':
      return 'image/gif';
    case '.webp':
      return 'image/webp';
    case '.mp4':
      return 'video/mp4';
    case '.pdf':
      return 'application/pdf';
    default:
      return 'application/octet-stream';
  }
}
