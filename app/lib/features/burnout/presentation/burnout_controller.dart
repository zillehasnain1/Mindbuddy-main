import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failures.dart';
import '../../../core/logging.dart';
import '../../../core/time/app_clock.dart';
import '../../home/presentation/home_controller.dart';
import '../data/burnout_progress_store.dart';
import '../data/burnout_repository.dart';
import '../domain/burnout_questionnaire.dart';
import '../domain/burnout_record.dart';
import '../domain/burnout_score.dart';

/// Completed checks, newest first (spec §7.8).
final burnoutHistoryProvider = StreamProvider<List<BurnoutRecord>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream<List<BurnoutRecord>>.value(const []);
  return ref.watch(burnoutRepositoryProvider).watch(uid);
});

/// The most recent completed check, or null.
final lastBurnoutProvider = Provider<BurnoutRecord?>((ref) {
  final history = ref.watch(burnoutHistoryProvider).value ?? const [];
  return history.isEmpty ? null : history.first;
});

/// One stored check by id, for `/burnout/result/:id`.
final burnoutRecordProvider = Provider.family<BurnoutRecord?, String>((
  ref,
  id,
) {
  final history = ref.watch(burnoutHistoryProvider).value ?? const [];
  for (final record in history) {
    if (record.id == id) return record;
  }
  return null;
});

/// Spec §7.8: offer again after 28 days.
const Duration burnoutOfferAfter = Duration(days: 28);

/// When the check is next due, or null if it has never been taken.
final burnoutNextDueProvider = Provider<DateTime?>((ref) {
  final last = ref.watch(lastBurnoutProvider);
  if (last == null) return null;
  return last.completedAt.add(burnoutOfferAfter);
});

/// Whether enough time has passed for the check to be offered unprompted.
///
/// The user may always start one earlier by choice — the intro screen says
/// that a short gap says little, and then lets them through (spec §7.8). This
/// flag only decides what Home's card says.
final burnoutDueProvider = Provider<bool>((ref) {
  final due = ref.watch(burnoutNextDueProvider);
  if (due == null) return true;
  return !ref.watch(appClockProvider).now().isBefore(due);
});

/// Where a check-in-progress stands.
class BurnoutSessionState {
  const BurnoutSessionState({
    this.questionnaire,
    this.answers = const {},
    this.current = 1,
    this.loading = true,
    this.saving = false,
    this.resumed = false,
    this.failure,
    this.savedId,
  });

  /// Null until the asset has loaded.
  final BurnoutQuestionnaire? questionnaire;

  /// Keyed by item number.
  final Map<int, BurnoutAnswer> answers;

  /// The item on screen, 1 to 25.
  final int current;

  final bool loading;
  final bool saving;

  /// True when the session picked up saved progress, so the screen can say so.
  final bool resumed;

  final Failure? failure;

  /// Set once the check has been saved; the screen then goes to the result.
  final String? savedId;

  int get total => questionnaire?.items.length ?? 25;

  BurnoutItem? get item => questionnaire?.item(current);

  BurnoutAnswer? get answer => answers[current];

  /// Spec §4 change 1: progress is over all 25 questions, in four parts —
  /// never "4 of 12".
  double get progress => total == 0 ? 0 : (current - 1) / total;

  bool get isFirst => current <= 1;

  bool get isLast => current >= total;

  bool get isComplete => answers.length >= total;

  /// Which part of four the current item belongs to, for the part label.
  BurnoutScale? get part => item?.scale;

  BurnoutSessionState copyWith({
    BurnoutQuestionnaire? questionnaire,
    Map<int, BurnoutAnswer>? answers,
    int? current,
    bool? loading,
    bool? saving,
    bool? resumed,
    Failure? failure,
    bool clearFailure = false,
    String? savedId,
  }) {
    return BurnoutSessionState(
      questionnaire: questionnaire ?? this.questionnaire,
      answers: answers ?? this.answers,
      current: current ?? this.current,
      loading: loading ?? this.loading,
      saving: saving ?? this.saving,
      resumed: resumed ?? this.resumed,
      failure: clearFailure ? null : (failure ?? this.failure),
      savedId: savedId ?? this.savedId,
    );
  }
}

/// Drives one run through the questionnaire (spec §7.8).
class BurnoutSession extends Notifier<BurnoutSessionState> {
  Timer? _saveDebounce;

