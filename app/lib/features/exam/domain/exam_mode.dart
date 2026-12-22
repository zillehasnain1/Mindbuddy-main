import 'exam.dart';

/// Whether Exam Mode is on, and what it is on for (spec §7.9).
class ExamMode {
  const ExamMode({
    this.active = false,
    this.next,
    this.upcoming = const [],
    this.justFinished,
    this.override,
  });

  final bool active;

  /// The next thing that has not started yet.
  final Exam? next;

  /// Everything today or later, soonest first.
  final List<Exam> upcoming;

  /// Something that ended in the last day, for "How did it feel?".
  final Exam? justFinished;

  final String? override;

  /// Exam Mode comes on by itself this many days before.
  static const int autoDays = 7;

  static const String overrideOn = 'on';

  /// Turning it off lasts until the exams known about now have passed, so a new
  /// set of exams next month still turns it on.
  static String overrideOff(List<Exam> upcoming) =>
      'off:${upcoming.isEmpty ? '' : _dayKey(upcoming.last.at)}';

  static ExamMode from({
    required List<Exam> exams,
    required DateTime now,
    String? override,
  }) {
    final sorted = [...exams]..sort((a, b) => a.at.compareTo(b.at));
    // The day of the exam still counts: it turns off the day after.
    final upcoming = sorted.where((e) => daysUntil(e.at, now) >= 0).toList();
    final next = upcoming.where((e) => e.at.isAfter(now)).firstOrNull;
    final justFinished = sorted
        .where((e) => !e.at.isAfter(now) && now.difference(e.at).inHours < 24)
        .lastOrNull;

    final bool active;
    if (upcoming.isEmpty) {
      active = false;
    } else if (override == overrideOn) {
      active = true;
    } else if (override == overrideOff(upcoming)) {
      active = false;
    } else {
      active = daysUntil(upcoming.first.at, now) <= autoDays;
    }

    return ExamMode(
      active: active,
      next: next,
      upcoming: upcoming,
      justFinished: justFinished,
      override: override,
    );
  }

  static String _dayKey(DateTime at) => '${at.year}-${at.month}-${at.day}';
}
