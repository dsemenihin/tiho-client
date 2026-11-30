import 'package:libsignal/libsignal.dart';
import 'package:synchronized/synchronized.dart';

/// Сериализация операций шифрования/дешифрования по адресу собеседника.
///
/// Инвариант 3: для одного `ProtocolAddress` нельзя одновременно выполнять
/// `loadSession → encrypt/decrypt → storeSession`. Иначе два параллельных
/// вызова прочитают одну и ту же сессию, каждый продвинет ratchet и запишет
/// результат — один из шагов потеряется, и собеседник не сможет расшифровать.
///
/// Блокировка берётся ДО `loadSession` и снимается ПОСЛЕ `storeSession`
/// (то есть охватывает весь цикл работы с сессией).
class AddressLock {
  final Map<String, Lock> _locks = {};

  /// Ключ блокировки — `'${name}:${deviceId}'` (как в SessionStore).
  static String keyOf(ProtocolAddress address) =>
      '${address.name()}:${address.deviceId()}';

  Lock _lockFor(String key) => _locks.putIfAbsent(key, Lock.new);

  /// Выполняет [action] под блокировкой для [address].
  Future<T> run<T>(ProtocolAddress address, Future<T> Function() action) {
    return _lockFor(keyOf(address)).synchronized(action);
  }
}
