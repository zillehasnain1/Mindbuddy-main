import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buddy/mood_picker.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../../../shared/forms/app_text_field.dart';
import '../domain/journal_entry.dart';
import 'journal_controller.dart';

/// The journal list (spec §7.5).
///
/// Grouped by week, searchable over decrypted text, filterable by mood. The
/// "Only you can see this" line at the top is true: every word is encrypted on
/// this phone before it is stored (spec §4, change 6).
class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final entries = ref.watch(journalEntriesProvider);
    final byWeek = ref.watch(journalByWeekProvider);
    final moodFilter = ref.watch(journalMoodFilterProvider);
    final prompt = ref.watch(todaysPromptProvider);

    return AppScaffold(
      actions: [
        IconButton(
          onPressed: () => context.push(Routes.letters),
          icon: const Icon(Icons.mail_outline_rounded),
          tooltip: l.lettersTitle,
        ),
        IconButton(
          onPressed: () => context.push(Routes.journalNew),
          icon: const Icon(Icons.edit_outlined),
          tooltip: l.journalNew,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l.journalTitle, style: context.text.displaySmall),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.lock_outline_rounded, size: 16, color: colors.safe),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  l.journalOnlyYou,
                  style: context.text.bodySmall?.copyWith(color: colors.safe),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),

          if (prompt != null) ...[
            AppCard(
              color: colors.mood(Mood.calm).tint,
              onTap: () =>
                  context.push('${Routes.journalNew}?prompt=${prompt.id}'),
              semanticLabel: '${l.journalPromptToday}: ${prompt.text}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.journalPromptToday,
                    style: context.text.bodySmall?.copyWith(color: colors.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    prompt.text,
                    style: context.text.titleLarge?.copyWith(color: colors.ink),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.sm),
          ],

          AppButton(
            label: l.journalNew,
            icon: Icons.edit_outlined,
            onPressed: () => context.push(Routes.journalNew),
          ),
          const SizedBox(height: AppSpace.xs),
          AppButton(
            label: l.lettersWrite,
            icon: Icons.mail_outline_rounded,
            tone: AppButtonTone.secondary,
            onPressed: () => context.push(Routes.letters),
          ),
          const SizedBox(height: AppSpace.md),

          AppTextField(
            label: l.journalSearch,
            controller: _search,
            onChanged: (value) =>
                ref.read(journalSearchProvider.notifier).set(value),
          ),
          const SizedBox(height: AppSpace.xs),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                AppChip(
                  label: l.journalFilterAll,
                  selected: moodFilter == null,
                  onTap: () =>
                      ref.read(journalMoodFilterProvider.notifier).clear(),
                ),
                for (final mood in MoodPicker.order) ...[
                  const SizedBox(width: AppSpace.xs),
                  AppChip(
                    label: moodLabel(l, mood),
                    selected: moodFilter == mood,
                    onTap: () => ref
                        .read(journalMoodFilterProvider.notifier)
                        .toggle(mood),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),

          switch (entries) {
            AsyncLoading() => const AppLoadingBlock(height: 140),
            AsyncError() => AppEmptyState(
              headline: l.journalErrorHeadline,
              body: l.journalErrorBody,
              action: AppButton(
                label: l.actionRetry,
                tone: AppButtonTone.secondary,
                expand: false,
                onPressed: () => ref.invalidate(journalEntriesProvider),
              ),
            ),
            _ when byWeek.isEmpty && _search.text.isNotEmpty => AppEmptyState(
              headline: l.journalNoMatchHeadline,
              body: l.journalNoMatchBody,
            ),
            _ when byWeek.isEmpty => AppEmptyState(
              headline: l.journalEmptyHeadline,
              body: l.journalEmptyBody,
              action: AppButton(
                label: l.journalNew,
                expand: false,
                onPressed: () => context.push(Routes.journalNew),
              ),
            ),
            _ => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final week
                    in byWeek.keys.toList()..sort((a, b) => b.compareTo(a)))
                  _WeekGroup(weekStart: week, entries: byWeek[week]!),
              ],
            ),
          },
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }
}

class _WeekGroup extends StatelessWidget {
  const _WeekGroup({required this.weekStart, required this.entries});

  final String weekStart;
  final List<JournalEntry> entries;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final monday = DateTime.parse(weekStart);
    final sunday = monday.add(const Duration(days: 6));
    final format = DateFormat.MMMd(locale);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.sm, bottom: AppSpace.xs),
          child: Text(
            '${format.format(monday)} – ${format.format(sunday)}',
            style: context.text.labelMedium?.copyWith(
              color: context.colors.inkMuted,
            ),
          ),
        ),
        for (final entry in entries) ...[
          _EntryCard(entry: entry),
          const SizedBox(height: AppSpace.xs),
        ],
      ],
    );
  }
}

class _EntryCard extends ConsumerWidget {
  const _EntryCard({required this.entry});

  final JournalEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateTime.tryParse(entry.localDate);

    return AppCard(
      onTap: () => context.push(Routes.journalEntry(entry.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (entry.mood != null) ...[
                Buddy(mood: entry.mood!, size: 32, animate: false),
                const SizedBox(width: AppSpace.xs),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (entry.heading.isNotEmpty)
                      Text(entry.heading, style: context.text.titleMedium),
                    if (date != null)
                      Text(
                        DateFormat.EEEE(locale)
                            .add_jm()
                            .format(entry.updatedAt ?? date),
                        style: context.text.bodySmall?.copyWith(
                          color: colors.inkMuted,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _delete(context, ref),
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                tooltip: l.journalDelete,
              ),
            ],
          ),
          if (entry.preview.isNotEmpty) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              entry.preview,
              style: context.text.bodyMedium,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  /// Deletes with an undo (spec §7.5).
  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final editor = ref.read(journalEditorProvider.notifier);

    final removed = await editor.delete(entry);
    if (removed == null) return;

    messenger.showSnackBar(
      SnackBar(
        content: Text(l.journalDeleted),
        action: SnackBarAction(
          label: l.journalUndo,
          onPressed: () => editor.undoDelete(removed),
        ),
        duration: const Duration(seconds: 8),
      ),
    );
  }
}
