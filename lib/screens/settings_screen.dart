import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/avatar_versions.dart';
import '../providers/data_providers.dart';
import '../providers/font_scale_provider.dart';
import '../providers/link_preview_provider.dart';
import '../providers/notifications_provider.dart';
import '../providers/theme_provider.dart';
import '../services/avatar_service.dart';
import '../services/link_preview_store.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final isDark = theme == ThemeMode.dark;
    final fontScale = ref.watch(fontScaleProvider);
    final notificationsOn = ref.watch(notificationsEnabledProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки', style: TextStyle(fontSize: 28)),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Тёмная тема', style: TextStyle(fontSize: 28)),
            value: isDark,
            onChanged: (v) => ref.read(themeProvider.notifier).setDark(v),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text('Размер шрифта', style: TextStyle(fontSize: 28)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<FontScale>(
              segments: const [
                ButtonSegment(value: FontScale.small, label: Text('Мелкий')),
                ButtonSegment(value: FontScale.medium, label: Text('Обычный')),
                ButtonSegment(value: FontScale.large, label: Text('Крупный')),
              ],
              selected: {fontScale},
              onSelectionChanged: (s) {
                ref.read(fontScaleProvider.notifier).set(s.first);
              },
            ),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text(
              'Уведомления в приложении',
              style: TextStyle(fontSize: 28),
            ),
            subtitle: const Text(
              'Баннер о новом сообщении в другом чате',
              style: TextStyle(fontSize: 16),
            ),
            value: notificationsOn,
            onChanged: (v) =>
                ref.read(notificationsEnabledProvider.notifier).set(v),
          ),
          const Divider(),
          const _LinkPreviewSection(),
          const Divider(),
          const _AvatarCacheSection(),
        ],
      ),
    );
  }
}

/// Раздел «Превью ссылок»: белый список доменов, режим «все домены»,
/// очистка кэша превью.
class _LinkPreviewSection extends ConsumerStatefulWidget {
  const _LinkPreviewSection();

  @override
  ConsumerState<_LinkPreviewSection> createState() =>
      _LinkPreviewSectionState();
}

class _LinkPreviewSectionState extends ConsumerState<_LinkPreviewSection> {
  final _input = TextEditingController();
  LinkPreviewStore? _store;
  List<String> _domains = const [];
  bool _allowAll = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  /// Подтягиваем хранилище и текущее состояние списка.
  Future<void> _load() async {
    final store = await ref.read(linkPreviewStoreProvider.future);
    if (!mounted) return;
    setState(() {
      _store = store;
      _domains = store.domains();
      _allowAll = store.allowAll;
    });
  }

  Future<void> _add() async {
    final store = _store;
    if (store == null) return;
    final text = _input.text;
    if (LinkPreviewStore.normalizeDomain(text).isEmpty) return;
    await store.addDomain(text);
    _input.clear();
    if (!mounted) return;
    setState(() => _domains = store.domains());
  }

  Future<void> _remove(String domain) async {
    final store = _store;
    if (store == null) return;
    // Превью при удалении домена НЕ трогаем — они остаются в кэше.
    await store.removeDomain(domain);
    if (!mounted) return;
    setState(() => _domains = store.domains());
  }

  Future<void> _toggleAllowAll(bool value) async {
    final store = _store;
    if (store == null) return;
    await store.setAllowAll(value);
    if (!mounted) return;
    setState(() => _allowAll = value);
  }

  Future<void> _clearCache() async {
    final store = _store;
    if (store == null) return;
    await store.clearCache();
    try {
      final svc = await ref.read(linkPreviewServiceProvider.future);
      await svc.clearImages();
    } catch (_) {
      // Не критично.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Кэш превью очищен')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text('Превью ссылок', style: TextStyle(fontSize: 28)),
        ),
        SwitchListTile(
          title: const Text(
            'Разрешить все домены',
            style: TextStyle(fontSize: 22),
          ),
          subtitle: const Text(
            'Превью грузятся для любых ссылок, без белого списка',
            style: TextStyle(fontSize: 16),
          ),
          value: _allowAll,
          onChanged: _store == null ? null : _toggleAllowAll,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  enabled: _store != null && !_allowAll,
                  decoration: const InputDecoration(
                    labelText: 'Домен',
                    hintText: 'example.com',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onSubmitted: (_) => _add(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _store == null || _allowAll ? null : _add,
                child: const Text('Добавить'),
              ),
            ],
          ),
        ),
        if (_domains.isEmpty)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              'Список пуст — превью показываются только после включения '
              'домена в сообщении.',
              style: TextStyle(fontSize: 16),
            ),
          )
        else
          for (final d in _domains)
            ListTile(
              dense: true,
              leading: const Icon(Icons.public, size: 20),
              title: Text(d, style: const TextStyle(fontSize: 20)),
              trailing: IconButton(
                icon: const Icon(Icons.close, size: 20),
                tooltip: 'Убрать из списка',
                onPressed: _allowAll ? null : () => _remove(d),
              ),
            ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: OutlinedButton.icon(
            onPressed: _store == null ? null : _clearCache,
            icon: const Icon(Icons.delete_sweep_outlined),
            label: const Text('Очистить кэш превью'),
          ),
        ),
      ],
    );
  }
}

/// Раздел «Кэш аватарок»: показывает занятый размер и позволяет удалить
/// «мёртвые» файлы (версии которых больше нигде не используются).
///
/// Живые версии защищены: файл удаляется, только если его версии нет ни в
/// `avatarVersion`, ни в `lastKnownAvatarVersion` (см. `liveAvatarVersions`).
class _AvatarCacheSection extends ConsumerStatefulWidget {
  const _AvatarCacheSection();

  @override
  ConsumerState<_AvatarCacheSection> createState() =>
      _AvatarCacheSectionState();
}

class _AvatarCacheSectionState extends ConsumerState<_AvatarCacheSection> {
  /// Занятый кэшем размер в байтах (null — ещё не посчитан).
  int? _sizeBytes;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _refreshSize();
  }

  /// Пересчитывает размер кэша аватарок.
  Future<void> _refreshSize() async {
    final size = await AvatarService(token: '').cacheSizeBytes();
    if (!mounted) return;
    setState(() => _sizeBytes = size);
  }

  /// Удаляет «мёртвые» аватарки и показывает результат.
  Future<void> _clear() async {
    final db = ref.read(databaseProvider);
    if (db == null || _busy) return;
    setState(() => _busy = true);
    try {
      final live = await liveAvatarVersions(db);
      final res = await AvatarService(token: '').clearUnused(live);
      if (!mounted) return;
      final mb = (res.freedBytes / (1024 * 1024)).toStringAsFixed(1);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Удалено ${res.deleted} файлов, освобождено $mb МБ'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        await _refreshSize();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = _sizeBytes;
    final mb = size == null ? '…' : (size / (1024 * 1024)).toStringAsFixed(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text('Кэш аватарок', style: TextStyle(fontSize: 28)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            'Занято: $mb МБ. Удаляются только неиспользуемые файлы — '
            'текущие аватарки остаются.',
            style: const TextStyle(fontSize: 16),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: OutlinedButton.icon(
            onPressed: _busy ? null : _clear,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.delete_sweep_outlined),
            label: const Text('Очистить кэш аватарок'),
          ),
        ),
      ],
    );
  }
}
