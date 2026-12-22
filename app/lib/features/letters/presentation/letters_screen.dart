import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure_messages.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/time/app_clock.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../../home/presentation/home_controller.dart';
import '../data/letter_repository.dart';
import '../domain/letter.dart';
import 'letters_controller.dart';

/// Future Me letters (spec §7.5).
class LettersScreen extends ConsumerWidget {
  const LettersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final letters = ref.watch(lettersProvider);
    final waiting = {
      for (final letter in ref.watch(waitingLettersProvider)) letter.id,
    };
    final all = letters.value ?? const <Letter>[];

    return AppScaffold(
      title: l.lettersTitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.lettersSubtitle,
            style: context.text.bodyLarge?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.xs),
          // True: the words are encrypted on this phone before they are saved.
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
          AppButton(
            label: l.lettersWrite,
            icon: Icons.edit_outlined,
            onPressed: () => _write(context),
          ),
          const SizedBox(height: AppSpace.md),

          if (letters.hasError && all.isEmpty)
            AppEmptyState(
              headline: l.lettersErrorHeadline,
              body: l.lettersErrorBody,
              action: AppButton(
                label: l.actionRetry,
                tone: AppButtonTone.secondary,
                onPressed: () => ref.invalidate(lettersProvider),
              ),
            )
          else if (letters.isLoading && all.isEmpty)
            AppLoadingBlock(label: l.loading)
          else if (all.isEmpty)
            AppEmptyState(
              headline: l.lettersEmptyHeadline,
              body: l.lettersEmptyBody,
            )
          else
            for (final letter in all) ...[
              _LetterCard(letter: letter, waiting: waiting.contains(letter.id)),
              const SizedBox(height: AppSpace.sm),
            ],
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }

  Future<void> _write(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    // A swipe must not throw a half-written letter away.
    isDismissible: false,
    enableDrag: false,
    builder: (context) => const _WriteSheet(),
  );
}

class _LetterCard extends ConsumerWidget {
  const _LetterCard({required this.letter, required this.waiting});

  final Letter letter;
  final bool waiting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final format = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final openOn = DateTime.tryParse(letter.openOn ?? '');

    final status = switch (letter) {
      Letter(:final openedAt?) => l.lettersOpenedOn(format.format(openedAt)),
      _ when waiting => l.lettersReady,
      _ when letter.rule == LetterRule.hardDay => l.lettersForHardDay,
      _ when openOn != null => l.lettersOpensOn(format.format(openOn)),
      _ => l.lettersSealed,
    };

    return AppCard(
      color: waiting ? colors.mood(Mood.great).tint : null,
      onTap: () => _open(context, ref),
      semanticLabel: '${l.lettersOne}. $status',
      child: Row(
        children: [
          Icon(
            letter.isOpened
                ? Icons.drafts_outlined
                : Icons.mail_outline_rounded,
            color: colors.ink,
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(status, style: context.text.titleMedium),
                if (letter.createdAt case final at?)
                  Text(
                    l.lettersWrittenOn(format.format(at)),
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
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);

    // Before its time it asks first, but it is the user's own letter: nothing
    // locks them out of it.
    if (!letter.isOpened && !waiting) {
      final early = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.lettersEarlyTitle),
          content: Text(l.lettersEarlyBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.lettersKeepSealed),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l.lettersOpenNow),
            ),
          ],
        ),
      );
      if (early != true || !context.mounted) return;
    }

    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final repository = ref.read(letterRepositoryProvider);
    if (!letter.isOpened) {
      await repository.markOpened(
        uid,
        letter.id,
        ref.read(appClockProvider).now(),
      );
      if (!context.mounted) return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.85,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.screen,
              0,
              AppSpace.screen,
              AppSpace.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.lettersOne, style: sheetContext.text.headlineMedium),
                const SizedBox(height: AppSpace.sm),
                SelectableText(letter.text, style: sheetContext.text.bodyLarge),
                const SizedBox(height: AppSpace.md),
                AppButton(
                  label: l.actionClose,
                  onPressed: () => Navigator.of(sheetContext).pop(),
                ),
                AppButton(
                  label: l.lettersDelete,
                  tone: AppButtonTone.quiet,
                  onPressed: () async {
                    final sure = await showDialog<bool>(
                      context: sheetContext,
                      builder: (context) => AlertDialog(
                        title: Text(l.lettersDeleteTitle),
                        content: Text(l.lettersDeleteBody),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: Text(l.actionCancel),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: Text(l.lettersDelete),
                          ),
                        ],
                      ),
                    );
                    if (sure != true) return;
                    await repository.delete(uid, letter.id);
                    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WriteSheet extends ConsumerStatefulWidget {
  const _WriteSheet();

  @override
  ConsumerState<_WriteSheet> createState() => _WriteSheetState();
}

