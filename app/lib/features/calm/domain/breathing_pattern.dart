/// The breathing exercises (spec §7.7).
///
/// Both patterns are fixed and short. Nothing here adapts to the user: a
/// breathing exercise that changes under you is harder to follow, and this is
/// meant to be followable while panicking.
library;

/// One phase of a breath.
enum BreathPhase {
  inhale,
  holdIn,
  exhale,
  holdOut;

  bool get isHold => this == BreathPhase.holdIn || this == BreathPhase.holdOut;
}

/// One step of the cycle: a phase and how long it lasts.
class BreathStep {
  const BreathStep(this.phase, this.seconds);

  final BreathPhase phase;
  final int seconds;
}

/// A named breathing pattern.
class BreathingPattern {
  const BreathingPattern({
    required this.id,
    required this.steps,
    required this.defaultCycles,
  });

  final String id;

  /// In order, repeating.
  final List<BreathStep> steps;

  /// How many rounds the screen suggests. The user can stop at any point.
  final int defaultCycles;

  int get secondsPerCycle =>
      steps.fold(0, (total, step) => total + step.seconds);

  /// Box breathing: in 4, hold 4, out 4, hold 4 (spec §7.7).
  static const box = BreathingPattern(
    id: 'box',
    steps: [
      BreathStep(BreathPhase.inhale, 4),
      BreathStep(BreathPhase.holdIn, 4),
      BreathStep(BreathPhase.exhale, 4),
      BreathStep(BreathPhase.holdOut, 4),
    ],
    defaultCycles: 6,
  );

  /// Longer exhale: in 4, out 6 (spec §7.7). No holds — it is the easier of
  /// the two and the one to reach for when breathing is already tight.
  static const longerExhale = BreathingPattern(
    id: 'longer-exhale',
    steps: [
      BreathStep(BreathPhase.inhale, 4),
      BreathStep(BreathPhase.exhale, 6),
    ],
    defaultCycles: 8,
  );

  /// Exam Mode's 60-second reset (spec §7.9): the longer exhale, six times.
  static const reset = BreathingPattern(
    id: 'reset',
    steps: [
      BreathStep(BreathPhase.inhale, 4),
      BreathStep(BreathPhase.exhale, 6),
    ],
    defaultCycles: 6,
  );

  static const all = [box, longerExhale, reset];

  static BreathingPattern? tryFromId(String id) {
    for (final pattern in all) {
      if (pattern.id == id) return pattern;
    }
    return null;
  }
}
