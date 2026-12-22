import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/env.dart';
import '../../../core/logging.dart';
import '../domain/trusted_contact.dart';

/// Where the trusted contact lives: **this phone, and nowhere else**
/// (spec §11).
///
/// It is kept in the same secure storage as the data key, not in Firestore and
/// not in `LocalPrefs` — `LocalPrefs` is for flags, and this is a real person's
/// name and phone number.
abstract interface class TrustedContactRepository {
  Future<TrustedContact?> read();

  Future<void> save(TrustedContact contact);

  /// Part of "delete my data" and account deletion (spec §11).
  Future<void> clear();
}

class SecureTrustedContactRepository implements TrustedContactRepository {
  SecureTrustedContactRepository({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: false),
            iOptions: IOSOptions(
              // Out of iCloud and out of encrypted backups, like the data key.
              accessibility: KeychainAccessibility.first_unlock_this_device,
              synchronizable: false,
            ),
          );

  final FlutterSecureStorage _storage;

  static const String _key = 'mindbuddy.trustedContact.v1';

  @override
  Future<TrustedContact?> read() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null || raw.isEmpty) return null;

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      return TrustedContact.tryFromJson(decoded);
    } on Object catch (_) {
      // Unreadable is treated as absent: Support still shows the helpline and
      // the emergency number, which never depended on this.
      Log.failure('trustedContact.read', 'unreadable');
      return null;
    }
  }

  @override
  Future<void> save(TrustedContact contact) =>
      _storage.write(key: _key, value: jsonEncode(contact.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

class InMemoryTrustedContactRepository implements TrustedContactRepository {
  InMemoryTrustedContactRepository([this._contact]);

  TrustedContact? _contact;

  @override
  Future<TrustedContact?> read() async => _contact;

  @override
  Future<void> save(TrustedContact contact) async => _contact = contact;

  @override
  Future<void> clear() async => _contact = null;
}

final trustedContactRepositoryProvider = Provider<TrustedContactRepository>((
  ref,
) {
  if (AppConfig.env.isDemo) {
    // Invented, like the rest of demo mode's data.
    return InMemoryTrustedContactRepository(
      const TrustedContact(name: 'Ayesha (sample)', phone: '+92 300 0000000'),
    );
  }
  return SecureTrustedContactRepository();
});

final trustedContactProvider = FutureProvider<TrustedContact?>(
  (ref) => ref.watch(trustedContactRepositoryProvider).read(),
);
