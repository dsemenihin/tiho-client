# Messenger MVP client (Flutter)

Клиент для кастомного мессенджера (1-1). Работает с сервером из `../server`
(см. `PROTOCOL.md`, `ARCHITECTURE.md` там). История — в локальной SQLite (Drift),
WebSocket — транспорт, offline-first: UI читает из БД, WS пишет в БД.

## Требования

- Flutter 3.47+ (Dart 3.9+)
- Linux: `libsecret-devel`, `gtk3-devel` (для `flutter_secure_storage`, `window_manager`)
- Android: Android SDK + эмулятор/устройство (для `flutter run -d android`)

## Установка

    flutter pub get
    dart run build_runner build   # генерирует lib/data/database.g.dart

`database.g.dart` уже в репозитории, но если меняли схему Drift — перегенерируйте.

## Запуск (Linux desktop)

Терминал 1 — сервер:

    cd ../server
    go run ./cmd/server -v

Терминал 2 — клиент alice:

    flutter run -d linux --dart-define=CLIENT_ID=alice

Терминал 3 — клиент bob:

    flutter run -d linux --dart-define=CLIENT_ID=bob

`--dart-define=CLIENT_ID=...` — слот для secure storage (`token_alice`/`token_bob`)
и суффикс файла БД (`messenger_alice.sqlite`/`messenger_bob.sqlite`). Без него —
`default` (один клиент).

Первый запуск: экран логина, введите токен из `../server/users.json`
(`alice-secret-change-me` / `bob-secret-change-me`). Дальше — автологин.

## Запуск (Android)

Эмулятор: хост-машина доступна как `10.0.2.2` (не `localhost`).

    flutter run -d android \
      --dart-define=CLIENT_ID=alice \
      --dart-define=WS_URL=ws://10.0.2.2:8080/ws

Реальное устройство (та же Wi-Fi сеть):

    flutter run -d <device> \
      --dart-define=CLIENT_ID=alice \
      --dart-define=WS_URL=ws://<IP-хоста>:8080/ws

Сервер слушает `:8080` (все интерфейсы), так что доступен по IP.

## `--dart-define`

- `CLIENT_ID` — слот клиента (secure storage + имя БД). По умолчанию `default`.
- `WS_URL` — WebSocket URL. По умолчанию `ws://127.0.0.1:8080/ws`.

## Тесты

    flutter test

(Сейчас — smoke-тест логина; расширяется по мере роста.)

## Структура

    lib/
    ├── main.dart                  — ProviderScope, MaterialApp, window_manager
    ├── window_state.dart          — сохранение размера окна
    ├── data/
    │   ├── database.dart          — Drift-схема (Chats, Messages, Outbox, ReadHwm)
    │   ├── database.g.dart        — сгенерировано build_runner
    │   └── ws_client.dart         — WebSocket (dart:io), ping/pong, reconnect
    ├── providers/
    │   ├── data_providers.dart    — database, secureStorage, wsClient, clientId
    │   ├── auth_provider.dart     — логин, обработка всех кадров, реконнект
    │   ├── messages_provider.dart — StreamProvider из Drift
    │   └── outbox_provider.dart   — отправка, resendAll после реконнекта
    ├── screens/
    │   ├── login_screen.dart      — ввод токена
    │   ├── chat_list_screen.dart  — список чатов (имя оппонента)
    │   └── chat_screen.dart       — сообщения, отправка, read по видимости
    └── (models/ — задел)

## Что реализовано

- Логин по токену, автологин (secure storage).
- Список чатов, имя оппонента.
- Приём/отправка сообщений, дедуп по `(chatId, seq)`.
- Статусы: ⏳ (`pending`/`queued`), ✓ (`delivered`), ✓✓ (`read`).
- `ack` на входящие, `read` по видимым сообщениям (`VisibilityDetector`).
- Outbox: повторная отправка после реконнекта (`resendAll`).
- Реконнект с бэкоффом (1s→30s).
- Автоскролл к новому/своему сообщению.
- Время в сообщениях (`hh:mm` сегодня, `YYYY-MM-DD hh:mm` иначе).
- Фокус остаётся в поле после отправки; Shift+Enter — новая строка.
- Заголовок окна = `Messenger — <clientId>`, сохранение размера окна.

## Что дальше

- E2E-шифрование текста (`enc:"aesgcm-v1"`, TOFU + X25519 + AES-GCM).
- Медиа (E2E-blob + HTTP upload/download).
- Группы (сервер уже заложил `chat_id`/`members`).
