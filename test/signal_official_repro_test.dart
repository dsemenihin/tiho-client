import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:libsignal/libsignal.dart';

/// Точная копия официального теста libsignal (TestParty-сценарий),
/// чтобы понять, работает ли X3DH в этом окружении вообще.
void main() {
  setUpAll(LibSignal.init);

  test('official repro: Alice and Bob can exchange messages', () async {
    // --- Alice ---
    final aliceIdentity = IdentityKeyPair.generate();
    final aliceSessionStore = InMemorySessionStore();
    final aliceIdentityStore = InMemoryIdentityKeyStore(aliceIdentity, 111);
    final alicePreKeyStore = InMemoryPreKeyStore();
    final aliceSignedStore = InMemorySignedPreKeyStore();
    final aliceKyberStore = InMemoryKyberPreKeyStore();
    final aliceAddress = ProtocolAddress(name: 'alice', deviceId: 1);

    final aliceBuilder = SessionBuilder(
      localAddress: ProtocolAddress(name: 'alice', deviceId: 1),
      sessionStore: aliceSessionStore,
      identityKeyStore: aliceIdentityStore,
    );
    final aliceCipher = SessionCipher(
      localAddress: ProtocolAddress(name: 'alice', deviceId: 1),
      sessionStore: aliceSessionStore,
      identityKeyStore: aliceIdentityStore,
      preKeyStore: alicePreKeyStore,
      signedPreKeyStore: aliceSignedStore,
      kyberPreKeyStore: aliceKyberStore,
    );

    // --- Bob ---
    final bobIdentity = IdentityKeyPair.generate();
    final bobSessionStore = InMemorySessionStore();
    final bobIdentityStore = InMemoryIdentityKeyStore(bobIdentity, 222);
    final bobPreKeyStore = InMemoryPreKeyStore();
    final bobSignedStore = InMemorySignedPreKeyStore();
    final bobKyberStore = InMemoryKyberPreKeyStore();
    final bobAddress = ProtocolAddress(name: 'bob', deviceId: 1);

    // Bob pre-keys (как generatePreKeys: preKeyId=42, signedPreKeyId=7, kyberPreKeyId=1)
    final preKeyPrivate = PrivateKey.generate();
    final preKeyPublic = preKeyPrivate.getPublicKey();
    final preKeyRecord = PreKeyRecord(
      id: 42,
      publicKey: preKeyPublic,
      privateKey: preKeyPrivate,
    );
    await bobPreKeyStore.storePreKey(42, preKeyRecord);

    final signedPreKeyPrivate = PrivateKey.generate();
    final signedPreKeyPublic = signedPreKeyPrivate.getPublicKey();
    final signedPreKeySignature = bobIdentity.sign(
      message: signedPreKeyPublic.serialize().toList(),
    );
    final timestamp = BigInt.from(DateTime.now().millisecondsSinceEpoch);
    final signedPreKeyRecord = SignedPreKeyRecord(
      id: 7,
      publicKey: signedPreKeyPublic,
      privateKey: signedPreKeyPrivate,
      signature: signedPreKeySignature.toList(),
      timestamp: timestamp,
    );
    await bobSignedStore.storeSignedPreKey(7, signedPreKeyRecord);

    final kyberKeyPair = KyberKeyPair.generate();
    final kyberPreKey = kyberKeyPair.getPublicKey();
    final kyberPreKeySignature = bobIdentity.sign(
      message: kyberPreKey.serialize().toList(),
    );
    final kyberPreKeyRecord = KyberPreKeyRecord.create(
      id: 1,
      keyPair: kyberKeyPair,
      signature: kyberPreKeySignature.toList(),
      timestamp: timestamp,
    );
    await bobKyberStore.storeKyberPreKey(1, kyberPreKeyRecord);

    final bobCipher = SessionCipher(
      localAddress: ProtocolAddress(name: 'bob', deviceId: 1),
      sessionStore: bobSessionStore,
      identityKeyStore: bobIdentityStore,
      preKeyStore: bobPreKeyStore,
      signedPreKeyStore: bobSignedStore,
      kyberPreKeyStore: bobKyberStore,
    );

    // Bundle — точно как RemotePartyKeys.toBundle()
    final bundle = PreKeyBundle(
      registrationId: 222,
      deviceId: 1,
      preKeyId: 42,
      preKeyPublic: preKeyRecord.publicKey(),
      signedPreKeyId: 7,
      signedPreKeyPublic: signedPreKeyPublic.serialize().toList(),
      signedPreKeySignature: signedPreKeySignature.toList(),
      identityKey: bobIdentity.publicKey.toList(),
      kyberPreKeyId: 1,
      kyberPreKeyPublic: kyberPreKey.serialize().toList(),
      kyberPreKeySignature: kyberPreKeySignature.toList(),
    );

    // Alice establishes session
    await aliceBuilder.processPreKeyBundle(bobAddress, bundle);
    expect(await aliceSessionStore.containsSession(bobAddress), isTrue);

    // Alice encrypts
    const message1 = 'Hello Bob! This is the first message.';
    final encrypted1 = await aliceCipher.encrypt(
      bobAddress,
      Uint8List.fromList(utf8.encode(message1)),
    );
    expect(encrypted1.isPreKeyMessage, isTrue);

    // Bob decrypts
    final decrypted1 = await bobCipher.decrypt(aliceAddress, encrypted1);
    expect(utf8.decode(decrypted1), equals(message1));
  });
}
