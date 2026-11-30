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

class MediaService {
  MediaService({required this.token});
  final String token;

  // AES-GCM 256 бит: сам генерирует nonce и проверяет MAC (тег).
  static final AesGcm _aesGcm = AesGcm.with256bits();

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

  /// Зашифровать файл AES-GCM случайным ключом.
  ///
  /// Возвращает шифротекст (cipherText + mac) и ключ/nonce для передачи
  /// получателю внутри E2E-сообщения. Сервер видит только шифротекст.
  Future<EncryptedMedia> encryptFile(File file) async {
    final plain = await file.readAsBytes();
    final secretKey = await _aesGcm.newSecretKey();
    final secretBox = await _aesGcm.encrypt(plain, secretKey: secretKey);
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
        Uri.parse('$_kHttpBase/media/$sha'),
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
        Uri.parse('$_kHttpBase/media/$sha/touch'),
        headers: _headers,
      );
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// POST /media?sha256={sha}&blob_sha256={blobSha} — upload шифротекста.
  ///
  /// `sha` — sha256 ОРИГИНАЛА (ключ дедупа/blob_id), `blobSha` — sha256
  /// тела (шифротекста). Сервер проверяет целостность тела по `blobSha`.
  /// Возвращает true при 200 (в т.ч. дедуп) и false при ошибке/конфликте.
  Future<bool> upload(String sha, List<int> cipherBytes) async {
    try {
      final blobSha = sha256OfBytes(cipherBytes);
      final resp = await http.post(
        Uri.parse('$_kHttpBase/media?sha256=$sha&blob_sha256=$blobSha'),
        headers: {
          ..._headers,
          'Content-Type': 'application/octet-stream',
        },
        body: cipherBytes,
      );
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Зашифровать файл и загрузить шифротекст на сервер.
  ///
  /// Возвращает `media` map для E2E-сообщения:
  /// `{blob_id, key, nonce, size, mime, filename}` — ключ/nonce уходят
  /// получателю внутри зашифрованного сообщения, сервер их не видит.
  /// null — если загрузка не удалась.
  Future<Map<String, dynamic>?> uploadEncrypted({
    required File file,
    required String mime,
    String? filename,
  }) async {
    final enc = await encryptFile(file);
    final blobId = await sha256OfFile(file); // sha256 оригинала — ключ дедупа
    final ok = await upload(blobId, enc.cipherBytes);
    if (!ok) return null;
    return {
      'blob_id': blobId,
      'key': enc.mediaKey.key,
      'nonce': enc.mediaKey.nonce,
      'size': enc.cipherBytes.length,
      'mime': mime,
      if (filename != null) 'filename': filename,
    };
  }

  /// GET /media/{blobId} — скачать шифротекст (сырые байты) с сервера.
  Future<Uint8List?> downloadCipher(String blobId) async {
    try {
      final resp = await http.get(
        Uri.parse('$_kHttpBase/media/$blobId'),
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
    case '.mp4':
      return 'video/mp4';
    case '.pdf':
      return 'application/pdf';
    default:
      return 'application/octet-stream';
  }
}
