/// Слот клиента (`--dart-define CLIENT_ID`).
///
/// Разделяет секреты (`token_<слот>`), последний адрес сервера и выбор
/// профиля БД у нескольких клиентов на одной машине (Alice/Bob).
const String kClientSlot = String.fromEnvironment(
  'CLIENT_ID',
  defaultValue: 'default',
);
