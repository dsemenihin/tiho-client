import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import 'data_providers.dart';
import 'profiles_provider.dart';

/// Сколько живёт индикатор «печатает…» после последнего события.
/// TTL (5 с) больше интервала отправки (3 с), чтобы индикатор не мигал
/// при длинном наборе текста.
final typingTtlProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 5),
);

/// Состояние: chatId -> {clientId: время последнего события (мс, локальные
/// часы)}. Хранится только в памяти: сервер кадры не буферизует.
typedef TypingState = Map<String, Map<String, int>>;

/// Индикатор набора: слушает эфемерные кадры `typing` (PROTOCOL.md §4.12)
/// и знает, кто печатает в каждом чате. Ничего не сохраняет: после обрыва
/// связи всё гаснет, офлайн-события не «догоняются».
class TypingNotifier extends Notifier<TypingState> {
  StreamSubscription<Map<String, dynamic>>? _framesSub;
  StreamSubscription<bool>? _connSub;
  Timer? _ticker;

  @override
  TypingState build() {
    final ws = ref.read(wsClientProvider);
    _framesSub = ws.frames.listen(handleFrame);
    // При обрыве связи индикаторы гасим сразу: ждать TTL незачем.
    _connSub = ws.connected.listen((ok) {
      if (!ok) clear();
    });
    // Периодическая чистка просроченных записей: state меняется, и UI
    // перерисовывается даже без новых кадров.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _sweep());
    // Индикатор нужен и в списке чатов, когда ни один экран его не держит.
    ref.keepAlive();
    ref.onDispose(() {
      _framesSub?.cancel();
      _connSub?.cancel();
      _ticker?.cancel();
    });
    return const {};
  }

  /// Публичный вход: обрабатывает кадры `typing` и `msg` (без сети — для
  /// тестов). Кадры других типов игнорируются.
  void handleFrame(Map<String, dynamic> frame) {
    final type = frame['type'];
    // Новое сообщение приоритетнее индикатора: гасим «печатает…» в этом
    // чате целиком, чтобы список чатов сразу показал превью сообщения, а
    // шапка — обычный статус (PROTOCOL.md §4.12.4). Если кто-то продолжает
    // печатать, следующий кадр вернёт индикатор (не позже чем через 3 с).
    if (type == 'msg') {
      _dropChat(frame['chat_id'] as String?);
      return;
    }
    if (type != 'typing') return;
    final chatId = frame['chat_id'] as String?;
    final from = frame['from'] as String?;
    if (chatId == null || chatId.isEmpty || from == null || from.isEmpty) {
      return;
    }
    // Свои события не показываем (страховка: сервер автору не пересылает).
    if (from == ref.read(clientIdProvider)) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    final next = Map<String, Map<String, int>>.from(state);
    next[chatId] = {...?next[chatId], from: now};
    state = next;
  }

  /// Кто печатает в чате прямо сейчас (с учётом TTL).
  List<String> typers(String chatId) {
    final map = state[chatId];
    if (map == null || map.isEmpty) return const [];
    final ttl = ref.read(typingTtlProvider).inMilliseconds;
    final now = DateTime.now().millisecondsSinceEpoch;
    final out = <String>[];
    map.forEach((from, ts) {
      if (now - ts < ttl) out.add(from);
    });
    return out;
  }

  /// Печатает ли кто-то в чате (кроме нас самих).
  bool isTyping(String chatId) => typers(chatId).isNotEmpty;

  /// Погасить все индикаторы (обрыв связи, выход из аккаунта).
  void clear() {
    if (state.isNotEmpty) state = const {};
  }

  /// Погасить индикаторы одного чата (пришло новое сообщение).
  void _dropChat(String? chatId) {
    if (chatId == null || chatId.isEmpty || !state.containsKey(chatId)) {
      return;
    }
    final next = Map<String, Map<String, int>>.from(state)..remove(chatId);
    state = next;
  }

  /// Удаляет записи старше TTL и пустые чаты.
  void _sweep() {
    if (state.isEmpty) return;
    final ttl = ref.read(typingTtlProvider).inMilliseconds;
    final now = DateTime.now().millisecondsSinceEpoch;
    var changed = false;
    final next = <String, Map<String, int>>{};
    state.forEach((chatId, map) {
      final alive = <String, int>{};
      map.forEach((from, ts) {
        if (now - ts < ttl) {
          alive[from] = ts;
        } else {
          changed = true;
        }
      });
      if (alive.isNotEmpty) next[chatId] = alive;
    });
    if (changed) state = next;
  }
}

final typingProvider = NotifierProvider<TypingNotifier, TypingState>(
  TypingNotifier.new,
);

/// Текст индикатора набора для шапки чата и строки списка чатов.
/// 1:1 — «печатает…» (собеседник один); группа — с именами:
/// «Аня печатает…», «Аня и Боря печатают…», «Несколько печатают…».
/// Пустой список → пустая строка (индикатор не показывается).
String typingLabel(
  List<String> typers,
  Map<String, Profile> profiles, {
  required bool isGroup,
}) {
  if (typers.isEmpty) return '';
  if (!isGroup) return 'печатает…';
  if (typers.length >= 3) return 'Несколько печатают…';
  final names = typers.map((id) => displayNameOf(profiles, id)).toList();
  if (names.length == 1) return '${names[0]} печатает…';
  return '${names[0]} и ${names[1]} печатают…';
}
