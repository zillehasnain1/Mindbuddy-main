import 'dart:async';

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
import '../domain/grounding.dart';
import 'breathing_screen.dart' show DidThatHelpCard;
import 'exercise_controller.dart';

/// Five senses grounding, one step per screen (spec §7.7).
///
/// Nothing is typed in and nothing is stored but the fact that it was done.
/// Looking around the room is the exercise; filling in a form is not.
class GroundingScreen extends ConsumerStatefulWidget {
  const GroundingScreen({super.key});

  @override
  ConsumerState<GroundingScreen> createState() => _GroundingScreenState();
}

class _GroundingScreenState extends ConsumerState<GroundingScreen> {
  int _index = 0;
  bool _finished = false;
  final Stopwatch _elapsed = Stopwatch()..start();

  @override
  void dispose() {
    _elapsed.stop();
    super.dispose();
  }

  void _next() {
    if (_index + 1 < GroundingStep.steps.length) {
      setState(() => _index++);
      return;
    }

    _elapsed.stop();
    setState(() => _finished = true);
    unawaited(
      ref
          .read(exerciseRecorderProvider.notifier)
          .record(
            exercise: 'grounding-5-senses',
            seconds: _elapsed.elapsed.inSeconds,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final step = GroundingStep.steps[_index];

    return AppScaffold(
      title: l.calmGrounding,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: Buddy(mood: Mood.calm, size: 110, semanticLabel: ''),
          ),
          const SizedBox(height: AppSpace.md),

          if (_finished) ...[
            Text(
              l.calmGroundingDone,
              style: context.text.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              l.calmGroundingDoneBody,
              style: context.text.bodyMedium?.copyWith(color: colors.inkMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpace.md),
            const DidThatHelpCard(),
            const SizedBox(height: AppSpace.sm),
            AppButton(
              label: l.calmAgain,
              tone: AppButtonTone.secondary,
              onPressed: () => setState(() {
                _index = 0;
                _finished = false;
                _elapsed
                  ..reset()
                  ..start();
                ref.read(exerciseRecorderProvider.notifier).reset();
              }),
            ),
          ] else ...[
            Text(
              l.calmGroundingStepOf(_index + 1, GroundingStep.steps.length),
              style: context.text.labelLarge?.copyWith(color: colors.inkMuted),
            ),
            const SizedBox(height: AppSpace.xs),

            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _senseHeadline(l, step),
                    style: context.text.headlineSmall,
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    _senseBody(l, step),
                    style: context.text.bodyMedium?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.sm),

            AppMessage(text: l.calmGroundingNoTyping),
            const SizedBox(height: AppSpace.md),

            AppButton(
              label: _index + 1 < GroundingStep.steps.length
                  ? l.actionNext
                  : l.calmGroundingFinish,
              onPressed: _next,
            ),
            if (_index > 0) ...[
              const SizedBox(height: AppSpace.xs),
              AppButton(
                label: l.actionBack,
                tone: AppButtonTone.quiet,
                onPressed: () => setState(() => _index--),
              ),
            ],
          ],
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }

  String _senseHeadline(AppLocalizations l, GroundingStep step) =>
      switch (step.sense) {
        'see' => l.calmGroundingSee(step.count),
        'feel' => l.calmGroundingFeel(step.count),
        'hear' => l.calmGroundingHear(step.count),
        'smell' => l.calmGroundingSmell(step.count),
        _ => l.calmGroundingTaste(step.count),
      };

  String _senseBody(AppLocalizations l, GroundingStep step) =>
      switch (step.sense) {
        'see' => l.calmGroundingSeeBody,
        'feel' => l.calmGroundingFeelBody,
        'hear' => l.calmGroundingHearBody,
        'smell' => l.calmGroundingSmellBody,
        _ => l.calmGroundingTasteBody,
      };
}
