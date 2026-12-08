import 'package:flutter_test/flutter_test.dart';
import 'package:messenger_client/services/smiley_map.dart';

/// Тесты автозамены текстовых смайлов на эмодзи (применяется при отправке).
void main() {
  test('заменяет одиночный смайл', () {
    expect(replaceSmileys('привет :)'), 'привет 🙂');
  });

  test('заменяет несколько смайлов в строке', () {
    expect(replaceSmileys(':) :( ;)'), '🙂 🙁 😉');
  });

  test('регистр различает варианты', () {
    expect(replaceSmileys('XD'), '😆');
    expect(replaceSmileys('xD'), '😆');
    expect(replaceSmileys(':D'), '😄');
    expect(replaceSmileys(':P'), '😜');
    expect(replaceSmileys(':p'), '😜');
    expect(replaceSmileys(';P'), '😜');
    expect(replaceSmileys(';p'), '😜');
    expect(replaceSmileys('B)'), '😎');
    expect(replaceSmileys(':|'), '😐');
  });

  test('варианты с «носом» не заменяются', () {
    expect(replaceSmileys(':-)'), ':-)');
    expect(replaceSmileys(':-( '), ':-( ');
    expect(replaceSmileys(':-D'), ':-D');
    expect(replaceSmileys(':-P'), ':-P');
    expect(replaceSmileys(':-*'), ':-*');
    expect(replaceSmileys(':-O'), ':-O');
    expect(replaceSmileys(':-o'), ':-o');
    expect(replaceSmileys(':-/'), ':-/');
    expect(replaceSmileys(':-|'), ':-|');
    expect(replaceSmileys('B-)'), 'B-)');
    expect(replaceSmileys('8-)'), '8-)');
    expect(replaceSmileys(":'-)"), ":'-)");
    expect(replaceSmileys('%-)'), '%-)');
  });

  test('текст без смайлов не меняется', () {
    expect(replaceSmileys('обычный текст'), 'обычный текст');
    expect(replaceSmileys(''), '');
    expect(replaceSmileys('время 10:30'), 'время 10:30');
  });

  test('содержимое URL не меняется', () {
    expect(
      replaceSmileys('ссылка http://example.com/a:)b :)'),
      'ссылка http://example.com/a:)b 🙂',
    );
    expect(replaceSmileys('ws://host/;P и ;P'), 'ws://host/;P и 😜');
  });

  test('особые символы заменяются по таблице', () {
    expect(replaceSmileys('люблю <3'), 'люблю ❤️');
    expect(replaceSmileys('мне плохо %)'), 'мне плохо 😵‍💫');
    expect(replaceSmileys(":'("), '😢');
    expect(replaceSmileys(':)'), '🙂');
  });

  test('уже вставленные эмодзи не ломаются', () {
    expect(replaceSmileys('уже 🙂 :)'), 'уже 🙂 🙂');
  });
}
