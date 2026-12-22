import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/mood.dart';
import '../../../core/time/app_clock.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../checkin/data/check_in_repository.dart';
import '../../checkin/domain/check_in.dart';
import '../../exam/presentation/exam_controller.dart';
import '../data/suggestion_repository.dart';
import '../domain/suggestion_engine.dart';

/// The signed-in uid, or null. Everything that reads the user's own data goes
/// through this rather than reaching for Firebase Auth itself.
final currentUidProvider = Provider<String?>(
  (ref) => ref.watch(authSnapshotProvider).user?.uid,
);

/// Today's check-ins, newest first. Several a day are allowed (spec §7.2).
final todayCheckInsProvider = StreamProvider<List<CheckIn>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream<List<CheckIn>>.value(const []);

  final clock = ref.watch(appClockProvider);
  return ref.watch(checkInRepositoryProvider).watchDay(uid, clock.localDate());
});

/// The most recent check-in of today, which is the one Home shows.
final todayCheckInProvider = Provider<CheckIn?>((ref) {
  final today = ref.watch(todayCheckInsProvider).value ?? const <CheckIn>[];
  return today.isEmpty ? null : today.first;
});

/// Check-ins over the last `days` days, oldest first.
final recentCheckInsProvider = StreamProvider.family<List<CheckIn>, int>((
  ref,
  days,
) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream<List<CheckIn>>.value(const []);

  final clock = ref.watch(appClockProvider);
  final now = clock.now();
  return ref
      .watch(checkInRepositoryProvider)
      .watchRange(
        uid,
        clock.localDate(now.subtract(Duration(days: days - 1))),
        clock.localDate(now),
      );
});

/// How many of the last seven check-in **days** were low or stressed.
///
/// Days, not entries: two low check-ins on one day are one hard day, which is
/// what spec §10's rule 5 counts.
int lowOrStressedDays(List<CheckIn> recent) {
  final days = <String>{};
  for (final checkIn in recent) {
    if (checkIn.mood == Mood.low || checkIn.mood == Mood.stressed) {
      days.add(checkIn.localDate);
    }
  }
  return days.length;
}

/// Today's one suggestion (spec §10).
///
/// Null while the catalogue is still loading, and null if no rule produced
/// anything — in which case Home shows no card rather than an empty one.
final homeSuggestionProvider = FutureProvider<SuggestionResult?>((ref) async {
  final engine = await ref.watch(suggestionEngineProvider.future);
  final clock = ref.watch(appClockProvider);
  final history = ref.watch(suggestionHistoryStoreProvider);

  final today = ref.watch(todayCheckInProvider);
  final recent =
      ref.watch(recentCheckInsProvider(7)).value ?? const <CheckIn>[];
  final nextExam = ref.watch(examModeProvider).next;

  final stored = await history.read();

  final result = engine.pick(
    SuggestionInput(
      now: clock.now(),
      mood: today?.mood,
      stress: today?.stress,
      sleepHours: today?.sleepHours,
      todayTags: today?.tags.toSet() ?? const {},
      lowOrStressedDaysInLast7: lowOrStressedDays(recent),
      counsellorOfferedWithinWeek: await history.counsellorOfferedWithinWeek(),
      helpfulIds: stored.helpful,
      shownWithinThreeDays: stored.shownWithin(clock.now()),
      examInHours: nextExam?.at.difference(clock.now()).inHours,
      // The on-phone safety layer arrives with feature 2 and is wired in
      // there. Until then nothing sets this, and rule 1 cannot misfire.
      safetyConcern: false,
    ),
  );

  if (result != null) {
    // Remembering what was shown is what makes "avoid repeats within three
    // days" work, so it happens here rather than in the widget — a rebuild
    // must not count as a second showing.
    await history.recordShown(result.suggestion.id);
    if (result.offerCounsellor || result.rule == SuggestionRule.hardWeek) {
      await history.recordCounsellorOffered();
    }
  }
  return result;
});
