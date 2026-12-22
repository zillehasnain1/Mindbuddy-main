import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/support_contact.dart';

/// Reads the support directory.
///
/// Support must open signed out and offline (spec §6), so the contacts are a
/// bundled asset and are never fetched.
abstract interface class SupportRepository {
  Future<SupportDirectory> load();
}

/// Reads `assets/content/support_pk.json`.
///
/// The file is structured so other countries can be added later by dropping in
/// `support_<cc>.json` and choosing it here.
class AssetSupportRepository implements SupportRepository {
  const AssetSupportRepository({this.countryCode = 'pk'});

  final String countryCode;

  @override
  Future<SupportDirectory> load() async {
    final raw = await rootBundle.loadString(
      'assets/content/support_$countryCode.json',
    );
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return parseSupportDirectory(json);
  }
}

/// A fixed directory, for tests and demo mode.
class FakeSupportRepository implements SupportRepository {
  const FakeSupportRepository(this._directory);

  final SupportDirectory _directory;

  @override
  Future<SupportDirectory> load() async => _directory;
}

/// Turns the content file into a [SupportDirectory].
///
/// Entries missing a name or a phone number are dropped rather than rendered,
/// because the designs' bracketed placeholders must never reach a user
/// (spec §4, change 4). The campus counsellor is in that state until the owner
/// supplies the details.
SupportDirectory parseSupportDirectory(Map<String, dynamic> json) {
  SupportContact? parse(Map<String, dynamic> m) {
    final name = m['name'] as String?;
    final phone = m['phone'] as String?;
    if (name == null || name.trim().isEmpty) return null;
    if (phone == null || phone.trim().isEmpty) return null;

    final verifiedRaw = m['lastVerified'] as String?;
    return SupportContact(
      id: (m['id'] as String?) ?? name.toLowerCase().replaceAll(' ', '-'),
      name: name,
      phone: phone,
      kind: SupportKind.fromKey(m['kind'] as String?),
      hours: m['hours'] as String?,
      source: (m['source'] as String?) ?? 'unknown',
      lastVerified: verifiedRaw == null ? null : DateTime.tryParse(verifiedRaw),
    );
  }

  final emergencyJson = json['emergency'] as Map<String, dynamic>?;

  return SupportDirectory(
    countryName: (json['countryName'] as String?) ?? '',
    hoursConfirmed: json['hoursConfirmed'] == true,
    emergency: emergencyJson == null ? null : parse(emergencyJson),
    contacts: [
      for (final c in (json['contacts'] as List<dynamic>? ?? const []))
        ?parse(c as Map<String, dynamic>),
    ],
  );
}

final supportRepositoryProvider = Provider<SupportRepository>(
  (ref) => const AssetSupportRepository(),
);

final supportDirectoryProvider = FutureProvider<SupportDirectory>(
  (ref) => ref.watch(supportRepositoryProvider).load(),
);
