import 'dart:math';

import '../theme/mood.dart';
import '../time/app_clock.dart';

/// A single seeded check-in used by demo mode and by tests.
class SeededCheckIn {
  const SeededCheckIn({
    required this.localDate,
    required this.mood,
    required this.stress,
    required this.sleepHours,
    required this.tags,
    this.note,
  });

  final String localDate;
  final Mood mood;
  final int stress;
  final double sleepHours;
  final List<String> tags;
  final String? note;
}

/// Believable sample data for demo mode (spec §3, §7).
///
/// Everything this produces is invented. Demo mode shows a banner saying so,
/// and no number from here is ever presented as a real measurement.
///
/// The shape is deliberate, so that the features built in later phases have
/// something true to show rather than noise:
///   * 70 days of history — enough for Insights' 14-day minimum, for a month of
///     Mood Wrapped, and for the "5 of the last 7 days" suggestion rule.
///   * A mid-semester exam week where stress climbs and sleep drops, so the
///     exam-mode and pattern findings have a real signal to find.
///   * A handful of missed days, because nobody checks in every single day and
///     the empty states have to be exercised.
class DemoSeed {
  DemoSeed(this._clock, {int seed = 20261222}) : _random = Random(seed);

  final AppClock _clock;
  final Random _random;

  /// Days before today that the exam week starts.
  static const int _examWeekStartsDaysAgo = 24;
  static const int _examWeekLength = 7;

  /// Days with no check-in at all, counted back from today.
  static const Set<int> _missedDaysAgo = {3, 11, 12, 26, 40, 41, 55};

  static const List<String> _calmTags = ['outdoors', 'friends', 'faith'];
  static const List<String> _examTags = ['exams', 'classes', 'sleep'];
  static const List<String> _midTags = [
    'assignments',
    'group_project',
    'money',
  ];

  List<SeededCheckIn> checkIns({int days = 70}) {
    final today = _clock.now();
    final out = <SeededCheckIn>[];

    for (var ago = days - 1; ago >= 0; ago--) {
      if (_missedDaysAgo.contains(ago)) continue;

      final date = today.subtract(Duration(days: ago));
      final inExamWeek =
          ago <= _examWeekStartsDaysAgo &&
          ago > _examWeekStartsDaysAgo - _examWeekLength;

      final Mood mood;
      final int stress;
      final double sleep;
      final List<String> tags;

      if (inExamWeek) {
        mood = _pick(const [Mood.stressed, Mood.stressed, Mood.low, Mood.meh]);
        stress = 6 + _random.nextInt(5); // 6–10
        sleep = 4.0 + _random.nextInt(5) * 0.5; // 4.0–6.0
        tags = _sample(_examTags, 2);
      } else if (ago % 7 == 0 || ago % 7 == 6) {
        // Weekends run calmer and better rested.
        mood = _pick(const [Mood.calm, Mood.great, Mood.calm, Mood.meh]);
        stress = 1 + _random.nextInt(4); // 1–4
        sleep = 7.0 + _random.nextInt(5) * 0.5; // 7.0–9.0
        tags = _sample(_calmTags, 1);
      } else {
        mood = _pick(const [
          Mood.meh,
          Mood.calm,
          Mood.low,
          Mood.meh,
          Mood.great,
        ]);
        stress = 3 + _random.nextInt(5); // 3–7
        sleep = 5.5 + _random.nextInt(6) * 0.5; // 5.5–8.0
        tags = _sample(_midTags, _random.nextInt(2) + 1);
      }

      out.add(
        SeededCheckIn(
          localDate: _clock.localDate(date),
          mood: mood,
          stress: stress,
          sleepHours: sleep,
          tags: tags,
          note: _noteFor(mood, inExamWeek),
        ),
      );
    }
    return out;
  }

  /// Notes are sparse, as they are in real use — the mood tap is the only
  /// required part of a check-in (spec §1).
  String? _noteFor(Mood mood, bool inExamWeek) {
    if (_random.nextInt(5) != 0) return null;
    if (inExamWeek) {
      return _pick(const [
        'Two papers left. Running on tea.',
        'Could not focus in the library today.',
        'Finished the second paper. One more.',
      ]);
    }
    return switch (mood) {
      Mood.great => _pick(const [
        'Good day. Walked back with Ayesha.',
        'Presentation went fine.',
      ]),
      Mood.calm => _pick(const [
        'Quiet morning for once.',
        'Caught up on sleep.',
      ]),
      Mood.meh => _pick(const [
        'Nothing much happened.',
        'Long day of classes.',
      ]),
      Mood.low => _pick(const [
        'Missing home a bit.',
        'Flat all day, no reason.',
      ]),
      Mood.stressed => _pick(const [
        'Group project is a mess.',
        'Too much due this week.',
      ]),
    };
  }

  T _pick<T>(List<T> from) => from[_random.nextInt(from.length)];

  List<String> _sample(List<String> from, int count) {
    final copy = [...from]..shuffle(_random);
    return copy.take(count.clamp(0, copy.length)).toList();
  }

  /// The nickname demo mode signs in as. Invented, like everything else here.
  static const String demoNickname = 'Zara';
}
