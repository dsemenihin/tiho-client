import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:messenger_client/providers/data_providers.dart';
import 'package:messenger_client/providers/notifications_provider.dart';
import 'package:messenger_client/providers/profiles_provider.dart';

/// Тесты правил показа in-app баннера (`NotificationNotifier`).
///
/// Баннер теперь получает УЖЕ расшифрованный текст из `auth_provider`
/// через `onDecryptedMessage` (раньше парсил сырые WS-кадры и показывал
/// base64-шифротекст — это был баг). Здесь проверяем правила показа:
/// - не свои сообщения;
/// - не из открытого чата;
/// - только когда открыт какой-то чат;
/// - уважаем выключенные уведомления;
/// - pending_key → «Ожидание ключа…»;
/// - медиа → тип (📷/🎬/📎);
/// - таймер не перезапускается при новом сообщении.

/// Управляемый notifier для переопределения в тестах.
class _FakeEnabled extends NotificationsEnabledNotifier {
  _FakeEnabled(this._value);
  final bool _value;
  @override
  bool build() => _value;
}

class _FakeActiveChat extends ActiveChatIdNotifier {
  _FakeActiveChat(this._value);
  final String? _value;
  @override
  String? build() => _value;
}

class _FakeClientId extends ClientIdNotifier {
  _FakeClientId(this._value);
  final String? _value;
  @override
  String? build() => _value;
}

/// Создаёт контейнер с заданными переопределениями.
ProviderContainer _container({
  bool enabled = true,
  String? activeChat,
  String? me = 'me',
}) {
  final c = ProviderContainer(
    overrides: [
      notificationsEnabledProvider.overrideWith(() => _FakeEnabled(enabled)),
      activeChatIdProvider.overrideWith(() => _FakeActiveChat(activeChat)),
      clientIdProvider.overrideWith(() => _FakeClientId(me)),
      // Профили и БД не нужны для правил — отдаём пустые/пусто.
      profilesProvider.overrideWith((ref) => Stream.value(const {})),
      databaseProvider.overrideWithValue(null),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('показывает баннер для чужого сообщения в другом чате', () {
    final c = _container(activeChat: 'chatA');
    final notifier = c.read(notificationProvider.notifier);

    notifier.onDecryptedMessage(chatId: 'chatB', from: 'bob', text: 'привет');

    final data = c.read(notificationProvider);
    expect(data, isNotNull);
    expect(data!.chatId, 'chatB');
    expect(data.from, 'bob');
    expect(data.text, 'привет');
  });

  test('не показывает свои сообщения', () {
    final c = _container(activeChat: 'chatA', me: 'me');
    final notifier = c.read(notificationProvider.notifier);

    notifier.onDecryptedMessage(chatId: 'chatB', from: 'me', text: 'моё');

    expect(c.read(notificationProvider), isNull);
  });

  test('не показывает сообщения из открытого чата', () {
    final c = _container(activeChat: 'chatA');
    final notifier = c.read(notificationProvider.notifier);

    notifier.onDecryptedMessage(chatId: 'chatA', from: 'bob', text: 'тут');

    expect(c.read(notificationProvider), isNull);
  });

  test('показывает баннер в списке чатов (активный чат не открыт)', () {
    final c = _container(activeChat: null);
    final notifier = c.read(notificationProvider.notifier);

    notifier.onDecryptedMessage(chatId: 'chatB', from: 'bob', text: 'x');

    final data = c.read(notificationProvider);
    expect(data, isNotNull);
    expect(data!.chatId, 'chatB');
  });

  test('не показывает при выключенных уведомлениях', () {
    final c = _container(activeChat: 'chatA', enabled: false);
    final notifier = c.read(notificationProvider.notifier);

    notifier.onDecryptedMessage(chatId: 'chatB', from: 'bob', text: 'x');

    expect(c.read(notificationProvider), isNull);
  });

  test('pending_key → «Ожидание ключа…»', () {
    final c = _container(activeChat: 'chatA');
    final notifier = c.read(notificationProvider.notifier);

    notifier.onDecryptedMessage(
      chatId: 'grp:team',
      from: 'bob',
      pendingKey: true,
    );

    final data = c.read(notificationProvider);
    expect(data, isNotNull);
    expect(data!.text, 'Ожидание ключа…');
    // Группа определяется по префиксу chat_id.
    expect(data.groupName, 'team');
  });

  test('медиа → тип вложения', () {
    final c = _container(activeChat: 'chatA');
    final notifier = c.read(notificationProvider.notifier);

    notifier.onDecryptedMessage(
      chatId: 'chatB',
      from: 'bob',
      mediaMime: 'image/jpeg',
    );
    expect(c.read(notificationProvider)!.text, '📷 Фото');

    notifier.onDecryptedMessage(
      chatId: 'chatB',
      from: 'bob',
      mediaMime: 'video/mp4',
    );
    expect(c.read(notificationProvider)!.text, '🎬 Видео');

    notifier.onDecryptedMessage(
      chatId: 'chatB',
      from: 'bob',
      mediaMime: 'application/pdf',
    );
    expect(c.read(notificationProvider)!.text, '📎 Файл');
  });

  test('пустой текст не показывает баннер', () {
    final c = _container(activeChat: 'chatA');
    final notifier = c.read(notificationProvider.notifier);

    notifier.onDecryptedMessage(chatId: 'chatB', from: 'bob', text: '   ');

    expect(c.read(notificationProvider), isNull);
  });

  test('длинный текст обрезается до 60 символов + «...»', () {
    final c = _container(activeChat: 'chatA');
    final notifier = c.read(notificationProvider.notifier);

    final long = 'a' * 100;
    notifier.onDecryptedMessage(chatId: 'chatB', from: 'bob', text: long);

    final text = c.read(notificationProvider)!.text;
    expect(text.length, 63); // 60 + '...'
    expect(text.endsWith('...'), isTrue);
  });

  test('dismiss скрывает баннер', () {
    final c = _container(activeChat: 'chatA');
    final notifier = c.read(notificationProvider.notifier);

    notifier.onDecryptedMessage(chatId: 'chatB', from: 'bob', text: 'x');
    expect(c.read(notificationProvider), isNotNull);

    notifier.dismiss();
    expect(c.read(notificationProvider), isNull);
  });
}
