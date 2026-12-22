import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/local/local_prefs.dart';
import '../../../core/logging.dart';
import '../../../core/time/app_clock.dart';
import '../domain/suggestion.dart';
import '../domain/suggestion_engine.dart';

/// Reads the suggestion catalogue (spec §10).
///
/// A bundled asset, so suggestions work with no signal — which matters,
/// because the moment a student most needs one is not the moment to depend on
/// a network.
abstract interface class SuggestionRepository {
  Future<List<Suggestion>> load();
}

class AssetSuggestionRepository implements SuggestionRepository {
  const AssetSuggestionRepository();

  @override
  Future<List<Suggestion>> load() async {
    final raw = await rootBundle.loadString('assets/content/suggestions.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return parseSuggestions(json);
  }
}

class FakeSuggestionRepository implements SuggestionRepository {
  const FakeSuggestionRepository(this._suggestions);

  final List<Suggestion> _suggestions;

  @override
  Future<List<Suggestion>> load() async => _suggestions;
}

/// Turns the content file into a list.
///
/// An entry the parser cannot read is dropped and counted, rather than
/// crashing the screen that asked for a suggestion. Dropping it is safe: the
/// engine falls through to the next item of the same kind.
List<Suggestion> parseSuggestions(Map<String, dynamic> json) {
  final entries = json['suggestions'] as List<dynamic>? ?? const [];
  final out = <Suggestion>[];
  var dropped = 0;

  for (final entry in entries) {
    final parsed = entry is Map<String, dynamic>
        ? Suggestion.tryFromJson(entry)
        : null;
    if (parsed == null) {
      dropped++;
      continue;
    }
    out.add(parsed);
  }

  if (dropped > 0) Log.failure('suggestions.parse', 'dropped_$dropped');
  return out;
}

/// What the user has seen and what they found helpful (spec §10).
///
/// Ids and dates only. Nothing the user wrote goes in here, so it is kept
/// beside the other local flags rather than encrypted.
class SuggestionHistory {
  const SuggestionHistory({this.shownOn = const {}, this.helpful = const {}});

  /// Suggestion id to the `yyyy-MM-dd` it was last shown.
  final Map<String, String> shownOn;

  /// Ids the user marked helpful.
  final Set<String> helpful;

  Map<String, Object?> toJson() => {
    'shownOn': shownOn,
    'helpful': helpful.toList(),
  };

  static SuggestionHistory fromJson(Map<String, Object?> json) {
    return SuggestionHistory(
      shownOn: {
        for (final entry
            in (json['shownOn'] as Map<Object?, Object?>? ?? const {}).entries)
          if (entry.key is String && entry.value is String)
            entry.key! as String: entry.value! as String,
      },
      helpful: {
        for (final id in (json['helpful'] as List<Object?>? ?? const []))
          if (id is String) id,
      },
    );
  }

  /// Ids shown within three days of [today], which the engine down-ranks.
  Set<String> shownWithin(DateTime today, {int days = 3}) {
    final cutoff = today.subtract(Duration(days: days));
    return {
      for (final entry in shownOn.entries)
        if ((DateTime.tryParse(entry.value) ?? DateTime(2000)).isAfter(cutoff))
          entry.key,
    };
  }
}

/// Keeps [SuggestionHistory] on the phone.
class SuggestionHistoryStore {
  const SuggestionHistoryStore({required this.prefs, required this.clock});

  final LocalPrefs prefs;
  final AppClock clock;

  /// Entries older than this are dropped on write, so the record cannot grow
  /// without limit on a phone the app lives on for years.
  static const int keepDays = 30;

  Future<SuggestionHistory> read() async {
    final raw = await prefs.getString(PrefKeys.suggestionHistory);
    if (raw == null || raw.isEmpty) return const SuggestionHistory();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return const SuggestionHistory();
      return SuggestionHistory.fromJson(decoded);
    } on FormatException {
      Log.failure('suggestions.history', 'unreadable');
      return const SuggestionHistory();
    }
  }

  Future<void> recordShown(String id) async {
    final history = await read();
    final cutoff = clock.now().subtract(const Duration(days: keepDays));

    final shownOn = {
      for (final entry in history.shownOn.entries)
        if ((DateTime.tryParse(entry.value) ?? DateTime(2000)).isAfter(cutoff))
          entry.key: entry.value,
      id: clock.localDate(),
    };

    await _write(SuggestionHistory(shownOn: shownOn, helpful: history.helpful));
  }

  Future<void> setHelpful(String id, {required bool helpful}) async {
    final history = await read();
    final updated = {...history.helpful};
    if (helpful) {
      updated.add(id);
    } else {
      updated.remove(id);
    }
    await _write(SuggestionHistory(shownOn: history.shownOn, helpful: updated));
  }

  /// Rule 5's "at most once a week" (spec §10).
  Future<bool> counsellorOfferedWithinWeek() async {
    final raw = await prefs.getString(PrefKeys.counsellorOfferedOn);
    final at = raw == null ? null : DateTime.tryParse(raw);
    if (at == null) return false;
    return clock.now().difference(at).inDays < 7;
  }

  Future<void> recordCounsellorOffered() =>
      prefs.setString(PrefKeys.counsellorOfferedOn, clock.localDate());

  Future<void> _write(SuggestionHistory history) =>
      prefs.setString(PrefKeys.suggestionHistory, jsonEncode(history.toJson()));
}

final suggestionRepositoryProvider = Provider<SuggestionRepository>(
  (ref) => const AssetSuggestionRepository(),
);

final suggestionHistoryStoreProvider = Provider<SuggestionHistoryStore>((ref) {
  return SuggestionHistoryStore(
    prefs: ref.watch(localPrefsProvider),
    clock: ref.watch(appClockProvider),
  );
});

/// The catalogue, read once per launch.
final suggestionCatalogueProvider = FutureProvider<List<Suggestion>>(
  (ref) => ref.watch(suggestionRepositoryProvider).load(),
);

final suggestionEngineProvider = FutureProvider<SuggestionEngine>((ref) async {
  final catalogue = await ref.watch(suggestionCatalogueProvider.future);
  return SuggestionEngine(catalogue);
});
