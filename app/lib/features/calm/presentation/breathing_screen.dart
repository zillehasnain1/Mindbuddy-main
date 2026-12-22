import 'dart:async';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../data/exercise_repository.dart';
import '../domain/breathing_pattern.dart';
import 'exercise_controller.dart';

/// Guided breathing (spec §7.7).
///
/// Buddy scales with the breath, haptics are optional and off until asked for,
/// the user can pause at any moment, and "stop if you feel dizzy" is on screen
/// before the first breath rather than in a disclaimer at the end.
class BreathingScreen extends ConsumerStatefulWidget {
  const BreathingScreen({super.key, required this.pattern});

  final BreathingPattern pattern;

  @override
  ConsumerState<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends ConsumerState<BreathingScreen> {
  Timer? _ticker;

  /// Seconds elapsed inside the current step.
  int _inStep = 0;
  int _stepIndex = 0;
  int _cyclesDone = 0;
  int _totalSeconds = 0;

  bool _running = false;
  bool _finished = false;
  bool _haptics = false;

  BreathStep get _step => widget.pattern.steps[_stepIndex];

  int get _remainingInStep => _step.seconds - _inStep;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _start() {
    if (_running) return;
    setState(() {
      _running = true;
      _finished = false;
    });
    if (_haptics) unawaited(HapticFeedback.lightImpact());

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _pause() {
    _ticker?.cancel();
    _ticker = null;
    setState(() => _running = false);
  }

  void _tick() {
    setState(() {
      _inStep++;
      _totalSeconds++;

      if (_inStep >= _step.seconds) {
        _inStep = 0;
        _stepIndex++;

        if (_stepIndex >= widget.pattern.steps.length) {
          _stepIndex = 0;
          _cyclesDone++;
        }

        // One tap at each change of phase, so the exercise can be followed
        // with the screen off or with eyes closed.
        if (_haptics) unawaited(HapticFeedback.selectionClick());
      }
    });

    if (_cyclesDone >= widget.pattern.defaultCycles) _finish();
  }

  void _finish() {
    _ticker?.cancel();
    _ticker = null;
    setState(() {
      _running = false;
      _finished = true;
    });

    unawaited(
      ref
          .read(exerciseRecorderProvider.notifier)
          .record(
            exercise: 'breathing-${widget.pattern.id}',
            seconds: _totalSeconds,
          ),
    );
  }

  void _restart() {
    setState(() {
      _inStep = 0;
      _stepIndex = 0;
      _cyclesDone = 0;
      _totalSeconds = 0;
      _finished = false;
    });
    ref.read(exerciseRecorderProvider.notifier).reset();
    _start();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    // Someone who has asked the system to reduce motion gets the count and the
    // words, and a Buddy that does not pulse.
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    // 0.8 at rest, 1.15 at the top of the breath.
    final progress = _step.seconds == 0 ? 0.0 : _inStep / _step.seconds;
    final scale = switch (_step.phase) {
      BreathPhase.inhale => 0.8 + 0.35 * progress,
      BreathPhase.holdIn => 1.15,
      BreathPhase.exhale => 1.15 - 0.35 * progress,
      BreathPhase.holdOut => 0.8,
    };

    return AppScaffold(
      title: _patternLabel(l, widget.pattern),
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Said before the exercise starts, not after (spec §7.7).
          AppMessage(text: l.calmDizzyNote),
          const SizedBox(height: AppSpace.md),

          SizedBox(
            height: 240,
            child: Center(
              child: AnimatedScale(
                scale: reduceMotion ? 1 : scale,
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 950),
                curve: Curves.easeInOut,
                child: const Buddy(
                  mood: Mood.calm,
                  size: 150,
                  animate: false,
                  semanticLabel: '',
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.md),

          Semantics(
            liveRegion: true,
            label: '${_phaseLabel(l, _step.phase)}, $_remainingInStep',
            excludeSemantics: true,
            child: Column(
              children: [
                Text(
                  _finished ? l.calmDone : _phaseLabel(l, _step.phase),
                  style: context.text.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  _finished
                      ? l.calmRoundsDone(widget.pattern.defaultCycles)
                      : '$_remainingInStep',
                  style: context.text.displaySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xs),

          if (!_finished)
            Text(
              l.calmRoundOf(_cyclesDone + 1, widget.pattern.defaultCycles),
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
            ),
          const SizedBox(height: AppSpace.md),

          if (_finished) ...[
            const DidThatHelpCard(),
            const SizedBox(height: AppSpace.sm),
            AppButton(
              label: l.calmAgain,
              tone: AppButtonTone.secondary,
              onPressed: _restart,
            ),
          ] else ...[
            AppButton(
              label: _running ? l.calmPause : l.calmStart,
              onPressed: _running ? _pause : _start,
            ),
            const SizedBox(height: AppSpace.xs),
            // Stopping early still counts: the exercise was done, whatever the
            // round counter says. No guilt (product principle 2).
            if (_totalSeconds > 0)
              AppButton(
                label: l.calmFinishNow,
                tone: AppButtonTone.quiet,
                onPressed: _finish,
              ),
          ],

          const SizedBox(height: AppSpace.sm),
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Text(l.calmHaptics, style: context.text.bodyMedium),
                ),
                Switch(
                  value: _haptics,
                  onChanged: (value) => setState(() => _haptics = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }
}

/// The optional "Did that help?" (spec §7.7). Skipping it is normal and the
/// screen does not ask twice.
class DidThatHelpCard extends ConsumerStatefulWidget {
  const DidThatHelpCard({super.key});

  @override
  ConsumerState<DidThatHelpCard> createState() => _DidThatHelpState();
}

class _DidThatHelpState extends ConsumerState<DidThatHelpCard> {
  ExerciseHelped? _answer;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    if (_answer != null) {
      return AppMessage(text: l.calmThanks, tone: AppMessageTone.done);
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.calmDidThatHelp, style: context.text.titleSmall),
          const SizedBox(height: AppSpace.xs),
          Wrap(
            spacing: AppSpace.xs,
            runSpacing: AppSpace.xs,
            children: [
              for (final option in ExerciseHelped.values)
                AppChip(
                  label: _helpedLabel(l, option),
                  selected: false,
                  onTap: () {
                    setState(() => _answer = option);
                    unawaited(
                      ref
                          .read(exerciseRecorderProvider.notifier)
                          .setHelped(option),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

String _helpedLabel(AppLocalizations l, ExerciseHelped helped) =>
    switch (helped) {
      ExerciseHelped.yes => l.calmHelpedYes,
      ExerciseHelped.aBit => l.calmHelpedABit,
      ExerciseHelped.no => l.calmHelpedNo,
    };

String _phaseLabel(AppLocalizations l, BreathPhase phase) => switch (phase) {
  BreathPhase.inhale => l.calmBreatheIn,
  BreathPhase.holdIn => l.calmHold,
  BreathPhase.exhale => l.calmBreatheOut,
  BreathPhase.holdOut => l.calmHold,
};

String _patternLabel(AppLocalizations l, BreathingPattern pattern) =>
    switch (pattern.id) {
      'box' => l.calmBoxBreathing,
      'reset' => l.examReset,
      _ => l.calmLongerExhale,
    };
