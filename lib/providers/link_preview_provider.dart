import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/link_preview.dart';
import '../services/link_preview_store.dart';

/// Хранилище превью ссылок (белый список доменов + кэш метаданных).
///
/// Создаётся лениво: `SharedPreferences` грузится асинхронно, поэтому
/// провайдер возвращает `null`, пока настройки не прочитаны.
final linkPreviewStoreProvider = FutureProvider<LinkPreviewStore>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return LinkPreviewStore(prefs);
});

/// Сервис загрузки превью (сеть + парсинг OG-тегов).
final linkPreviewServiceProvider = FutureProvider<LinkPreviewService>((
  ref,
) async {
  final store = await ref.watch(linkPreviewStoreProvider.future);
  return LinkPreviewService(store);
});
