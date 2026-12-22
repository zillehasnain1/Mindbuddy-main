import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../data/burnout_repository.dart';
import '../domain/burnout_record.dart';
import 'burnout_controller.dart';
import 'burnout_result_screen.dart' show BurnoutScaleBars, burnoutScaleLabel;

/// What the burnout check is, before anyone answers anything (spec §7.8).
///
/// Three things are said plainly here and nowhere buried: it is a screening
/// and not a diagnosis, it takes about five minutes, and — while the owner has
/// not yet checked the items against the paper — that the wording on the next
/// screens is draft. Principle 5 cuts both ways: do not claim more than the
/// code delivers, including about the instrument.
class BurnoutIntroScreen extends ConsumerWidget {
  const BurnoutIntroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final questionnaire = ref.watch(burnoutQuestionnaireProvider);
    final session = ref.watch(burnoutSessionProvider);
    final last = ref.watch(lastBurnoutProvider);
    final due = ref.watch(burnoutDueProvider);
    final nextDue = ref.watch(burnoutNextDueProvider);
    final resuming = session.answers.isNotEmpty && !session.isComplete;

    return AppScaffold(
      title: l.burnoutTitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: Buddy(mood: Mood.calm, size: 120)),
          const SizedBox(height: AppSpace.md),

          Text(l.burnoutIntroHeadline, style: context.text.headlineSmall),
          const SizedBox(height: AppSpace.xs),
          Text(
            l.burnoutIntroBody,
            style: context.text.bodyMedium?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.md),

          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.burnoutWhatItIs, style: context.text.titleSmall),
                const SizedBox(height: AppSpace.xs),
                Text(
                  l.burnoutWhatItIsBody,
                  style: context.text.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  l.burnoutOverallIsAppOnly,
                  style: context.text.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          // The instrument's own state. Shown to the user, not just recorded
          // in a document they will never read (spec §9).
          questionnaire.when(
            loading: () => const AppLoadingBlock(height: 56),
            error: (_, _) => AppMessage(
              text: l.burnoutLoadFailed,
              tone: AppMessageTone.problem,
            ),
            data: (loaded) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!loaded.wordingVerified) ...[
                  AppMessage(text: l.burnoutDraftWording),
                  const SizedBox(height: AppSpace.sm),
                ],
                AppCard(
                  raised: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.burnoutSourceTitle,
                        style: context.text.labelLarge,
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        loaded.source,
                        style: context.text.bodySmall?.copyWith(
                          color: colors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),

          if (last != null) ...[
            AppSectionCard(
              title: l.burnoutLastResult,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _when(context, l, last.completedAt),
                    style: context.text.bodySmall?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  BurnoutScaleBars(result: last.result),
                  const SizedBox(height: AppSpace.sm),
                  AppButton(
                    label: l.burnoutOpenLastResult,
                    tone: AppButtonTone.quiet,
                    onPressed: () =>
                        context.push(Routes.burnoutResult(last.id)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.sm),
          ],

          // Spec §7.8: allow an early check by choice, with a note that short
          // gaps say little. The note never blocks the button.
          if (!due && nextDue != null) ...[
            AppMessage(text: l.burnoutEarlyNote(_date(context, nextDue))),
            const SizedBox(height: AppSpace.sm),
          ],

          if (session.failure != null) ...[
            AppMessage(
              text: failureMessage(l, session.failure!),
              tone: AppMessageTone.problem,
            ),
            const SizedBox(height: AppSpace.sm),
          ],

          AppButton(
            label: resuming ? l.burnoutContinue : l.burnoutStart,
            onPressed: session.loading || questionnaire.hasError
                ? null
                : () => context.push(Routes.burnoutQuestions),
          ),
          const SizedBox(height: AppSpace.xs),

          Text(
            l.burnoutProgressKept,
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.sm),

          // Support is reachable from here, as it is from every screen that
          // could raise something hard (spec §7.12).
          AppButton(
            label: l.actionGetHelp,
            tone: AppButtonTone.quiet,
            onPressed: () => context.push(Routes.support),
          ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }

  String _date(BuildContext context, DateTime when) =>
      DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(when);

  String _when(BuildContext context, AppLocalizations l, DateTime when) {
    final days = DateTime.now().difference(when).inDays;
    if (days <= 0) return l.burnoutTakenToday;
    return l.burnoutTakenDaysAgo(days, _date(context, when));
  }
}

/// Exposed so Home's card can name the highest scale without importing the
/// result screen's private helpers.
String burnoutHighestLabel(AppLocalizations l, BurnoutRecord record) =>
    burnoutScaleLabel(l, record.result.highest.scale);