class _WriteSheetState extends ConsumerState<_WriteSheet> {
  final TextEditingController _text = TextEditingController();
  LetterRule _rule = LetterRule.hardDay;
  DateTime? _openOn;
  bool _saving = false;
  Object? _error;

  /// Well under the 64 KB the rules allow, once encrypted and encoded.
  static const int _maxLength = 8000;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool get _ready =>
      _text.text.trim().isNotEmpty &&
      (_rule == LetterRule.hardDay || _openOn != null);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.lettersWriteTitle, style: context.text.headlineMedium),
                const SizedBox(height: AppSpace.xs),
                Text(
                  l.lettersWriteBody,
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                TextField(
                  controller: _text,
                  minLines: 5,
                  maxLines: 12,
                  maxLength: _maxLength,
                  textCapitalization: TextCapitalization.sentences,
                  style: context.text.bodyLarge,
                  decoration: InputDecoration(
                    hintText: l.lettersHint,
                    filled: true,
                    fillColor: colors.ground,
                    counterText: '',
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(
                        Radius.circular(AppRadius.field),
                      ),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                Text(l.lettersWhen, style: context.text.labelLarge),
                const SizedBox(height: AppSpace.xs),
                Wrap(
                  spacing: AppSpace.xs,
                  runSpacing: AppSpace.xs,
                  children: [
                    AppChip(
                      label: l.lettersRuleHardDay,
                      selected: _rule == LetterRule.hardDay,
                      onTap: () => setState(() => _rule = LetterRule.hardDay),
                    ),
                    AppChip(
                      label: _openOn == null
                          ? l.lettersRuleDate
                          : DateFormat.yMMMd(locale).format(_openOn!),
                      selected: _rule == LetterRule.date,
                      onTap: _pickDate,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  _rule == LetterRule.hardDay
                      ? l.lettersRuleHardDayNote
                      : l.lettersRuleDateNote,
                  style: context.text.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                if (_error != null) ...[
                  AppMessage(
                    text: failureMessage(l, _error),
                    tone: AppMessageTone.problem,
                  ),
                  const SizedBox(height: AppSpace.sm),
                ],
                AppButton(
                  label: l.lettersSeal,
                  onPressed: _ready && !_saving ? _save : null,
                ),
                AppButton(
                  label: l.actionCancel,
                  tone: AppButtonTone.quiet,
                  onPressed: _saving ? null : _cancel,
                ),
                const SizedBox(height: AppSpace.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = ref.read(appClockProvider).now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _openOn ?? now.add(const Duration(days: 30)),
      firstDate: now.add(const Duration(days: 1)),
      lastDate: DateTime(now.year + 5, now.month, now.day),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _openOn = picked;
      _rule = LetterRule.date;
    });
  }

  Future<void> _cancel() async {
    if (_text.text.trim().isNotEmpty) {
      final l = AppLocalizations.of(context);
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.lettersDiscardTitle),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.lettersKeepWriting),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l.lettersDiscard),
            ),
          ],
        ),
      );
      if (discard != true) return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _save() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final openOn = _openOn;
      await ref
          .read(letterRepositoryProvider)
          .add(
            uid,
            text: _text.text.trim(),
            rule: _rule,
            openOn: _rule == LetterRule.date && openOn != null
                ? ref.read(appClockProvider).localDate(openOn)
                : null,
          );
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(l.lettersSealed)));
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error;
        });
      }
    }
  }
}
