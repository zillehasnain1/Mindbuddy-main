import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../env.dart';
import '../errors/failures.dart';
import '../logging.dart';
import 'app_crypto.dart';
import 'recovery_code.dart';

/// Where the data key lives.
///
/// The real implementation keeps it in the iOS Keychain or the Android
/// Keystore-backed EncryptedSharedPreferences, **excluded from cloud backups**
/// so it cannot leak into an iCloud or Google backup the user did not think
/// about (spec §11).
abstract interface class KeyStore {
  /// The key for this account, or null if this device does not have it.
  ///
  /// Null is a normal state, not an error: it is what a reinstall or a new
  /// phone looks like before the recovery code is entered.
  Future<SecretKey?> read();

  Future<void> write(SecretKey key);

  /// Used by account deletion, which must leave nothing behind (spec §11).
  Future<void> delete();

  Future<bool> exists();
}

class SecureStorageKeyStore implements KeyStore {
  SecureStorageKeyStore({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            // flutter_secure_storage 11 uses EncryptedSharedPreferences with
            // AES-GCM and RSA-OAEP key wrapping by default, so there is no
            // `encryptedSharedPreferences` flag to set any more.
            //
            // `resetOnError: false` matters: the default silently wipes the
            // store when it cannot be read, which would destroy the data key
            // and make every encrypted item unreadable without a word to the
            // user. Failing to read is reported instead, so the recovery
            // code can be asked for.
            aOptions: AndroidOptions(resetOnError: false),
            iOptions: IOSOptions(
              // `first_unlock_this_device` keeps the key out of iCloud and
              // out of an encrypted iTunes backup, so it never leaves this
              // phone (spec §11).
              accessibility: KeychainAccessibility.first_unlock_this_device,
              synchronizable: false,
            ),
          );

  final FlutterSecureStorage _storage;

  static const String _key = 'mindbuddy.datakey.v1';

  @override
  Future<SecretKey?> read() async {
    try {
      final stored = await _storage.read(key: _key);
      if (stored == null) return null;

      final bytes = base64Decode(stored);
      if (bytes.length != RecoveryCode.keyLengthBytes) {
        // A stored value of the wrong length is corrupt, not a key. Treat it as
        // absent rather than handing a broken key to the cipher.
        Log.failure('keystore.read', 'wrong_length');
        return null;
      }
      return SecretKey(bytes);
    } on FormatException {
      Log.failure('keystore.read', 'not_base64');
      return null;
    }
  }

  @override
  Future<void> write(SecretKey key) async {
    final bytes = await AppCrypto.keyBytes(key);
    if (bytes.length != RecoveryCode.keyLengthBytes) {
      throw ArgumentError(
        'the data key must be ${RecoveryCode.keyLengthBytes} bytes',
      );
    }
    await _storage.write(key: _key, value: base64Encode(bytes));
  }

  @override
  Future<void> delete() => _storage.delete(key: _key);

  @override
  Future<bool> exists() async => await read() != null;
}

/// An in-memory key store, for tests and demo mode.
///
/// Demo mode encrypts for real — the same code path, the same cipher — so that
/// a demo exercises the actual encryption rather than a bypass. It just does
/// not persist the key anywhere.
class InMemoryKeyStore implements KeyStore {
  InMemoryKeyStore([this._key]);

  SecretKey? _key;

  @override
  Future<SecretKey?> read() async => _key;

  @override
  Future<void> write(SecretKey key) async => _key = key;

  @override
  Future<void> delete() async => _key = null;

  @override
  Future<bool> exists() async => _key != null;
}

/// The key demo mode uses.
///
/// Fixed, and obviously so: demo mode has no account, no network and no real
/// entries, and it exists to be opened on a fresh clone. A random key here
/// would mean a demo that cannot show an already-written note. It is never
/// used outside demo mode — [keyStoreProvider] is the only thing that reads it.
Uint8List demoDataKeyBytes() => Uint8List.fromList(
  List<int>.generate(RecoveryCode.keyLengthBytes, (i) => (i * 7 + 13) % 256),
);

final keyStoreProvider = Provider<KeyStore>((ref) {
  if (AppConfig.env.isDemo) {
    return InMemoryKeyStore(SecretKey(demoDataKeyBytes()));
  }
  return SecureStorageKeyStore();
});

final appCryptoProvider = Provider<AppCrypto>((ref) => AppCrypto());

/// Creates, restores and forgets the data key.
class KeyManager {
  const KeyManager({required this.store, required this.crypto});

  final KeyStore store;
  final AppCrypto crypto;

  /// Creates a key for a new account and returns its recovery code.
  ///
  /// The code is returned, not stored: it is shown once and the user writes it
  /// down. **It is never uploaded.**
  Future<String> createKey() async {
    final key = await crypto.newDataKey();
    await store.write(key);
    final bytes = await AppCrypto.keyBytes(key);
    return RecoveryCode.encode(bytes);
  }

  /// Restores a key on a new phone from a recovery code.
  ///
  /// Returns false if the code does not decode or its checksum fails, so a typo
  /// is reported as a typo rather than as "your data is unreadable".
  Future<bool> restoreFromRecoveryCode(String code) async {
    final bytes = RecoveryCode.decode(code);
    if (bytes == null) return false;

    await store.write(SecretKey(bytes));
    return true;
  }

  /// The key, or a [Failure] the UI can turn into a sentence.
  ///
  /// This is the one place that decides what "no key on this device" means.
  /// Everything downstream gets either a key or a failure, so no caller has to
  /// remember that a missing key is possible.
  Future<SecretKey> requireKey() async {
    final key = await store.read();
    if (key == null) {
      throw const Failure(
        FailureKind.missingEncryptionKey,
        retryable: false,
        debugHint: 'no key on this device',
      );
    }
    return key;
  }

  Future<bool> hasKey() => store.exists();

  /// Shows the recovery code again, from Settings behind a device unlock.
  ///
  /// Returns null when this device does not hold the key, which is the honest
  /// answer: the app cannot show a code it does not have.
  Future<String?> revealRecoveryCode() async {
    final key = await store.read();
    if (key == null) return null;
    return RecoveryCode.encode(await AppCrypto.keyBytes(key));
  }

  /// Removes the key from this device. Part of account deletion.
  Future<void> forget() => store.delete();

  /// Raw bytes, for the tests that check the round trip.
  Future<Uint8List?> debugKeyBytes() async {
    final key = await store.read();
    return key == null ? null : AppCrypto.keyBytes(key);
  }
}

final keyManagerProvider = Provider<KeyManager>((ref) {
  return KeyManager(
    store: ref.watch(keyStoreProvider),
    crypto: ref.watch(appCryptoProvider),
  );
});
