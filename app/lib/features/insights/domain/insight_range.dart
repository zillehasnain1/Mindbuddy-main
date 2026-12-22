import '../../../core/theme/mood.dart';
import '../../checkin/domain/check_in.dart';

/// How far back Insights is looking (spec §7.6).
enum InsightRange {
  week(7),
  month(30),
  semester(120);

  const InsightRange(this.days);

  /// How many days back the range covers, counting today.
  final int days;
}

/// One day's check-ins, rolled up.
///
/// A day with several check-ins becomes one point: the mood is the mean of
/// that day's moods on the display scale, which is what the bar chart shows.
class DaySummary {
  const DaySummary({
    required this.localDate,
    required this.date,
    required this.moodValue,
    required this.mood,
    required this.stress,
    required this.sleepHours,
    required this.tags,
    required this.count,
  });

  /// `yyyy-MM-dd`, the user's own day (spec §11).
  final String localDate;

  /// Midnight of [localDate], for the axis.
  final DateTime date;

  /// The mean of the day's moods, 1 to 5. Null on a day with no check-in.
  final double? moodValue;

  /// The mood nearest [moodValue], for the Buddy face on the bar.
  final Mood? mood;

  /// The mean of the day's stress answers, or null if none were given.
  final double? stress;

  /// The day's sleep answer, or the mean if more than one was given.
  final double? sleepHours;

  /// Every tag used that day, preset ids and custom names together.
  final Set<String> tags;

  /// How many check-ins the day holds.
  final int count;

  bool get hasCheckIn => count > 0;

  /// An empty day, so the chart's axis keeps its gaps instead of closing them.
  factory DaySummary.empty(String localDate, DateTime date) => DaySummary(
    localDate: localDate,
    date: date,
    moodValue: null,
    mood: null,
    stress: null,
    sleepHours: null,
    tags: const {},
    count: 0,
  );
}

/// Rolls check-ins up into one summary per day, oldest first, with the days
/// that have no check-in included as gaps.
///
/// All of this runs on the phone (spec §3).
List<DaySummary> summariseByDay({
  required List<CheckIn> checkIns,
  required DateTime today,
  required int days,
}) {
  final byDate = <String, List<CheckIn>>{};
  for (final checkIn in checkIns) {
    byDate.putIfAbsent(checkIn.localDate, () => []).add(checkIn);
  }

  final out = <DaySummary>[];
  for (var back = days - 1; back >= 0; back--) {
    final date = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(Duration(days: back));
    final key = formatLocalDate(date);
    final forDay = byDate[key];

    if (forDay == null || forDay.isEmpty) {
      out.add(DaySummary.empty(key, date));
      continue;
    }

    final moodMean =
        forDay.map((c) => c.mood.displayValue).reduce((a, b) => a + b) /
        forDay.length;

    final stresses = forDay
        .map((c) => c.stress)
        .whereType<int>()
        .toList(growable: false);
    final sleeps = forDay
        .map((c) => c.sleepHours)
        .whereType<double>()
        .toList(growable: false);

    out.add(
      DaySummary(
        localDate: key,
        date: date,
        moodValue: moodMean,
        mood: Mood.values[(moodMean.round() - 1).clamp(0, 4)],
        stress: stresses.isEmpty
            ? null
            : stresses.reduce((a, b) => a + b) / stresses.length,
        sleepHours: sleeps.isEmpty
            ? null
            : sleeps.reduce((a, b) => a + b) / sleeps.length,
        tags: {
          for (final checkIn in forDay) ...checkIn.tags,
          for (final checkIn in forDay) ...checkIn.customTags,
        },
        count: forDay.length,
      ),
    );
  }

  return out;
}

/// How often each mood appears across a range, for the donut.
Map<Mood, int> moodShare(List<CheckIn> checkIns) {
  final counts = <Mood, int>{for (final mood in Mood.values) mood: 0};
  for (final checkIn in checkIns) {
    counts[checkIn.mood] = (counts[checkIn.mood] ?? 0) + 1;
  }
  return counts;
}

/// `yyyy-MM-dd`. The same format the documents store, so a day never shifts
/// because of a timezone (spec §11).
String formatLocalDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
