import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failures.dart';
import '../../../core/logging.dart';
import '../../../core/theme/mood.dart';
import '../../../core/time/app_clock.dart';
import '../../home/presentation/home_controller.dart';
import '../../support/data/safety_repository.dart';
import '../../support/domain/safety.dart';
import '../data/journal_draft_store.dart';
import '../data/journal_repository.dart';
import '../domain/journal_entry.dart';

/// Every entry, decrypted, newest first.
final journalEntriesProvider = StreamProvider<List<JournalEntry>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream<List<JournalEntry>>.value(const []);
  return ref.watch(journalRepositoryProvider).watch(uid);
});

/// The search term, applied in memory over decrypted text (spec §7.5).
///
/// Search never leaves the phone: the stored entry is a single encrypted blob,
/// so there is nothing on the server that could be queried even if we wanted to.
class JournalSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;

  void clear() => state = '';
}

final journalSearchProvider = NotifierProvider<JournalSearch, String>(
  JournalSearch.new,
);

/// The mood filter, or null for all.
class JournalMoodFilter extends Notifier<Mood?> {
  @override
  Mood? build() => null;

  /// Tapping the mood that is already chosen clears the filter.
  void toggle(Mood mood) => state = state == mood ? null : mood;

  void clear() => state = null;
}

final journalMoodFilterProvider = NotifierProvider<JournalMoodFilter, Mood?>(
  JournalMoodFilter.new,
);

/// The entries to show, after the search term and the mood filter.
final filteredJournalEntriesProvider = Provider<List<JournalEntry>>((ref) {
  final entries = ref.watch(journalEntriesProvider).value ?? const [];
  final query = ref.watch(journalSearchProvider);
  final mood = ref.watch(journalMoodFilterProvider);

  return entries
      .where((e) => mood == null || e.mood == mood)
      .where((e) => e.matches(query))
      .toList();
});

/// Entries grouped by the week they belong to (spec §7.5).
///
/// The key is the Monday of that week as `yyyy-MM-dd`, so the groups sort
/// correctly as strings and do not depend on the device's first-day-of-week.
final journalByWeekProvider = Provider<Map<String, List<JournalEntry>>>((ref) {
  final entries = ref.watch(filteredJournalEntriesProvider);
  final grouped = <String, List<JournalEntry>>{};

  for (final entry in entries) {
    final date = DateTime.tryParse(entry.localDate);
    if (date == null) continue;
    final monday = date.subtract(Duration(days: date.weekday - 1));
    final key =
        '${monday.year.toString().padLeft(4, '0')}-'
        '${monday.month.toString().padLeft(2, '0')}-'
        '${monday.day.toString().padLeft(2, '0')}';
    grouped.putIfAbsent(key, () => []).add(entry);
  }

  return grouped;
});

/// Today's prompt, chosen for today's mood and stable for the whole day
/// (spec §7.5).
///
/// The date seeds the choice, so the question does not change under the user
/// while they are deciding whether to answer it.
final todaysPromptProvider = Provider<JournalPrompt?>((ref) {
  final prompts = ref.watch(journalPromptsProvider).value ?? const [];
  if (prompts.isEmpty) return null;

  final clock = ref.watch(appClockProvider);
  final mood = ref.watch(todayCheckInProvider)?.mood;

  final fitting = prompts.where((p) => p.fits(mood)).toList();
  if (fitting.isEmpty) return prompts.first;

  final seed = clock.localDate().hashCode ^ (mood?.index ?? 0);
  return fitting[Random(seed).nextInt(fitting.length)];
});

/// The entry being written or edited.
class JournalEditorState {
  const JournalEditorState({
    this.entryId,
    this.saving = false,
    this.saved = false,
    this.failure,
    this.safety = SafetyOutcome.clear,
    this.draftRestored = false,
  });

  final String? entryId;
  final bool saving;
  final bool saved;
  final Failure? failure;

  /// What the on-phone phrase layer found in the text. Nothing is sent
  /// anywhere: journal text runs layer 1 only (spec §8).
  final SafetyOutcome safety;

  /// An autosaved draft was found and put back.
  final bool draftRestored;

  JournalEditorState copyWith({
    String? entryId,
    bool? saving,
    bool? saved,
    Failure? failure,
    bool clearFailure = false,
    SafetyOutcome? safety,
    bool? draftRestored,
  }) {
    return JournalEditorState(
      entryId: entryId ?? this.entryId,
      saving: saving ?? this.saving,
      saved: saved ?? this.saved,
      failure: clearFailure ? null : (failure ?? this.failure),
      safety: safety ?? this.safety,
      draftRestored: draftRestored ?? this.draftRestored,
    );
  }
}

