import '../../../core/theme/mood.dart';

/// When a letter is offered back (spec §7.5).
enum LetterRule {
  /// On a day the user picked.
  date,

  /// After the next low or stressed check-in.
  hardDay,
}

/// A letter to your future self (spec §7.5).
///
/// [text] is encrypted on the phone before it is stored. The rule and the date
/// are not, because the phone has to be able to see which letters are ready.
class Letter {
  const Letter({
    required this.id,
    required this.text,
    required this.rule,
    this.openOn,
    this.openedAt,
    this.createdAt,
  });

  final String id;
  final String text;
  final LetterRule rule;

  /// `yyyy-MM-dd`. Only for [LetterRule.date].
  final String? openOn;
  final DateTime? openedAt;
  final DateTime? createdAt;

  bool get isOpened => openedAt != null;

  /// Whether to offer it now. Offered, never forced open.
  bool isWaiting({required String today, required Mood? mood}) {
    if (isOpened) return false;
    return switch (rule) {
      // ISO dates sort as text.
      LetterRule.date => (openOn ?? '').compareTo(today) <= 0,
      LetterRule.hardDay => mood == Mood.low || mood == Mood.stressed,
    };
  }

  /// Never the text, so it is safe in a log line.
  @override
  String toString() => 'Letter(${rule.name}, opened: $isOpened)';
}
