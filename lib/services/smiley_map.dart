/// Автозамена текстовых смайлов на эмодзи.
///
/// Применяется к тексту в момент отправки (см. `chat_screen.dart`), до
/// шифрования. Историю и поле ввода задним числом не переписываем.
/// Варианты с «носом» (`:-)`, `:-D`, `8-)` и т.п.) намеренно не
/// поддерживаются.
library;

/// Соответствие «текстовый смайл → эмодзи».
///
/// Регистр важен только там, где он различает варианты (`XD`/`xD`,
/// `:D`, `:P`/`:p`, `;P`/`;p`, `:O`/`:o`).
const Map<String, String> kSmileyMap = {
  ':)': '🙂',
  ':(': '🙁',
  ';)': '😉',
  ':D': '😄',
  'XD': '😆',
  'xD': '😆',
  ':P': '😜',
  ':p': '😜',
  ';P': '😜',
  ';p': '😜',
  ':*': '😘',
  ':O': '😮',
  ':o': '😮',
  ':/': '😕',
  ':|': '😐',
  'B)': '😎',
  '<3': '❤️',
  '%)': '😵‍💫',
  ":'(": '😢',
};

/// Regex по ключам таблицы. Ключи сортируем по убыванию длины, чтобы
/// при расширении таблицы побеждал самый длинный вариант.
final RegExp _smileyRegex = _buildSmileyRegex();

RegExp _buildSmileyRegex() {
  final keys = kSmileyMap.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  return RegExp(keys.map(RegExp.escape).join('|'));
}

/// URL со схемой (`http://`, `ws://`, `ftp://` …): их содержимое не трогаем,
/// ссылка уходит как есть. Схему не ограничиваем списком, но требуем `://`.
final RegExp _urlRegex = RegExp(r'[a-zA-Z][a-zA-Z0-9+.\-]*://\S*');

/// Заменяет текстовые смайлы на эмодзи.
///
/// - меняются только известные комбинации из [kSmileyMap];
/// - содержимое URL не меняется;
/// - обычный текст и уже вставленные эмодзи остаются без изменений.
String replaceSmileys(String text) {
  if (text.isEmpty) return text;
  final buffer = StringBuffer();
  var last = 0;
  for (final url in _urlRegex.allMatches(text)) {
    buffer.write(_replaceInPlain(text.substring(last, url.start)));
    buffer.write(url.group(0));
    last = url.end;
  }
  buffer.write(_replaceInPlain(text.substring(last)));
  return buffer.toString();
}

/// Замена в куске текста, где заведомо нет URL.
String _replaceInPlain(String part) {
  if (part.isEmpty) return part;
  return part.replaceAllMapped(_smileyRegex, (m) => kSmileyMap[m.group(0)]!);
}
