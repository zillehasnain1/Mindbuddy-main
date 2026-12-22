import '../../../core/theme/mood.dart';
import 'suggestion.dart';

/// Which of spec §10's rules chose the suggestion.
///
/// Carried on the result so the reason is inspectable rather than guessed at.
enum SuggestionRule {
  safety,
  examSoon,
  highStress,
  low,
  hardWeek,
  shortSleep,
  byMood,

  /// No check-in yet today, so there is nothing to react to.
  noCheckInYet,
}

/// What the engine knows when it picks (spec §10).
class SuggestionInput {
  const SuggestionInput({
    required this.now,
    this.mood,
    this.stress,
    this.sleepHours,
    this.todayTags = const {},
    this.safetyConcern = false,
    this.lowOrStressedDaysInLast7 = 0,
    this.examInHours,
    this.counsellorOfferedWithinWeek = false,
    this.helpfulIds = const {},
    this.shownWithinThreeDays = const {},
  });

  /// Today's latest mood, or null before the first check-in of the day.
  final Mood? mood;
  final int? stress;
  final double? sleepHours;
  final Set<String> todayTags;

  /// True when the on-phone phrase layer matched something in a mood note
  /// (spec §8). Support is then the only thing offered.
  final bool safetyConcern;

  /// Rule 5's counter.
  final int lowOrStressedDaysInLast7;

  /// Hours to the next exam, or null when none is coming up.
  final int? examInHours;

  /// Rule 5 may fire at most once a week.
  final bool counsellorOfferedWithinWeek;

  /// Suggestions the user has marked helpful. Preferred when they fit.
  final Set<String> helpfulIds;

  /// Suggestions already shown in the last three days. Avoided.
  final Set<String> shownWithinThreeDays;

  final DateTime now;
}

/// A suggestion, why it was chosen, and whether a real person is offered too.
class SuggestionResult {
  const SuggestionResult({
    required this.suggestion,
    required this.rule,
    this.offerCounsellor = false,
  });

  final Suggestion suggestion;
  final SuggestionRule rule;

  /// Rule 5 (spec §10): low or stressed on five of the last seven check-in
  /// days gently offers a counsellor.
  ///
  /// It rides **alongside** the suggestion rather than replacing it. Spec §10
  /// fixes the order of the rules, and on a low day rule 4 wins — but a week
  /// of low days is the more serious signal, and dropping it because today also
  /// matched an earlier rule would be the wrong way to resolve that. So the
  /// order is kept exactly as written for the suggestion card, and the gentle
  /// support card is additive, still at most once a week.
  final bool offerCounsellor;
}

/// Picks one suggestion, by the rules in spec §10, in that order.
///
/// No AI, no network: this is arithmetic on the phone (spec §3).
class SuggestionEngine {
  const SuggestionEngine(this.catalogue);

  /// Every suggestion from the content file.
  final List<Suggestion> catalogue;

  /// Rule 5's threshold: low or stressed on this many of the last seven
  /// check-in days.
  static const int hardWeekDays = 5;

  /// Rule 3's threshold.
  static const int highStress = 8;

  /// Rule 6's threshold, in hours.
  static const double shortSleepHours = 6;

