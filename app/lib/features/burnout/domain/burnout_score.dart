import 'burnout_questionnaire.dart';

/// Scoring and bands for the CBI-S (spec §9).
///
/// All of this runs on the phone (spec §3). A score is a **screening result**,
/// never a diagnosis, and no part of this file produces a sentence saying the
/// user "has" anything (product principle 3).

/// The published bands, per scale.
///
/// The paper gives 50–74 moderate, 75–99 high and 100 severe, and no label
/// under 50. It gives no rule for fractional scores, so spec §9 fixes the
/// boundaries as: under 50, 50 to under 75, 75 to under 100, and exactly 100.
enum BurnoutBand {
  /// Under 50. The paper has no label here, so neither do we.
  low,
  moderate,
  high,
  severe;

  static BurnoutBand of(double score) {
    if (score >= 100) return BurnoutBand.severe;
    if (score >= 75) return BurnoutBand.high;
    if (score >= 50) return BurnoutBand.moderate;
    return BurnoutBand.low;
  }

  /// Whether this band should put "Find a person" first (spec §9).
  bool get needsPersonFirst =>
      this == BurnoutBand.high || this == BurnoutBand.severe;
}

/// The headline band for the overall number (spec §9's table).
///
/// This is a separate scale from [BurnoutBand] because the overall number is an
/// app convenience, not a published total — it has three steps, not four.
enum BurnoutOverall {
  holdingUp,
  runningHot,
  runningVeryHot;

  static BurnoutOverall of(double overall) {
    if (overall >= 75) return BurnoutOverall.runningVeryHot;
    if (overall >= 50) return BurnoutOverall.runningHot;
    return BurnoutOverall.holdingUp;
  }

  /// Spec §9: at 75 and over, suggest talking to a counsellor first.
  bool get suggestCounsellorFirst => this == BurnoutOverall.runningVeryHot;
}

/// One scale's result.
class BurnoutScaleScore {
  const BurnoutScaleScore({required this.scale, required this.score});

  final BurnoutScale scale;

  /// The mean of the scale's items, 0 to 100.
  final double score;

  BurnoutBand get band => BurnoutBand.of(score);

  /// 0 to 1, for the result screen's bars.
  double get fraction => (score / 100).clamp(0, 1);

  @override
  String toString() =>
      'BurnoutScaleScore(${scale.key}, ${score.toStringAsFixed(1)})';
}

/// A complete, scored result.
class BurnoutResult {
  const BurnoutResult({
    required this.scales,
    required this.overall,
    required this.instrumentVersion,
  });

  /// All four, in the spec's order.
  final List<BurnoutScaleScore> scales;

  /// The mean of all 25 items. An app convenience, not a published total —
  /// the info sheet says so (spec §9).
  final double overall;

  final int instrumentVersion;

  BurnoutOverall get headline => BurnoutOverall.of(overall);

  BurnoutScaleScore scale(BurnoutScale which) =>
      scales.firstWhere((s) => s.scale == which);

  /// The scale to tie the three small steps to (spec §7.8). Ties go to the
  /// spec's order, which is the order a student meets them in.
  BurnoutScaleScore get highest {
    var best = scales.first;
    for (final scale in scales.skip(1)) {
      if (scale.score > best.score) best = scale;
    }
    return best;
  }

  /// Spec §9: if any scale is 75 or over, "Find a person" comes first —
  /// whatever the overall number says.
  bool get personFirst => scales.any((s) => s.band.needsPersonFirst);
}

/// Thrown when scoring is asked for an incomplete set of answers.
///
/// Spec §9: all items are required. A mean over "the ones they answered" would
/// be a different number pretending to be this one.
class IncompleteBurnoutAnswers implements Exception {
  const IncompleteBurnoutAnswers(this.missing);

  /// The item numbers with no answer, ascending.
  final List<int> missing;

  @override
  String toString() => 'IncompleteBurnoutAnswers(${missing.length} missing)';
}

/// Scores a complete set of answers, keyed by item number (1 to 25).
///
/// Item 10 is reversed by [BurnoutItem.score], not here, so the reversal lives
/// in exactly one place.
BurnoutResult scoreBurnout({
  required BurnoutQuestionnaire questionnaire,
  required Map<int, BurnoutAnswer> answers,
}) {
  final missing = <int>[
    for (final item in questionnaire.items)
      if (!answers.containsKey(item.number)) item.number,
  ]..sort();
  if (missing.isNotEmpty) throw IncompleteBurnoutAnswers(missing);

  final scales = <BurnoutScaleScore>[];
  var total = 0;
  var counted = 0;

  for (final scale in BurnoutScale.values) {
    final items = questionnaire.itemsFor(scale);
    if (items.isEmpty) continue;

    var sum = 0;
    for (final item in items) {
      final points = item.score(answers[item.number]!);
      sum += points;
      total += points;
      counted++;
    }
    scales.add(BurnoutScaleScore(scale: scale, score: sum / items.length));
  }

  return BurnoutResult(
    scales: scales,
    overall: counted == 0 ? 0 : total / counted,
    instrumentVersion: questionnaire.instrumentVersion,
  );
}
