import '../../exam/domain/exam.dart';
import 'insight_range.dart';

/// What a pattern compares.
enum PatternKind {
  /// Nights under 6 hours against the rest.
  shortSleep,

  /// Days carrying one tag against days without it.
  tag,

  /// One weekday against the other six.
  weekday,

  /// The seven days up to and including an exam against the rest.
  examWeek,
}

/// One finding, worded as a tendency and never as a cause (spec §7.6).
///
/// The app says "tend to". It does not say "because": two averages cannot tell
/// a student that their sleep caused their mood, and saying so to someone
/// already blaming themselves would be worse than saying nothing.
class InsightPattern {
  const InsightPattern({
    required this.kind,
    required this.subject,
    required this.better,
    required this.difference,
    required this.withCount,
    required this.withoutCount,
  });

  final PatternKind kind;

  /// The tag id, or the weekday as 1 (Monday) to 7, as a string. Empty for
  /// [PatternKind.shortSleep].
  final String subject;

  /// True when the group with [subject] had the *higher* mood average.
  final bool better;

  /// How far apart the two averages are, on the 1-to-5 display scale.
  final double difference;

  final int withCount;
  final int withoutCount;

  /// Bigger differences sort first, so the two shown are the two clearest.
  static int byStrength(InsightPattern a, InsightPattern b) =>
      b.difference.compareTo(a.difference);
}

/// The thresholds in spec §7.6. A finding below any of them is not shown.
///
/// These are deliberately strict. A pattern drawn from four days is noise, and
/// an app that tells a stressed student a confident story about four days is
/// doing harm, not insight.
abstract final class PatternRules {
  /// Days with at least one check-in, across the whole range.
  static const int minCheckInDays = 14;

  /// Days in each side of the comparison.
  static const int minPerGroup = 5;

  /// On the 1-to-5 display scale.
  static const double minDifference = 0.7;

  /// At most two findings are shown at once.
  static const int maxShown = 2;

  /// "Short sleep" means under six hours.
  static const double shortSleepHours = 6;
}

/// Finds at most two patterns, or none.
///
/// [examDays] are the user's own exams and deadlines from Exam Mode; without
/// any, exam weeks are simply not compared.
List<InsightPattern> findPatterns(
  List<DaySummary> days, {
  List<DateTime> examDays = const [],
}) {
  final withCheckIn = days.where((day) => day.hasCheckIn).toList();
  if (withCheckIn.length < PatternRules.minCheckInDays) return const [];

  final found = <InsightPattern>[];

  // --- sleep under six hours -------------------------------------------
  final slept = withCheckIn
      .where((day) => day.sleepHours != null && day.moodValue != null)
      .toList();
  final short = slept
      .where((day) => day.sleepHours! < PatternRules.shortSleepHours)
      .toList();
  final rest = slept
      .where((day) => day.sleepHours! >= PatternRules.shortSleepHours)
      .toList();

  final sleepPattern = _compare(
    kind: PatternKind.shortSleep,
    subject: '',
    inGroup: short,
    outGroup: rest,
  );
  if (sleepPattern != null) found.add(sleepPattern);

  // --- each tag ----------------------------------------------------------
  final tags = <String>{for (final day in withCheckIn) ...day.tags};
  for (final tag in tags) {
    final tagged = withCheckIn
        .where((day) => day.tags.contains(tag) && day.moodValue != null)
        .toList();
    final untagged = withCheckIn
        .where((day) => !day.tags.contains(tag) && day.moodValue != null)
        .toList();

    final pattern = _compare(
      kind: PatternKind.tag,
      subject: tag,
      inGroup: tagged,
      outGroup: untagged,
    );
    if (pattern != null) found.add(pattern);
  }

  // --- each weekday -------------------------------------------------------
  for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++) {
    final onDay = withCheckIn
        .where((day) => day.date.weekday == weekday && day.moodValue != null)
        .toList();
    final otherDays = withCheckIn
        .where((day) => day.date.weekday != weekday && day.moodValue != null)
        .toList();

    final pattern = _compare(
      kind: PatternKind.weekday,
      subject: '$weekday',
      inGroup: onDay,
      outGroup: otherDays,
    );
    if (pattern != null) found.add(pattern);
  }

  // --- exam weeks ---------------------------------------------------------
  bool inExamWeek(DaySummary day) => examDays.any((exam) {
    final ahead = daysUntil(exam, day.date);
    return ahead >= 0 && ahead < 7;
  });
  final rated = withCheckIn.where((day) => day.moodValue != null).toList();
  final examPattern = _compare(
    kind: PatternKind.examWeek,
    subject: '',
    inGroup: rated.where(inExamWeek).toList(),
    outGroup: rated.where((day) => !inExamWeek(day)).toList(),
  );
  if (examPattern != null) found.add(examPattern);

  found.sort(InsightPattern.byStrength);
  return found.take(PatternRules.maxShown).toList();
}

/// Returns a pattern only if both groups are big enough and the two mood
/// averages are at least [PatternRules.minDifference] apart.
InsightPattern? _compare({
  required PatternKind kind,
  required String subject,
  required List<DaySummary> inGroup,
  required List<DaySummary> outGroup,
}) {
  if (inGroup.length < PatternRules.minPerGroup ||
      outGroup.length < PatternRules.minPerGroup) {
    return null;
  }

  final inMean = _mean(inGroup);
  final outMean = _mean(outGroup);
  if (inMean == null || outMean == null) return null;

  final difference = (inMean - outMean).abs();
  if (difference < PatternRules.minDifference) return null;

  return InsightPattern(
    kind: kind,
    subject: subject,
    better: inMean > outMean,
    difference: difference,
    withCount: inGroup.length,
    withoutCount: outGroup.length,
  );
}

double? _mean(List<DaySummary> days) {
  final values = days
      .map((day) => day.moodValue)
      .whereType<double>()
      .toList(growable: false);
  if (values.isEmpty) return null;
  return values.reduce((a, b) => a + b) / values.length;
}
