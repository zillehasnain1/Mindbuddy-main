import '../../../core/theme/mood.dart';
import '../../checkin/domain/check_in.dart';

/// One month, looked back on (spec §7.11).
///
/// There is deliberately no "worst day", no comparison with another month and
/// no count of days missed.
class WrappedSummary {
  const WrappedSummary({
    required this.month,
    required this.daysShownUp,
    required this.checkInCount,
    required this.dayMoods,
    required this.commonMood,
    required this.lightestWeekday,
    required this.averageSleep,
    required this.isHardMonth,
  });

  /// The first of the month.
  final DateTime month;

  final int daysShownUp;
  final int checkInCount;

  /// The last mood of each check-in day, in date order.
  final List<(DateTime, Mood)> dayMoods;

  final Mood commonMood;

  /// The weekday that tended to be lightest, or null without enough days.
  final int? lightestWeekday;

  /// Null when sleep was answered on fewer than five days.
  final double? averageSleep;

  /// Half the days or more were low or stressed. It changes the framing, and is
  /// never shown to the user as a label.
  final bool isHardMonth;

  /// Spec §7.11: ready when there are at least this many check-in days.
  static const int minDays = 8;

  static const int _minSleepDays = 5;

  /// Null below [minDays].
  static WrappedSummary? from(DateTime month, List<CheckIn> all) {
    final byDay = <String, List<CheckIn>>{};
    for (final checkIn in all) {
      final day = DateTime.tryParse(checkIn.localDate);
      if (day == null || day.year != month.year || day.month != month.month) {
        continue;
      }
      byDay.putIfAbsent(checkIn.localDate, () => []).add(checkIn);
    }
    if (byDay.length < minDays) return null;

    final dayMoods = <(DateTime, Mood)>[];
    final counts = <Mood, int>{};
    final byWeekday = <int, List<int>>{};
    final sleeps = <double>[];
    var checkInCount = 0;

    for (final key in byDay.keys.toList()..sort()) {
      final day = DateTime.parse(key);
      final entries = byDay[key]!..sort((a, b) => a.at.compareTo(b.at));
      final mood = entries.last.mood;
      checkInCount += entries.length;
      dayMoods.add((day, mood));
      counts[mood] = (counts[mood] ?? 0) + 1;
      byWeekday.putIfAbsent(day.weekday, () => []).add(mood.displayValue);
      for (final entry in entries) {
        if (entry.sleepHours != null) sleeps.add(entry.sleepHours!);
      }
    }

    // On a tie the lighter mood is named.
    final commonMood = counts.keys.reduce((a, b) {
      final byCount = counts[a]!.compareTo(counts[b]!);
      if (byCount != 0) return byCount > 0 ? a : b;
      return a.displayValue > b.displayValue ? a : b;
    });

    final hard = (counts[Mood.low] ?? 0) + (counts[Mood.stressed] ?? 0);

    int? lightest;
    var best = 0.0;
    for (final MapEntry(key: weekday, value: values) in byWeekday.entries) {
      if (values.length < 2) continue;
      final mean = values.reduce((a, b) => a + b) / values.length;
      if (mean > best) {
        best = mean;
        lightest = weekday;
      }
    }

    return WrappedSummary(
      month: DateTime(month.year, month.month),
      daysShownUp: byDay.length,
      checkInCount: checkInCount,
      dayMoods: dayMoods,
      commonMood: commonMood,
      lightestWeekday: lightest,
      averageSleep: sleeps.length < _minSleepDays
          ? null
          : sleeps.reduce((a, b) => a + b) / sleeps.length,
      isHardMonth: hard * 2 >= byDay.length,
    );
  }
}

/// `yyyy-MM`, as used in `/wrapped/:month`.
String monthKey(DateTime month) =>
    '${month.year}-${month.month.toString().padLeft(2, '0')}';

DateTime? monthFromKey(String key) => DateTime.tryParse('$key-01');
