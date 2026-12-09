import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../providers/photo_quality_provider.dart';
import 'media_service.dart' show extFromMime;

/// Фото, готовое к отправке: байты, mime, расширение имени файла.
class PreparedPhoto {
  const PreparedPhoto({
    required this.bytes,
    required this.mime,
    required this.ext,
    required this.compressed,
  });

  final Uint8List bytes;
  final String mime;

  /// Расширение с точкой (`.jpg`, `.png`, `.webp`).
  final String ext;

  /// true — пиксели перекодированы (сжатие/уменьшение/поворот по EXIF).
  /// false — отправляется оригинал (возможно, без метаданных).
  final bool compressed;

  int get sizeBytes => bytes.length;
}

/// mime, которые умеем декодировать и сжимать пакетом `image`.
/// GIF сюда не входит: сжатие убило бы анимацию.
const Set<String> _kCompressibleMimes = {
  'image/jpeg',
  'image/jpg',
  'image/png',
  'image/webp',
  'image/bmp',
};

/// Предел пикселей для декодирования в Dart-изоляте.
///
/// 200-мегапиксельный JPEG (16320×12240) в RGBA занимает ~600 МБ — на
/// телефоне это OOM. Такие файлы уменьшаем нативным кодеком Flutter
/// (он умеет масштабировать при декодировании), не разворачивая оригинал.
const int _kMaxDartPixels = 50 * 1000 * 1000;

/// Ниже этого качества JPEG не опускаем: дальше уменьшаем размер картинки.
const int _kMinJpegQuality = 50;

/// Подготовить изображение к отправке по настройкам пользователя.
///
/// - Возвращает null, если [mime] — не изображение (файлы/видео не трогаем).
/// - Если формат не умеем декодировать (например, HEIC) или декодирование
///   не удалось — возвращает оригинальные байты без изменений.
/// - Для [PhotoQuality.none] пиксели не меняются: только опциональное
///   снятие метаданных на уровне контейнера.
///
/// Тяжёлое кодирование выполняется в фоновом изоляте (`compute`), чтобы
/// не подвешивать UI.
Future<PreparedPhoto?> preparePhotoForSend({
  required Uint8List bytes,
  required String mime,
  required PhotoQuality quality,
  required bool stripExif,
}) async {
  if (!mime.startsWith('image/')) return null;

  // Форматы, которые не сжимаем: отдаём как есть.
  if (!_kCompressibleMimes.contains(mime)) {
    return PreparedPhoto(
      bytes: bytes,
      mime: mime,
      ext: extFromMime(mime),
      compressed: false,
    );
  }

  // «Без сжатия»: пиксели не трогаем, по желанию снимаем метаданные.
  if (quality == PhotoQuality.none) {
    return PreparedPhoto(
      bytes: stripExif ? stripMetadata(bytes, mime) : bytes,
      mime: mime,
      ext: extFromMime(mime),
      compressed: false,
    );
  }

  // Дешёвая проверка по заголовку: фото уже укладывается в лимиты —
  // не перекодируем (качество не теряем).
  final info = _probe(bytes);
  if (info != null) {
    final longSide = math.max(info.width, info.height);
    final fits =
        longSide <= quality.longSide &&
        bytes.length <= quality.maxBytes &&
        info.numFrames <= 1;
    if (fits) {
      return PreparedPhoto(
        bytes: stripExif ? stripMetadata(bytes, mime) : bytes,
        mime: mime,
        ext: extFromMime(mime),
        compressed: false,
      );
    }

    // Слишком много пикселей для Dart-декодера — уменьшаем нативным кодеком.
    if (info.width * info.height > _kMaxDartPixels) {
      final huge = await compressWithFlutterCodec(
        bytes: bytes,
        maxSide: quality.longSide,
        jpegQuality: quality.jpegQuality,
        maxBytes: quality.maxBytes,
      );
      if (huge != null) return huge;
      return PreparedPhoto(
        bytes: stripExif ? stripMetadata(bytes, mime) : bytes,
        mime: mime,
        ext: extFromMime(mime),
        compressed: false,
      );
    }
  }

  // Основной путь: декодирование, поворот по EXIF, ресайз и подгонка веса.
  final res = await compute(
    _compressInIsolate,
    _CompressRequest(
      bytes: bytes,
      maxSide: quality.longSide,
      jpegQuality: quality.jpegQuality,
      maxBytes: quality.maxBytes,
    ),
  );
  if (res == null) {
    // Декодировать не удалось — отправляем оригинал, но без метаданных.
    return PreparedPhoto(
      bytes: stripExif ? stripMetadata(bytes, mime) : bytes,
      mime: mime,
      ext: extFromMime(mime),
      compressed: false,
    );
  }
  return PreparedPhoto(
    bytes: res.bytes,
    mime: res.mime,
    ext: res.ext,
    compressed: true,
  );
}

