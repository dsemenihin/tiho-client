import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:libsignal/libsignal.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/avatar_versions.dart';
import '../data/database.dart';
import '../data/ws_client.dart';

import '../services/history_service.dart';
import '../services/media_service.dart';
import '../services/signal_service.dart';
import 'data_providers.dart';
import 'notifications_provider.dart';
import 'outbox_provider.dart';
import 'presence_provider.dart';
import 'security_notice_provider.dart';

const String kClientSlot = String.fromEnvironment(
  'CLIENT_ID',
  defaultValue: 'default',
);

String get _tokenKey => 'token_$kClientSlot';

/// Диагностический лог только в debug-сборке (в release вызовы удаляются).
/// В логи попадают ТОЛЬКО метаданные (chatId, seq, enc, ok=N/N и т.п.),
/// без расшифрованного текста сообщений и без ключей.
void _log(String message) {
  if (kDebugMode) debugPrint(message);
}

sealed class AuthState {
  const AuthState();
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({required this.clientId});
  final String clientId;
}

/// Сессию вытеснило другое устройство (сервер закрыл соединение кодом 4409).
/// Автоматически не переподключаемся — иначе устройства будут выбивать
/// друг друга бесконечно. Пользователь решает сам: «Подключиться снова»
/// или «Выйти».
class AuthSuperseded extends AuthState {
  const AuthSuperseded();
}

class AuthNotifier extends AsyncNotifier<AuthState> {
  StreamSubscription<Map<String, dynamic>>? _frameSub;
  StreamSubscription<bool>? _connSub;
  AppLifecycleListener? _lifecycle;
  String? _token;
  int _reconnectAttempt = 0;
  bool _reconnectScheduled = false;

  @override
  Future<AuthState> build() async {
    final ws = ref.watch(wsClientProvider);
    _frameSub = ws.frames.listen(_onFrame);
    _connSub = ws.connected.listen(_onConnectionChanged);
    _lifecycle = AppLifecycleListener(onResume: _onAppResumed);
    ref.onDispose(() {
      _frameSub?.cancel();
      _connSub?.cancel();
      _lifecycle?.dispose();
    });

    final storage = ref.read(secureStorageProvider);
    String? saved;
    try {
      saved = await storage
          .read(key: _tokenKey)
          .timeout(const Duration(seconds: 2));
    } catch (_) {
      saved = null;
    }
    if (saved != null && saved.isNotEmpty) {
      _token = saved;
      ref.read(authTokenProvider.notifier).set(saved);
      unawaited(_connectAndAuth(saved));
    }
    return const AuthUnauthenticated();
  }

  void _onAppResumed() {
    if (_token == null) return;
    if (ref.read(wsClientProvider).isConnected) return;
    // Вытеснены другим устройством — не переподключаемся сами.
    if (state.value is AuthSuperseded) return;
    _reconnectAttempt = 0;
    _reconnectScheduled = false;
    _connectAndAuth(_token!);
  }

  /// Ручное переподключение после вытеснения (кнопка «Подключиться снова»).
  /// Если другое устройство всё ещё онлайн, сервер снова закроет нас
  /// кодом 4409 — и мы опять покажем этот экран, без пинг-понга.
  Future<void> reconnect() async {
    final token = _token;
    if (token == null) return;
    state = const AsyncLoading();
    _reconnectAttempt = 0;
    _reconnectScheduled = false;
    await _connectAndAuth(token);
  }

