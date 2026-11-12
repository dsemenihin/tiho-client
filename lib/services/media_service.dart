import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const String _kHttpBase = String.fromEnvironment(
  'HTTP_URL',
  defaultValue: 'http://127.0.0.1:8080',
);

class MediaService {
  MediaService({required this.token});
  final String token;

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $token',
      };

  /// SHA-256 файла (hex).
  Future<String> sha256OfFile(File file) async {
    final bytes = await file.readAsBytes();
    return sha256.convert(bytes).toString();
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

  /// POST /media?sha256={sha} — upload (тело — байты).
  Future<bool> upload(String sha, File file) async {
    try {
      final bytes = await file.readAsBytes();
      final resp = await http.post(
        Uri.parse('$_kHttpBase/media?sha256=$sha'),
        headers: {
          ..._headers,
          'Content-Type': 'application/octet-stream',
        },
        body: bytes,
      );
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// GET /media/{sha} — download в локальный файл.
  Future<File?> download(String sha, String chatId, String ext) async {
    try {
      final resp = await http.get(
        Uri.parse('$_kHttpBase/media/$sha'),
        headers: _headers,
      );
      if (resp.statusCode != 200) return null;
      final dir = await getApplicationDocumentsDirectory();
      final mediaDir = Directory(p.join(dir.path, 'media', chatId));
      await mediaDir.create(recursive: true);
      final file = File(p.join(mediaDir.path, '$sha$ext'));
      await file.writeAsBytes(resp.bodyBytes);
      return file;
    } catch (_) {
      return null;
    }
  }

  /// Гарантировать blob на сервере: check → (touch | upload) → download.
  /// Возвращает локальный путь (или null при ошибке).
  Future<String?> ensureUploaded({
    required File file,
    required String chatId,
    required String ext,
  }) async {
    final sha = await sha256OfFile(file);
    final onServer = await exists(sha);
    if (onServer) {
      await touch(sha); // продлить TTL (если владелец)
    } else {
      final ok = await upload(sha, file);
      if (!ok) return null;
    }
    return sha;
  }

  /// Скачать blob, если его нет локально.
  Future<String?> ensureDownloaded({
    required String sha,
    required String chatId,
    required String ext,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final local = File(p.join(dir.path, 'media', chatId, '$sha$ext'));
    if (await local.exists()) return local.path;
    final f = await download(sha, chatId, ext);
    return f?.path;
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
