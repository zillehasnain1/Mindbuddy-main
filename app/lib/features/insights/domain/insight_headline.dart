import '../../../core/theme/mood.dart';
import 'insight_range.dart';

/// What the headline at the top of Insights is saying (spec §7.6).
///
/// The headline states a finding, from rules, on the phone. It is deliberately
/// a small vocabulary: a sentence generator that can say anything can also say
/// something untrue about a bad fortnight.
enum HeadlineKind {
  /// Not enough check-ins yet. Carries how many more are wanted.
  needMore,

  /// The second half of the range averaged clearly higher than the first.
  liftedLater,

  /// The second half averaged clearly lower.
  dippedLater,

  /// One weekday stands out as the lightest.
  brightestWeekday,

  /// One weekday stands out as the heaviest.
  heaviestWeekday,

  /// Stress came down across the range.
  stressEased,

  /// Stress went up across the range.
  stressRose,

  /// One mood accounts for most of the range.
  mostlyOneMood,

  /// Nothing stood out. Said plainly rather than dressed up.
  steady,
}

/// A headline, with whatever its wording needs.
class InsightHeadline {
  const InsightHeadline({
    required this.kind,
    this.moreNeeded = 0,
    this.weekday,
    this.mood,
  });

  final HeadlineKind kind;

  /// For [HeadlineKind.needMore]: how many more check-ins are wanted.
  final int moreNeeded;

  /// 1 (Monday) to 7, for the weekday headlines.
  final int? weekday;

  /// For [HeadlineKind.mostlyOneMood].
  final Mood? mood;
}

/// How many check-in days a range needs before the headline says anything
/// about it at all.
///
/// Lower than `PatternRules.minCheckInDays` on purpose: "your week got lighter
/// after Wednesday" is a description of the days on the chart, not a claim
/// about a tendency, so it needs less behind it. Anything stronger than a
/// description is a pattern and goes through the pattern rules.
const int minDaysForHeadline = 5;

/// Picks one headline for a range. Rules are tried in order and the first that
/// fires wins.
InsightHeadline headlineFor(List<DaySummary> days) {
  final withCheckIn = days.where((day) => day.hasCheckIn).toList();

  if (withCheckIn.length < minDaysForHeadline) {
    return InsightHeadline(
      kind: HeadlineKind.needMore,
      moreNeeded: minDaysForHeadline - withCheckIn.length,
    );
  }

  // 1. Did the range turn? Compare the two halves of the days that have a
  //    check-in, so a quiet patch in the middle does not count as a dip.
  final half = withCheckIn.length ~/ 2;
  final first = _mean(withCheckIn.take(half));
  final second = _mean(withCheckIn.skip(withCheckIn.length - half));
  if (first != null && second != null && half >= 3) {
    final change = second - first;
    if (change >= 0.7) {
      return const InsightHeadline(kind: HeadlineKind.liftedLater);
    }
    if (change <= -0.7) {
      return const InsightHeadline(kind: HeadlineKind.dippedLater);
    }
  }

  // 2. Does one weekday stand out? Only once there are two of each, otherwise
  //    "Tuesdays are hard" rests on a single Tuesday.
  final byWeekday = <int, List<DaySummary>>{};
  for (final day in withCheckIn) {
    byWeekday.putIfAbsent(day.date.weekday, () => []).add(day);
  }
  final repeated = byWeekday.entries.where((e) => e.value.length >= 2).toList();
  if (repeated.length >= 3) {
    final means = <int, double>{
      for (final entry in repeated) entry.key: ?_mean(entry.value),
    };
    if (means.length >= 3) {
      final overall = _mean(withCheckIn)!;
      final sorted = means.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      if (sorted.first.value - overall >= 0.7) {
        return InsightHeadline(
          kind: HeadlineKind.brightestWeekday,
          weekday: sorted.first.key,
        );
      }
      if (overall - sorted.last.value >= 0.7) {
        return InsightHeadline(
          kind: HeadlineKind.heaviestWeekday,
          weekday: sorted.last.key,
        );
      }
    }
  }

  // 3. Did stress move? Only where it was answered often enough to mean
  //    something — stress is optional on every check-in (spec §7.3).
  final stressed = withCheckIn
      .where((day) => day.stress != null)
      .toList(growable: false);
  if (stressed.length >= minDaysForHeadline) {
    final stressHalf = stressed.length ~/ 2;
    final firstStress = _meanStress(stressed.take(stressHalf));
    final lastStress = _meanStress(stressed.skip(stressed.length - stressHalf));
    if (firstStress != null && lastStress != null && stressHalf >= 2) {
      // The stress slider is 0 to 10, so 1.5 is the same sort of step as 0.7
      // on the 1-to-5 mood scale.
      if (firstStress - lastStress >= 1.5) {
        return const InsightHeadline(kind: HeadlineKind.stressEased);
      }
      if (lastStress - firstStress >= 1.5) {
        return const InsightHeadline(kind: HeadlineKind.stressRose);
      }
    }
  }

  // 4. Was it mostly one mood?
  final counts = <Mood, int>{};
  for (final day in withCheckIn) {
    if (day.mood != null) counts[day.mood!] = (counts[day.mood!] ?? 0) + 1;
  }
  if (counts.isNotEmpty) {
    final top = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
    if (top.value / withCheckIn.length >= 0.6) {
      return InsightHeadline(kind: HeadlineKind.mostlyOneMood, mood: top.key);
    }
  }

  return const InsightHeadline(kind: HeadlineKind.steady);
}

double? _mean(Iterable<DaySummary> days) {
  final values = days
      .map((day) => day.moodValue)
      .whereType<double>()
      .toList(growable: false);
  if (values.isEmpty) return null;
  return values.reduce((a, b) => a + b) / values.length;
}

double? _meanStress(Iterable<DaySummary> days) {
  final values = days
      .map((day) => day.stress)
      .whereType<double>()
      .toList(growable: false);
  if (values.isEmpty) return null;
  return values.reduce((a, b) => a + b) / values.length;
}
