import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure_messages.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/mood_picker.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../../../shared/forms/app_text_field.dart';
import '../../checkin/domain/check_in_tags.dart';
import '../../checkin/presentation/check_in_sheet.dart' show tagLabel;
import '../../support/presentation/safety_sheet.dart';
import '../data/journal_repository.dart';
import '../domain/journal_entry.dart';
import 'journal_controller.dart';

/// Writing or editing one entry (spec §7.5).
///
/// Autosaves an encrypted draft as the user types, so a crash or an incoming
/// call does not cost them what they wrote.
class JournalEntryScreen extends ConsumerStatefulWidget {
  const JournalEntryScreen({super.key, this.entryId, this.promptId});

  /// Null for a new entry.
  final String? entryId;

  /// Set when the entry was started from today's prompt.
  final String? promptId;

  @override
  ConsumerState<JournalEntryScreen> createState() => _JournalEntryScreenState();
}

class _JournalEntryScreenState extends ConsumerState<JournalEntryScreen> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _text = TextEditingController();

  Mood? _mood;
  final Set<String> _tags = {};
  String? _promptId;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _promptId = widget.promptId;
    _text.addListener(_onChanged);
    _title.addListener(_onChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  void _onChanged() {
    ref
        .read(journalEditorProvider.notifier)
        .onChanged(
          text: _text.text,
          title: _title.text,
          entryId: widget.entryId,
          promptId: _promptId,
        );
  }

  /// Loads an existing entry, or restores an autosaved draft for a new one.
  Future<void> _load() async {
    if (_loaded) return;
    _loaded = true;

    if (widget.entryId != null) {
      final existing = ref
          .read(journalEntriesProvider)
          .value
          ?.where((e) => e.id == widget.entryId)
          .firstOrNull;

      if (existing != null && mounted) {
        setState(() {
          _title.text = existing.title ?? '';
          _text.text = existing.text;
          _mood = existing.mood;
          _tags
            ..clear()
            ..addAll(existing.tags);
          _promptId = existing.promptId;
        });
      }
      return;
    }

    final draft = await ref.read(journalEditorProvider.notifier).restoreDraft();
    if (draft == null || !mounted) return;

    setState(() {
      _title.text = draft.title ?? '';
      _text.text = draft.text;
      _promptId ??= draft.promptId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final state = ref.watch(journalEditorProvider);
    final prompt = _promptFor(_promptId);

    return AppScaffold(
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
          const SizedBox(height: AppSpace.sm),

          if (state.draftRestored) ...[
            AppMessage(text: l.journalDraftRestored, tone: AppMessageTone.note),
            const SizedBox(height: AppSpace.sm),
          ],

          if (prompt != null) ...[
            AppCard(
              color: colors.mood(Mood.calm).tint,
              child: Text(
                prompt.text,
                style: context.text.titleMedium?.copyWith(color: colors.ink),
              ),
            ),
            const SizedBox(height: AppSpace.sm),
          ],

          AppTextField(
            label: l.journalTitleOptional,
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            maxLength: 80,
          ),
          const SizedBox(height: AppSpace.sm),

          TextField(
            controller: _text,
            autofocus: widget.entryId == null,
            minLines: 8,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l.journalWriteHint,
              filled: true,
              fillColor: colors.surface,
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(AppRadius.field),
                ),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: AppSpace.md),

          Text(l.journalHowWasIt, style: context.text.titleLarge),
          const SizedBox(height: AppSpace.xs),
          MoodPicker(
            faceSize: 48,
            selected: _mood,
            onSelect: (mood) =>
                setState(() => _mood = _mood == mood ? null : mood),
          ),
          const SizedBox(height: AppSpace.md),

          Text(l.checkInTags, style: context.text.titleLarge),
          const SizedBox(height: AppSpace.xs),
          Wrap(
            spacing: AppSpace.xs,
            runSpacing: AppSpace.xs,
            children: [
              for (final id in CheckInTags.all)
                AppChip(
                  label: tagLabel(l, id),
                  selected: _tags.contains(id),
                  onTap: () => setState(() {
                    if (!_tags.remove(id) &&
                        _tags.length < CheckInTags.maxTags) {
                      _tags.add(id);
                    }
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.md),

          if (state.failure != null) ...[
            AppMessage(
              text: failureMessage(l, state.failure),
              tone: AppMessageTone.problem,
            ),
            const SizedBox(height: AppSpace.sm),
          ],

          // Journal text runs the on-phone layer only. Nothing is sent
          // anywhere, and the card says what it is for (spec §8).
          if (state.safety.showSupport) ...[
            SafetyNoticeCard(
              onDismiss: () =>
                  ref.read(journalEditorProvider.notifier).dismissSafety(),
            ),
            const SizedBox(height: AppSpace.sm),
          ],

          AppButton(
            label: state.saving ? l.loading : l.actionSave,
            onPressed: state.saving ? null : _save,
          ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }

  JournalPrompt? _promptFor(String? id) {
    if (id == null) return null;
    final prompts = ref.watch(journalPromptsProvider).value ?? const [];
    for (final prompt in prompts) {
      if (prompt.id == id) return prompt;
    }
    return null;
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final id = await ref
        .read(journalEditorProvider.notifier)
        .save(
          text: _text.text,
          title: _title.text.trim().isEmpty ? null : _title.text.trim(),
          entryId: widget.entryId,
          mood: _mood,
          tags: _tags.toList(),
          promptId: _promptId,
        );

    if (id == null || !mounted) return;

    messenger.showSnackBar(SnackBar(content: Text(l.journalSaved)));

    // Stay on the page when a safety card is showing: closing the screen under
    // someone who has just written something hard would take the offer of help
    // away with it.
    if (!ref.read(journalEditorProvider).safety.showSupport &&
        navigator.canPop()) {
      navigator.pop();
    }
  }
}