/// Снять метаданные без перекодирования: пиксели не меняются.
///
/// JPEG — выкидываем APP1 (EXIF/XMP) и APP13 (IPTC), остальные сегменты
/// (JFIF, ICC, таблицы Хаффмана, сжатые данные) копируем как есть.
/// PNG — выкидываем текстовые чанки и `eXIf`.
Uint8List stripMetadata(Uint8List bytes, String mime) {
  try {
    if (mime == 'image/jpeg' || mime == 'image/jpg') {
      return _stripJpegMetadata(bytes);
    }
    if (mime == 'image/png') {
      return _stripPngMetadata(bytes);
    }
  } catch (_) {
    // Контейнер не разобрали — лучше отправить оригинал, чем сломать файл.
  }
  return bytes;
}

/// Размеры и число кадров из заголовка файла (без полного декодирования).
img.DecodeInfo? _probe(Uint8List bytes) {
  try {
    final decoder = img.findDecoderForData(bytes);
    return decoder?.startDecode(bytes);
  } catch (_) {
    return null;
  }
}

class _CompressRequest {
  const _CompressRequest({
    required this.bytes,
    required this.maxSide,
    required this.jpegQuality,
    required this.maxBytes,
  });

  final Uint8List bytes;
  final int maxSide;
  final int jpegQuality;
  final int maxBytes;
}

/// Результат сжатия; возвращается из фонового изолята.
class _PreparedBytes {
  const _PreparedBytes({
    required this.bytes,
    required this.mime,
    required this.ext,
  });

  final Uint8List bytes;
  final String mime;
  final String ext;
}

/// Сжатие в фоновом изоляте: декодирование, поворот по EXIF, ресайз и
/// подгонка веса под лимит. null — файл не удалось декодировать.
_PreparedBytes? _compressInIsolate(_CompressRequest req) {
  final decoded = img.decodeImage(req.bytes);
  if (decoded == null) return null;
  // Анимированные картинки не сжимаем: перекодирование убьёт анимацию.
  if (decoded.numFrames > 1) return null;

  // Запекаем поворот из EXIF в пиксели — метаданные всё равно удаляем,
  // иначе фото «ляжет на бок».
  var work = img.bakeOrientation(decoded);

  // Уменьшение по длинной стороне (без апскейла).
  final longSide = math.max(work.width, work.height);
  if (longSide > req.maxSide) {
    work = _resize(work, req.maxSide / longSide);
  }

  // Прозрачность сохраняем как PNG: JPEG сделал бы её чёрной.
  final keepAlpha = work.hasAlpha;
  var quality = req.jpegQuality;
  var out = _encode(work, keepAlpha: keepAlpha, quality: quality);
  var shrink = 0;

  // Дожимаем вес: сначала качеством, затем размером.
  while (out.length > req.maxBytes && shrink < 3) {
    if (!keepAlpha && quality > _kMinJpegQuality) {
      quality = math.max(_kMinJpegQuality, quality - 10);
    } else {
      work = _resize(work, 0.85);
      quality = req.jpegQuality;
      shrink++;
    }
    out = _encode(work, keepAlpha: keepAlpha, quality: quality);
  }

  if (keepAlpha) {
    return _PreparedBytes(bytes: out, mime: 'image/png', ext: '.png');
  }
  return _PreparedBytes(bytes: out, mime: 'image/jpeg', ext: '.jpg');
}

/// Уменьшить картинку в [scale] раз (средним фильтром — без «лесенки»).
img.Image _resize(img.Image src, double scale) => img.copyResize(
  src,
  width: math.max(1, (src.width * scale).round()),
  height: math.max(1, (src.height * scale).round()),
  interpolation: img.Interpolation.average,
);

/// Закодировать картинку, гарантированно вычистив метаданные.
Uint8List _encode(
  img.Image image, {
  required bool keepAlpha,
  required int quality,
}) {
  image.exif.clear();
  image.textData?.clear();
  return keepAlpha
      ? img.encodePng(image)
      : img.encodeJpg(image, quality: quality);
}

