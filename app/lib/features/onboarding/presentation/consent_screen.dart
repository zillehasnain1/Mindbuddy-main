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
import 'setup_controller.dart';

/// Consent, on one plain page (spec §7.1, §11).
///
/// Three separate switches, and then exactly what goes where. The wording here
/// is held to the same standard as the code: "only you can see this" appears
/// once, beside the things that are really encrypted, and nowhere else.
class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  bool _wellbeingData = false;

  /// Off by default, and the app is complete without it (spec §7.1).
  bool _aiChat = false;

  bool _notifications = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final action = ref.watch(setupControllerProvider);
    final busy = action.isLoading;

    return Scaffold(
      backgroundColor: context.colors.ground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpace.md),
              Text(l.consentTitle, style: context.text.displaySmall),
              const SizedBox(height: AppSpace.sm),
              Text(
                l.consentIntro,
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.inkMuted,
                ),
              ),
              const SizedBox(height: AppSpace.md),

              _ConsentSwitch(
                title: l.consentDataTitle,
                body: l.consentDataBody,
                note: l.consentRequired,
                value: _wellbeingData,
                enabled: !busy,
                onChanged: (value) => setState(() => _wellbeingData = value),
              ),
              const SizedBox(height: AppSpace.sm),
              _ConsentSwitch(
                title: l.consentAiTitle,
                body: l.consentAiBody,
                note: l.consentOptional,
                value: _aiChat,
                enabled: !busy,
                onChanged: (value) => setState(() => _aiChat = value),
              ),
              const SizedBox(height: AppSpace.sm),
              _ConsentSwitch(
                title: l.consentNotificationsTitle,
                body: l.consentNotificationsBody,
                note: l.consentOptional,
                value: _notifications,
                enabled: !busy,
                onChanged: (value) => setState(() => _notifications = value),
              ),
              const SizedBox(height: AppSpace.md),

              Text(l.consentWhereTitle, style: context.text.headlineSmall),
              const SizedBox(height: AppSpace.sm),
              _WhereBlock(
                title: l.consentWhereEncryptedTitle,
                body: l.consentWhereEncryptedBody,
                icon: Icons.lock_outline,
              ),
              const SizedBox(height: AppSpace.xs),
              _WhereBlock(
                title: l.consentWherePlainTitle,
                body: l.consentWherePlainBody,
                icon: Icons.cloud_outlined,
              ),
              const SizedBox(height: AppSpace.xs),
              _WhereBlock(
                title: l.consentWhereChatTitle,
                body: l.consentWhereChatBody,
                icon: Icons.send_outlined,
              ),
              const SizedBox(height: AppSpace.md),

              Text(l.consentNoUniversity, style: context.text.bodyMedium),
              const SizedBox(height: AppSpace.sm),
              Text(l.consentNotTherapy, style: context.text.bodyMedium),
              const SizedBox(height: AppSpace.md),

              if (action.hasError) ...[
                AppMessage(
                  text: failureMessage(l, action.error),
                  tone: AppMessageTone.problem,
                ),
                const SizedBox(height: AppSpace.md),
              ],

              AppButton(
                label: l.consentAgree,
                // Disabled rather than hidden, with the reason beside the
                // switch it belongs to: there are no dead buttons, and no
                // button that silently does nothing.
                onPressed: busy || !_wellbeingData ? null : () => _agree(l),
              ),
              const SizedBox(height: AppSpace.xs),
              AppButton(
                label: l.welcomeNeedHelpNow,
                tone: AppButtonTone.quiet,
                onPressed: () => context.push(Routes.support),
              ),
              const SizedBox(height: AppSpace.md),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _agree(AppLocalizations l) async {
    await ref
        .read(setupControllerProvider.notifier)
        .acceptConsent(
          wellbeingData: _wellbeingData,
          aiChat: _aiChat,
          notifications: _notifications,
        );
    // The router moves on by itself once the profile carries current consent.
  }
}

class _ConsentSwitch extends StatelessWidget {
  const _ConsentSwitch({
    required this.title,
    required this.body,
    required this.note,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String title;
  final String body;
  final String note;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleMedium),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(note, style: context.text.labelMedium),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          // The switch carries the whole block's meaning for a screen reader,
          // so the text beside it is not read twice.
          Semantics(
            label: title,
            hint: note,
            child: Switch(value: value, onChanged: enabled ? onChanged : null),
          ),
        ],
      ),
    );
  }
}

class _WhereBlock extends StatelessWidget {
  const _WhereBlock({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      color: colors.surface,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: Icon(icon, size: 20, color: colors.inkMuted)),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleSmall),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
