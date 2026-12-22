import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../../burnout/data/burnout_repository.dart';

/// About and licences (spec §7.13).
///
/// The questionnaire's source is cited here as well as on the burnout screens,
/// because spec §9 asks for it in the app and in the report.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final questionnaire = ref.watch(burnoutQuestionnaireProvider).value;

    return AppScaffold(
      title: l.settingsAboutAndLicences,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.aboutAppName, style: context.text.titleLarge),
                const SizedBox(height: AppSpace.xs),
                Text(
                  l.aboutWhatItIs,
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Text(l.aboutNotMedical, style: context.text.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          AppSectionCard(
            title: l.aboutQuestionnaire,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  questionnaire?.source ?? l.aboutQuestionnaireUnavailable,
                  style: context.text.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
                if (questionnaire != null &&
                    !questionnaire.wordingVerified) ...[
                  const SizedBox(height: AppSpace.xs),
                  Text(l.burnoutDraftWording, style: context.text.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          AppSectionCard(
            title: l.aboutLicences,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.aboutLicencesBody,
                  style: context.text.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                AppButton(
                  label: l.aboutOpenLicences,
                  tone: AppButtonTone.secondary,
                  onPressed: () => showLicensePage(
                    context: context,
                    applicationName: l.aboutAppName,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          AppButton(
            label: l.actionGetHelp,
            tone: AppButtonTone.secondary,
            onPressed: () => context.push(Routes.support),
          ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }
}
