import 'dart:convert';
import 'dart:typed_data';

/// An encrypted value as it is stored in Firestore (spec §11).
///
/// `{v, nonce, ciphertext, mac}`. The Firestore rules check exactly this shape
/// and cap the ciphertext size, so a client cannot park arbitrary data in a
/// field the rules believe is a blob.
class EncryptedBlob {
  const EncryptedBlob({
    required this.version,
    required this.nonce,
    required this.ciphertext,
    required this.mac,
  });

  /// The envelope version, so a future change of algorithm can be rolled out
  /// without guessing how an old value was encrypted.
  static const int currentVersion = 1;

  final int version;

  /// Base64. A fresh random nonce every single time — never reused, never
  /// derived from a counter.
  final String nonce;

  /// Base64.
  final String ciphertext;

  /// Base64. The GCM authentication tag.
  final String mac;

  Map<String, Object?> toMap() => {
    'v': version,
    'nonce': nonce,
    'ciphertext': ciphertext,
    'mac': mac,
  };

  static EncryptedBlob? tryFromMap(Map<String, Object?>? map) {
    if (map == null) return null;

    final version = map['v'];
    final nonce = map['nonce'];
    final ciphertext = map['ciphertext'];
    final mac = map['mac'];

    if (version is! int ||
        nonce is! String ||
        ciphertext is! String ||
        mac is! String) {
      return null;
    }

    return EncryptedBlob(
      version: version,
      nonce: nonce,
      ciphertext: ciphertext,
      mac: mac,
    );
  }

  Uint8List get nonceBytes => base64Decode(nonce);
  Uint8List get ciphertextBytes => base64Decode(ciphertext);
  Uint8List get macBytes => base64Decode(mac);

  /// Deliberately says nothing about the contents.
  ///
  /// A blob must be safe to put in a log line or an error message by accident,
  /// which means its `toString` must never include the ciphertext.
  @override
  String toString() =>
      'EncryptedBlob(v$version, ${ciphertextBytes.length} bytes)';
}
