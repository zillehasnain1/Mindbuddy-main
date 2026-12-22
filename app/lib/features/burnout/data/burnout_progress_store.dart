import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/local/local_prefs.dart';
import '../../../core/logging.dart';
import '../../../core/time/app_clock.dart';
import '../domain/burnout_record.dart';

/// Keeps a part-finished check on the phone for 7 days (spec §7.8).
///
/// This never reaches Firestore. Answers to a screening questionnaire are not
/// something to sync half-done, and the user can walk away from the check at
/// any point without leaving a trail on a server.
class BurnoutProgressStore {
  BurnoutProgressStore({required LocalPrefs prefs, required AppClock clock})
    : this._(prefs, clock);

  BurnoutProgressStore._(this._prefs, this._clock);

  final LocalPrefs _prefs;
  final AppClock _clock;

  /// Returns the saved progress, or null if there is none, it cannot be read,
  /// it is older than 7 days, or it came from a different instrument version.
  ///
  /// Stale progress is cleared as it is read, so a user who comes back after
  /// three weeks starts clean rather than resuming half an old questionnaire.
  Future<BurnoutProgress?> read({required int instrumentVersion}) async {
    final raw = await _prefs.getString(PrefKeys.burnoutProgress);
    if (raw == null || raw.isEmpty) return null;

    BurnoutProgress? progress;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        progress = BurnoutProgress.tryFromJson(decoded);
      }
    } on FormatException {
      progress = null;
    }

    if (progress == null) {
      await clear();
      return null;
    }

    if (progress.isStale(_clock.now()) ||
        progress.instrumentVersion != instrumentVersion) {
      // A corrected instrument means the old answers are answers to different
      // questions. Scoring them together would be wrong (spec §9).
      Log.event('burnout.progress.discarded');
      await clear();
      return null;
    }

    return progress;
  }

  Future<void> save(BurnoutProgress progress) async {
    await _prefs.setString(
      PrefKeys.burnoutProgress,
      jsonEncode(progress.toJson()),
    );
  }

  Future<void> clear() => _prefs.remove(PrefKeys.burnoutProgress);
}

final burnoutProgressStoreProvider = Provider<BurnoutProgressStore>((ref) {
  return BurnoutProgressStore(
    prefs: ref.watch(localPrefsProvider),
    clock: ref.watch(appClockProvider),
  );
});
