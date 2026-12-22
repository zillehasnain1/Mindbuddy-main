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

/// What is stored where, in plain words (spec §11).
///
/// This screen is the one place the app makes privacy claims, so every line of
/// it has to be true of the code as it actually stands. Where something is not
/// encrypted, it says so. Where a feature is not built, it is not claimed.
class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    final rows = <(String, String)>[
      (l.privacyRowEncryptedWhat, l.privacyRowEncryptedWhere),
      (l.privacyRowClearWhat, l.privacyRowClearWhere),
      (l.privacyRowPhoneOnlyWhat, l.privacyRowPhoneOnlyWhere),
      (l.privacyRowWorkerWhat, l.privacyRowWorkerWhere),
      (l.privacyRowVoiceWhat, l.privacyRowVoiceWhere),
    ];

    return AppScaffold(
      title: l.settingsPrivacy,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.privacyHeadline, style: context.text.headlineSmall),
          const SizedBox(height: AppSpace.xs),
          Text(
            l.privacyIntro,
            style: context.text.bodyMedium?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.md),

          for (final row in rows) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.$1, style: context.text.titleSmall),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    row.$2,
                    style: context.text.bodySmall?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.sm),
          ],

          AppSectionCard(
            title: l.privacyNeverTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in [
                  l.privacyNeverAge,
                  l.privacyNeverUniversity,
                  l.privacyNeverAnalytics,
                  l.privacyNeverKey,
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.xs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('— ', style: context.text.bodyMedium),
                        Expanded(
                          child: Text(line, style: context.text.bodyMedium),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          AppButton(
            label: l.settingsYourData,
            tone: AppButtonTone.secondary,
            onPressed: () => context.push(Routes.settingsData),
          ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }
}
