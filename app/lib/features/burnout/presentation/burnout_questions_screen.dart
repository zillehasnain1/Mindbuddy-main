import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../domain/burnout_questionnaire.dart';
import 'burnout_controller.dart';
import 'burnout_result_screen.dart' show burnoutScaleLabel;

/// One question per screen, 25 of them, back allowed (spec §7.8).
///
/// The progress line counts all 25 and names the part, never "4 of 12"
/// (spec §4, change 1) — four separate counters would make the check feel
/// four times as long as it is.
class BurnoutQuestionsScreen extends ConsumerWidget {
  const BurnoutQuestionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final state = ref.watch(burnoutSessionProvider);
    final session = ref.read(burnoutSessionProvider.notifier);

    if (state.loading) {
      return AppScaffold(
        title: l.burnoutTitle,
        showBack: true,
        child: const AppLoadingBlock(height: 220),
      );
    }

    final item = state.item;
    if (item == null || state.failure != null) {
      return AppScaffold(
        title: l.burnoutTitle,
        showBack: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppMessage(
              text: state.failure == null
                  ? l.burnoutLoadFailed
                  : failureMessage(l, state.failure),
              tone: AppMessageTone.problem,
            ),
            const SizedBox(height: AppSpace.sm),
            AppButton(
              label: l.actionBack,
              tone: AppButtonTone.secondary,
              onPressed: () => context.pop(),
            ),
          ],
        ),
      );
    }

    return AppScaffold(
      title: l.burnoutTitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.resumed) ...[
            AppMessage(text: l.burnoutResumed),
            const SizedBox(height: AppSpace.sm),
          ],

          Text(
            l.burnoutQuestionOf(state.current, state.total),
            style: context.text.labelLarge?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.xs),

          // One bar over all 25, so the four parts read as one check.
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(999)),
            child: LinearProgressIndicator(
              value: (state.current - 1) / state.total,
              minHeight: 8,
              backgroundColor: colors.track,
              valueColor: AlwaysStoppedAnimation<Color>(colors.ink),
              semanticsLabel: l.burnoutQuestionOf(state.current, state.total),
            ),
          ),
          const SizedBox(height: AppSpace.xs),

          Text(
            l.burnoutPartOf(burnoutScaleLabel(l, item.scale)),
            style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.md),

          AppCard(child: Text(item.text, style: context.text.titleMedium)),
          const SizedBox(height: AppSpace.md),

          for (final answer in BurnoutAnswer.values) ...[
            _AnswerTile(
              label: burnoutAnswerLabel(l, answer),
              selected: state.answer == answer,
              onTap: () {
                session.answerCurrent(answer);
                // Moving on is the user's choice, not an automatic jump: at
                // 200% text the tap target and the next question can share a
                // spot on screen, and an auto-advance would answer the next
                // question for them.
              },
            ),
            const SizedBox(height: AppSpace.xs),
          ],
          const SizedBox(height: AppSpace.xs),

          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l.actionBack,
                  tone: AppButtonTone.secondary,
                  onPressed: state.isFirst ? () => context.pop() : session.back,
                ),
              ),
              const SizedBox(width: AppSpace.xs),
              Expanded(
                child: AppButton(
                  label: state.isLast ? l.burnoutSeeResult : l.actionNext,
                  onPressed: state.answer == null || state.saving
                      ? null
                      : () async {
                          if (!state.isLast) {
                            session.next();
                            return;
                          }
                          final id = await session.finish();
                          if (id != null && context.mounted) {
                            // Replaces the questionnaire, so Back from the
                            // result does not walk into question 25.
                            context.pushReplacement(Routes.burnoutResult(id));
                          }
                        },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),

          Text(
            l.burnoutProgressKept,
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }
}

/// A full-width answer, large enough to hit and announced as a radio.
class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: AppCard(
        onTap: onTap,
        color: selected ? colors.ink : colors.surface,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.md,
          vertical: AppSpace.sm,
        ),
        child: SizedBox(
          height: AppSpace.minTouchTarget - AppSpace.sm * 2,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              label,
              style: context.text.titleSmall?.copyWith(
                color: selected ? colors.onInk : colors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The five answers, in the order the paper lists them.
String burnoutAnswerLabel(AppLocalizations l, BurnoutAnswer answer) =>
    switch (answer) {
      BurnoutAnswer.always => l.burnoutAnswerAlways,
      BurnoutAnswer.often => l.burnoutAnswerOften,
      BurnoutAnswer.sometimes => l.burnoutAnswerSometimes,
      BurnoutAnswer.rarely => l.burnoutAnswerRarely,
      BurnoutAnswer.never => l.burnoutAnswerNever,
    };