  Future<void> login(String token) async {
    state = const AsyncLoading();
    _token = token;
    ref.read(authTokenProvider.notifier).set(token);
    _reconnectAttempt = 0;
    _reconnectScheduled = false;
    try {
      await ref.read(secureStorageProvider).write(key: _tokenKey, value: token);
      await _connectAndAuth(token).timeout(const Duration(seconds: 10));
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> _connectAndAuth(String token) async {
    final ws = ref.read(wsClientProvider);
    try {
      await ws.connect(token);
    } catch (_) {
      _onConnectionChanged(false);
    }
  }

  Future<void> logout() async {
    try {
      await ref.read(secureStorageProvider).delete(key: _tokenKey);
    } catch (_) {}
    // Не держим в памяти ключи/идентификаторы медиа прошлого аккаунта.
    MediaService.uploadCache.clear();
    await ref.read(wsClientProvider).disconnect();
    ref.read(clientIdProvider.notifier).set(null);
    ref.read(authTokenProvider.notifier).set(null);
    _token = null;
    _reconnectAttempt = 0;
    _reconnectScheduled = false;
    state = const AsyncData(AuthUnauthenticated());
  }

  void _onConnectionChanged(bool connected) {
    if (connected) {
      _reconnectAttempt = 0;
      _reconnectScheduled = false;
      return;
    }
    if (_token == null) return;

    // Вытеснение другим устройством (4409): автореконнект запрещён,
    // иначе два клиента одного пользователя будут бесконечно выбивать
    // друг друга. Показываем экран «вы вошли на другом устройстве».
    if (ref.read(wsClientProvider).lastCloseCode == kCloseSuperseded) {
      _reconnectScheduled = false;
      _reconnectAttempt = 0;
      state = const AsyncData(AuthSuperseded());
      return;
    }

    if (_reconnectScheduled) return;

    _reconnectScheduled = true;
    _reconnectAttempt++;
    final delayMs = (1000 * (1 << (_reconnectAttempt - 1))).clamp(1000, 30000);
    Future.delayed(Duration(milliseconds: delayMs), () {
      _reconnectScheduled = false;
      if (_token != null && !ref.read(wsClientProvider).isConnected) {
        _connectAndAuth(_token!);
      }
    });
  }

  Future<void> _onFrame(Map<String, dynamic> frame) async {
    final type = frame['type'] as String?;
    // listen() не ловит исключения из async-колбэка — оборачиваем сами,
    // чтобы ошибка одного кадра не терялась молча.
    try {
      switch (type) {
        case 'auth_ok':
          await _handleAuthOk(frame);
          break;
        case 'auth_err':
          final reason = frame['reason'] as String? ?? 'unknown';
          state = AsyncError(
            Exception('auth failed: $reason'),
            StackTrace.current,
          );
          break;
        case 'msg':
          await _handleMsg(frame);
          break;
        case 'ack':
          await _handleAck(frame);
          break;
        case 'read':
          await _handleRead(frame);
          break;
        case 'read_result':
          await _handleReadResult(frame);
          break;
        case 'reaction':
          await _handleReaction(frame);
          break;
        case 'msg_result':
          await _handleMsgResult(frame);
          break;
        case 'msg_cancel_result':
          await _handleMsgCancelResult(frame);
          break;
        case 'profile':
          await _handleProfile(frame);
          break;
        case 'profile_update_result':
          await _handleProfileUpdateResult(frame);
          break;
        case 'group':
          await _handleGroup(frame);
          break;
        case 'group_update_result':
          await _handleGroupUpdateResult(frame);
          break;
        case 'key_request':
          // Собеседник просит переопубликовать наш pre-key bundle (E2E).
          // Дополнительно сбрасываем сессию с ним: запрос означает, что
          // у собеседника рассинхрон (например, он переустановил
          // приложение). Сброс гарантирует, что наше следующее сообщение
          // установит новую сессию через X3DH по свежему bundle.
          unawaited(_handleKeyRequest(frame));
          break;
        case 'error':
          _handleError(frame);
          break;
        default:
          break;
      }
    } catch (e) {
      _log('frame handling failed type=$type: ${e.runtimeType}');
    }
  }

  Future<void> _handleAuthOk(Map<String, dynamic> frame) async {
    final clientId = frame['client_id'] as String;

    ref.read(clientIdProvider.notifier).set(clientId);
    // Берём БД напрямую по clientId: databaseProvider мог закэшировать null
    // (clientId был null при старте), и ref.read вернул бы устаревшее значение.
    final db = ref.read(databaseProvider) ?? AppDatabase(clientId);

    // Любая ошибка при разборе auth_ok не должна оставлять вечный спиннер:
    // переводим состояние в AsyncError, чтобы UI показал экран логина.
    try {
      final chats = (frame['chats'] as List<dynamic>? ?? []);
      final presence = ref.read(presenceProvider.notifier);

      for (final raw in chats) {
        final c = raw as Map<String, dynamic>;
        final chatId = c['chat_id'] as String;
        final members = (c['members'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList();
        final lastSeq = (c['last_seq'] as int?) ?? 0;
        // Название и аватарка группы (для 1:1 сервер их не присылает).
        final title = (c['title'] as String?) ?? '';
        final avatarVersion = (c['avatar_version'] as String?) ?? '';
        // Сначала создаём/обновляем чат (участники, last_seq, название),
        // затем версию аватарки пишем через слой (fallback на последнюю).
        await db.upsertChat(chatId, members, lastSeq, title: title);
        await setChatVersion(db, chatId: chatId, version: avatarVersion);

        final p = c['presence'] as Map<String, dynamic>? ?? {};
        for (final e in p.entries) {
          presence.set(e.key, e.value as bool);
        }
      }

      final hwm = (frame['read_hwm'] as List<dynamic>? ?? []);
      for (final raw in hwm) {
        final h = raw as Map<String, dynamic>;
        // Только вверх: серверный снимок может быть устаревшим (Redis пуст
        // после рестарта) и не должен откатывать локальный прогресс чтения.
        await db.raiseReadHwm(
          chatId: h['chat_id'] as String,
          reader: h['reader'] as String,
          upTo: h['up_to'] as int,
          readTs: (h['read_ts'] as int?) ?? 0,
        );
      }

      // Профили участников моих чатов (PROTOCOL.md §4.9).
      final profiles = (frame['profiles'] as List<dynamic>? ?? []);
      for (final raw in profiles) {
        final p = raw as Map<String, dynamic>;
        final pid = p['client_id'] as String;
        await setProfileVersion(
          db,
          clientId: pid,
          displayName: (p['display_name'] as String?) ?? '',
          version: (p['avatar_version'] as String?) ?? '',
        );
        // last_seen — время последней активности (PROTOCOL.md §3.1).
        presence.setLastSeen(pid, (p['last_seen'] as int?) ?? 0);
      }

      state = AsyncData(AuthAuthenticated(clientId: clientId));

      // Автоочистка истории по сроку хранения (настройка «История»).
      // Делаем в фоне: не задерживаем вход и не ломаем его при ошибке.
      unawaited(_purgeHistory(db));

      // Публикуем свой pre-key bundle на сервере (E2E). В фоне: собеседник
      // сможет установить сессию, как только мы онлайн.
      unawaited(_publishBundle());

      await ref.read(outboxProvider.notifier).resendAll();
    } catch (e, st) {
      // Ошибка разбора auth_ok (БД/парсинг) — не оставляем вечный спиннер.
      _log('auth_ok handling failed: ${e.runtimeType}');
      state = AsyncError(e, st);
    }
  }

  /// Публикует свой pre-key bundle на сервере (POST /keys).
  /// Ошибки не критичны — повторим при следующем auth_ok/key_request.
  Future<void> _publishBundle() async {
    final token = _token;
    final signal = ref.read(signalServiceProvider);
    if (token == null || signal == null) return;
    try {
      await signal.publishBundle(token: token);
    } catch (e) {
      _log('publishBundle failed: ${e.runtimeType}');
    }
  }

  /// Обработка кадра `key_request` от собеседника (E2E).
  ///
  /// `key_request` — абсолютный триггер «забыть всё, что было раньше»:
  /// собеседник (в первую очередь бот без персистентности) потерял ключи и
  /// не может расшифровать ни наши 1:1 сообщения, ни SKDM. Поэтому:
  ///   1) сбрасываем сессию с ним и ВСЕ свои sender keys (ключ пересоздастся);
  ///   2) помечаем его нерасшифрованные входящие как окончательно
  ///      потерянные (повторные попытки бессмысленны и только шумят);
  ///   3) принудительно пересоздаём и рассылаем SKDM по всем группам
  ///      (resendAll зависит от непустого outbox и может ничего не сделать);
  ///   4) переотправляем зависшие сообщения и переопубликовываем bundle.
  Future<void> _handleKeyRequest(Map<String, dynamic> frame) async {
    final from = frame['from'] as String?;
    final signal = ref.read(signalServiceProvider);
    if (from != null && signal != null) {
      try {
        await signal.deleteSession(ProtocolAddress(name: from, deviceId: 1));
        _log('SESSION RESET on key_request from=$from');
      } catch (e) {
        _log('deleteSession on key_request failed from=$from: ${e.runtimeType}');
      }
      // Собеседник потерял ключи (например, рестарт бота) и не может
      // расшифровать наши групповые сообщения. Сбрасываем ВСЕ свои sender
      // keys: следующий SKDM пересоздаст ключ с нуля.
      try {
        await signal.resetAllSenderKeys();
        _log('ALL SENDER KEYS RESET on key_request from=$from');
      } catch (e) {
        _log('resetAllSenderKeys on key_request failed: ${e.runtimeType}');
      }
      // Входящие от него, которые не расшифровались (pending_key), уже не
      // расшифровать никогда: его ключи потеряны. Переводим в signal_error,
      // чтобы не пытаться повторно при каждом SKDM. Историю не удаляем —
      // пользователь увидит «не удалось прочитать».
      final db = ref.read(databaseProvider);
      if (db != null) {
        try {
          final marked = await db.markPendingKeyAsLost(from);
          if (marked > 0) {
            _log('PENDING_KEY marked lost from=$from count=$marked');
          }
        } catch (e) {
          _log('markPendingKeyAsLost failed: ${e.runtimeType}');
        }
      }
      // Сбрасываем отметку «SKDM разослан» в outbox: иначе _broadcastSkdm
      // решит «уже разослано» и НЕ пересоздаст ключ.
      ref.read(outboxProvider.notifier).resetSkdmSent();
      // Принудительно разослать новые SKDM по всем группам, затем
      // переотправить зависшие сообщения. Последовательно: ключ обязан уйти
      // ДО текста (сервер присвоит SKDM меньший seq), и не должно быть гонки
      // двух параллельных _broadcastSkdm.
      unawaited(() async {
        final outbox = ref.read(outboxProvider.notifier);
        await outbox.rebroadcastGroupKeys();
        await outbox.resendAll();
      }());
    }
    await _publishBundle();
  }

  /// Чистит локальную историю по сроку хранения. Ошибки не критичны.
  Future<void> _purgeHistory(AppDatabase db) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await HistoryService(db, prefs).purgeByRetention();
    } catch (e) {
      _log('history purge failed: ${e.runtimeType}');
    }
  }

  Future<void> _handleMsg(Map<String, dynamic> frame) async {
    _log(
      'MSG chat=${frame['chat_id']} seq=${frame['seq']} '
      'enc=${frame['enc']} from=${frame['from']} media=${frame['media']}',
    );
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final ws = ref.read(wsClientProvider);
    // SignalService создаём напрямую из db+clientId, а не через
    // signalServiceProvider: после auth_ok провайдер может ещё не
    // пересоздаться (гонка ref.watch), и сообщения, пришедшие сразу
    // после входа, остались бы нерасшифрованными (signal == null).
    final signal = _signalFor(db);

    final chatId = frame['chat_id'] as String;
    final seq = frame['seq'] as int;
    final clientMsgId = frame['client_msg_id'] as String;
    final from = frame['from'] as String;
    final rawPayload = frame['payload'] as String;
    final enc = (frame['enc'] as String?) ?? 'none';
    final clientTs = (frame['client_ts'] as int?) ?? 0;

    // Служебный кадр SKDM (Sender Key Distribution Message) для групп:
    // расшифровываем 1:1, сохраняем sender key отправителя и НЕ пишем
    // в историю (это не сообщение пользователя).
    if (enc == kEncSkdm) {
      if (signal != null) {
        try {
          final plain = await signal.decryptFromPayload(
            ProtocolAddress(name: from, deviceId: 1),
            rawPayload,
          );
          final skdm = base64Decode(utf8.decode(plain));
          await signal.processSkdm(
            ProtocolAddress(name: from, deviceId: 1),
            chatId,
            skdm,
          );
          // Ключ отправителя сохранён — повторно расшифровываем ранее
          // нерасшифрованные сообщения этого отправителя (enc='pending_key').
          // Это закрывает сценарий «позднего участника»: сообщения пришли
          // раньше SKDM и ждали ключ. Делаем в фоне, чтобы не задерживать
          // обработку кадра.
          unawaited(_retryPendingKey(chatId, from));
        } catch (e) {
          _log('processSkdm failed from=$from: ${e.runtimeType}');
        }
      }
      // Подтверждаем доставку, чтобы сервер не держал кадр в буфере.
      ws.sendAck(chatId: chatId, seq: seq);
      return;
    }

    // E2E: расшифровываем входящее (enc=signal). В БД храним открытый текст.
    // Если расшифровать не удалось — сохраняем сырой payload с пометкой,
    // чтобы не потерять сообщение (пользователь увидит «не удалось прочитать»).
    var payload = rawPayload;
    var storedEnc = enc;
    if (enc == kEncSignal) {
      if (signal != null) {
        // Группа (больше 2 участников) — расшифровываем через Sender Key,
        // 1:1 — обычным Signal-сессионным шифром.
        final isGroup = await _isGroupChat(chatId);
        // Диагностика: разбираем payload до расшифровки (маркер типа,
        // размер) и состояние сессии — чтобы понять причину сбоя.
        final remoteAddr = ProtocolAddress(name: from, deviceId: 1);
        int? marker;
        int? payloadLen;
        try {
          final raw = base64Decode(rawPayload);
          payloadLen = raw.length;
          if (raw.isNotEmpty) marker = raw[0];
        } catch (_) {}
        final hasSess = await signal.hasSession(remoteAddr);
        _log(
          'DECRYPT start from=$from chat=$chatId isGroup=$isGroup '
          'hasSession=$hasSess marker=$marker payloadLen=$payloadLen',
        );
        try {
          final plain = isGroup
              ? await signal.groupDecrypt(
                  remoteAddr,
                  chatId,
                  rawPayload,
                )
              : await signal.decryptFromPayload(
                  remoteAddr,
                  rawPayload,
                );
          payload = utf8.decode(plain);
          _log('DECRYPT ok from=$from chat=$chatId');
        } catch (e) {
          // В лог — только тип ошибки и метаданные, без текста/ключей.
          _log(
            'DECRYPT FAILED from=$from chat=$chatId isGroup=$isGroup '
            'hasSession=$hasSess marker=$marker payloadLen=$payloadLen '
            'type=${e.runtimeType}',
          );
          // Группа: если ключа отправителя ещё нет (SKDM не пришёл или
          // пришёл позже), это НЕ ошибка — сообщение ждёт ключ. Помечаем
          // enc='pending_key' и расшифруем повторно, когда придёт SKDM
          // (см. _retryPendingKey). Иначе сообщение потерялось бы навсегда.
          final noSenderKey = e is LibSignalException &&
              (e.code == LibSignalErrorCode.sessionNotFound ||
                  e.code == LibSignalErrorCode.invalidSenderKeySession);
          if (isGroup && noSenderKey) {
            storedEnc = 'pending_key';
            _log(
              'DECRYPT pending_key from=$from chat=$chatId '
              '(нет sender key, ждём SKDM)',
            );
          } else {
            storedEnc = 'signal_error';
          }
          // Гибрид-режим TOFU (1:1): собеседник переустановил приложение,
          // его identity key изменился. Автоматически принимаем новый ключ
          // (чтобы чат «сам лечился»), сбрасываем сессию и просим его
          // сбросить сессию с нами (key_request). Пользователю показываем
          // жёлтый баннер «ключ безопасности изменился» (не блокирующий
          // диалог). Следующее сообщение установит новую сессию через X3DH.
          if (!isGroup && e is UntrustedIdentityError) {
            try {
              final token = _token;
              final accepted = token != null &&
                  await signal.acceptNewIdentity(
                    token: token,
                    remoteAddress: remoteAddr,
                  );
              if (accepted) {
                ws.sendKeyRequest(to: from);
                ref.read(securityNoticeProvider.notifier).mark(chatId);
                _log(
                  'IDENTITY ACCEPTED from=$from chat=$chatId '
                  '(untrustedIdentity)',
                );
              } else {
                _log(
                  'IDENTITY ACCEPT failed from=$from chat=$chatId '
                  '(bundle unavailable)',
                );
              }
            } catch (e2) {
              _log('acceptNewIdentity failed from=$from: ${e2.runtimeType}');
            }
          }
          // Авто-восстановление после рассинхрона сессии (1:1).
          // Собеседник переустановил приложение и потерял свои ключи:
          // его pre-key сообщение ссылается на signed pre-key, которого
          // у нас нет (invalidKeyIdentifier). Сбрасываем свою сессию с
          // ним и просим его сбросить сессию с нами (key_request), чтобы
          // следующее сообщение установило новую сессию через X3DH.
          if (!isGroup &&
              e is LibSignalException &&
              e.code == LibSignalErrorCode.invalidKeyIdentifier) {
            try {
              await signal.deleteSession(remoteAddr);
              ws.sendKeyRequest(to: from);
              _log(
                'SESSION RESET requested from=$from chat=$chatId '
                '(invalidKeyIdentifier)',
              );
            } catch (e2) {
              _log('session reset failed from=$from: ${e2.runtimeType}');
            }
          }
          // MAC fail (invalidMessage) — ключи не сходятся. Типичная причина:
          // собеседник (бот) перезапустился и потерял ключи (stateless),
          // либо у нас устаревший bundle. Сбрасываем сессию и просим
          // собеседника переопубликовать bundle (key_request), чтобы
          // следующее сообщение установило свежую сессию через X3DH.
          if (!isGroup &&
              e is LibSignalException &&
              e.code == LibSignalErrorCode.invalidMessage) {
            try {
              await signal.deleteSession(remoteAddr);
              ws.sendKeyRequest(to: from);
              ref.read(securityNoticeProvider.notifier).mark(chatId);
              _log(
                'SESSION RESET requested from=$from chat=$chatId '
                '(invalidMessage/MAC)',
              );
            } catch (e2) {
              _log('session reset failed from=$from: ${e2.runtimeType}');
            }
          }
          // Группа: MAC fail при расшифровке группового сообщения означает,
          // что sender key отправителя не сходится (например, отправитель
          // пересоздал свой ключ). Сбрасываем СВОЙ sender key (пересоздастся
          // при следующей отправке) и просим отправителя переслать SKDM
          // (key_request). Сообщение останется pending_key до прихода SKDM.
          if (isGroup &&
              e is LibSignalException &&
              e.code == LibSignalErrorCode.invalidMessage) {
            try {
              await signal.resetSenderKey(chatId);
              ws.sendKeyRequest(to: from);
              _log(
                'GROUP SENDER KEY RESET requested from=$from chat=$chatId '
                '(invalidMessage/MAC)',
              );
            } catch (e2) {
              _log('group sender key reset failed from=$from: ${e2.runtimeType}');
            }
          }
        }
      }
    }
    final serverTs = (frame['server_ts'] as int?) ?? 0;
    final replyTo = frame['reply_to'];
    final replyToJson = replyTo != null ? jsonEncode(replyTo) : null;
    final forwardedFrom = frame['forwarded_from'];
    final forwardedFromJson = forwardedFrom != null
        ? jsonEncode(forwardedFrom)
        : null;
    final media = frame['media'];
    _log('MSG media=${media != null}');
    final mediaJson = media != null ? jsonEncode(media) : null;

    final inserted = await db.insertMessageIfAbsent(
      MessagesCompanion.insert(
        chatId: chatId,
        seq: seq,
        clientMsgId: clientMsgId,
        from: from,
        payload: payload,
        enc: Value(storedEnc),
        status: const Value('delivered'),
        clientTs: Value(clientTs),
        serverTs: Value(serverTs),
        replyToJson: Value(replyToJson),
        forwardedFromJson: Value(forwardedFromJson),
        mediaJson: Value(mediaJson),
        mediaStatus: Value(media != null ? 'pending' : 'none'),
      ),
    );
    ws.sendAck(chatId: chatId, seq: seq);
    if (inserted) {
      await db.updateChatLastSeq(chatId, seq);
      // In-app баннер: показываем ТОЛЬКО для нового сообщения и только с
      // расшифрованным текстом (единственная точка расшифровки — здесь).
      // pending_key → «Ожидание ключа…», signal_error → не уведомляем
      // (нечего показать), иначе — текст/тип медиа.
      if (storedEnc == 'pending_key') {
        ref
            .read(notificationProvider.notifier)
            .onDecryptedMessage(chatId: chatId, from: from, pendingKey: true);
      } else if (storedEnc != 'signal_error') {
        final mediaMime = media is Map ? (media['mime'] as String?) : null;
        ref
            .read(notificationProvider.notifier)
            .onDecryptedMessage(
              chatId: chatId,
              from: from,
              text: payload,
              mediaMime: mediaMime,
            );
      }
    }
  }

  /// Создаёт SignalService напрямую из БД и текущего clientId.
  ///
  /// Не используем signalServiceProvider: он зависит от databaseProvider
  /// через ref.watch и после auth_ok может ещё не пересоздаться (гонка),
  /// из-за чего сообщения, пришедшие сразу после входа, остались бы
  /// нерасшифрованными. Возвращает null, если clientId ещё неизвестен.
  SignalService? _signalFor(AppDatabase db) {
    final clientId = ref.read(clientIdProvider);
    if (clientId == null) return null;
    return SignalService(
      db: db,
      localAddress: ProtocolAddress(name: clientId, deviceId: 1),
    );
  }

  /// true, если чат — группа (больше 2 участников). Для групп enc=signal
  /// означает Sender Key шифротекст, для 1:1 — обычный Signal.
  Future<bool> _isGroupChat(String chatId) async {
    final db = ref.read(databaseProvider);
    if (db == null) return false;
    final chat = await db.getChat(chatId);
    if (chat == null) return false;
    final members = chat.membersJson
        .split(',')
        .where((p) => p.isNotEmpty)
        .toList();
    return members.length > 2;
  }

  /// Повторно расшифровывает сообщения чата, ожидавшие ключ (enc='pending_key').
  ///
  /// Вызывается после обработки SKDM от [from]: sender key отправителя
  /// теперь сохранён, и ранее нерасшифрованные его сообщения можно
  /// прочитать. Успешно расшифрованные обновляем в БД (payload + enc='signal'),
  /// что автоматически перерисует UI (watchMessages). Неудачные оставляем
  /// как pending_key — попробуем при следующем SKDM.
  Future<void> _retryPendingKey(String chatId, String from) async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final signal = _signalFor(db);
    if (signal == null) return;

    final pending = await db.pendingKeyMessages(chatId, from: from);
    if (pending.isEmpty) return;
    _log(
      'RETRY pending_key chat=$chatId from=$from count=${pending.length}',
    );

    final remoteAddr = ProtocolAddress(name: from, deviceId: 1);
    var ok = 0;
    for (final m in pending) {
      try {
        final plain = await signal.groupDecrypt(remoteAddr, chatId, m.payload);
        final text = utf8.decode(plain);
        await db.updateMessageDecrypted(chatId, m.seq, text);
        ok++;
        _log('RETRY ok chat=$chatId seq=${m.seq}');
        // Сообщение «ожило» — показываем баннер с расшифрованным текстом.
        ref
            .read(notificationProvider.notifier)
            .onDecryptedMessage(chatId: chatId, from: from, text: text);
      } catch (e) {
        // Всё ещё не расшифровывается — оставляем pending_key.
        _log('RETRY failed chat=$chatId seq=${m.seq}: ${e.runtimeType}');
      }
    }
    _log('RETRY done chat=$chatId from=$from ok=$ok/${pending.length}');
  }

  Future<void> _handleAck(Map<String, dynamic> frame) async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final chatId = frame['chat_id'] as String;
    final seq = frame['seq'] as int;
    await db.updateMessageStatus(chatId, seq, 'delivered');
  }

