import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logging.dart';

/// One university the user can pick in the semester setup.
class University {
  const University({required this.id, required this.name});

  final String id;
  final String name;

  /// The fallback every list ends with. Its name is localised at the point of
  /// display, so it is not stored here.
  static const String otherId = 'other';
}

/// The university list (spec §17: the owner's own university, plus "Other").
///
/// Only the ones in the bundled file are offered. The file ships empty, so
/// until the owner adds theirs the semester setup leaves the row out
/// altogether — a list whose only entry is "Other" is not a choice.
abstract interface class UniversityRepository {
  Future<List<University>> list();
}

class AssetUniversityRepository implements UniversityRepository {
  const AssetUniversityRepository();

  static const String assetPath = 'assets/content/universities.json';

  @override
  Future<List<University>> list() async {
    try {
      final raw = await rootBundle.loadString(assetPath);
      return parseUniversities(raw);
    } on Object catch (_) {
      // A missing or broken asset must not take the setup screen down: the
      // whole row is optional and skippable.
      Log.failure('universities.load', 'unreadable');
      return const [];
    }
  }
}

class FakeUniversityRepository implements UniversityRepository {
  const FakeUniversityRepository([this.universities = const []]);

  final List<University> universities;

  @override
  Future<List<University>> list() async => universities;
}

/// Parses the bundled file, dropping any entry without both an id and a name.
List<University> parseUniversities(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, Object?>) return const [];

  final entries = decoded['universities'];
  if (entries is! List) return const [];

  final result = <University>[];
  for (final entry in entries) {
    if (entry is! Map<String, Object?>) continue;
    final id = entry['id'];
    final name = entry['name'];
    if (id is! String || name is! String) continue;
    if (id.isEmpty || name.isEmpty) continue;
    if (id == University.otherId) continue;
    result.add(University(id: id, name: name));
  }
  return result;
}

final universityRepositoryProvider = Provider<UniversityRepository>((ref) {
  return const AssetUniversityRepository();
});

final universitiesProvider = FutureProvider<List<University>>((ref) {
  return ref.watch(universityRepositoryProvider).list();
});
