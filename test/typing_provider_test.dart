import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:messenger_client/data/database.dart';
import 'package:messenger_client/data/ws_client.dart';
import 'package:messenger_client/providers/data_providers.dart';
import 'package:messenger_client/providers/typing_provider.dart';

/// Тесты индикатора «печатает…» (PROTOCOL.md §4.12).
/// TTL переопределён на 50 мс, чтобы не ждать реальные 5 с.

class _FakeClientId extends ClientIdNotifier {
  _FakeClientId(this._value);
  final String? _value;
  @override
  String? build() => _value;
}

/// Контейнер без сети: WsClient создаётся, но connect() не вызывается.
ProviderContainer _container({String? me = 'me'}) {
  final ws = WsClient(url: 'ws://127.0.0.1:1/ws');
  addTearDown(ws.dispose);
  final c = ProviderContainer(
    overrides: [
      typingTtlProvider.overrideWithValue(const Duration(milliseconds: 50)),
      wsClientProvider.overrideWithValue(ws),
      clientIdProvider.overrideWith(() => _FakeClientId(me)),
    ],
  );
  // Отменяем подписки раньше, чем закроются контроллеры WsClient.
  addTearDown(c.dispose);
  return c;
}

Map<String, dynamic> _frame(String chatId, String from) => {
  'type': 'typing',
  'chat_id': chatId,
  'from': from,
  'server_ts': 1,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('кадр typing включает индикатор в своём чате', () {
    final c = _container();
    final notifier = c.read(typingProvider.notifier);

    notifier.handleFrame(_frame('dm:alice:bob', 'bob'));

    expect(notifier.isTyping('dm:alice:bob'), isTrue);
    expect(notifier.typers('dm:alice:bob'), ['bob']);
    // Соседний чат не затронут.
    expect(notifier.isTyping('grp:team'), isFalse);
  });

  test('индикатор гаснет после TTL без новых кадров', () async {
    final c = _container();
    final notifier = c.read(typingProvider.notifier);

    notifier.handleFrame(_frame('dm:alice:bob', 'bob'));
    expect(notifier.isTyping('dm:alice:bob'), isTrue);

    await Future<void>.delayed(const Duration(milliseconds: 80));

    expect(notifier.isTyping('dm:alice:bob'), isFalse);
    expect(notifier.typers('dm:alice:bob'), isEmpty);
  });

  test('новый кадр продлевает TTL', () async {
    final c = _container();
    final notifier = c.read(typingProvider.notifier);

    notifier.handleFrame(_frame('dm:alice:bob', 'bob'));
    await Future<void>.delayed(const Duration(milliseconds: 40));
    notifier.handleFrame(_frame('dm:alice:bob', 'bob'));

    // 80 мс от первого кадра, но 40 мс от второго — индикатор жив.
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(notifier.isTyping('dm:alice:bob'), isTrue);

    // 80 мс от второго кадра — погас.
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(notifier.isTyping('dm:alice:bob'), isFalse);
  });

  test('своё событие игнорируется', () {
    final c = _container(me: 'alice');
    final notifier = c.read(typingProvider.notifier);

    notifier.handleFrame(_frame('dm:alice:bob', 'alice'));

    expect(notifier.isTyping('dm:alice:bob'), isFalse);
  });

  test('в группе видно несколько авторов', () {
    final c = _container();
    final notifier = c.read(typingProvider.notifier);

    notifier.handleFrame(_frame('grp:team', 'bob'));
    notifier.handleFrame(_frame('grp:team', 'deepseek'));

    expect(notifier.typers('grp:team'), ['bob', 'deepseek']);
  });

  test('неизвестные кадры игнорируются', () {
    final c = _container();
    final notifier = c.read(typingProvider.notifier);

    notifier.handleFrame({'type': 'ping'});
    notifier.handleFrame({'type': 'presence', 'client_id': 'bob'});

    expect(notifier.isTyping('dm:alice:bob'), isFalse);
  });

  test('кадр msg гасит индикаторы всего чата', () {
    final c = _container();
    final notifier = c.read(typingProvider.notifier);

    notifier.handleFrame(_frame('grp:team', 'bob'));
    notifier.handleFrame(_frame('grp:team', 'deepseek'));
    notifier.handleFrame(_frame('dm:alice:bob', 'bob'));
    expect(notifier.isTyping('grp:team'), isTrue);

    // bob прислал сообщение — «печатают…» в этом чате больше не актуально:
    // превью сообщения важнее индикатора (PROTOCOL.md §4.12.4).
    notifier.handleFrame({
      'type': 'msg',
      'chat_id': 'grp:team',
      'from': 'bob',
      'seq': 1,
    });

    expect(notifier.isTyping('grp:team'), isFalse);
    expect(c.read(typingProvider).containsKey('grp:team'), isFalse);
    // Соседний 1:1 не затронут.
    expect(notifier.isTyping('dm:alice:bob'), isTrue);
  });

  test('msg без chat_id индикаторы не гасит', () {
    final c = _container();
    final notifier = c.read(typingProvider.notifier);

    notifier.handleFrame(_frame('dm:alice:bob', 'bob'));
    notifier.handleFrame({'type': 'msg', 'from': 'bob'});

    expect(notifier.isTyping('dm:alice:bob'), isTrue);
  });

  test('clear() гасит все индикаторы', () {
    final c = _container();
    final notifier = c.read(typingProvider.notifier);

    notifier.handleFrame(_frame('dm:alice:bob', 'bob'));
    notifier.handleFrame(_frame('grp:team', 'deepseek'));
    expect(c.read(typingProvider), isNotEmpty);

    notifier.clear();

    expect(c.read(typingProvider), isEmpty);
    expect(notifier.isTyping('dm:alice:bob'), isFalse);
    expect(notifier.isTyping('grp:team'), isFalse);
  });

  group('typingLabel', () {
    Profile profile(String id, String name) => Profile(
      clientId: id,
      displayName: name,
      avatarVersion: '',
      lastKnownAvatarVersion: '',
    );
    final profiles = {
      'bob': profile('bob', 'Боб'),
      'carol': profile('carol', 'Кэрол'),
      'dave': profile('dave', 'Дэйв'),
    };

    test('пусто — пустая строка (индикатор не показываем)', () {
      expect(typingLabel(const [], profiles, isGroup: false), '');
      expect(typingLabel(const [], profiles, isGroup: true), '');
    });

    test('1:1 — «печатает…» без имени', () {
      expect(typingLabel(['bob'], profiles, isGroup: false), 'печатает…');
      // Даже если авторов несколько (не должно быть), 1:1 без имён.
      expect(
        typingLabel(['bob', 'carol'], profiles, isGroup: false),
        'печатает…',
      );
    });

    test('группа: один автор', () {
      expect(typingLabel(['bob'], profiles, isGroup: true), 'Боб печатает…');
    });

    test('группа: два автора', () {
      expect(
        typingLabel(['bob', 'carol'], profiles, isGroup: true),
        'Боб и Кэрол печатают…',
      );
    });

    test('группа: трое и больше — «Несколько печатают…»', () {
      expect(
        typingLabel(['bob', 'carol', 'dave'], profiles, isGroup: true),
        'Несколько печатают…',
      );
    });

    test('нет профиля — fallback на client_id', () {
      expect(
        typingLabel(['ghost'], profiles, isGroup: true),
        'ghost печатает…',
      );
    });
  });
}
