import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/late_night.dart';
import '../../../core/theme/theme_providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../../../shared/forms/app_text_field.dart';
import 'settings_controller.dart';

/// Settings (spec §7.13).
///
/// Only settings that do something are here. Spec §7.13 also lists an app lock,
/// which the owner left out of this version, so there is no row for it.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _nickname = TextEditingController();
  bool _nicknameLoaded = false;

  @override
  void dispose() {
    _nickname.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final profile = ref.watch(settingsProfileProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final reducedMotion = ref.watch(reducedMotionProvider);
    final lateNight = ref.watch(lateNightSettingProvider);

    if (!_nicknameLoaded && profile.value != null) {
      _nickname.text = profile.value?.nickname ?? '';
      _nicknameLoaded = true;
    }

    return AppScaffold(
      title: l.settingsTitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (profile.isLoading) ...[
            const AppLoadingBlock(height: 120),
            const SizedBox(height: AppSpace.sm),
          ],

          AppSectionCard(
            title: l.settingsProfile,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: l.settingsNickname,
                  controller: _nickname,
                  onChanged: controller.setNickname,
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  l.settingsNicknameNote,
                  style: context.text.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                _SemesterRow(
                  semesterEnd: profile.value?.semesterEnd,
                  onPick: controller.setSemesterEnd,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          AppSectionCard(
            title: l.settingsAppearance,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ChoiceRow(
                  label: l.settingsTheme,
                  value: _themeLabel(l, themeMode),
                  onTap: () => _pickTheme(context, l, controller),
                ),
                _ChoiceRow(
                  label: l.settingsAppLanguage,
                  value: locale == null
                      ? l.settingsFollowPhone
                      : _languageLabel(l, locale.languageCode),
                  onTap: () => context.push(Routes.settingsLanguage),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    l.settingsReducedMotion,
                    style: context.text.bodyMedium,
                  ),
                  subtitle: Text(
                    l.settingsReducedMotionNote,
                    style: context.text.bodySmall?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
                  value: reducedMotion,
                  onChanged: (value) => ref
                      .read(reducedMotionProvider.notifier)
                      .set(value: value),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    l.settingsLateNight,
                    style: context.text.bodyMedium,
                  ),
                  subtitle: Text(
                    l.settingsLateNightNote,
                    style: context.text.bodySmall?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
                  value: lateNight,
                  onChanged: (value) => ref
                      .read(lateNightSettingProvider.notifier)
                      .set(on: value),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          AppSectionCard(
            title: l.settingsRoutine,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ChoiceRow(
                  label: l.remindersTitle,
                  value: l.settingsRemindersNote,
                  onTap: () => context.push(Routes.settingsReminders),
                ),
                _ChoiceRow(
                  label: l.examTitle,
                  value: l.settingsExamNote,
                  onTap: () => context.push(Routes.exam),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          AppSectionCard(
            title: l.settingsSafety,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ChoiceRow(
                  label: l.settingsTrustedContact,
                  value: l.settingsTrustedContactNote,
                  onTap: () => context.push(Routes.settingsTrustedContact),
                ),
                _ChoiceRow(
                  label: l.actionGetHelp,
                  value: l.settingsSupportNote,
                  onTap: () => context.push(Routes.support),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          AppSectionCard(
            title: l.settingsAiAndPrivacy,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    l.settingsAiConsent,
                    style: context.text.bodyMedium,
                  ),
                  subtitle: Text(
                    l.settingsAiConsentNote,
                    style: context.text.bodySmall?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
                  value: profile.value?.consent?.aiChat ?? false,
                  onChanged: (value) => controller.setAiConsent(allowed: value),
                ),
                _ChoiceRow(
                  label: l.settingsRecoveryCode,
                  value: l.settingsRecoveryCodeNote,
                  onTap: () => context.push(Routes.settingsRecovery),
                ),
                _ChoiceRow(
                  label: l.settingsPrivacy,
                  value: l.settingsPrivacyNote,
                  onTap: () => context.push(Routes.settingsPrivacy),
                ),
                _ChoiceRow(
                  label: l.settingsYourData,
                  value: l.settingsYourDataNote,
                  onTap: () => context.push(Routes.settingsData),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          AppSectionCard(
            title: l.settingsAbout,
            child: _ChoiceRow(
              label: l.settingsAboutAndLicences,
              value: l.settingsAboutNote,
              onTap: () => context.push(Routes.settingsAbout),
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          AppCard(
            onTap: () async {
              await controller.signOut();
              if (context.mounted) context.go(Routes.welcome);
            },
            semanticLabel: l.settingsSignOut,
            child: Text(
              l.settingsSignOut,
              style: context.text.titleSmall,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }

  String _themeLabel(AppLocalizations l, ThemeMode mode) => switch (mode) {
    ThemeMode.system => l.settingsFollowPhone,
    ThemeMode.light => l.settingsThemeLight,
    ThemeMode.dark => l.settingsThemeDark,
  };

  String _languageLabel(AppLocalizations l, String code) =>
      code == 'ur' ? l.settingsLanguageUrdu : l.settingsLanguageEnglish;

  Future<void> _pickTheme(
    BuildContext context,
    AppLocalizations l,
    SettingsController controller,
  ) async {
    final chosen = await showModalBottomSheet<ThemeMode>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final mode in ThemeMode.values)
              ListTile(
                title: Text(_themeLabel(l, mode)),
                onTap: () => Navigator.of(sheetContext).pop(mode),
              ),
          ],
        ),
      ),
    );
    if (chosen == null) return;

    ref.read(themeModeProvider.notifier).set(chosen);
    await controller.setTheme(chosen.name);
  }
}

/// The semester end date, which Insights and the suggestions use.
class _SemesterRow extends StatelessWidget {
  const _SemesterRow({required this.semesterEnd, required this.onPick});

  final DateTime? semesterEnd;
  final Future<void> Function(DateTime?) onPick;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return _ChoiceRow(
      label: l.settingsSemesterEnd,
      value: semesterEnd == null
          ? l.settingsNotSet
          : DateFormat.yMMMd(Localizations.localeOf(context).toString())
                .format(semesterEnd!),
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: semesterEnd ?? now.add(const Duration(days: 60)),
          firstDate: now.subtract(const Duration(days: 365)),
          lastDate: now.add(const Duration(days: 730)),
        );
        if (picked != null) await onPick(picked);
      },
    );
  }
}

/// A settings row: a label, what it is currently set to, and a chevron.
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      button: true,
      label: '$label. $value',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: context.text.bodyMedium),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: context.text.bodySmall?.copyWith(
                        color: colors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colors.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}
