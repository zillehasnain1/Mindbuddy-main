import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure_messages.dart';
import '../../../core/notifications/local_notifications.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/domain/user_profile.dart';
import '../../settings/presentation/settings_controller.dart';
import 'reminder_controller.dart';

/// Settings → Reminders (spec §7.13, §12).
class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  bool _quietTimePicked = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final async = ref.watch(currentProfileProvider);
    final profile = async.value;
    final on = profile?.consent?.notifications ?? false;
    final allowed = ref.watch(notificationsAllowedProvider).value ?? true;
    final reminder = profile?.reminder ?? defaultReminder;
    final controller = ref.read(settingsControllerProvider.notifier);
    final saving = ref.watch(settingsControllerProvider);

    return AppScaffold(
      title: l.remindersTitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.remindersIntro,
            style: context.text.bodyLarge?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.md),

          if (profile == null && async.isLoading)
            AppLoadingBlock(label: l.loading)
          else ...[
            if (saving.hasError) ...[
              AppMessage(
                text: failureMessage(l, saving.error),
                tone: AppMessageTone.problem,
              ),
              const SizedBox(height: AppSpace.sm),
            ],
            AppCard(
              child: Column(
                children: [
                  _SwitchRow(
                    title: l.remindersAll,
                    note: l.remindersAllNote,
                    value: on,
                    onChanged: (value) => _setAll(value: value),
                  ),
                  if (on) ...[
                    const Divider(),
                    _SwitchRow(
                      title: l.remindersDaily,
                      note: l.remindersDailyNote,
                      value: reminder.enabled,
                      onChanged: (value) => controller.setReminder(
                        ReminderSetting(
                          enabled: value,
                          hour: reminder.hour,
                          minute: reminder.minute,
                        ),
                      ),
                    ),
                    if (reminder.enabled)
                      AppButton(
                        label: TimeOfDay(
                          hour: reminder.hour,
                          minute: reminder.minute,
                        ).format(context),
                        semanticLabel: l.remindersPickTime,
                        icon: Icons.schedule_outlined,
                        tone: AppButtonTone.quiet,
                        onPressed: () => _pickTime(reminder),
                      ),
                  ],
                ],
              ),
            ),
            if (_quietTimePicked) ...[
              const SizedBox(height: AppSpace.sm),
              AppMessage(text: l.remindersQuietHours),
            ],
            if (on && !allowed) ...[
              const SizedBox(height: AppSpace.sm),
              AppMessage(
                text: l.remindersBlocked,
                action: AppButton(
                  label: l.remindersOpenSettings,
                  tone: AppButtonTone.secondary,
                  expand: false,
                  onPressed: () =>
                      ref.read(localNotificationsProvider).openPhoneSettings(),
                ),
              ),
            ],
            if (on) ...[
              const SizedBox(height: AppSpace.sm),
              AppSectionCard(
                title: l.remindersAlso,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final line in [
                      l.remindersAlsoExams,
                      l.remindersAlsoLetters,
                      l.remindersAlsoMonthly,
                      l.remindersAlsoWrapped,
                    ])
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.xs),
                        child: Text(line, style: context.text.bodyMedium),
                      ),
                    Text(
                      l.remindersRules,
                      style: context.text.bodySmall?.copyWith(
                        color: colors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }

  Future<void> _setAll({required bool value}) async {
    await ref
        .read(settingsControllerProvider.notifier)
        .setNotificationConsent(allowed: value);
    if (value) await ref.read(localNotificationsProvider).askPermission();
    if (!mounted) return;
    ref
      ..invalidate(notificationsAllowedProvider)
      ..invalidate(reminderMessagesProvider);
  }

  Future<void> _pickTime(ReminderSetting current) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (picked == null || !mounted) return;

    final next = ReminderSetting(
      enabled: true,
      hour: picked.hour,
      minute: picked.minute,
    );
    // Said out loud rather than quietly moved to another time.
    setState(() => _quietTimePicked = next.isInQuietHours);
    if (next.isInQuietHours) return;
    await ref.read(settingsControllerProvider.notifier).setReminder(next);
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.note,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String note;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
    contentPadding: EdgeInsets.zero,
    title: Text(title, style: context.text.titleMedium),
    subtitle: Text(
      note,
      style: context.text.bodySmall?.copyWith(color: context.colors.inkMuted),
    ),
    value: value,
    onChanged: onChanged,
  );
}
