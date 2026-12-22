import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/mood.dart';
import '../../../core/time/app_clock.dart';
import '../../burnout/domain/burnout_record.dart';
import '../../burnout/presentation/burnout_controller.dart';
import '../../checkin/domain/check_in.dart';
import '../../exam/domain/exam.dart';
import '../../exam/presentation/exam_controller.dart';
import '../../home/presentation/home_controller.dart';
import '../domain/insight_headline.dart';
import '../domain/insight_pattern.dart';
import '../domain/insight_range.dart';

/// Which range Insights is showing (spec §7.6).
class InsightRangeController extends Notifier<InsightRange> {
  @override
  InsightRange build() => InsightRange.week;

  void select(InsightRange range) => state = range;
}

final insightRangeProvider =
    NotifierProvider<InsightRangeController, InsightRange>(
      InsightRangeController.new,
    );

/// The check-ins in the chosen range.
final rangeCheckInsProvider = Provider<AsyncValue<List<CheckIn>>>((ref) {
  final range = ref.watch(insightRangeProvider);
  return ref.watch(recentCheckInsProvider(range.days));
});

/// One summary per day, oldest first, gaps included.
final daySummariesProvider = Provider<List<DaySummary>>((ref) {
  final range = ref.watch(insightRangeProvider);
  final checkIns = ref.watch(rangeCheckInsProvider).value ?? const [];
  return summariseByDay(
    checkIns: checkIns,
    today: ref.watch(appClockProvider).now(),
    days: range.days,
  );
});

/// How often each mood appears in the range, for the donut.
final moodShareProvider = Provider<Map<Mood, int>>((ref) {
  return moodShare(ref.watch(rangeCheckInsProvider).value ?? const []);
});

/// The headline at the top (spec §7.6).
final insightHeadlineProvider = Provider<InsightHeadline>(
  (ref) => headlineFor(ref.watch(daySummariesProvider)),
);

/// At most two findings, or none. The thresholds are in [PatternRules].
final insightPatternsProvider = Provider<List<InsightPattern>>(
  (ref) => findPatterns(
    ref.watch(daySummariesProvider),
    examDays: [
      for (final exam in ref.watch(examsProvider).value ?? const <Exam>[])
        exam.at,
    ],
  ),
);

/// Completed burnout checks inside the range, oldest first, for the history
/// chart (spec §7.6).
final burnoutHistoryInRangeProvider = Provider<List<BurnoutRecord>>((ref) {
  final range = ref.watch(insightRangeProvider);
  final all = ref.watch(burnoutHistoryProvider).value ?? const [];
  final from = ref
      .watch(appClockProvider)
      .now()
      .subtract(Duration(days: range.days));

  return all.where((record) => record.completedAt.isAfter(from)).toList()
    ..sort((a, b) => a.completedAt.compareTo(b.completedAt));
});

/// How many days in the range carry a check-in, for the empty state and for
/// the "N more to go" line under the patterns.
final checkInDayCountProvider = Provider<int>(
  (ref) =>
      ref.watch(daySummariesProvider).where((day) => day.hasCheckIn).length,
);