  Future<void> _handleRead(Map<String, dynamic> frame) async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final chatId = frame['chat_id'] as String;
    final reader = frame['from'] as String;
    final upTo = frame['up_to'] as int;
    final readTs = (frame['read_ts'] as int?) ?? 0;

    await db.upsertReadHwm(
      ReadHwmCompanion.insert(
        chatId: chatId,
        reader: reader,
        upTo: upTo,
        readTs: Value(readTs),
      ),
    );
    // ✓✓ ставим только на СВОИ сообщения (PROTOCOL.md §6.3).
    final me = ref.read(clientIdProvider);
    if (me != null) {
      await db.markOwnMessagesRead(chatId, me, upTo);
    }
  }

  /// Ответ сервера на наш кадр `read` (PROTOCOL.md §6.2).
  /// `stored`/`delivered` — hwm сохранён, применяем ✓✓.
  /// `degraded` — сервер не сохранил hwm (Redis недоступен): ✓✓ не ставим,
  /// иначе после реконнекта hwm откатится и ✓✓ «пропадут».
  Future<void> _handleReadResult(Map<String, dynamic> frame) async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final chatId = frame['chat_id'] as String;
    final upTo = (frame['up_to'] as int?) ?? 0;
    final status = (frame['status'] as String?) ?? 'degraded';

    if (status == 'degraded') {
      _log('read_result degraded chat=$chatId up_to=$upTo');
      return;
    }

    final me = ref.read(clientIdProvider);
    if (me == null) return;
    await db.markOwnMessagesRead(chatId, me, upTo);
  }

  Future<void> _handleReaction(Map<String, dynamic> frame) async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final chatId = frame['chat_id'] as String;
    final seq = frame['seq'] as int;
    final from = frame['from'] as String;
    final emojiRaw = frame['emoji'];
    final emoji = emojiRaw is String ? emojiRaw : '';

    await db.upsertReaction(
      chatId: chatId,
      seq: seq,
      userId: from,
      emoji: emoji,
    );
  }

  Future<void> _handleMsgResult(Map<String, dynamic> frame) async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final clientMsgId = frame['client_msg_id'] as String;
    final seq = frame['seq'] as int;
    final recipients = frame['recipients'] as List<dynamic>? ?? [];

    String status = 'queued';
    for (final r in recipients) {
      final m = r as Map<String, dynamic>;
      if (m['status'] == 'delivered') {
        status = 'delivered';
        break;
      }
    }

    await db.updateMessageAfterResult(
      clientMsgId: clientMsgId,
      seq: seq,
      status: status,
    );
    await db.removeOutbox(clientMsgId);
  }

  /// Результат отмены недоставленного сообщения (PROTOCOL.md §4.5).
  /// cancelled / not_found — сообщение удаляем локально и из outbox.
  /// already_delivered — сообщение уже ушло получателю, оставляем.
  Future<void> _handleMsgCancelResult(Map<String, dynamic> frame) async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final clientMsgId = frame['client_msg_id'] as String?;
    final status = frame['status'] as String? ?? 'not_found';
    if (clientMsgId == null) return;

    if (status == 'cancelled' || status == 'not_found') {
      await db.deleteMessageByClientMsgId(clientMsgId);
      await db.removeOutbox(clientMsgId);
    }
  }

  /// Кадр `profile` — изменился профиль участника (имя/аватарка).
  Future<void> _handleProfile(Map<String, dynamic> frame) async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final clientId = frame['client_id'] as String?;
    if (clientId == null) return;
    await setProfileVersion(
      db,
      clientId: clientId,
      displayName: (frame['display_name'] as String?) ?? '',
      version: (frame['avatar_version'] as String?) ?? '',
    );
  }

  /// Результат смены своего имени. При успехе сразу обновляем локальный
  /// профиль, чтобы UI показал новое имя, не дожидаясь кадра `profile`.
  Future<void> _handleProfileUpdateResult(Map<String, dynamic> frame) async {
    if ((frame['status'] as String?) != 'ok') return;
    final db = ref.read(databaseProvider);
    final me = ref.read(clientIdProvider);
    if (db == null || me == null) return;
    final name = (frame['display_name'] as String?) ?? '';
    // Версию аватарки не трогаем: кадр несёт только имя.
    final existing = await (db.select(
      db.profiles,
    )..where((t) => t.clientId.equals(me))).getSingleOrNull();
    await db.upsertProfile(
      clientId: me,
      displayName: name,
      avatarVersion: existing?.avatarVersion ?? '',
      lastKnownAvatarVersion: existing?.lastKnownAvatarVersion ?? '',
    );
  }

  /// Кадр `group` — изменилось название/аватарка группы (PROTOCOL.md §4.10).
  /// Пустые поля означают «не менять» — не затираем локальные данные.
  Future<void> _handleGroup(Map<String, dynamic> frame) async {
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final chatId = frame['chat_id'] as String?;
    if (chatId == null) return;
    final title = frame['title'] as String?;
    final avatarVersion = frame['avatar_version'] as String?;
    await setChatVersion(
      db,
      chatId: chatId,
      title: (title != null && title.isNotEmpty) ? title : null,
      version: avatarVersion,
    );
  }

  /// Результат смены названия/аватарки группы. При успехе сразу обновляем
  /// локальный чат, чтобы UI показал новое название, не дожидаясь кадра
  /// `group` (он тоже придёт — обновление идемпотентно).
  Future<void> _handleGroupUpdateResult(Map<String, dynamic> frame) async {
    if ((frame['status'] as String?) != 'ok') return;
    final db = ref.read(databaseProvider);
    if (db == null) return;
    final chatId = frame['chat_id'] as String?;
    if (chatId == null) return;
    final title = frame['title'] as String?;
    final avatarVersion = frame['avatar_version'] as String?;
    await setChatVersion(
      db,
      chatId: chatId,
      title: (title != null && title.isNotEmpty) ? title : null,
      version: avatarVersion,
    );
  }

  /// Кадр `error` от сервера (PROTOCOL.md §8).
  /// rate_limited — ждём retry_after_ms и повторяем отправку из outbox
  /// (сообщение осталось в outbox, т.к. msg_result не пришёл).
  /// Остальные коды — только логируем: сообщение остаётся в outbox
  /// и уйдёт при следующем resendAll (at-least-once, дедуп по client_msg_id).
  void _handleError(Map<String, dynamic> frame) {
    final code = (frame['code'] as String?) ?? 'unknown';
    final ref_ = frame['ref'] as Map<String, dynamic>?;
    final retryAfterMs = (frame['retry_after_ms'] as int?) ?? 0;
    _log('error code=$code ref=$ref_ retry_after_ms=$retryAfterMs');

    if (code == 'rate_limited') {
      // Небольшой запас сверху, чтобы не попасть в тот же бакет.
      final delay = Duration(milliseconds: retryAfterMs + 100);
      Future.delayed(delay, () {
        if (ref.read(wsClientProvider).isConnected) {
          ref.read(outboxProvider.notifier).resendAll();
        }
      });
    }
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

/// Текущий токен авторизации (для HTTP-запросов, например /keys).
/// null — не авторизован.
class AuthTokenNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? token) => state = token;
}

final authTokenProvider = NotifierProvider<AuthTokenNotifier, String?>(
  AuthTokenNotifier.new,
);
