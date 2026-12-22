import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindbuddy/core/crypto/app_crypto.dart';
import 'package:mindbuddy/core/crypto/encrypted_blob.dart';
import 'package:mindbuddy/core/crypto/key_store.dart';
import 'package:mindbuddy/core/crypto/recovery_code.dart';
import 'package:mindbuddy/core/errors/failures.dart';

void main() {
  late AppCrypto crypto;
  late SecretKey key;

  setUp(() async {
    crypto = AppCrypto();
    key = await crypto.newDataKey();
  });

  group('the data key', () {
    test('is 256 bits', () async {
      final bytes = await AppCrypto.keyBytes(key);
      expect(bytes.length, 32);
    });

    test('is different every time', () async {
      final a = await AppCrypto.keyBytes(await crypto.newDataKey());
      final b = await AppCrypto.keyBytes(await crypto.newDataKey());
      expect(a, isNot(equals(b)));
    });
  });

  group('encrypt and decrypt', () {
    const path = 'users/abc/journal/xyz';

    test('round-trips a string', () async {
      const text = 'Rough week. The group project is a mess.';
      final blob = await crypto.encryptString(
        plaintext: text,
        key: key,
        documentPath: path,
      );

      expect(
        await crypto.decryptString(blob: blob, key: key, documentPath: path),
        text,
      );
    });

    test('round-trips Urdu script and emoji', () async {
      const text = 'آج دل بجھا ہوا ہے 🙁 but kal better hoga';
      final blob = await crypto.encryptString(
        plaintext: text,
        key: key,
        documentPath: path,
      );

      expect(
        await crypto.decryptString(blob: blob, key: key, documentPath: path),
        text,
      );
    });

    test('round-trips a long entry', () async {
      final text = 'x' * 20000;
      final blob = await crypto.encryptString(
        plaintext: text,
        key: key,
        documentPath: path,
      );

      expect(
        await crypto.decryptString(blob: blob, key: key, documentPath: path),
        text,
      );
    });

    test('round-trips an empty string', () async {
      final blob = await crypto.encryptString(
        plaintext: '',
        key: key,
        documentPath: path,
      );

      expect(
        await crypto.decryptString(blob: blob, key: key, documentPath: path),
        '',
      );
    });

    test('round-trips a JSON payload', () async {
      final payload = <String, Object?>{
        'title': 'Monday',
        'text': 'Could not focus in the library.',
        'mood': 'low',
        'tags': ['exams', 'sleep'],
      };

      final blob = await crypto.encryptJson(
        payload: payload,
        key: key,
        documentPath: path,
      );

      expect(
        await crypto.decryptJson(blob: blob, key: key, documentPath: path),
        payload,
      );
    });

    test('uses a fresh nonce for identical plaintext', () async {
      // Two identical entries must not produce identical ciphertext — that
      // would tell anyone reading the database that the user wrote the same
      // thing twice. A reused GCM nonce is also catastrophic for the cipher.
      final a = await crypto.encryptString(
        plaintext: 'same',
        key: key,
        documentPath: path,
      );
      final b = await crypto.encryptString(
        plaintext: 'same',
        key: key,
        documentPath: path,
      );

      expect(a.nonce, isNot(b.nonce));
      expect(a.ciphertext, isNot(b.ciphertext));
    });

    test('the nonce is 96 bits', () async {
      final blob = await crypto.encryptString(
        plaintext: 'x',
        key: key,
        documentPath: path,
      );
      expect(blob.nonceBytes.length, AppCrypto.nonceLengthBytes);
    });

    test('the stored blob never contains the plaintext', () async {
      const text = 'RECOGNISABLE-SECRET-STRING';
      final blob = await crypto.encryptString(
        plaintext: text,
        key: key,
        documentPath: path,
      );

      final stored = jsonEncode(blob.toMap());
      expect(stored, isNot(contains('RECOGNISABLE')));
      expect(stored, isNot(contains(text)));
    });

    test('toString does not leak the ciphertext', () async {
      // A blob has to be safe to print by accident.
      final blob = await crypto.encryptString(
        plaintext: 'x',
        key: key,
        documentPath: path,
      );
      expect(blob.toString(), isNot(contains(blob.ciphertext)));
    });
  });

  group('tampering and wrong keys are both rejected', () {
    const path = 'users/abc/journal/xyz';

    Future<EncryptedBlob> blobFor(String text) =>
        crypto.encryptString(plaintext: text, key: key, documentPath: path);

    test('a wrong key fails', () async {
      final blob = await blobFor('private');
      final other = await crypto.newDataKey();

      expect(
        () => crypto.decryptString(blob: blob, key: other, documentPath: path),
        throwsA(
          isA<Failure>().having(
            (f) => f.kind,
            'kind',
            FailureKind.decryptionFailed,
          ),
        ),
      );
    });

    test('a changed ciphertext fails', () async {
      final blob = await blobFor('private');
      final bytes = Uint8List.fromList(blob.ciphertextBytes);
      bytes[0] = bytes[0] ^ 0x01;

      final tampered = EncryptedBlob(
        version: blob.version,
        nonce: blob.nonce,
        ciphertext: base64Encode(bytes),
        mac: blob.mac,
      );

      expect(
        () =>
            crypto.decryptString(blob: tampered, key: key, documentPath: path),
        throwsA(isA<Failure>()),
      );
    });

    test('a changed mac fails', () async {
      final blob = await blobFor('private');
      final bytes = Uint8List.fromList(blob.macBytes);
      bytes[0] = bytes[0] ^ 0x01;

      final tampered = EncryptedBlob(
        version: blob.version,
        nonce: blob.nonce,
        ciphertext: blob.ciphertext,
        mac: base64Encode(bytes),
      );

      expect(
        () =>
            crypto.decryptString(blob: tampered, key: key, documentPath: path),
        throwsA(isA<Failure>()),
      );
    });

    test('a changed nonce fails', () async {
      final blob = await blobFor('private');
      final bytes = Uint8List.fromList(blob.nonceBytes);
      bytes[0] = bytes[0] ^ 0x01;

      final tampered = EncryptedBlob(
        version: blob.version,
        nonce: base64Encode(bytes),
        ciphertext: blob.ciphertext,
        mac: blob.mac,
      );

      expect(
        () =>
            crypto.decryptString(blob: tampered, key: key, documentPath: path),
        throwsA(isA<Failure>()),
      );
    });

    test('a blob moved to another document path fails', () async {
      // This is what the associated data buys. A ciphertext lifted out of one
      // user's journal and written into another's cannot be read there, even
      // with the right key — so a mix-up fails loudly instead of quietly
      // showing one person another person's entry.
      final blob = await blobFor('my private entry');

      expect(
        () => crypto.decryptString(
          blob: blob,
          key: key,
          documentPath: 'users/someone-else/journal/xyz',
        ),
        throwsA(
          isA<Failure>().having(
            (f) => f.kind,
            'kind',
            FailureKind.decryptionFailed,
          ),
        ),
      );
    });

    test('an unknown envelope version fails rather than guessing', () async {
      final blob = await blobFor('x');
      final future = EncryptedBlob(
        version: 99,
        nonce: blob.nonce,
        ciphertext: blob.ciphertext,
        mac: blob.mac,
      );

      expect(
        () => crypto.decryptString(blob: future, key: key, documentPath: path),
        throwsA(isA<Failure>()),
      );
    });
  });

  group('EncryptedBlob parsing', () {
    test('rejects a map that is not a blob', () {
      expect(EncryptedBlob.tryFromMap(null), isNull);
      expect(EncryptedBlob.tryFromMap({}), isNull);
      expect(EncryptedBlob.tryFromMap({'v': 1}), isNull);
      expect(
        EncryptedBlob.tryFromMap({
          'v': '1',
          'nonce': 'a',
          'ciphertext': 'b',
          'mac': 'c',
        }),
        isNull,
      );
    });

    test('round-trips through a map', () async {
      final blob = await crypto.encryptString(
        plaintext: 'x',
        key: key,
        documentPath: 'p',
      );
      final parsed = EncryptedBlob.tryFromMap(blob.toMap());

      expect(parsed?.nonce, blob.nonce);
      expect(parsed?.ciphertext, blob.ciphertext);
      expect(parsed?.mac, blob.mac);
      expect(parsed?.version, blob.version);
    });
  });

  group('RecoveryCode', () {
    test('round-trips a key', () async {
      final bytes = await AppCrypto.keyBytes(key);
      final code = RecoveryCode.encode(bytes);

      expect(RecoveryCode.decode(code), bytes);
    });

    test('is grouped in fours and readable', () async {
      final code = RecoveryCode.encode(await AppCrypto.keyBytes(key));

      expect(code, contains('-'));
      for (final group in code.split('-')) {
        expect(group.length, lessThanOrEqualTo(4));
      }
      // No letters that can be confused with digits by hand.
      expect(code, isNot(matches(RegExp('[ILOU]'))));
    });

    test('accepts a code typed back with the common confusions', () async {
      final bytes = await AppCrypto.keyBytes(key);
      final code = RecoveryCode.encode(bytes);

      // Someone copying by hand writes O for 0 and l for 1.
      final mistyped = code
          .replaceAll('0', 'O')
          .replaceAll('1', 'l')
          .toLowerCase();

      expect(RecoveryCode.decode(mistyped), bytes);
    });

    test('accepts a code with the dashes or spaces removed', () async {
      final bytes = await AppCrypto.keyBytes(key);
      final code = RecoveryCode.encode(bytes);

      expect(RecoveryCode.decode(code.replaceAll('-', '')), bytes);
      expect(RecoveryCode.decode(code.replaceAll('-', ' ')), bytes);
      expect(RecoveryCode.decode('  $code  '), bytes);
    });

    test('rejects a code with a changed character', () async {
      final code = RecoveryCode.encode(await AppCrypto.keyBytes(key));

      // Flip one character in the body and the checksum should catch it.
      final chars = code.split('');
      final index = chars.indexWhere((c) => c != '-');
      chars[index] = chars[index] == '7' ? '8' : '7';

      expect(RecoveryCode.decode(chars.join()), isNull);
      expect(RecoveryCode.isValid(chars.join()), isFalse);
    });

    test('rejects nonsense', () {
      expect(RecoveryCode.decode(''), isNull);
      expect(RecoveryCode.decode('hello'), isNull);
      expect(RecoveryCode.decode('----'), isNull);
    });

    test('rejects a key of the wrong length', () {
      expect(
        () => RecoveryCode.encode(Uint8List(16)),
        throwsA(isA<ArgumentError>()),
      );
    });

    test(
      'exposes its groups for the two-group confirmation at setup',
      () async {
        final code = RecoveryCode.encode(await AppCrypto.keyBytes(key));
        final groups = RecoveryCode.groupsOf(code);

        expect(groups.length, greaterThanOrEqualTo(4));
        expect(groups.first.length, 4);
      },
    );
  });

  group('KeyManager', () {
    late KeyManager manager;
    late InMemoryKeyStore store;

    setUp(() {
      store = InMemoryKeyStore();
      manager = KeyManager(store: store, crypto: crypto);
    });

    test('creates a key and hands back its recovery code', () async {
      final code = await manager.createKey();

      expect(RecoveryCode.isValid(code), isTrue);
      expect(await manager.hasKey(), isTrue);
    });

    test('a new device restores the same key from the code', () async {
      // Spec §14, phase 2: "a second device restores with the code".
      final code = await manager.createKey();
      final original = await manager.debugKeyBytes();

      final secondDevice = KeyManager(
        store: InMemoryKeyStore(),
        crypto: crypto,
      );
      expect(await secondDevice.restoreFromRecoveryCode(code), isTrue);
      expect(await secondDevice.debugKeyBytes(), original);
    });

    test('a restored key decrypts what the first device wrote', () async {
      const path = 'users/abc/journal/1';
      final code = await manager.createKey();

      final blob = await crypto.encryptString(
        plaintext: 'written on the old phone',
        key: await manager.requireKey(),
        documentPath: path,
      );

      final secondDevice = KeyManager(
        store: InMemoryKeyStore(),
        crypto: crypto,
      );
      await secondDevice.restoreFromRecoveryCode(code);

      expect(
        await crypto.decryptString(
          blob: blob,
          key: await secondDevice.requireKey(),
          documentPath: path,
        ),
        'written on the old phone',
      );
    });

    test('a mistyped code is reported as a typo, not as lost data', () async {
      expect(await manager.restoreFromRecoveryCode('not-a-code'), isFalse);
      expect(await manager.hasKey(), isFalse);
    });

    test('requireKey fails clearly when the device has no key', () async {
      // A reinstall looks exactly like this, and it must not crash (spec §11).
      expect(
        manager.requireKey,
        throwsA(
          isA<Failure>()
              .having((f) => f.kind, 'kind', FailureKind.missingEncryptionKey)
              .having((f) => f.retryable, 'retryable', false),
        ),
      );
    });

    test('shows the recovery code again from Settings', () async {
      final code = await manager.createKey();
      expect(await manager.revealRecoveryCode(), code);
    });

    test('cannot show a code it does not have', () async {
      expect(await manager.revealRecoveryCode(), isNull);
    });

    test('forgets the key, for account deletion', () async {
      await manager.createKey();
      await manager.forget();

      expect(await manager.hasKey(), isFalse);
      expect(await store.read(), isNull);
    });
  });
}
