import 'package:flutter_test/flutter_test.dart';
import 'package:messenger_client/services/size_format.dart';

/// Тесты форматирования размера для ссылки на скачивание.
void main() {
  test('до 1 КБ — в байтах', () {
    expect(formatBytes(0), '0 Б');
    expect(formatBytes(1), '1 Б');
    expect(formatBytes(999), '999 Б');
    expect(formatBytes(1023), '1023 Б');
  });

  test('килобайты', () {
    expect(formatBytes(1024), '1 КБ');
    expect(formatBytes(1536), '1,5 КБ');
    expect(formatBytes(1024 * 512), '512 КБ');
  });

  test('мегабайты', () {
    expect(formatBytes(1024 * 1024), '1 МБ');
    expect(formatBytes(1024 * 1024 * 3), '3 МБ');
    expect(formatBytes((1024 * 1024 * 2.4).round()), '2,4 МБ');
    expect(formatBytes(1024 * 1024 * 15), '15 МБ');
  });

  test('гигабайты', () {
    expect(formatBytes(1024 * 1024 * 1024), '1 ГБ');
    expect(formatBytes((1024 * 1024 * 1024 * 1.5).round()), '1,5 ГБ');
  });

  test('отрицательное значение не ломает вид', () {
    expect(formatBytes(-5), '0 Б');
  });
}
