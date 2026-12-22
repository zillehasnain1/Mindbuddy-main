import 'dart:typed_data';

/// The recovery code: the data key itself, written so a person can copy it
/// down (spec §11).
///
/// A 256-bit key becomes 52 characters of Crockford base32 in groups of four,
/// plus a two-character checksum:
///
/// ```
/// MIND-BUDY-7K3Q-…-9F2H-X4
/// ```
///
/// It is shown once at setup and again in Settings behind a device unlock.
/// **It is never uploaded.** Losing it means encrypted items cannot be read on
/// a new phone — not by the user, not by the owner of the Firebase project, not
/// by anybody. The app says so plainly before it asks the user to save it.
abstract final class RecoveryCode {
  /// Crockford base32: no I, L, O or U, so a handwritten code cannot be
  /// misread as a digit, and no swear words can appear in a group.
  static const String _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

  /// Characters a person is likely to write in place of the real one.
  static const Map<String, String> _confusions = {
    'I': '1',
    'L': '1',
    'O': '0',
    'U': 'V',
  };

  static const int keyLengthBytes = 32;
  static const int _groupSize = 4;

  /// Encodes a 32-byte key as a grouped, checksummed string.
  static String encode(Uint8List key) {
    if (key.length != keyLengthBytes) {
      throw ArgumentError.value(
        key.length,
        'key',
        'a recovery code encodes exactly $keyLengthBytes bytes',
      );
    }

    final body = _toBase32(key);
    final checksum = _checksum(body);
    return _group('$body$checksum');
  }

  /// Decodes a recovery code back to the key.
  ///
  /// Returns null if the code does not decode or the checksum does not match,
  /// so a typo is caught before the app tries — and fails — to decrypt
  /// everything with a wrong key.
  static Uint8List? decode(String input) {
    final cleaned = normalise(input);
    if (cleaned.length < 3) return null;

    final body = cleaned.substring(0, cleaned.length - 2);
    final checksum = cleaned.substring(cleaned.length - 2);
    if (_checksum(body) != checksum) return null;

    final bytes = _fromBase32(body);
    if (bytes == null || bytes.length != keyLengthBytes) return null;
    return bytes;
  }

  /// True when a code is well formed and its checksum matches.
  static bool isValid(String input) => decode(input) != null;

  /// Strips spaces and dashes, upper-cases, and fixes the letters people
  /// commonly mistake for digits.
  ///
  /// This is what makes a code copied off paper work: someone who writes `O`
  /// for zero or `l` for one still gets in.
  static String normalise(String input) {
    final buffer = StringBuffer();
    for (final rune in input.toUpperCase().runes) {
      final char = String.fromCharCode(rune);
      if (char == ' ' || char == '-' || char == '\n' || char == '\t') continue;
      buffer.write(_confusions[char] ?? char);
    }
    return buffer.toString();
  }

  /// Splits into groups of four for display.
  static String _group(String raw) {
    final groups = <String>[];
    for (var i = 0; i < raw.length; i += _groupSize) {
      groups.add(raw.substring(i, (i + _groupSize).clamp(0, raw.length)));
    }
    return groups.join('-');
  }

  /// The groups, for the two-group confirmation at setup (spec §7.1).
  static List<String> groupsOf(String code) =>
      _group(normalise(code)).split('-');

  static String _toBase32(Uint8List bytes) {
    final out = StringBuffer();
    var buffer = 0;
    var bits = 0;

    for (final byte in bytes) {
      buffer = (buffer << 8) | byte;
      bits += 8;
      while (bits >= 5) {
        out.write(_alphabet[(buffer >> (bits - 5)) & 0x1F]);
        bits -= 5;
      }
    }
    if (bits > 0) {
      out.write(_alphabet[(buffer << (5 - bits)) & 0x1F]);
    }
    return out.toString();
  }

  static Uint8List? _fromBase32(String input) {
    var buffer = 0;
    var bits = 0;
    final out = <int>[];

    for (final rune in input.runes) {
      final index = _alphabet.indexOf(String.fromCharCode(rune));
      if (index < 0) return null;

      buffer = (buffer << 5) | index;
      bits += 5;
      if (bits >= 8) {
        out.add((buffer >> (bits - 8)) & 0xFF);
        bits -= 8;
      }
    }
    return Uint8List.fromList(out);
  }

  /// Two characters derived from the whole body.
  ///
  /// This is a typo check, not a security measure: the key's own secrecy is
  /// what protects the data, and the checksum only stops the app trying to
  /// decrypt with a mistyped key.
  static String _checksum(String body) {
    var hash = 0x811C9DC5;
    for (final rune in body.runes) {
      hash ^= rune;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    final a = _alphabet[(hash >> 5) & 0x1F];
    final b = _alphabet[hash & 0x1F];
    return '$a$b';
  }
}
