import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/key_store.dart';
import '../../../core/errors/failures.dart';
import '../../../core/local/local_prefs.dart';
import '../../../core/logging.dart';
import '../../../core/notifications/local_notifications.dart';
import '../../auth/data/auth_repository.dart';
import '../../burnout/data/burnout_repository.dart';
import '../../calm/data/exercise_repository.dart';
import '../../chat/data/chat_repository.dart';
import '../../checkin/data/check_in_repository.dart';
import '../../exam/data/exam_repository.dart';
import '../../journal/data/journal_repository.dart';
import '../../letters/data/letter_repository.dart';
import '../../profile/data/profile_repository.dart';
import '../../support/data/trusted_contact_repository.dart';

/// One step of deleting an account (spec §11).
///
/// The order matters and is deliberate: everything that needs the signed-in
/// user's credentials goes first, and the Auth user goes last. Deleting the
/// Auth user first would leave the Firestore documents behind with no
/// credential that can ever reach them again — the rules only let the owner
/// read their own data, so they would be unreachable and undeletable.
enum DeletionStep {
  checkIns,
  journal,
  letters,
  chat,
  burnout,
  exams,
  exercises,
  profileDocument,
  localData,
  encryptionKey,
  authUser;

  /// Everything before [authUser]: the steps that only touch the user's own
  /// data and can safely be run again.
  bool get isResumable => this != DeletionStep.authUser;
}

/// Where a deletion got to.
class DeletionProgress {
  const DeletionProgress({
    this.done = const {},
    this.current,
    this.failedAt,
    this.failure,
    this.finished = false,
  });

  final Set<DeletionStep> done;
  final DeletionStep? current;
  final DeletionStep? failedAt;
  final Failure? failure;
  final bool finished;

  double get fraction => done.length / DeletionStep.values.length;
}

/// Deletes everything belonging to one account (spec §11).
///
/// Every step is idempotent: deleting a collection that is already empty is a
/// no-op, and clearing a key that is already gone succeeds. That is what makes
/// it safe to resume after a failure, which spec §11 requires — a deletion
/// that half-finished and cannot be retried is the worst outcome of all.
class AccountDeletionService {
  AccountDeletionService({
    required AuthRepository auth,
    required ProfileRepository profiles,
    required CheckInRepository checkIns,
    required JournalRepository journal,
    required LetterRepository letters,
    required ChatRepository chat,
    required BurnoutRepository burnout,
    required ExamRepository exams,
    required ExerciseRepository exercises,
    required TrustedContactRepository trustedContact,
    required KeyManager keys,
    required LocalPrefs prefs,
    required LocalNotifications notifications,
  }) : this._(
         auth,
         profiles,
         checkIns,
         journal,
         letters,
         chat,
         burnout,
         exams,
         exercises,
         trustedContact,
         keys,
         prefs,
         notifications,
       );

  AccountDeletionService._(
    this._auth,
    this._profiles,
    this._checkIns,
    this._journal,
    this._letters,
    this._chat,
    this._burnout,
    this._exams,
    this._exercises,
    this._trustedContact,
    this._keys,
    this._prefs,
    this._notifications,
  );

  final AuthRepository _auth;
  final ProfileRepository _profiles;
  final CheckInRepository _checkIns;
  final JournalRepository _journal;
  final LetterRepository _letters;
  final ChatRepository _chat;
  final BurnoutRepository _burnout;
  final ExamRepository _exams;
  final ExerciseRepository _exercises;
  final TrustedContactRepository _trustedContact;
  final KeyManager _keys;
  final LocalPrefs _prefs;
  final LocalNotifications _notifications;

  /// Deletes the user's data and, when [keepAccount] is false, the Auth user
  /// too.
  ///
  /// "Delete my data" and "delete account" are the same walk; the only
  /// difference is whether the last step runs (spec §7.13).
  ///
  /// [onProgress] is called before each step so the screen can say what is
  /// happening — this can take a while on a slow connection and a silent
  /// progress bar during an irreversible delete is frightening.
  Future<DeletionProgress> run({
    required String uid,
    required bool keepAccount,
    void Function(DeletionProgress)? onProgress,
  }) async {
    final done = <DeletionStep>{};

    for (final step in DeletionStep.values) {
      if (step == DeletionStep.authUser && keepAccount) continue;

      onProgress?.call(DeletionProgress(done: done, current: step));

      try {
        await _run(step, uid);
        done.add(step);
      } on Failure catch (failure) {
        // Stop here. What is already deleted stays deleted, and running this
        // again picks up from the same place.
        Log.failure('deletion.${step.name}', failure.kind.name);
        final progress = DeletionProgress(
          done: done,
          failedAt: step,
          failure: failure,
        );
        onProgress?.call(progress);
        return progress;
      } on Object catch (error) {
        Log.failure('deletion.${step.name}', error.runtimeType.toString());
        final progress = DeletionProgress(
          done: done,
          failedAt: step,
          failure: const Failure(FailureKind.unexpected),
        );
        onProgress?.call(progress);
        return progress;
      }
    }

    final progress = DeletionProgress(done: done, finished: true);
    onProgress?.call(progress);
    return progress;
  }

  Future<void> _run(DeletionStep step, String uid) {
    return switch (step) {
      DeletionStep.checkIns => _checkIns.deleteAll(uid),
      DeletionStep.journal => _journal.deleteAll(uid),
      DeletionStep.letters => _letters.deleteAll(uid),
      DeletionStep.chat => _chat.deleteAll(uid),
      DeletionStep.burnout => _burnout.deleteAll(uid),
      DeletionStep.exams => _exams.deleteAll(uid),
      DeletionStep.exercises => _exercises.deleteAll(uid),
      DeletionStep.profileDocument => _profiles.deleteProfileDocument(uid),
      DeletionStep.localData => _clearLocal(),
      // After this the data is unreadable even if a document somehow survives
      // a failed batch: without the key there is nothing to decrypt with.
      DeletionStep.encryptionKey => _keys.forget(),
      DeletionStep.authUser => _auth.deleteAccount(),
    };
  }

  /// Local preferences, booked notifications and the trusted contact, which
  /// never left the phone.
  Future<void> _clearLocal() async {
    await _notifications.cancelAll();
    await _trustedContact.clear();
    for (final key in PrefKeys.all) {
      await _prefs.remove(key);
    }
  }
}

final accountDeletionServiceProvider = Provider<AccountDeletionService>((ref) {
  return AccountDeletionService(
    auth: ref.watch(authRepositoryProvider),
    profiles: ref.watch(profileRepositoryProvider),
    checkIns: ref.watch(checkInRepositoryProvider),
    journal: ref.watch(journalRepositoryProvider),
    letters: ref.watch(letterRepositoryProvider),
    chat: ref.watch(chatRepositoryProvider),
    burnout: ref.watch(burnoutRepositoryProvider),
    exams: ref.watch(examRepositoryProvider),
    exercises: ref.watch(exerciseRepositoryProvider),
    trustedContact: ref.watch(trustedContactRepositoryProvider),
    keys: ref.watch(keyManagerProvider),
    prefs: ref.watch(localPrefsProvider),
    notifications: ref.watch(localNotificationsProvider),
  );
});
