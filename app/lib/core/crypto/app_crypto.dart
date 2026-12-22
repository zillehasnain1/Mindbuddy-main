import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../errors/failures.dart';
import 'encrypted_blob.dart';

/// On-device encryption (spec §11).
///
/// AES-256-GCM, a fresh random nonce every time, and **the document path as
/// associated data**. Only `package:cryptography`'s standard primitives are
/// used: there is no home-made crypto here, no custom KDF and no key
/// stretching, because the key is already 256 random bits.
///
/// The associated data matters more than it looks. It binds a blob to the place
/// it was stored, so a ciphertext copied from one document to another — say,
/// from one user's journal entry into another's — fails to decrypt rather than
/// silently producing the wrong plaintext under the wrong owner.
class AppCrypto {
  AppCrypto({AesGcm? algorithm})
    : _algorithm = algorithm ?? AesGcm.with256bits();

  final AesGcm _algorithm;

  /// 96 bits, the size GCM is specified for.
  static const int nonceLengthBytes = 12;

  /// Encrypts [plaintext], binding it to [documentPath].
  ///
  /// [documentPath] is the Firestore path the blob will live at, for example
  /// `users/abc/journal/xyz`. Decryption must be given the same string.
  Future<EncryptedBlob> encryptString({
    required String plaintext,
    required SecretKey key,
    required String documentPath,
  }) async {
    final box = await _algorithm.encrypt(
      utf8.encode(plaintext),
      secretKey: key,
      nonce: _algorithm.newNonce(),
      aad: utf8.encode(documentPath),
    );

    return EncryptedBlob(
      version: EncryptedBlob.currentVersion,
      nonce: base64Encode(box.nonce),
      ciphertext: base64Encode(box.cipherText),
      mac: base64Encode(box.mac.bytes),
    );
  }

  /// Encrypts a JSON-serialisable map.
  ///
  /// Journal entries, letters, chat messages and burnout results all store a
  /// whole object rather than one string, so that adding a field later does not
  /// need a second encrypted column.
  Future<EncryptedBlob> encryptJson({
    required Map<String, Object?> payload,
    required SecretKey key,
    required String documentPath,
  }) {
    return encryptString(
      plaintext: jsonEncode(payload),
      key: key,
      documentPath: documentPath,
    );
  }

  /// Decrypts a blob.
  ///
  /// Throws [Failure] with [FailureKind.decryptionFailed] if the key is wrong,
  /// the path does not match, or a single bit has been changed. GCM detects all
  /// three the same way, and the app must not try to tell them apart: a
  /// tampered blob and a wrong key are both "this cannot be read".
  Future<String> decryptString({
    required EncryptedBlob blob,
    required SecretKey key,
    required String documentPath,
  }) async {
    if (blob.version != EncryptedBlob.currentVersion) {
      throw const Failure(
        FailureKind.decryptionFailed,
        retryable: false,
        debugHint: 'unknown envelope version',
      );
    }

    try {
      final clear = await _algorithm.decrypt(
        SecretBox(
          blob.ciphertextBytes,
          nonce: blob.nonceBytes,
          mac: Mac(blob.macBytes),
        ),
        secretKey: key,
        aad: utf8.encode(documentPath),
      );
      return utf8.decode(clear);
    } on SecretBoxAuthenticationError {
      throw const Failure(
        FailureKind.decryptionFailed,
        retryable: false,
        debugHint: 'authentication failed',
      );
    } on FormatException {
      throw const Failure(
        FailureKind.decryptionFailed,
        retryable: false,
        debugHint: 'not valid utf-8',
      );
    }
  }

  /// Decrypts a blob written by [encryptJson].
  Future<Map<String, Object?>> decryptJson({
    required EncryptedBlob blob,
    required SecretKey key,
    required String documentPath,
  }) async {
    final text = await decryptString(
      blob: blob,
      key: key,
      documentPath: documentPath,
    );

    final decoded = jsonDecode(text);
    if (decoded is! Map<String, Object?>) {
      throw const Failure(
        FailureKind.decryptionFailed,
        retryable: false,
        debugHint: 'payload is not an object',
      );
    }
    return decoded;
  }

  /// A new random 256-bit data key.
  ///
  /// `AesGcm.newSecretKey` uses the platform's secure random. Nothing here
  /// derives a key from a password, a user ID or a device identifier — those
  /// would all be guessable, and the recovery code exists precisely so the key
  /// does not have to be derivable.
  Future<SecretKey> newDataKey() => _algorithm.newSecretKey();

  static Future<Uint8List> keyBytes(SecretKey key) async =>
      Uint8List.fromList(await key.extractBytes());
}