  @override
  BurnoutSessionState build() {
    ref.onDispose(() => _saveDebounce?.cancel());
    unawaited(_load());
    return const BurnoutSessionState();
  }

  Future<void> _load() async {
    try {
      final questionnaire = await ref.read(burnoutQuestionnaireProvider.future);

      if (!questionnaire.isComplete) {
        // A partial instrument is not a screening. Better to say the check
        // cannot be opened than to score 19 items as if they were 25.
        Log.failure('burnout.load', 'incomplete_instrument');
        state = state.copyWith(
          loading: false,
          failure: const Failure(
            FailureKind.unexpected,
            debugHint: 'cbi_s.json is incomplete',
          ),
        );
        return;
      }

      final saved = await ref
          .read(burnoutProgressStoreProvider)
          .read(instrumentVersion: questionnaire.instrumentVersion);

      state = state.copyWith(
        questionnaire: questionnaire,
        answers: saved?.answers ?? const {},
        current: saved?.nextNumber(count: questionnaire.items.length) ?? 1,
        resumed: saved != null && saved.answers.isNotEmpty,
        loading: false,
        clearFailure: true,
      );
    } on Failure catch (failure) {
      state = state.copyWith(loading: false, failure: failure);
    } on Object catch (error) {
      Log.failure('burnout.load', error.runtimeType.toString());
      state = state.copyWith(
        loading: false,
        failure: const Failure(FailureKind.unexpected),
      );
    }
  }

  /// Answers the item on screen. Does not advance — the screen does that, so
  /// the user sees their choice register first.
  void answerCurrent(BurnoutAnswer answer) {
    final answers = Map<int, BurnoutAnswer>.from(state.answers)
      ..[state.current] = answer;
    state = state.copyWith(answers: answers, resumed: false);
    _scheduleSave();
  }

  void next() {
    if (state.isLast) return;
    state = state.copyWith(current: min(state.current + 1, state.total));
  }

  /// Spec §7.8: back is allowed.
  void back() {
    if (state.isFirst) return;
    state = state.copyWith(current: max(state.current - 1, 1));
  }

  void goTo(int number) {
    state = state.copyWith(current: number.clamp(1, state.total));
  }

  void _scheduleSave() {
    final questionnaire = state.questionnaire;
    if (questionnaire == null) return;

    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 400), () {
      unawaited(
        ref
            .read(burnoutProgressStoreProvider)
            .save(
              BurnoutProgress(
                startedAt: ref.read(appClockProvider).now(),
                answers: state.answers,
                instrumentVersion: questionnaire.instrumentVersion,
              ),
            )
            .catchError((Object _) {
              // Losing saved progress is a nuisance, not a failure worth
              // interrupting the questionnaire for.
              Log.failure('burnout.progress.save', 'write_failed');
            }),
      );
    });
  }

  /// Scores and saves the finished check. Returns the new record's id.
  ///
  /// All 25 items are required (spec §9); if any are missing this moves to the
  /// first one instead of scoring a partial set.
  Future<String?> finish() async {
    final questionnaire = state.questionnaire;
    final uid = ref.read(currentUidProvider);
    if (questionnaire == null || state.saving) return null;

    state = state.copyWith(saving: true, clearFailure: true);
    try {
      final result = scoreBurnout(
        questionnaire: questionnaire,
        answers: state.answers,
      );

      final record = BurnoutRecord(
        id: '',
        completedAt: ref.read(appClockProvider).now(),
        answers: state.answers,
        result: result,
      );

      if (uid == null) {
        state = state.copyWith(
          saving: false,
          failure: const Failure(FailureKind.notSignedIn),
        );
        return null;
      }

      final id = await ref.read(burnoutRepositoryProvider).add(uid, record);

      _saveDebounce?.cancel();
      await ref.read(burnoutProgressStoreProvider).clear();

      state = state.copyWith(saving: false, savedId: id);
      return id;
    } on IncompleteBurnoutAnswers catch (incomplete) {
      state = state.copyWith(saving: false, current: incomplete.missing.first);
      return null;
    } on Failure catch (failure) {
      state = state.copyWith(saving: false, failure: failure);
      return null;
    }
  }

  /// Leaves the check without finishing. Progress stays for 7 days.
  void dismissFailure() => state = state.copyWith(clearFailure: true);
}

final burnoutSessionProvider =
    NotifierProvider<BurnoutSession, BurnoutSessionState>(BurnoutSession.new);