  SuggestionResult? pick(SuggestionInput input) {
    final offerCounsellor =
        input.lowOrStressedDaysInLast7 >= hardWeekDays &&
        !input.counsellorOfferedWithinWeek;

    // Rule 1. A safety state offers a person and nothing else — not an
    // exercise, not a planning step (spec §10, and §8's safety flow).
    if (input.safetyConcern) {
      final support = _choose([SuggestionKind.support], input);
      if (support != null) {
        return SuggestionResult(
          suggestion: support,
          rule: SuggestionRule.safety,
          offerCounsellor: true,
        );
      }
    }

    final rules = <(SuggestionRule, bool, List<SuggestionKind>)>[
      // Rule 2. Exam within 24 hours.
      (
        SuggestionRule.examSoon,
        input.examInHours != null && input.examInHours! <= 24,
        [SuggestionKind.breathing, SuggestionKind.planning],
      ),
      // Rule 3. Breathing first, then one planning step.
      (
        SuggestionRule.highStress,
        (input.stress != null && input.stress! >= highStress) ||
            input.mood == Mood.stressed,
        [SuggestionKind.breathing, SuggestionKind.planning],
      ),
      // Rule 4. Low: Buddy or a friend. A Future Me letter that is waiting has
      // its own card on Home, above this one.
      (
        SuggestionRule.low,
        input.mood == Mood.low,
        [SuggestionKind.talk, SuggestionKind.connect],
      ),
      // Rule 5. A hard week.
      (SuggestionRule.hardWeek, offerCounsellor, [SuggestionKind.support]),
      // Rule 6. Short sleep.
      (
        SuggestionRule.shortSleep,
        input.sleepHours != null && input.sleepHours! < shortSleepHours,
        [SuggestionKind.windDown, SuggestionKind.rest],
      ),
      // Rule 7. Whatever the mood asks for.
      (
        SuggestionRule.byMood,
        input.mood != null,
        switch (input.mood) {
          Mood.meh => [SuggestionKind.reset],
          Mood.calm => [SuggestionKind.keepGoing, SuggestionKind.reset],
          Mood.great => [SuggestionKind.savour, SuggestionKind.keepGoing],
          Mood.low => [SuggestionKind.talk, SuggestionKind.connect],
          Mood.stressed => [SuggestionKind.breathing],
          null => const <SuggestionKind>[],
        },
      ),
      // Nothing recorded today: offer something small and mood-neutral rather
      // than reacting to a feeling the user has not reported.
      (
        SuggestionRule.noCheckInYet,
        true,
        [SuggestionKind.reset, SuggestionKind.breathing, SuggestionKind.talk],
      ),
    ];

    for (final (rule, applies, kinds) in rules) {
      if (!applies || kinds.isEmpty) continue;
      final chosen = _choose(kinds, input);
      if (chosen == null) continue;
      return SuggestionResult(
        suggestion: chosen,
        rule: rule,
        // Rule 5 already *is* the counsellor offer when it won on its own.
        offerCounsellor: offerCounsellor && rule != SuggestionRule.hardWeek,
      );
    }

    return null;
  }

  /// The best item of the first [kinds] that has one.
  ///
  /// "Best" is spec §10's two preferences: items the user marked helpful come
  /// first, and anything shown in the last three days comes last.
  Suggestion? _choose(List<SuggestionKind> kinds, SuggestionInput input) {
    final timeBand = SuggestionTime.ofHour(input.now.hour);

    for (final kind in kinds) {
      final candidates = catalogue
          .where((s) => s.kind == kind)
          .where((s) => s.fitsMood(input.mood))
          .toList();
      if (candidates.isEmpty) continue;

      candidates.sort((a, b) {
        final byScore = _score(
          b,
          input,
          timeBand,
        ).compareTo(_score(a, input, timeBand));
        if (byScore != 0) return byScore;
        // A stable, non-alphabetical tie-break that changes with the day, so
        // two equally good items do not always come out in the same order.
        return _rotation(a.id, input).compareTo(_rotation(b.id, input));
      });

      return candidates.first;
    }
    return null;
  }

  int _score(Suggestion s, SuggestionInput input, SuggestionTime timeBand) {
    var score = 0;
    if (input.helpfulIds.contains(s.id)) score += 8;
    if (input.shownWithinThreeDays.contains(s.id)) score -= 6;
    if (s.tags.isNotEmpty && s.tags.intersection(input.todayTags).isNotEmpty) {
      score += 3;
    }
    if (s.fitsTime(timeBand)) score += 2;
    if (s.moods.isNotEmpty && input.mood != null) score += 1;
    return score;
  }

  int _rotation(String id, SuggestionInput input) {
    final day = input.now.difference(DateTime(2026)).inDays;
    return (id.hashCode ^ day).abs() % 1000;
  }
}
