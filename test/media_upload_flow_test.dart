import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:messenger_client/services/media_service.dart';

/// Мини-сервер с логикой дедупа как у настоящего (`internal/media/http.go`):
/// тот же blob_id + тот же blob_sha256 → 200 (dedup), тот же blob_id + другой
/// шифротекст → 409, неизвестный id → запись и 200.
class _FakeMediaServer {
  _FakeMediaServer._(this._server) {
    _server.listen(_handle);
  }

  final HttpServer _server;

  /// blob_id → sha256 шифротекста.
  final Map<String, String> blobs = <String, String>{};
  int posts = 0;
  int heads = 0;

  String get baseUrl => 'http://127.0.0.1:${_server.port}';

  static Future<_FakeMediaServer> start() async => _FakeMediaServer._(
    await HttpServer.bind(InternetAddress.loopbackIPv4, 0),
  );

  Future<void> close() => _server.close(force: true);

  Future<void> _handle(HttpRequest req) async {
    try {
      final segments = req.uri.pathSegments;
      final id = segments.length > 1 ? segments[1] : '';
      if (req.method == 'HEAD') {
        heads++;
        req.response.statusCode = blobs.containsKey(id) ? 200 : 404;
        await req.response.close();
        return;
      }
      if (req.method == 'POST' && req.uri.path == '/media') {
        posts++;
        await req.fold<List<int>>(<int>[], (a, b) => a..addAll(b));
        final blobId = req.uri.queryParameters['sha256'] ?? '';
        final blobSha = req.uri.queryParameters['blob_sha256'] ?? '';
        if (blobId.isEmpty || blobSha.isEmpty) {
          req.response.statusCode = 400;
        } else if (!blobs.containsKey(blobId)) {
          blobs[blobId] = blobSha;
          req.response.statusCode = 200;
        } else if (blobs[blobId] == blobSha) {
          req.response.statusCode = 200; // дедуп: тот же шифротекст
        } else {
          req.response.statusCode = 409; // конфликт версий
        }
        await req.response.close();
        return;
      }
      req.response.statusCode = 404;
      await req.response.close();
    } catch (_) {
      // Клиент мог закрыть соединение — тест из-за этого падать не должен.
    }
  }
}

// Регрессия: повторная отправка того же фото не должна давать «не удалось
// загрузить файл» (сервер отвечал 409 на другой шифротекст при том же sha).
void main() {
  late Directory tmp;
  late _FakeMediaServer server;
  late File file;

  setUp(() async {
    MediaService.uploadCache.clear();
    tmp = await Directory.systemTemp.createTemp('media_upload_flow_test');
    file = File('${tmp.path}/photo.jpg');
    await file.writeAsBytes(List.generate(2048, (i) => (i * 13) % 256));
    server = await _FakeMediaServer.start();
  });

  tearDown(() async {
    MediaService.uploadCache.clear();
    await server.close();
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  test('повторная отправка того же фото: успех без второй загрузки', () async {
    final first = await MediaService(
      token: 't',
      baseUrl: server.baseUrl,
    ).uploadEncrypted(file: file, mime: 'image/jpeg', filename: 'a.jpg');
    expect(first, isNotNull);
    expect(server.posts, 1);
    expect(server.blobs.length, 1);

    // Новый экземпляр сервиса (как при отправке из другого чата).
    final second = await MediaService(
      token: 't',
      baseUrl: server.baseUrl,
    ).uploadEncrypted(file: file, mime: 'image/jpeg', filename: 'a.jpg');
    expect(second, isNotNull);
    expect(second!['blob_id'], first!['blob_id']);
    expect(second['key'], first['key']);
    expect(second['nonce'], first['nonce']);
    // Blob жив — повторной загрузки (POST) не было, был только HEAD.
    expect(server.posts, 1);
    expect(server.heads, greaterThanOrEqualTo(1));
  });

  test('blob истёк (HEAD 404) — перезаливка с прежним ключом', () async {
    final svc = MediaService(token: 't', baseUrl: server.baseUrl);
    final first = await svc.uploadEncrypted(file: file, mime: 'image/jpeg');
    expect(first, isNotNull);

    server.blobs.clear(); // janitor удалил blob по TTL

    final again = await svc.uploadEncrypted(file: file, mime: 'image/jpeg');
    expect(again, isNotNull);
    expect(again!['blob_id'], first!['blob_id']);
    expect(again['key'], first['key']);
    expect(again['nonce'], first['nonce']);
    expect(server.posts, 2);
  });

  test('чужой blob по тому же sha (409) — копия под производным id', () async {
    final sha = sha256.convert(await file.readAsBytes()).toString();
    server.blobs[sha] = 'deadbeef'; // по этому sha уже лежит чужое шифрование

    final media = await MediaService(
      token: 't',
      baseUrl: server.baseUrl,
    ).uploadEncrypted(file: file, mime: 'image/jpeg');
    expect(media, isNotNull);
    expect(media!['blob_id'], isNot(sha));
    expect(media['blob_id'], deriveBlobId(sha, media['nonce'] as String));
    expect(server.posts, 2); // 409 → повтор под производным id → 200
  });
}
