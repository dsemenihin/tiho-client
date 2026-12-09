/// Форматирование размера файла для UI («2,4 МБ»).
///
/// Нужно, чтобы в ссылке на скачивание было видно, сколько предстоит
/// качать: «Скачать (2,4 МБ): IMG_1234.jpg».
library;

const List<String> _kUnits = <String>['Б', 'КБ', 'МБ', 'ГБ', 'ТБ'];

/// Преобразовать размер в байтах в человекочитаемую строку.
///
/// До 1024 байт — как есть (`512 Б`), дальше — КБ/МБ/ГБ/ТБ. Округление:
/// меньше 10 единиц — один знак после запятой (`1,5 МБ`), от 10 — целое
/// (`15 МБ`). Разделитель дробной части — запятая, как принято в русском.
String formatBytes(int bytes) {
  if (bytes <= 0) return '0 Б';
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < _kUnits.length - 1) {
    value /= 1024;
    unit++;
  }
  if (unit == 0) return '$bytes Б';
  final text = value < 10
      ? _trimTrailingZero(value.toStringAsFixed(1))
      : value.round().toString();
  return '$text ${_kUnits[unit]}';
}

/// «2.0» → «2», «2.4» → «2,4».
String _trimTrailingZero(String fixed) {
  final s = fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
  return s.replaceAll('.', ',');
}
