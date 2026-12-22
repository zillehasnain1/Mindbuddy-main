import 'dart:async';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../domain/stretch_pose.dart';
import 'breathing_screen.dart' show DidThatHelpCard;
import 'exercise_controller.dart';
import 'stretch_figure.dart';

class _Step {
  const _Step(this.title, this.body, {this.pose});

  final String title;
  final String body;

  /// Null shows Buddy instead.
  final StretchPose? pose;
}

/// A timed list of steps: the desk stretch and the wind-down (spec §7.7).
class GuidedStepsScreen extends ConsumerStatefulWidget {
  /// Eight illustrated steps at a desk.
  const GuidedStepsScreen.stretch({super.key})
    : exercise = 'desk-stretch',
      secondsPerStep = 20;

  /// Three minutes before sleep.
  const GuidedStepsScreen.windDown({super.key})
    : exercise = 'wind-down',
      secondsPerStep = 30;

  final String exercise;
  final int secondsPerStep;

  @override
  ConsumerState<GuidedStepsScreen> createState() => _GuidedStepsScreenState();
}

class _GuidedStepsScreenState extends ConsumerState<GuidedStepsScreen> {
  Timer? _ticker;
  int _index = 0;
  int _inStep = 0;
  int _total = 0;
  bool _finished = false;

  bool get _isStretch => widget.exercise == 'desk-stretch';
  bool get _running => _ticker != null;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  List<_Step> _steps(AppLocalizations l) => _isStretch
      ? [
          _Step(l.stretch1, l.stretch1Body, pose: StretchPose.neckTilt),
          _Step(l.stretch2, l.stretch2Body, pose: StretchPose.shoulderRoll),
          _Step(l.stretch3, l.stretch3Body, pose: StretchPose.overheadReach),
          _Step(l.stretch4, l.stretch4Body, pose: StretchPose.sideBend),
          _Step(l.stretch5, l.stretch5Body, pose: StretchPose.twist),
          _Step(l.stretch6, l.stretch6Body, pose: StretchPose.chestOpen),
          _Step(l.stretch7, l.stretch7Body, pose: StretchPose.wrist),
          _Step(l.stretch8, l.stretch8Body, pose: StretchPose.forwardFold),
        ]
      : [
          _Step(l.wind1, l.wind1Body),
          _Step(l.wind2, l.wind2Body),
          _Step(l.wind3, l.wind3Body),
          _Step(l.wind4, l.wind4Body),
          _Step(l.wind5, l.wind5Body),
          _Step(l.wind6, l.wind6Body),
        ];

  void _start(int stepCount) {
    _ticker?.cancel();
    setState(() {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() {
          _inStep++;
          _total++;
        });
        if (_inStep >= widget.secondsPerStep) _next(stepCount);
      });
    });
  }

  void _pause() => setState(() {
    _ticker?.cancel();
    _ticker = null;
  });

  void _next(int stepCount) {
    if (_index + 1 >= stepCount) {
      _finish();
      return;
    }
    // Only the stretch: a buzz has no place in winding down.
    if (_isStretch) unawaited(HapticFeedback.selectionClick());
    setState(() {
      _index++;
      _inStep = 0;
    });
  }

  void _finish() {
    _ticker?.cancel();
    setState(() {
      _ticker = null;
      _finished = true;
    });
    unawaited(
      ref
          .read(exerciseRecorderProvider.notifier)
          .record(exercise: widget.exercise, seconds: _total),
    );
  }

  void _again() {
    ref.read(exerciseRecorderProvider.notifier).reset();
    setState(() {
      _index = 0;
      _inStep = 0;
      _total = 0;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final steps = _steps(l);
    final step = steps[_index];

    return AppScaffold(
      title: _isStretch ? l.stretchTitle : l.windDownTitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_isStretch && !_finished) ...[
            AppMessage(text: l.stretchSafety),
            const SizedBox(height: AppSpace.sm),
          ],
          SizedBox(
            height: 230,
            child: Center(
              child: !_finished && step.pose != null
                  ? StretchFigure(key: ValueKey(_index), pose: step.pose!)
                  : const Buddy(mood: Mood.calm, size: 150),
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          if (_finished) ...[
            Text(
              _isStretch ? l.stretchDone : l.windDownDone,
              textAlign: TextAlign.center,
              style: context.text.headlineMedium,
            ),
            const SizedBox(height: AppSpace.md),
            const DidThatHelpCard(),
            const SizedBox(height: AppSpace.sm),
            AppButton(
              label: l.calmAgain,
              tone: AppButtonTone.secondary,
              onPressed: _again,
            ),
          ] else ...[
            Text(
              l.calmGroundingStepOf(_index + 1, steps.length),
              textAlign: TextAlign.center,
              style: context.text.labelLarge?.copyWith(color: colors.inkMuted),
            ),
            const SizedBox(height: 4),
            Semantics(
              liveRegion: true,
              child: Column(
                children: [
                  Text(
                    step.title,
                    textAlign: TextAlign.center,
                    style: context.text.headlineMedium,
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    step.body,
                    textAlign: TextAlign.center,
                    style: context.text.bodyLarge,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                minHeight: 10,
                value: _inStep / widget.secondsPerStep,
                color: colors.mood(Mood.calm).body,
              ),
            ),
            const SizedBox(height: AppSpace.md),
            AppButton(
              label: _running ? l.calmPause : l.calmStart,
              onPressed: _running ? _pause : () => _start(steps.length),
            ),
            const SizedBox(height: AppSpace.xs),
            AppButton(
              label: _index + 1 < steps.length ? l.actionNext : l.calmFinishNow,
              tone: AppButtonTone.quiet,
              onPressed: () => _next(steps.length),
            ),
          ],
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }
}
