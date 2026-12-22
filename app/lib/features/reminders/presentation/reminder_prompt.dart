import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/local/local_prefs.dart';
import '../../../core/notifications/local_notifications.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../profile/data/profile_repository.dart';
import 'reminder_controller.dart';

/// Asks once, after a check-in, and only someone who already said yes to
/// reminders on the consent screen (spec §12: "ask permission in context").
Future<void> offerReminders(BuildContext context, WidgetRef ref) async {
  final consent = ref.read(currentProfileProvider).value?.consent;
  if (!(consent?.notifications ?? false)) return;

  final prefs = ref.read(localPrefsProvider);
  final notifications = ref.read(localNotificationsProvider);
  if (await prefs.getFlag(PrefKeys.notificationsAsked)) return;
  if (await notifications.isAllowed() || !context.mounted) return;

  await prefs.setFlag(PrefKeys.notificationsAsked, value: true);
  if (!context.mounted) return;

  final yes = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      final l = AppLocalizations.of(context);
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.screen,
            0,
            AppSpace.screen,
            AppSpace.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.remindersAskTitle, style: context.text.headlineMedium),
              const SizedBox(height: AppSpace.sm),
              Text(l.remindersAskBody, style: context.text.bodyLarge),
              const SizedBox(height: AppSpace.md),
              AppButton(
                label: l.remindersAskYes,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              AppButton(
                label: l.remindersAskNo,
                tone: AppButtonTone.quiet,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      );
    },
  );
  if (yes != true) return;

  await notifications.askPermission();
  if (!context.mounted) return;
  ref
    ..invalidate(notificationsAllowedProvider)
    ..invalidate(reminderMessagesProvider);
}
