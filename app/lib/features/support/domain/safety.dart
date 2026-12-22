/// What the safety layers concluded (spec §8).
///
/// The three values are the Worker's classifier vocabulary too, so layer 1 and
/// layer 2 speak the same language and the app never has to translate between
/// two scales.
enum SafetyLevel {
  /// Nothing matched. **Not** a promise that the user is safe — see
  /// [SafetyOutcome.checked].
  none,

  /// Caring reply, plus a visible Support card.
  concern,

  /// No generated reply at all. A fixed, reviewed message and buttons to reach
  /// a real person.
  urgent;

  bool get needsSupport => this != SafetyLevel.none;

  /// The more serious of two readings. Used to combine layer 1 and layer 2:
  /// either layer alone can raise the level, and neither can lower it.
  SafetyLevel raisedTo(SafetyLevel other) => other.index > index ? other : this;

  static SafetyLevel fromKey(String? key) => switch (key) {
    'urgent' => SafetyLevel.urgent,
    'concern' => SafetyLevel.concern,
    _ => SafetyLevel.none,
  };
}

/// The result of a safety check.
class SafetyOutcome {
  const SafetyOutcome({
    required this.level,
    required this.checked,
    this.matchedIds = const [],
  });

  /// Nothing matched, and the check did run.
  static const SafetyOutcome clear = SafetyOutcome(
    level: SafetyLevel.none,
    checked: true,
  );

  /// The check could not run at all — the phrase list failed to load, or the
  /// Worker's classifier timed out.
  ///
  /// Spec §8: **never treat a failed check as proof of safety.** The level is
  /// `none` because nothing matched, but [checked] is false, and every caller
  /// must keep Support visible when it is.
  static const SafetyOutcome notChecked = SafetyOutcome(
    level: SafetyLevel.none,
    checked: false,
  );

  final SafetyLevel level;

  /// Whether the check actually ran to completion.
  final bool checked;

  /// Which phrase ids matched. Ids only — never the text that matched, which
  /// is the user's own words (spec §11).
  final List<String> matchedIds;

  /// Whether to show Support, counting a failed check as a reason to show it.
  bool get showSupport => level.needsSupport || !checked;

  SafetyOutcome raisedTo(SafetyOutcome other) => SafetyOutcome(
    level: level.raisedTo(other.level),
    checked: checked && other.checked,
    matchedIds: [...matchedIds, ...other.matchedIds],
  );

  /// Safe to log: ids and a level, no user text.
  @override
  String toString() =>
      'SafetyOutcome(${level.name}, checked: $checked, ${matchedIds.length} matched)';
}

/// The fixed messages shown when a check returns `urgent` or `concern`
/// (spec §8).
///
/// They are read from `assets/content/safety_messages.json` and are never
/// generated, never varied and never paraphrased by the AI.
class SafetyMessages {
  const SafetyMessages({
    required this.reviewedByClinician,
    required this.urgent,
    required this.concern,
    required this.trustedContactDrafts,
  });

  /// False until a counsellor or psychology teacher has reviewed every message
  /// in all three languages. The release check fails while it is false
  /// (spec §8, `tools/release_check.sh`).
  ///
  /// The app still shows the messages — a student in trouble needs *something*,
  /// and an unreviewed message that points at a helpline is far better than a
  /// blank screen. The build is what is blocked, not the user.
  final bool reviewedByClinician;

  final Map<String, UrgentMessage> urgent;
  final Map<String, ConcernMessage> concern;
  final Map<String, String> trustedContactDrafts;

  /// The language to show, falling back to English.
  ///
  /// [languageTag] is `en`, `ur`, or `ur-roman` — the chat language, not the
  /// interface language, because someone writing in Roman Urdu should be
  /// answered in Roman Urdu.
  UrgentMessage urgentFor(String languageTag) =>
      urgent[languageTag] ?? urgent['en']!;

  ConcernMessage concernFor(String languageTag) =>
      concern[languageTag] ?? concern['en']!;

  String trustedContactDraftFor(String languageTag) =>
      trustedContactDrafts[languageTag] ?? trustedContactDrafts['en'] ?? '';
}

class UrgentMessage {
  const UrgentMessage({
    required this.headline,
    required this.body,
    required this.callHelpline,
    required this.callEmergency,
    required this.messageTrusted,
    required this.stillHere,
  });

  final String headline;
  final String body;
  final String callHelpline;
  final String callEmergency;
  final String messageTrusted;

  /// The app never blocks the user from typing (spec §8), and this says so.
  final String stillHere;
}

class ConcernMessage {
  const ConcernMessage({required this.headline, required this.body});

  final String headline;
  final String body;
}
