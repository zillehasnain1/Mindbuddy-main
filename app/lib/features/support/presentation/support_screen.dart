import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/logging.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../data/support_repository.dart';
import '../domain/support_contact.dart';

/// Support (spec §7.12).
///
/// This screen has to work in the worst moment the app will ever see, so:
///   * it reads a bundled file and makes no network call, which means it opens
///     signed out, offline and on a phone with no credit for data;
///   * it never shows an hours claim the owner has not confirmed;
///   * nothing on it is ever hidden by a rate limit or a quota error;
///   * the app does not ring anyone by itself — every call is one the user taps.
class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final directory = ref.watch(supportDirectoryProvider);

    return AppScaffold(
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Talk to someone', style: context.text.displaySmall),
          const SizedBox(height: AppSpace.sm),
          Text(
            'These are real people, not the app. You do not have to explain '
            'everything to call.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.inkMuted,
            ),
          ),
          const SizedBox(height: AppSpace.md),
          directory.when(
            loading: () => const _SupportLoading(),
            error: (_, _) => const _SupportUnavailable(),
            data: (d) => d.hasAnything
                ? _SupportList(directory: d)
                : const _SupportUnavailable(),
          ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }
}

class _SupportLoading extends StatelessWidget {
  const _SupportLoading();

  @override
  Widget build(BuildContext context) {
    // A still block, not a spinner. Soft Pop has no spinners (spec §4), and a
    // perpetual animation means this screen can never settle — which matters
    // here more than anywhere, because Support is the screen a test, and a
    // person in a hurry, most needs to reach.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
      child: AppLoadingBlock(
        height: 96,
        label: AppLocalizations.of(context).loading,
      ),
    );
  }
}

/// Shown only if the bundled contact file cannot be read at all.
///
/// Even then the screen does not go blank: it says what happened and gives the
/// emergency number, which is the one thing that matters most.
class _SupportUnavailable extends StatelessWidget {
  const _SupportUnavailable();

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      headline: 'The contact list could not be opened',
      body:
          'If you might be in danger right now, call emergency services or go '
          'to someone near you.',
      action: FilledButton(
        onPressed: () => _dial(Uri(scheme: 'tel', path: '1122'), 'fallback'),
        child: const Text('Call 1122'),
      ),
    );
  }
}

class _SupportList extends StatelessWidget {
  const _SupportList({required this.directory});

  final SupportDirectory directory;

  @override
  Widget build(BuildContext context) {
    final emergency = directory.emergency;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (emergency != null) ...[
          _ContactCard(
            contact: emergency,
            showHours: directory.hoursConfirmed,
            emphasis: true,
          ),
          const SizedBox(height: AppSpace.sm),
        ],
        for (final c in directory.contacts) ...[
          _ContactCard(contact: c, showHours: directory.hoursConfirmed),
          const SizedBox(height: AppSpace.sm),
        ],
        const SizedBox(height: AppSpace.xs),
        _WhereTheseCameFrom(directory: directory),
      ],
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.contact,
    required this.showHours,
    this.emphasis = false,
  });

  final SupportContact contact;

  /// Hours are printed only once the owner has confirmed them.
  final bool showHours;

  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hours = showHours ? contact.hours : null;

    return Semantics(
      button: true,
      label: '${contact.name}, call ${contact.phone}',
      excludeSemantics: true,
      child: Material(
        color: emphasis ? colors.ink : colors.surface,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardAll),
        child: InkWell(
          onTap: () => _dial(contact.dialUri, contact.id),
          customBorder: const RoundedRectangleBorder(
            borderRadius: AppRadius.cardAll,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contact.name,
                        style: context.text.titleLarge?.copyWith(
                          color: emphasis ? colors.onInk : colors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        contact.phone,
                        style: context.text.bodyLarge?.copyWith(
                          color: emphasis ? colors.onInkMuted : colors.inkMuted,
                        ),
                      ),
                      if (hours != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          hours,
                          style: context.text.bodySmall?.copyWith(
                            color: emphasis
                                ? colors.onInkMuted
                                : colors.inkMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                Icon(
                  Icons.call_rounded,
                  color: emphasis ? colors.onInk : colors.ink,
                  size: 26,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lets a user check where a number came from, and says plainly when the app
/// has not confirmed the hours itself.
class _WhereTheseCameFrom extends StatelessWidget {
  const _WhereTheseCameFrom({required this.directory});

  final SupportDirectory directory;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (sheetContext) => SafeArea(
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
                  Text(
                    'Where these came from',
                    style: Theme.of(sheetContext).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpace.sm),
                  if (!directory.hoursConfirmed)
                    Text(
                      'We have not confirmed the opening hours of these services '
                      'ourselves, so we do not show any. Ring and see — an '
                      'emergency number always answers.',
                      style: Theme.of(sheetContext).textTheme.bodyLarge,
                    ),
                  const SizedBox(height: AppSpace.sm),
                  for (final c in [?directory.emergency, ...directory.contacts])
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.xs),
                      child: Text(
                        '${c.name} — ${c.source}',
                        style: Theme.of(sheetContext).textTheme.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      child: const Text('Where these came from'),
    );
  }
}

/// Opens the phone's dialler with the number filled in.
///
/// The app never places a call by itself (spec §8) — this hands over to the
/// dialler and the user presses the green button. Only the contact's id is
/// logged, never the number.
Future<void> _dial(Uri uri, String contactId) async {
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
    Log.event('support_dial_opened', {'contact': contactId});
  } catch (_) {
    Log.failure('support_dial', 'launch_failed');
  }
}
