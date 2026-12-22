import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../data/burnout_repository.dart';
import '../domain/burnout_questionnaire.dart';
import '../domain/burnout_record.dart';
import '../domain/burnout_score.dart';
import 'burnout_controller.dart';

/// The result of one check (spec §7.8, §9).
///
/// Four bars, the overall number, what it plainly means, three small steps
/// tied to the highest area, and two ways to reach a person. Nothing here is
/// styled as an alarm and nothing says the user "has" anything: it is a
/// screening result and the screen says so twice.
class BurnoutResultScreen extends ConsumerWidget {
  const BurnoutResultScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final history = ref.watch(burnoutHistoryProvider);
    final record = ref.watch(burnoutRecordProvider(id));
    final questionnaire = ref.watch(burnoutQuestionnaireProvider).value;

    if (record == null) {
      return AppScaffold(
        title: l.burnoutResultTitle,
        showBack: true,
        child: history.isLoading
            ? const AppLoadingBlock(height: 200)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppEmptyState(
                    headline: l.burnoutResultMissingHeadline,
                    body: l.burnoutResultMissingBody,
                  ),
                  const SizedBox(height: AppSpace.sm),
                  AppButton(
                    label: l.burnoutTitle,
                    tone: AppButtonTone.secondary,
                    onPressed: () => context.go(Routes.burnout),
                  ),
                ],
              ),
      );
    }

    final result = record.result;
    final previous = _previous(ref, record);
    // Spec §9: if any scale is 75 or over, "Find a person" comes first —
    // whatever the overall number says.
    final personFirst =
        result.personFirst || result.headline.suggestCounsellorFirst;

    final findAPerson = AppButton(
      label: l.burnoutFindAPerson,
      tone: personFirst ? AppButtonTone.primary : AppButtonTone.secondary,
      onPressed: () => context.push(Routes.support),
    );
    final talkItThrough = AppButton(
      label: l.burnoutTalkItThrough,
      tone: personFirst ? AppButtonTone.secondary : AppButtonTone.primary,
      onPressed: () => context.go(Routes.chat),
    );

    return AppScaffold(
      title: l.burnoutResultTitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Buddy stays calm at every score. Spec §9: never red alarm styling.
          const Center(child: Buddy(mood: Mood.calm, size: 112)),
          const SizedBox(height: AppSpace.md),

          Text(
            _headline(l, result.headline),
            style: context.text.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            _headlineBody(l, result.headline),
            style: context.text.bodyMedium?.copyWith(color: colors.inkMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpace.md),

          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(l.burnoutOverall, style: context.text.titleSmall),
                    Text(
                      _score(result.overall),
                      style: context.text.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  l.burnoutOverallIsAppOnly,
                  style: context.text.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                BurnoutScaleBars(result: result),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          // Not a diagnosis. Said here, on the screen with the numbers on it,
          // and not only in the intro the user may have skimmed.
          AppMessage(text: l.burnoutNotADiagnosis),
          const SizedBox(height: AppSpace.sm),

          AppSectionCard(
            title: l.burnoutStepsTitle(
              burnoutScaleLabel(l, result.highest.scale),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final step in _steps(questionnaire, result)) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.xs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('— ', style: context.text.bodyMedium),
                        Expanded(
                          child: Text(
                            step.text,
                            style: context.text.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          if (personFirst) ...[
            findAPerson,
            const SizedBox(height: AppSpace.xs),
            talkItThrough,
          ] else ...[
            talkItThrough,
            const SizedBox(height: AppSpace.xs),
            findAPerson,
          ],
          const SizedBox(height: AppSpace.sm),

          if (previous != null) ...[
            AppSectionCard(
              title: l.burnoutPreviousResult,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.burnoutPreviousOn(
                      DateFormat.yMMMd(
                        Localizations.localeOf(context).toString(),
                      ).format(previous.completedAt),
                      _score(previous.result.overall),
                    ),
                    style: context.text.bodyMedium,
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    // No arrows, no "improving"/"worsening". Two screenings a
                    // month apart do not make a trend (spec §7.8).
                    l.burnoutPreviousNote,
                    style: context.text.bodySmall?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.sm),
          ],

          if (questionnaire != null && !questionnaire.wordingVerified) ...[
            AppMessage(text: l.burnoutDraftWording),
            const SizedBox(height: AppSpace.sm),
          ],

          Text(
            questionnaire?.source ?? '',
            style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }

  /// The check before this one, if there is one.
  BurnoutRecord? _previous(WidgetRef ref, BurnoutRecord record) {
    final history = ref.watch(burnoutHistoryProvider).value ?? const [];
    for (final other in history) {
      if (other.completedAt.isBefore(record.completedAt)) return other;
    }
    return null;
  }

  /// Three steps for the highest-scoring scale (spec §7.8).
  List<BurnoutStep> _steps(
    BurnoutQuestionnaire? questionnaire,
    BurnoutResult result,
  ) {
    final steps = questionnaire?.steps[result.highest.scale] ?? const [];
    return steps.take(3).toList();
  }

  static String _score(double value) => value.toStringAsFixed(0);

  String _headline(AppLocalizations l, BurnoutOverall overall) =>
      switch (overall) {
        BurnoutOverall.holdingUp => l.burnoutHoldingUp,
        BurnoutOverall.runningHot => l.burnoutRunningHot,
        BurnoutOverall.runningVeryHot => l.burnoutRunningVeryHot,
      };

  String _headlineBody(AppLocalizations l, BurnoutOverall overall) =>
      switch (overall) {
        BurnoutOverall.holdingUp => l.burnoutHoldingUpBody,
        BurnoutOverall.runningHot => l.burnoutRunningHotBody,
        BurnoutOverall.runningVeryHot => l.burnoutRunningVeryHotBody,
      };
}

/// The four bars, named Personal, Studies, Classmates and Teachers
/// (spec §4, change 2).
///
/// Every bar is the same colour. A score is not a warning light, and colouring
/// the high ones red is exactly the alarm styling spec §9 forbids.
class BurnoutScaleBars extends StatelessWidget {
  const BurnoutScaleBars({super.key, required this.result});

  final BurnoutResult result;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final scale in result.scales) ...[
          Semantics(
            label: l.burnoutBarSemantics(
              burnoutScaleLabel(l, scale.scale),
              scale.score.toStringAsFixed(0),
              burnoutBandLabel(l, scale.band),
            ),
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      burnoutScaleLabel(l, scale.scale),
                      style: context.text.labelLarge,
                    ),
                    Text(
                      '${scale.score.toStringAsFixed(0)} · '
                      '${burnoutBandLabel(l, scale.band)}',
                      style: context.text.bodySmall?.copyWith(
                        color: colors.inkMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(999)),
                  child: SizedBox(
                    height: 12,
                    child: ColoredBox(
                      color: colors.track,
                      child: FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: scale.fraction,
                        child: ColoredBox(color: colors.ink),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),
        ],
      ],
    );
  }
}

/// The in-app names for the four scales (spec §9's table).
String burnoutScaleLabel(AppLocalizations l, BurnoutScale scale) =>
    switch (scale) {
      BurnoutScale.personal => l.burnoutScalePersonal,
      BurnoutScale.studies => l.burnoutScaleStudies,
      BurnoutScale.classmates => l.burnoutScaleClassmates,
      BurnoutScale.teachers => l.burnoutScaleTeachers,
    };

/// The published band labels. Under 50 has no published label, so the app
/// says what it means plainly rather than inventing a fifth band name.
String burnoutBandLabel(AppLocalizations l, BurnoutBand band) => switch (band) {
  BurnoutBand.low => l.burnoutBandLow,
  BurnoutBand.moderate => l.burnoutBandModerate,
  BurnoutBand.high => l.burnoutBandHigh,
  BurnoutBand.severe => l.burnoutBandSevere,
};
