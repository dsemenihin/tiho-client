import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:libsignal/libsignal.dart';

/// Smoke-тест Signal Protocol: проверяем, что нативная библиотека
/// загружается и базовый обмен (X3DH + Double Ratchet) работает.
///
/// Сценарий: Алиса и Боб генерируют identity/pre-keys, Алиса строит
/// сессию по pre-key bundle Боба, шифрует сообщение, Боб расшифровывает.
void main() {
  setUpAll(() async {
    await LibSignal.init();
  });

  test('X3DH + Double Ratchet: Алиса → Боб', () async {
    // --- Боб: identity + pre-keys ---
    final bobIdentity = IdentityKeyPair.generate();
    const bobRegId = 222;
    const bobDeviceId = 1;

    final bobPreKeyPair = PrivateKey.generate();
    final bobPreKey = PreKeyRecord(
      id: 42,
      publicKey: bobPreKeyPair.getPublicKey(),
      privateKey: bobPreKeyPair,
    );

    final bobSignedPair = PrivateKey.generate();
    final bobSignedSig = bobIdentity.sign(
      message: bobSignedPair.getPublicKey().serialize().toList(),
    );
    final bobSignedPreKey = SignedPreKeyRecord(
      id: 22,
      timestamp: BigInt.from(DateTime.now().millisecondsSinceEpoch),
      publicKey: bobSignedPair.getPublicKey(),
      privateKey: bobSignedPair,
      signature: bobSignedSig.toList(),
    );

    final bobKyberPair = KyberKeyPair.generate();
    final bobKyberSig = bobIdentity.sign(
      message: bobKyberPair.getPublicKey().serialize().toList(),
    );
    final bobKyberPreKey = KyberPreKeyRecord.create(
      id: 7,
      timestamp: BigInt.from(DateTime.now().millisecondsSinceEpoch),
      keyPair: bobKyberPair,
      signature: bobKyberSig.toList(),
    );

    // --- Сторы Боба ---
    final bobIdentityStore = InMemoryIdentityKeyStore(bobIdentity, bobRegId);
    final bobPreKeyStore = InMemoryPreKeyStore();
    final bobSignedStore = InMemorySignedPreKeyStore();
    final bobKyberStore = InMemoryKyberPreKeyStore();
    final bobSessionStore = InMemorySessionStore();

    await bobPreKeyStore.storePreKey(bobPreKey.id(), bobPreKey);
    await bobSignedStore.storeSignedPreKey(
      bobSignedPreKey.id(),
      bobSignedPreKey,
    );
    await bobKyberStore.storeKyberPreKey(
      bobKyberPreKey.id(),
      bobKyberPreKey,
    );

    final bobAddress = ProtocolAddress(name: 'bob', deviceId: bobDeviceId);

    // --- Алиса: identity + сторы ---
    final aliceIdentity = IdentityKeyPair.generate();
    final aliceIdentityStore = InMemoryIdentityKeyStore(aliceIdentity, 111);
    final aliceSessionStore = InMemorySessionStore();
    // Сторы pre-keys Алисы должны быть теми же экземплярами, что и в
    // SessionCipher ниже: иначе сессия/ключи окажутся в разных хранилищах.
    final alicePreKeyStore = InMemoryPreKeyStore();
    final aliceSignedStore = InMemorySignedPreKeyStore();
    final aliceKyberStore = InMemoryKyberPreKeyStore();
    final aliceAddress = ProtocolAddress(name: 'alice', deviceId: 1);

    // --- Алиса строит сессию по bundle Боба ---
    final bundle = PreKeyBundle(
      registrationId: bobRegId,
      deviceId: bobDeviceId,
      preKeyId: bobPreKey.id(),
      preKeyPublic: bobPreKey.publicKey(),
      signedPreKeyId: bobSignedPreKey.id(),
      signedPreKeyPublic: bobSignedPreKey.publicKey().toList(),
      signedPreKeySignature: bobSignedPreKey.signature().toList(),
      identityKey: bobIdentity.publicKey.toList(),
      kyberPreKeyId: bobKyberPreKey.id(),
      kyberPreKeyPublic: bobKyberPreKey.getPublicKey().serialize().toList(),
      kyberPreKeySignature: bobKyberPreKey.signature().toList(),
    );

    // Как в официальном TestParty: оба SessionCipher создаются ДО
    // processPreKeyBundle (порядок как в repro).
    final bobCipher = SessionCipher(
      localAddress: bobAddress,
      sessionStore: bobSessionStore,
      identityKeyStore: bobIdentityStore,
      preKeyStore: bobPreKeyStore,
      signedPreKeyStore: bobSignedStore,
      kyberPreKeyStore: bobKyberStore,
    );

    final aliceCipher = SessionCipher(
      localAddress: ProtocolAddress(name: 'alice', deviceId: 1),
      sessionStore: aliceSessionStore,
      identityKeyStore: aliceIdentityStore,
      preKeyStore: alicePreKeyStore,
      signedPreKeyStore: aliceSignedStore,
      kyberPreKeyStore: aliceKyberStore,
    );

    final aliceBuilder = SessionBuilder(
      localAddress: ProtocolAddress(name: 'alice', deviceId: 1),
      sessionStore: aliceSessionStore,
      identityKeyStore: aliceIdentityStore,
    );
    await aliceBuilder.processPreKeyBundle(bobAddress, bundle);

    // --- Алиса шифрует ---

    final plaintext = Uint8List.fromList('привет, Боб!'.codeUnits);
    final ciphertext = await aliceCipher.encrypt(bobAddress, plaintext);
    expect(ciphertext.isPreKeyMessage, isTrue);
    expect(ciphertext.ciphertext, isNotEmpty);

    // --- Боб расшифровывает ---
    final decrypted = await bobCipher.decrypt(aliceAddress, ciphertext);
    expect(decrypted, plaintext);

    // --- Ответ Боба: уже обычное Signal-сообщение ---
    final reply = Uint8List.fromList('привет, Алиса!'.codeUnits);
    final replyCipher = await bobCipher.encrypt(aliceAddress, reply);
    expect(replyCipher.isSignalMessage, isTrue);

    final aliceDecrypted = await aliceCipher.decrypt(bobAddress, replyCipher);
    expect(aliceDecrypted, reply);
  });

  test('SenderKey: группа из двух участников', () async {
    final aliceIdentity = IdentityKeyPair.generate();
    final bobIdentity = IdentityKeyPair.generate();

    final aliceIdentityStore = InMemoryIdentityKeyStore(aliceIdentity, 1);
    final bobIdentityStore = InMemoryIdentityKeyStore(bobIdentity, 2);

    final aliceSenderStore = InMemorySenderKeyStore();
    final bobSenderStore = InMemorySenderKeyStore();

    final aliceAddress = ProtocolAddress(name: 'alice', deviceId: 1);
    // distributionId должен быть валидным UUID (libsignal парсит его как UUID).
    const groupId = '01234567-89ab-cdef-0123-456789abcdef';

    final aliceGroup = GroupCipher(
      senderKeyStore: aliceSenderStore,
      identityKeyStore: aliceIdentityStore,
    );
    final bobGroup = GroupCipher(
      senderKeyStore: bobSenderStore,
      identityKeyStore: bobIdentityStore,
    );

    // Алиса создаёт distribution message и передаёт Бобу.
    final dist = await aliceGroup.createDistributionMessage(
      aliceAddress,
      groupId,
    );
    await bobGroup.processDistributionMessage(aliceAddress, groupId, dist);

    // Алиса шифрует, Боб расшифровывает.
    final plaintext = Uint8List.fromList('групповое сообщение'.codeUnits);
    final ciphertext = await aliceGroup.encrypt(
      aliceAddress,
      groupId,
      plaintext,
    );
    final decrypted = await bobGroup.decrypt(
      aliceAddress,
      groupId,
      ciphertext,
    );
    expect(decrypted, plaintext);
  });
}
