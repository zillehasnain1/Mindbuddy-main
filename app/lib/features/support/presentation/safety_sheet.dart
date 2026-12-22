import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/routes.dart';
import '../../../core/logging.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../data/safety_repository.dart';
import '../data/support_repository.dart';
import '../data/trusted_contact_repository.dart';
import '../domain/support_contact.dart';
import '../domain/trusted_contact.dart';

/// Shows the fixed `urgent` message (spec §8).
///
/// What this deliberately does **not** do:
///   * it does not call anyone — every number is a button the user presses;
///   * it does not stop the user typing or using the rest of the app;
///   * it does not promise confidentiality;
///   * it cannot be hidden by a quota error, because it reads bundled files.
///
/// It is dismissible. A student who taps away is not trapped, and Support stays
/// one tap away on every screen.
Future<void> showUrgentSafetySheet(
  BuildContext context, {
  String languageTag = 'en',
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => _UrgentSheet(languageTag: languageTag),
  );
}

class _UrgentSheet extends ConsumerWidget {
  const _UrgentSheet({required this.languageTag});

  final String languageTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final messages = ref.watch(safetyMessagesProvider);
    final directory = ref.watch(supportDirectoryProvider).value;
    final trusted = ref.watch(trustedContactProvider).value;

    // If even the message file will not load, the screen still offers the one
    // thing that matters: the route to a person.
    final message = messages.value?.urgentFor(languageTag);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.screen,
          0,
          AppSpace.screen,
          AppSpace.md,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The calm face, never an alarmed one (spec §8).
              const Center(
                child: Buddy(mood: Mood.calm, size: 96, animate: false),
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                message?.headline ?? l.safetyUrgentHeadlineFallback,
                style: context.text.headlineMedium,
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                message?.body ?? l.safetyUrgentBodyFallback,
                style: context.text.bodyLarge,
              ),
              const SizedBox(height: AppSpace.md),

              if (directory?.emergency case final emergency?) ...[
                AppButton(
                  label: message?.callEmergency ?? l.safetyCallEmergency,
                  icon: Icons.call_rounded,
                  onPressed: () => _dial(emergency, 'emergency'),
                ),
                const SizedBox(height: AppSpace.xs),
              ],

              for (final contact in _helplines(directory)) ...[
                AppButton(
                  label:
                      '${message?.callHelpline ?? l.safetyCallHelpline} — '
                      '${contact.name}',
                  tone: AppButtonTone.secondary,
                  icon: Icons.call_rounded,
                  onPressed: () => _dial(contact, contact.id),
                ),
                const SizedBox(height: AppSpace.xs),
              ],

              if (trusted != null && trusted.isUsable)
                AppButton(
                  label:
                      '${message?.messageTrusted ?? l.safetyMessageTrusted} — '
                      '${trusted.name}',
                  tone: AppButtonTone.secondary,
                  icon: Icons.chat_bubble_outline_rounded,
                  onPressed: () => _messageTrusted(
                    ref,
                    trusted,
                    messages.value?.trustedContactDraftFor(languageTag) ?? '',
                  ),
                )
              else
                AppButton(
                  label: l.safetyAddTrustedContact,
                  tone: AppButtonTone.quiet,
                  icon: Icons.person_add_alt_rounded,
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.push(Routes.settingsTrustedContact);
                  },
                ),

              const SizedBox(height: AppSpace.sm),
              AppButton(
                label: l.actionGetHelp,
                tone: AppButtonTone.quiet,
                onPressed: () {
                  Navigator.of(context).pop();
                  context.push(Routes.support);
                },
              ),

              if ((message?.stillHere ?? '').isNotEmpty) ...[
                const SizedBox(height: AppSpace.sm),
                Text(
                  message!.stillHere,
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Helplines and the campus counsellor, emergency excluded — it already has
  /// its own button above.
  static List<SupportContact> _helplines(SupportDirectory? directory) {
    if (directory == null) return const [];
    return directory.contacts
        .where((c) => c.kind != SupportKind.emergency)
        .toList();
  }
}

Future<void> _dial(SupportContact contact, String id) async {
  try {
    await launchUrl(contact.dialUri, mode: LaunchMode.externalApplication);
    Log.event('safety_dial_opened', {'contact': id});
  } on Object catch (_) {
    Log.failure('safety_dial', 'launch_failed');
  }
}

/// Opens a composer with the draft. Never sends anything (spec §7.12).
Future<void> _messageTrusted(
  WidgetRef ref,
  TrustedContact contact,
  String draft,
) async {
  for (final uri in [contact.whatsAppUri(draft), contact.smsUri(draft)]) {
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (opened) {
        Log.event('safety_compose_opened', {'via': uri.scheme});
        return;
      }
    } on Object catch (_) {
      // Try the next one. WhatsApp is not installed on every phone.
    }
  }
  Log.failure('safety_compose', 'no_composer');
}

/// The quieter `concern` card: a caring nudge towards a person, shown beside
/// whatever the user was doing rather than over it (spec §8).
class SafetyNoticeCard extends ConsumerWidget {
  const SafetyNoticeCard({super.key, this.languageTag = 'en', this.onDismiss});

  final String languageTag;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final message = ref
        .watch(safetyMessagesProvider)
        .value
        ?.concernFor(languageTag);

    return AppCard(
      color: colors.mood(Mood.calm).tint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message?.headline ?? l.safetyConcernHeadlineFallback,
            style: context.text.titleLarge?.copyWith(color: colors.ink),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            message?.body ?? l.safetyConcernBodyFallback,
            style: context.text.bodyMedium?.copyWith(color: colors.ink),
          ),
          const SizedBox(height: AppSpace.sm),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l.actionGetHelp,
                  icon: Icons.favorite_outline_rounded,
                  onPressed: () => context.push(Routes.support),
                ),
              ),
              if (onDismiss != null) ...[
                const SizedBox(width: AppSpace.xs),
                TextButton(onPressed: onDismiss, child: Text(l.actionClose)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
