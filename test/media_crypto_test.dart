import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:messenger_client/services/media_service.dart';

// Тесты ядра шифрования медиа (модуль 4): AES-GCM round-trip без сети.
void main() {
  late Directory tmp;
  late MediaService svc;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('media_crypto_test');
    svc = MediaService(token: 'test-token');
  });

  tearDown(() async {
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  test('encryptFile → decryptBytes возвращает исходные байты', () async {
    final data = Uint8List.fromList(List.generate(1024, (i) => i % 256));
    final file = File('${tmp.path}/sample.bin');
    await file.writeAsBytes(data);

    final enc = await svc.encryptFile(file);
    // Шифротекст длиннее оригинала на 16 байт MAC.
    expect(enc.cipherBytes.length, data.length + 16);
    // Ключ и nonce — непустые base64.
    expect(enc.mediaKey.key, isNotEmpty);
    expect(enc.mediaKey.nonce, isNotEmpty);

    final plain = await svc.decryptBytes(enc.cipherBytes, enc.mediaKey);
    expect(plain, equals(data));
  });

  test('два шифрования одного файла дают разные ключи и шифротексты', () async {
    final file = File('${tmp.path}/same.bin');
    await file.writeAsBytes(Uint8List.fromList([1, 2, 3, 4, 5]));

    final a = await svc.encryptFile(file);
    final b = await svc.encryptFile(file);
    expect(a.mediaKey.key, isNot(equals(b.mediaKey.key)));
    expect(a.mediaKey.nonce, isNot(equals(b.mediaKey.nonce)));
    expect(a.cipherBytes, isNot(equals(b.cipherBytes)));
  });

  test('неверный ключ → расшифровка бросает ошибку', () async {
    final file = File('${tmp.path}/secret.bin');
    await file.writeAsBytes(Uint8List.fromList([9, 8, 7, 6]));

    final enc = await svc.encryptFile(file);
    // Подменяем ключ на другой валидный (32 байта).
    final wrongKey = base64Encode(List<int>.filled(32, 0));
    final wrong = MediaKey(key: wrongKey, nonce: enc.mediaKey.nonce);

    expect(
      () => svc.decryptBytes(enc.cipherBytes, wrong),
      throwsA(anything),
    );
  });

  test('повреждённый шифротекст → ошибка аутентификации', () async {
    final file = File('${tmp.path}/tamper.bin');
    await file.writeAsBytes(Uint8List.fromList([10, 20, 30, 40]));

    final enc = await svc.encryptFile(file);
    final tampered = Uint8List.fromList(enc.cipherBytes);
    tampered[0] ^= 0xFF; // портим первый байт

    expect(
      () => svc.decryptBytes(tampered, enc.mediaKey),
      throwsA(anything),
    );
  });

  test('слишком короткий blob → FormatException', () async {
    final key = MediaKey(
      key: base64Encode(List<int>.filled(32, 1)),
      nonce: base64Encode(List<int>.filled(12, 2)),
    );
    expect(
      () => svc.decryptBytes([1, 2, 3], key),
      throwsA(isA<FormatException>()),
    );
  });

  test('MediaKey.fromJson/toJson — round-trip и отказ на пустых', () {
    const k = MediaKey(key: 'abc', nonce: 'def');
    final back = MediaKey.fromJson(k.toJson());
    expect(back?.key, 'abc');
    expect(back?.nonce, 'def');

    expect(MediaKey.fromJson(null), isNull);
    expect(MediaKey.fromJson({'key': '', 'nonce': 'x'}), isNull);
    expect(MediaKey.fromJson({'key': 'x'}), isNull);
  });

  test('extFromMime / mimeFromPath — базовые соответствия', () {
    expect(extFromMime('image/jpeg'), '.jpg');
    expect(extFromMime('video/mp4'), '.mp4');
    expect(extFromMime('application/unknown'), '.bin');
    expect(mimeFromPath('/a/b/photo.PNG'), 'image/png');
    expect(mimeFromPath('/a/b/file.xyz'), 'application/octet-stream');
  });
}
