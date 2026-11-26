import 'database.dart';

/// Слой записи версий аватарок.
///
/// Зачем он нужен: у профиля и у группы хранятся ДВЕ отметки версии:
///  - `avatarVersion` — что сервер говорит прямо сейчас;
///  - `lastKnownAvatarVersion` — последняя НЕПУСТАЯ версия, которую мы видели.
///
/// Правило (живёт только здесь, чтобы не размазывать по вызывающим местам):
///  - пришла непустая версия → пишем её в обе отметки;
///  - пришла пустая версия → пишем пустую в `avatarVersion`,
///    а `lastKnownAvatarVersion` НЕ трогаем (читаем старое значение).
///
/// Зачем: если сервер потерял данные и прислал пустые версии, мы показываем
/// старую картинку из кэша вместо заглушки.

/// Выбирает версию аватарки для отображения в UI.
///
/// Показываем текущую, если она непустая; иначе — последнюю известную;
/// иначе — пустую строку (виджет нарисует заглушку).
String displayVersion(String current, String lastKnown) {
  if (current.isNotEmpty) return current;
  return lastKnown;
}

/// Возвращает «живой набор» версий аватарок: все непустые `avatarVersion`
/// и `lastKnownAvatarVersion` по профилям и чатам.
///
/// Используется при очистке кэша: файлы с версиями из этого набора
/// удалять нельзя (иначе пропадут картинки, которые ещё показываются).
Future<Set<String>> liveAvatarVersions(AppDatabase db) async {
  final live = <String>{};

  final profiles = await db.select(db.profiles).get();
  for (final p in profiles) {
    if (p.avatarVersion.isNotEmpty) live.add(p.avatarVersion);
    if (p.lastKnownAvatarVersion.isNotEmpty) {
      live.add(p.lastKnownAvatarVersion);
    }
  }

  final chats = await db.select(db.chats).get();
  for (final c in chats) {
    if (c.avatarVersion.isNotEmpty) live.add(c.avatarVersion);
    if (c.lastKnownAvatarVersion.isNotEmpty) {
      live.add(c.lastKnownAvatarVersion);
    }
  }

  return live;
}

/// Записывает версию аватарки профиля по правилу выше.
///
/// [version] — версия с сервера (может быть пустой).
Future<void> setProfileVersion(
  AppDatabase db, {
  required String clientId,
  required String displayName,
  required String version,
}) async {
  // Непустая версия сразу становится «последней известной».
  if (version.isNotEmpty) {
    await db.upsertProfile(
      clientId: clientId,
      displayName: displayName,
      avatarVersion: version,
      lastKnownAvatarVersion: version,
    );
    return;
  }

  // Пустая версия: сохраняем прежнюю «последнюю известную», если она была.
  final existing = await (db.select(db.profiles)
        ..where((t) => t.clientId.equals(clientId)))
      .getSingleOrNull();
  await db.upsertProfile(
    clientId: clientId,
    displayName: displayName,
    avatarVersion: '',
    lastKnownAvatarVersion: existing?.lastKnownAvatarVersion ?? '',
  );
}

/// Записывает версию аватарки группы по правилу выше.
///
/// [title] == null — не менять название.
/// [version] == null — не менять версию вообще (кадр без аватарки).
/// [version] == '' — сервер прислал пустую версию (fallback на последнюю).
Future<void> setChatVersion(
  AppDatabase db, {
  required String chatId,
  String? title,
  String? version,
}) async {
  // Версию не трогаем — обновляем только название (если задано).
  if (version == null) {
    if (title != null) {
      await db.updateChatMeta(chatId, title: title);
    }
    return;
  }

  // Непустая версия сразу становится «последней известной».
  if (version.isNotEmpty) {
    await db.updateChatMeta(
      chatId,
      title: title,
      avatarVersion: version,
      lastKnownAvatarVersion: version,
    );
    return;
  }

  // Пустая версия: сохраняем прежнюю «последнюю известную», если она была.
  final existing = await db.getChat(chatId);
  await db.updateChatMeta(
    chatId,
    title: title,
    avatarVersion: '',
    lastKnownAvatarVersion: existing?.lastKnownAvatarVersion ?? '',
  );
}
