import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_scaffold.dart';
import 'settings_controller.dart';

/// Interface language and chat language (spec §7.13).
///
/// They are two different settings on purpose: the interface is English or
/// Urdu, but Buddy can reply in Roman Urdu, which is not an interface language
/// and never will be (spec §5).
class LanguageSettingsScreen extends ConsumerWidget {
  const LanguageSettingsScreen({super.key});

  static const _interface = [null, 'en', 'ur'];
  static const _chat = ['en', 'ur', 'ur-roman'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final locale = ref.watch(localeProvider);
    final profile = ref.watch(settingsProfileProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final chatLanguage = profile.value?.chatLanguage ?? 'en';

    return AppScaffold(
      title: l.settingsAppLanguage,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionCard(
            title: l.settingsAppLanguage,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RadioGroup<String?>(
                  groupValue: locale?.languageCode,
                  onChanged: (chosen) {
                    ref
                        .read(localeProvider.notifier)
                        .set(chosen == null ? null : Locale(chosen));
                    controller.setInterfaceLocale(chosen);
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final code in _interface)
                        RadioListTile<String?>(
                          contentPadding: EdgeInsets.zero,
                          title: Text(_interfaceLabel(l, code)),
                          value: code,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          AppSectionCard(
            title: l.settingsChatLanguage,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.settingsChatLanguageNote,
                  style: context.text.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpace.xs),
                RadioGroup<String>(
                  groupValue: chatLanguage,
                  onChanged: controller.setChatLanguage,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final code in _chat)
                        RadioListTile<String>(
                          contentPadding: EdgeInsets.zero,
                          title: Text(_chatLabel(l, code)),
                          value: code,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }

  String _interfaceLabel(AppLocalizations l, String? code) => switch (code) {
    null => l.settingsFollowPhone,
    'ur' => l.settingsLanguageUrdu,
    _ => l.settingsLanguageEnglish,
  };

  String _chatLabel(AppLocalizations l, String code) => switch (code) {
    'ur' => l.settingsLanguageUrdu,
    'ur-roman' => l.settingsLanguageRomanUrdu,
    _ => l.settingsLanguageEnglish,
  };
}
