import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../providers/server_config_provider.dart';
import '../services/local_dbs.dart';
import '../services/server_config.dart';

/// Экран входа: адрес сервера → профиль локальной базы → токен.
///
/// Адрес сервера вводит пользователь (сервер может переехать), поэтому
/// здесь же показываем, в какой файл локальной базы он войдёт. Это делает
/// выбор профиля осознанным: «общий» файл переезд сервера переживает,
/// «свой» — отдельная история на каждый `host:port`.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _serverCtrl = TextEditingController();
  final _tokenCtrl = TextEditingController();

  bool _obscure = true;

  /// Адрес уже подставлен из сохранённого конфига.
  bool _prefilled = false;

  /// Режим профиля (null — ещё не прочитали сохранённый).
  DbProfileMode? _mode;

  /// Последний авторизованный clientId — из него строится имя файла.
  String? _lastClientId;

  /// Файл выбранного профиля и «другого» (для предупреждения).
  LocalDbInfo? _dbInfo;
  LocalDbInfo? _otherDbInfo;

  /// Счётчик запросов: ответы на устаревший ввод отбрасываем.
  int _dbInfoSeq = 0;

  /// Текст ошибки формата адреса.
  String? _addressError;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void dispose() {
    _serverCtrl.dispose();
    _tokenCtrl.dispose();
    super.dispose();
  }

  /// Подставляет сохранённые адрес и режим, а также clientId прошлого входа.
  Future<void> _loadSaved() async {
    ServerConfig cfg;
    try {
      cfg = await ref.read(serverConfigProvider.future);
    } catch (_) {
      cfg = ServerConfig.fallback;
    }
    DbProfileMode mode = DbProfileMode.common;
    try {
      mode = await ref.read(dbProfileModeProvider.future);
    } catch (_) {}
    String? lastClient;
    try {
      lastClient = await ref.read(lastClientIdProvider.future);
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _mode = mode;
      _lastClientId = lastClient;
      if (!_prefilled) {
        _serverCtrl.text = cfg.authority;
        _prefilled = true;
      }
    });
    await _refreshDbInfo();
  }

  /// Пересчитывает сведения о файлах баз для текущего ввода и режима.
  Future<void> _refreshDbInfo() async {
    final mode = _mode ?? DbProfileMode.common;
    final clientId = _lastClientId;
    final server = ServerConfig.parse(_serverCtrl.text);
    // Профиль сервера без корректного адреса — файла ещё не существует.
    final canCompute = mode == DbProfileMode.common || server != null;
    final seq = ++_dbInfoSeq;
    if (!mounted) return;
    if (clientId == null || !canCompute) {
      setState(() {
        _dbInfo = null;
        _otherDbInfo = null;
      });
      return;
    }
    final otherMode = mode == DbProfileMode.common
        ? DbProfileMode.server
        : DbProfileMode.common;
    final key = dbKeyFor(clientId: clientId, mode: mode, server: server);
    final otherKey = dbKeyFor(
      clientId: clientId,
      mode: otherMode,
      server: server,
    );
    final info = await localDbInfo(key);
    final other = await localDbInfo(otherKey);
    if (!mounted || seq != _dbInfoSeq) return;
    setState(() {
      _dbInfo = info;
      _otherDbInfo = other;
    });
  }

  void _onAddressChanged(String raw) {
    final res = ServerConfig.parseDetailed(raw);
    setState(() => _addressError = res.error);
    _refreshDbInfo();
  }

  Future<void> _submit() async {
    final token = _tokenCtrl.text.trim();
    final parsed = ServerConfig.parseDetailed(_serverCtrl.text);
    if (parsed.error != null) {
      setState(() => _addressError = parsed.error);
      return;
    }
    if (token.isEmpty) return;
    final cfg = parsed.config!;
    // Показываем, как адрес понят серверу: «localhost» → «localhost:8080».
    if (_serverCtrl.text.trim() != cfg.authority) {
      _serverCtrl.text = cfg.authority;
    }
    await ref
        .read(authProvider.notifier)
        .login(token, config: cfg, mode: _mode ?? DbProfileMode.common);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final error = auth.hasError ? auth.error.toString() : null;
    final busy = auth.isLoading;
    final mode = _mode ?? DbProfileMode.common;
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Messenger',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Text('Подключение', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _serverCtrl,
                    enabled: !busy,
                    decoration: InputDecoration(
                      labelText: 'Адрес сервера',
                      hintText: 'host:port',
                      helperText: 'ws://host:port/ws',
                      errorText: _addressError,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: _onAddressChanged,
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<DbProfileMode>(
                    segments: const [
                      ButtonSegment(
                        value: DbProfileMode.common,
                        label: Text('Общий'),
                        icon: Icon(Icons.folder_shared_outlined),
                      ),
                      ButtonSegment(
                        value: DbProfileMode.server,
                        label: Text('Свой'),
                        icon: Icon(Icons.dns_outlined),
                      ),
                    ],
                    selected: {mode},
                    onSelectionChanged: busy
                        ? null
                        : (selection) {
                            setState(() => _mode = selection.first);
                            _refreshDbInfo();
                          },
                  ),
                  const SizedBox(height: 8),
                  _ProfileHint(
                    mode: mode,
                    info: _dbInfo,
                    other: _otherDbInfo,
                    clientIdKnown: _lastClientId != null,
                  ),
                  const SizedBox(height: 20),
                  Text('Доступ', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _tokenCtrl,
                    obscureText: _obscure,
                    enabled: !busy,
                    decoration: InputDecoration(
                      labelText: 'Токен',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 16),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        error,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  FilledButton(
                    onPressed: busy ? null : _submit,
                    child: busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Войти'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Пояснение под переключателем профиля: какой файл откроется и что будет
/// с историей. Предупреждаем, если в другом профиле уже есть данные.
class _ProfileHint extends StatelessWidget {
  const _ProfileHint({
    required this.mode,
    required this.info,
    required this.other,
    required this.clientIdKnown,
  });

  final DbProfileMode mode;
  final LocalDbInfo? info;
  final LocalDbInfo? other;
  final bool clientIdKnown;

  String _fileLine() {
    final i = info;
    if (!clientIdKnown) {
      return 'Файл появится после первого входа — имя определит сервер.';
    }
    if (i == null) {
      return 'Укажите корректный адрес — покажу файл базы.';
    }
    if (!i.exists) {
      return 'Файл: ${i.fileName} — не найден, создастся при входе.';
    }
    final parts = <String>[i.sizeText];
    final modified = i.modified;
    if (modified != null) parts.add('изменён ${_formatDate(modified)}');
    return 'Файл: ${i.fileName} — ${parts.join(', ')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hintStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final otherLabel = mode == DbProfileMode.common ? 'Свой' : 'Общий';
    final o = other;
    final showOtherWarning = o != null && o.exists && clientIdKnown;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_fileLine(), style: hintStyle),
        const SizedBox(height: 4),
        Text(
          mode == DbProfileMode.common
              ? 'История и ключи не привязаны к адресу: при переезде сервера '
                    'достаточно поменять адрес и войти снова.'
              : 'У этого сервера своя история и ключи. Другой сервер эти '
                    'сообщения не увидит.',
          style: hintStyle,
        ),
        if (showOtherWarning)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: theme.colorScheme.tertiary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'В профиле «$otherLabel» уже есть база (${o.fileName}). '
                    'В текущем режиме вы её не увидите.',
                    style: hintStyle?.copyWith(
                      color: theme.colorScheme.tertiary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static String _formatDate(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day.$month.${d.year}';
  }
}