/// Запасной путь для очень больших фото (>50 МП): уменьшаем нативным
/// кодеком Flutter (`instantiateCodec` масштабирует при декодировании),
/// затем кодируем JPEG уже из уменьшенных пикселей.
///
/// Публичный, чтобы можно было покрыть тестом: в тестах не создать
/// 200-мегапиксельный исходник, а путь должен работать.
Future<PreparedPhoto?> compressWithFlutterCodec({
  required Uint8List bytes,
  required int maxSide,
  required int jpegQuality,
  required int maxBytes,
}) async {
  ui.ImmutableBuffer? buffer;
  ui.ImageDescriptor? descriptor;
  ui.Codec? codec;
  ui.Image? image;
  try {
    buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    descriptor = await ui.ImageDescriptor.encoded(buffer);
    final longSide = math.max(descriptor.width, descriptor.height);
    final scale = longSide > maxSide ? maxSide / longSide : 1.0;
    codec = await descriptor.instantiateCodec(
      targetWidth: math.max(1, (descriptor.width * scale).round()),
      targetHeight: math.max(1, (descriptor.height * scale).round()),
    );
    final frame = await codec.getNextFrame();
    image = frame.image;
    final raw = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (raw == null) return null;

    // Нативный кодек уже применил поворот из EXIF.
    var work = img.Image.fromBytes(
      width: image.width,
      height: image.height,
      bytes: raw.buffer,
      bytesOffset: raw.offsetInBytes,
      numChannels: 4,
      order: img.ChannelOrder.rgba,
    );

    var quality = jpegQuality;
    var out = _encode(work, keepAlpha: false, quality: quality);
    var shrink = 0;
    while (out.length > maxBytes && shrink < 3) {
      if (quality > _kMinJpegQuality) {
        quality = math.max(_kMinJpegQuality, quality - 10);
      } else {
        work = _resize(work, 0.85);
        quality = jpegQuality;
        shrink++;
      }
      out = _encode(work, keepAlpha: false, quality: quality);
    }
    return PreparedPhoto(
      bytes: out,
      mime: 'image/jpeg',
      ext: '.jpg',
      compressed: true,
    );
  } catch (_) {
    return null;
  } finally {
    image?.dispose();
    codec?.dispose();
    descriptor?.dispose();
    buffer?.dispose();
  }
}

/// JPEG: выкидываем APP1 (EXIF/XMP) и APP13 (IPTC/Photoshop).
/// Остальные маркеры и сжатые данные копируем байт-в-байт.
Uint8List _stripJpegMetadata(Uint8List bytes) {
  if (bytes.length < 4 || bytes[0] != 0xFF || bytes[1] != 0xD8) return bytes;

  final out = BytesBuilder(copy: false)..add(const [0xFF, 0xD8]); // SOI
  var i = 2;
  while (i + 3 < bytes.length) {
    if (bytes[i] != 0xFF) return bytes; // структуру не поняли — не трогаем

    // Пропускаем 0xFF-заполнители перед маркером.
    var markerPos = i;
    var marker = bytes[i + 1];
    while (marker == 0xFF && markerPos + 2 < bytes.length) {
      markerPos++;
      marker = bytes[markerPos + 1];
    }
    i = markerPos;

    // SOS — дальше сжатые данные до EOI, копируем хвост целиком.
    if (marker == 0xDA || marker == 0xD9) {
      out.add(bytes.sublist(i));
      return out.takeBytes();
    }
    // Маркеры без длины (RSTn) копируем как есть.
    if (marker >= 0xD0 && marker <= 0xD7) {
      out.add(bytes.sublist(i, i + 2));
      i += 2;
      continue;
    }

    if (i + 4 > bytes.length) return bytes;
    final len = (bytes[i + 2] << 8) | bytes[i + 3];
    final end = i + 2 + len;
    if (len < 2 || end > bytes.length) return bytes;

    final isApp1 = marker == 0xE1; // EXIF, XMP
    final isApp13 = marker == 0xED; // IPTC, Photoshop
    if (isApp1) {
      // EXIF/XMP: оставляем только ориентацию. Без неё фото «ляжет на бок»,
      // а геометка, серийник и дата получателю не нужны.
      final orientation = _exifOrientationIn(bytes, i + 4, end);
      if (orientation != null && orientation != 1) {
        out.add(_minimalExifApp1(orientation));
      }
    } else if (!isApp13) {
      out.add(bytes.sublist(i, end));
    }
    i = end;
  }
  // До SOS не дошли — считаем, что не разобрали.
  return bytes;
}

