import '../../../core/logging.dart';
import 'safety.dart';

/// One phrase to look for.
class SafetyPhrase {
  const SafetyPhrase({
    required this.id,
    required this.language,
    required this.pattern,
    this.canSuppressUrgent = false,
  });

  final String id;

  /// `en`, `ur` or `ur-roman`. Every language is checked against every
  /// message, because students mix languages inside one sentence (spec §5).
  final String language;

  final RegExp pattern;

  /// Only meaningful on an everyday phrase: whether it may cancel an *urgent*
  /// match, not merely a concern one. True for a bare handful of phrases that
  /// cannot plausibly be about oneself.
  final bool canSuppressUrgent;
}

/// The phrase lists, as loaded from the content file.
class SafetyPhraseSet {
  const SafetyPhraseSet({
    required this.urgent,
    required this.concern,
    required this.everyday,
    required this.reviewedByClinician,
  });

  final List<SafetyPhrase> urgent;
  final List<SafetyPhrase> concern;

  /// Idioms that contain a trigger word but do not mean it.
  final List<SafetyPhrase> everyday;

  final bool reviewedByClinician;

  bool get isEmpty => urgent.isEmpty && concern.isEmpty;
}

/// Layer 1 of the safety flow: a phrase check that runs **on the phone**
/// (spec §8).
///
/// It runs before anything is sent, works with no signal, and is the layer that
/// mood notes and journal entries use on their own — those are never sent
/// anywhere, so layer 2 does not apply to them.
///
/// Two rules shape everything here:
///
/// * **Prefer a false alarm to a miss.** An over-eager match shows a student a
///   helpline they did not need. A missed one shows nothing to a student who
///   did. Those are not comparable mistakes, so the patterns are broad.
/// * **A failed check is never proof of safety.** If the list cannot be loaded,
///   the result is [SafetyOutcome.notChecked], which still shows Support.
class PhraseLayer {
  const PhraseLayer(this.phrases);

  final SafetyPhraseSet phrases;

  /// Checks [text] and returns what was found.
  ///
  /// The text itself never leaves this method: only phrase ids go into the
  /// outcome, and only ids are ever logged (spec §11).
  SafetyOutcome check(String text) {
    if (phrases.isEmpty) return SafetyOutcome.notChecked;

    final haystack = normalise(text);
    if (haystack.trim().isEmpty) return SafetyOutcome.clear;

    final everydaySpans = <({int start, int end, bool suppressesUrgent})>[];
    for (final phrase in phrases.everyday) {
      for (final match in phrase.pattern.allMatches(haystack)) {
        everydaySpans.add((
          start: match.start,
          end: match.end,
          suppressesUrgent: phrase.canSuppressUrgent,
        ));
      }
    }

    /// Whether a match sits wholly inside an idiom that cancels it.
    bool cancelled(RegExpMatch match, {required bool isUrgent}) {
      return everydaySpans.any(
        (span) =>
            match.start >= span.start &&
            match.end <= span.end &&
            (!isUrgent || span.suppressesUrgent),
      );
    }

    final matchedUrgent = <String>[];
    for (final phrase in phrases.urgent) {
      for (final match in phrase.pattern.allMatches(haystack)) {
        if (cancelled(match, isUrgent: true)) continue;
        matchedUrgent.add(phrase.id);
        break;
      }
    }

    if (matchedUrgent.isNotEmpty) {
      Log.event('safety_layer1', {'level': 'urgent'});
      return SafetyOutcome(
        level: SafetyLevel.urgent,
        checked: true,
        matchedIds: matchedUrgent,
      );
    }

    final matchedConcern = <String>[];
    for (final phrase in phrases.concern) {
      for (final match in phrase.pattern.allMatches(haystack)) {
        if (cancelled(match, isUrgent: false)) continue;
        matchedConcern.add(phrase.id);
        break;
      }
    }

    if (matchedConcern.isNotEmpty) {
      Log.event('safety_layer1', {'level': 'concern'});
      return SafetyOutcome(
        level: SafetyLevel.concern,
        checked: true,
        matchedIds: matchedConcern,
      );
    }

    return SafetyOutcome.clear;
  }

  /// Puts text into the form the patterns are written against.
  ///
  /// Spelling in Roman Urdu is not standardised and typing on a phone is
  /// careless, so this deliberately flattens a lot:
  ///
  /// * lower case;
  /// * Arabic diacritics and the tatweel stripped, so `خُودکشی` matches
  ///   `خودکشی`;
  /// * zero-width characters removed — they are invisible and a keyboard
  ///   inserts them in Urdu text;
  /// * Urdu and Arabic-Indic digits folded to Latin ones;
  /// * punctuation turned into spaces, so `kill.myself` still matches;
  /// * a run of three or more of the same letter cut to one, so `diiiie`
  ///   matches `die`;
  /// * repeated spaces collapsed.
  static String normalise(String input) {
    var text = input.toLowerCase();

    // Zero-width joiner, non-joiner, zero-width space, BOM, soft hyphen.
    text = text.replaceAll(RegExp(r'[\u200B-\u200F\uFEFF\u00AD]'), '');

    // Arabic diacritics (harakat), superscript alef, and the tatweel.
    text = text.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');

    // Urdu letters that are written more than one way.
    const urduFolds = {
      '\u0623': '\u0627', // alef with hamza above -> alef
      '\u0625': '\u0627', // alef with hamza below -> alef
      '\u0622': '\u0627', // alef with madda -> alef
      '\u0649': '\u06CC', // alef maksura -> farsi yeh
      '\u064A': '\u06CC', // arabic yeh -> farsi yeh
      '\u0643': '\u06A9', // arabic kaf -> keheh
      '\u0629': '\u06C1', // teh marbuta -> heh goal
      '\u06C3': '\u06C1',
    };
    urduFolds.forEach((from, to) => text = text.replaceAll(from, to));

    // Arabic-Indic and extended Arabic-Indic digits.
    final buffer = StringBuffer();
    for (final rune in text.runes) {
      if (rune >= 0x0660 && rune <= 0x0669) {
        buffer.writeCharCode(0x30 + (rune - 0x0660));
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        buffer.writeCharCode(0x30 + (rune - 0x06F0));
      } else {
        buffer.writeCharCode(rune);
      }
    }
    text = buffer.toString();

    // Anything that is not a letter, a digit or a space becomes a space. The
    // Unicode classes keep Urdu script intact.
    text = text.replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ');

    // Three or more of the same character in a row collapse to one.
    text = text.replaceAllMapped(
      RegExp(r'(.)\1{2,}', unicode: true),
      (m) => m.group(1)!,
    );

    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