/// Writing, autosaving, saving and deleting an entry (spec §7.5).
class JournalEditor extends Notifier<JournalEditorState> {
  Timer? _autosave;

  @override
  JournalEditorState build() {
    ref.onDispose(() => _autosave?.cancel());
    return const JournalEditorState();
  }

  /// How long after the last keystroke the draft is written.
  static const Duration autosaveAfter = Duration(seconds: 2);

  /// Puts back whatever was being written when the app last stopped.
  Future<JournalDraft?> restoreDraft() async {
    final draft = await ref.read(journalDraftStoreProvider).read();
    if (draft != null && !draft.isEmpty) {
      state = state.copyWith(draftRestored: true, entryId: draft.entryId);
    }
    return draft;
  }

  /// Called as the user types. Debounced, so a long entry is not re-encrypted
  /// on every keystroke.
  void onChanged({
    required String text,
    String? title,
    String? entryId,
    String? promptId,
  }) {
    _autosave?.cancel();
    _autosave = Timer(autosaveAfter, () {
      unawaited(
        ref
            .read(journalDraftStoreProvider)
            .save(
              JournalDraft(
                text: text,
                title: title,
                entryId: entryId,
                promptId: promptId,
                savedAt: ref.read(appClockProvider).now(),
              ),
            ),
      );
    });
  }

  /// Saves the entry and clears the draft.
  ///
  /// Returns the entry's id, or null if it failed. The text is checked by the
  /// on-phone phrase layer **after** saving, never before: a safety match must
  /// not cost someone the words they just wrote.
  Future<String?> save({
    required String text,
    String? title,
    String? entryId,
    Mood? mood,
    List<String> tags = const [],
    String? promptId,
  }) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) {
      state = state.copyWith(
        failure: const Failure(FailureKind.notSignedIn, retryable: false),
      );
      return null;
    }
    if (text.trim().isEmpty && (title?.trim().isEmpty ?? true)) return null;

    _autosave?.cancel();
    state = state.copyWith(saving: true, clearFailure: true, saved: false);

    final clock = ref.read(appClockProvider);
    final repository = ref.read(journalRepositoryProvider);

    try {
      String id;
      if (entryId == null) {
        id = await repository.add(
          uid,
          JournalEntry(
            id: '',
            localDate: clock.localDate(),
            text: text,
            title: title,
            mood: mood,
            tags: tags,
            promptId: promptId,
          ),
        );
      } else {
        final existing = await repository.read(uid, entryId);
        id = entryId;
        await repository.update(
          uid,
          JournalEntry(
            id: entryId,
            localDate: existing?.localDate ?? clock.localDate(),
            text: text,
            title: title,
            mood: mood,
            tags: tags,
            promptId: promptId ?? existing?.promptId,
          ),
        );
      }

      await ref.read(journalDraftStoreProvider).clear();

      final outcome = await _check(text);
      state = state.copyWith(
        saving: false,
        saved: true,
        entryId: id,
        safety: outcome,
      );
      return id;
    } on Failure catch (failure) {
      state = state.copyWith(saving: false, failure: failure);
      return null;
    } on Object catch (_) {
      Log.failure('journal.save', 'unexpected');
      state = state.copyWith(
        saving: false,
        failure: const Failure(FailureKind.unexpected),
      );
      return null;
    }
  }

  /// Deletes an entry, keeping it in memory so it can be put back (spec §7.5).
  Future<JournalEntry?> delete(JournalEntry entry) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return null;

    try {
      await ref.read(journalRepositoryProvider).delete(uid, entry.id);
      return entry;
    } on Failure catch (failure) {
      state = state.copyWith(failure: failure);
      return null;
    }
  }

  /// Puts back a deleted entry — the undo behind the snack bar.
  ///
  /// It comes back as a new document, because the old one is gone. The date and
  /// the words are what matter, and both are preserved.
  Future<void> undoDelete(JournalEntry entry) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    await ref.read(journalRepositoryProvider).add(uid, entry);
  }

  void dismissSafety() => state = state.copyWith(safety: SafetyOutcome.clear);

  Future<SafetyOutcome> _check(String text) async {
    try {
      final layer = await ref.read(phraseLayerProvider.future);
      return layer.check(text);
    } on Object catch (_) {
      Log.failure('journal.layer1', 'unavailable');
      return SafetyOutcome.notChecked;
    }
  }
}

final journalEditorProvider =
    NotifierProvider<JournalEditor, JournalEditorState>(JournalEditor.new);
