import 'burnout_questionnaire.dart';
import 'burnout_score.dart';

/// One completed check, as stored in `users/{uid}/burnout/{id}` (spec §11).
///
/// `completedAt` is the only readable field. The answers and the scores are
/// both inside the encrypted payload: a burnout score is a screening result
/// and nobody's business but the user's, and the Worker never sees one
/// (hard rule, spec §8).
class BurnoutRecord {
  const BurnoutRecord({
    required this.id,
    required this.completedAt,
    required this.answers,
    required this.result,
  });

  final String id;
  final DateTime completedAt;

  /// Keyed by item number, 1 to 25.
  final Map<int, BurnoutAnswer> answers;

  final BurnoutResult result;

  Map<String, Object?> toPayload() => {
    'instrumentVersion': result.instrumentVersion,
    'answers': {
      for (final entry in answers.entries) '${entry.key}': entry.value.key,
    },
    'scores': {
      for (final scale in result.scales) scale.scale.key: scale.score,
      'overall': result.overall,
    },
  };

  /// Rebuilds a record from its decrypted payload.
  ///
  /// The stored scores are read back rather than recomputed, so a result the
  /// user has already seen does not change under them if the instrument is
  /// corrected later. `instrumentVersion` tells the history screen which
  /// version produced it.
  static BurnoutRecord? tryFromPayload({
    required String id,
    required DateTime completedAt,
    required Map<String, Object?> payload,
  }) {
    final rawScores = payload['scores'];
    if (rawScores is! Map) return null;
    final scores = rawScores.cast<Object?, Object?>();

    final scales = <BurnoutScaleScore>[];
    for (final scale in BurnoutScale.values) {
      final value = scores[scale.key];
      if (value is! num) return null;
      scales.add(BurnoutScaleScore(scale: scale, score: value.toDouble()));
    }

    final overall = scores['overall'];
    if (overall is! num) return null;

    final answers = <int, BurnoutAnswer>{};
    final rawAnswers = payload['answers'];
    if (rawAnswers is Map) {
      for (final entry in rawAnswers.cast<Object?, Object?>().entries) {
        final number = int.tryParse('${entry.key}');
        final answer = entry.value is String
            ? BurnoutAnswer.tryFromKey(entry.value! as String)
            : null;
        if (number != null && answer != null) answers[number] = answer;
      }
    }

    final version = payload['instrumentVersion'];

    return BurnoutRecord(
      id: id,
      completedAt: completedAt,
      answers: answers,
      result: BurnoutResult(
        scales: scales,
        overall: overall.toDouble(),
        instrumentVersion: version is int ? version : 0,
      ),
    );
  }

  /// Never includes an answer or a score.
  @override
  String toString() => 'BurnoutRecord($id, completedAt: $completedAt)';
}

/// A part-finished check, kept on the phone only (spec §7.8: progress saved
/// for 7 days).
///
/// This never goes to Firestore. It is answers to a screening questionnaire,
/// and a half-finished one says less than a finished one — there is no reason
/// for it to leave the device.
class BurnoutProgress {
  const BurnoutProgress({
    required this.startedAt,
    required this.answers,
    required this.instrumentVersion,
  });

  final DateTime startedAt;
  final Map<int, BurnoutAnswer> answers;
  final int instrumentVersion;

  /// Spec §7.8: progress is kept for 7 days.
  static const Duration keepFor = Duration(days: 7);

  bool isStale(DateTime now) => now.difference(startedAt) > keepFor;

  /// The item to open on: the first unanswered one, or the last if somehow
  /// every item is answered but the check was never finished.
  int nextNumber({int count = 25}) {
    for (var number = 1; number <= count; number++) {
      if (!answers.containsKey(number)) return number;
    }
    return count;
  }

  Map<String, Object?> toJson() => {
    'startedAt': startedAt.toIso8601String(),
    'instrumentVersion': instrumentVersion,
    'answers': {
      for (final entry in answers.entries) '${entry.key}': entry.value.key,
    },
  };

  static BurnoutProgress? tryFromJson(Map<String, Object?> json) {
    final startedAt = DateTime.tryParse('${json['startedAt']}');
    if (startedAt == null) return null;

    final answers = <int, BurnoutAnswer>{};
    final raw = json['answers'];
    if (raw is Map) {
      for (final entry in raw.cast<Object?, Object?>().entries) {
        final number = int.tryParse('${entry.key}');
        final answer = entry.value is String
            ? BurnoutAnswer.tryFromKey(entry.value! as String)
            : null;
        if (number != null && answer != null) answers[number] = answer;
      }
    }

    final version = json['instrumentVersion'];
    return BurnoutProgress(
      startedAt: startedAt,
      answers: answers,
      instrumentVersion: version is int ? version : 0,
    );
  }

  @override
  String toString() =>
      'BurnoutProgress(${answers.length} answered, started $startedAt)';
}