/// Значение Orientation (тег 0x0112) из EXIF-сегмента JPEG или null.
///
/// [start] указывает на «Exif\0\0», [end] — на конец сегмента APP1.
int? _exifOrientationIn(Uint8List bytes, int start, int end) {
  // Сигнатура «Exif\0\0».
  if (start + 6 > end) return null;
  if (bytes[start] != 0x45 ||
      bytes[start + 1] != 0x78 ||
      bytes[start + 2] != 0x69 ||
      bytes[start + 3] != 0x66) {
    return null;
  }

  final tiff = start + 6;
  if (tiff + 8 > end) return null;
  final little = bytes[tiff] == 0x49 && bytes[tiff + 1] == 0x49;
  final big = bytes[tiff] == 0x4D && bytes[tiff + 1] == 0x4D;
  if (!little && !big) return null;

  int u16(int pos) => little
      ? bytes[pos] | (bytes[pos + 1] << 8)
      : (bytes[pos] << 8) | bytes[pos + 1];
  int u32(int pos) => little
      ? bytes[pos] |
            (bytes[pos + 1] << 8) |
            (bytes[pos + 2] << 16) |
            (bytes[pos + 3] << 24)
      : (bytes[pos] << 24) |
            (bytes[pos + 1] << 16) |
            (bytes[pos + 2] << 8) |
            bytes[pos + 3];

  if (u16(tiff + 2) != 0x2A) return null; // магия TIFF
  final ifd = tiff + u32(tiff + 4);
  if (ifd + 2 > end) return null;
  final count = u16(ifd);
  for (var k = 0; k < count; k++) {
    final pos = ifd + 2 + k * 12;
    if (pos + 12 > end) return null;
    if (u16(pos) != 0x0112) continue;
    final type = u16(pos + 2);
    if (type == 3) return u16(pos + 8); // SHORT
    if (type == 4) return u32(pos + 8); // LONG
    return null;
  }
  return null;
}

/// Минимальный APP1-сегмент с единственным тегом Orientation.
///
/// Используется при чистке EXIF: ориентация безвредна и нужна для
/// правильного показа, всё остальное (геометка, дата, модель) удаляется.
Uint8List _minimalExifApp1(int orientation) {
  const payloadLen = 6 + 8 + 2 + 12 + 4; // «Exif\0\0» + TIFF + IFD0
  final b = Uint8List(4 + payloadLen);
  b[0] = 0xFF;
  b[1] = 0xE1;
  const segLen = payloadLen + 2;
  b[2] = (segLen >> 8) & 0xFF;
  b[3] = segLen & 0xFF;

  var p = 4;
  // «Exif\0\0»
  b[p++] = 0x45;
  b[p++] = 0x78;
  b[p++] = 0x69;
  b[p++] = 0x66;
  p += 2;
  // TIFF-заголовок, little-endian, IFD0 сразу за ним.
  b[p++] = 0x49;
  b[p++] = 0x49;
  b[p++] = 0x2A;
  b[p++] = 0x00;
  b[p++] = 0x08;
  b[p++] = 0x00;
  b[p++] = 0x00;
  b[p++] = 0x00;
  // IFD0: одна запись — Orientation (SHORT, count 1).
  b[p++] = 0x01;
  b[p++] = 0x00; // число записей в IFD
  b[p++] = 0x12;
  b[p++] = 0x01; // тег 0x0112
  b[p++] = 0x03;
  b[p++] = 0x00; // тип SHORT
  b[p++] = 0x01;
  b[p++] = 0x00;
  b[p++] = 0x00;
  b[p++] = 0x00; // количество значений = 1
  b[p++] = orientation & 0xFF;
  b[p++] = 0x00;
  b[p++] = 0x00;
  b[p++] = 0x00; // значение
  // Следующий IFD отсутствует.
  b[p++] = 0x00;
  b[p++] = 0x00;
  b[p++] = 0x00;
  b[p++] = 0x00;
  return b;
}

const List<int> _kPngSignature = [
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
];

/// Чанки PNG с метаданными: EXIF и текстовые комментарии.
const Set<String> _kPngMetaChunks = {'eXIf', 'tEXt', 'iTXt', 'zTXt'};

/// PNG: выкидываем чанки метаданных, остальные (IDAT/IEND/палитру) копируем.
Uint8List _stripPngMetadata(Uint8List bytes) {
  if (bytes.length < 8) return bytes;
  for (var k = 0; k < 8; k++) {
    if (bytes[k] != _kPngSignature[k]) return bytes;
  }

  final out = BytesBuilder(copy: false)..add(bytes.sublist(0, 8));
  var i = 8;
  while (i + 12 <= bytes.length) {
    final len =
        (bytes[i] << 24) |
        (bytes[i + 1] << 16) |
        (bytes[i + 2] << 8) |
        bytes[i + 3];
    if (len < 0 || i + 12 + len > bytes.length) return bytes;
    final type = String.fromCharCodes(bytes.sublist(i + 4, i + 8));
    final end = i + 12 + len; // длина + тип + данные + CRC
    if (!_kPngMetaChunks.contains(type)) {
      out.add(bytes.sublist(i, end));
    }
    i = end;
    if (type == 'IEND') break;
  }
  return out.takeBytes();
}
