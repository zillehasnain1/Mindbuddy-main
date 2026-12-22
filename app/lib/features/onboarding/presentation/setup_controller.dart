import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/key_store.dart';
import '../../../core/errors/failures.dart';
import '../../../core/local/local_prefs.dart';
import '../../../core/logging.dart';
import '../../../core/time/app_clock.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/auth_state.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/domain/user_profile.dart';

/// The nickname typed at sign-up, held until it can be saved.
///
/// The Firestore rules refuse every write until the email address is verified,
/// so the profile document — where the nickname lives — cannot be created until
/// the consent step. It is kept in memory only, not written to the device: a
/// name is personal, and losing it costs nothing, because the semester setup
/// and Settings both ask for it again.
class PendingNickname extends Notifier<String?> {
  @override
  String? build() => null;

  void remember(String? value) {
    final trimmed = value?.trim();
    state = trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  void forget() => state = null;
}

final pendingNicknameProvider = NotifierProvider<PendingNickname, String?>(
  PendingNickname.new,
);

/// Consent, the recovery code and the skippable semester step (spec §7.1).
///
/// Separate from `AuthController` because none of this is about who is signed
/// in: it is the setup that happens once they are.
class SetupController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData<void>(null);

  ProfileRepository get _profiles => ref.read(profileRepositoryProvider);
  AppClock get _clock => ref.read(appClockProvider);

  String? get _uid => ref.read(authRepositoryProvider).currentUser?.uid;

  /// Records what the user agreed to, creating the profile if this is the first
  /// time (spec §7.1).
  ///
  /// The profile is created *here*, not at sign-up, because the Firestore rules
  /// refuse every write until the email address is verified.
  ///
  /// [wellbeingData] must be true — without it there is no app, and the screen
  /// keeps the button disabled until it is ticked. [aiChat] is off by default
  /// and chat stays unavailable while it is off.
  Future<bool> acceptConsent({
    required bool wellbeingData,
    required bool aiChat,
    required bool notifications,
  }) {
    assert(
      wellbeingData,
      'consent must not be submittable without the data switch',
    );
    return _run((uid) async {
      final consent = ConsentRecord(
        version: ConsentRecord.currentVersion,
        wellbeingData: wellbeingData,
        aiChat: aiChat,
        notifications: notifications,
        at: _clock.now(),
      );

      final existing = await _profiles.read(uid);
      if (existing == null) {
        // `ageConfirmed` was confirmed at sign-up and kept on the device until
        // now. If the flag is somehow gone, the profile is not created: the
        // app asks again rather than asserting something it cannot stand over.
        final confirmed = await ref
            .read(localPrefsProvider)
            .getFlag(PrefKeys.ageConfirmed);
        if (!confirmed) {
          throw const Failure(
            FailureKind.unexpected,
            retryable: false,
            debugHint: 'age not confirmed on this device',
          );
        }

        await _profiles.create(
          uid,
          UserProfile(
            ageConfirmed: true,
            consent: consent,
            nickname: ref.read(pendingNicknameProvider),
          ),
        );
        ref.read(pendingNicknameProvider.notifier).forget();
      } else {
        await _profiles.saveConsent(uid, consent);
      }
    });
  }

  /// Creates this account's data key and returns the recovery code to show.
  ///
  /// The code is returned, never stored and never uploaded (§11). It is shown
  /// once; [confirmRecoveryCodeSaved] is what finishes the step.
  ///
  /// Returns null if the key could not be created, with the reason in [state].
  Future<String?> createRecoveryCode() async {
    state = const AsyncLoading<void>();
    try {
      final manager = ref.read(keyManagerProvider);

      // If a key is already on this device — the user got here, closed the app
      // and came back — show that one again rather than replacing it, which
      // would make anything already written unreadable.
      final code =
          await manager.revealRecoveryCode() ?? await manager.createKey();

      ref.invalidate(hasEncryptionKeyProvider);
      state = const AsyncData<void>(null);
      return code;
    } on Failure catch (failure, stack) {
      state = AsyncError<void>(failure, stack);
      return null;
    } on Object catch (_, stack) {
      Log.failure('setup.createRecoveryCode', 'unexpected');
      state = AsyncError<void>(const Failure(FailureKind.unexpected), stack);
      return null;
    }
  }

  /// Records that a key now exists for this account, once the user has
  /// confirmed they wrote the code down.
  ///
  /// Only the timestamp goes to Firestore. It is what tells a second device to
  /// ask for the recovery code instead of quietly making a second key.
  Future<bool> confirmRecoveryCodeSaved() {
    return _run((uid) async {
      await _profiles.markKeyCreated(uid, _clock.now());
      ref.invalidate(hasEncryptionKeyProvider);
    });
  }

  /// Restores the key on a new device from the recovery code.
  ///
  /// Returns false for a code that does not decode or whose checksum fails —
  /// a typo, which the screen reports as a typo rather than as "your data is
  /// gone". [state] is left clean in that case; it is not an error.
  Future<bool> restoreWithRecoveryCode(String code) async {
    state = const AsyncLoading<void>();
    try {
      final restored = await ref
          .read(keyManagerProvider)
          .restoreFromRecoveryCode(code);
      ref.invalidate(hasEncryptionKeyProvider);
      state = const AsyncData<void>(null);
      return restored;
    } on Object catch (_, stack) {
      Log.failure('setup.restore', 'unexpected');
      state = AsyncError<void>(const Failure(FailureKind.unexpected), stack);
      return false;
    }
  }

  /// Gives up on the old key and starts with a new one (spec §11).
  ///
  /// Everything already written stays encrypted under the old key and can
  /// never be opened again — the screen says so before this is called. The new
  /// key's code is returned so it can be shown straight away.
  Future<String?> startFresh() async {
    state = const AsyncLoading<void>();
    try {
      final code = await ref.read(keyManagerProvider).createKey();
      final uid = _uid;
      if (uid != null) await _profiles.markKeyCreated(uid, _clock.now());
      ref.invalidate(hasEncryptionKeyProvider);
      state = const AsyncData<void>(null);
      return code;
    } on Failure catch (failure, stack) {
      state = AsyncError<void>(failure, stack);
      return null;
    } on Object catch (_, stack) {
      Log.failure('setup.startFresh', 'unexpected');
      state = AsyncError<void>(const Failure(FailureKind.unexpected), stack);
      return null;
    }
  }

  /// Saves the semester setup, all of it optional (spec §7.1).
  ///
  /// One write rather than one per field, so a half-saved form cannot happen.
  /// A null [semesterEnd] means "not now" and clears any stored date.
  Future<bool> saveSemesterDetails({
    String? nickname,
    String? universityId,
    DateTime? semesterEnd,
    String? chatLanguage,
    ReminderSetting? reminder,
  }) {
    final trimmedNickname = nickname?.trim();
    return _run((uid) async {
      final existing = await _profiles.read(uid);
      if (existing == null) {
        throw const Failure(
          FailureKind.unexpected,
          retryable: false,
          debugHint: 'no profile to update',
        );
      }
      await _profiles.update(
        uid,
        existing.copyWith(
          nickname: trimmedNickname,
          clearNickname: trimmedNickname == null || trimmedNickname.isEmpty,
          universityId: universityId,
          semesterEnd: semesterEnd,
          clearSemesterEnd: semesterEnd == null,
          chatLanguage: chatLanguage,
          reminder: reminder,
        ),
      );
    });
  }

  /// Saves the nickname, or clears it. Optional: the app greets the user
  /// without a name rather than insisting on one.
  Future<bool> saveNickname(String? nickname) {
    final trimmed = nickname?.trim();
    return _run((uid) async {
      final existing = await _profiles.read(uid);
      if (existing == null) return;
      await _profiles.update(
        uid,
        existing.copyWith(
          nickname: trimmed,
          clearNickname: trimmed == null || trimmed.isEmpty,
        ),
      );
    });
  }

  void clearError() {
    if (state.hasError) state = const AsyncData<void>(null);
  }

  Future<bool> _run(Future<void> Function(String uid) action) async {
    final uid = _uid;
    if (uid == null) {
      state = AsyncError<void>(
        const Failure(FailureKind.notSignedIn, retryable: false),
        StackTrace.current,
      );
      return false;
    }

    state = const AsyncLoading<void>();
    try {
      await action(uid);
      state = const AsyncData<void>(null);
      return true;
    } on Failure catch (failure, stack) {
      state = AsyncError<void>(failure, stack);
      return false;
    } on Object catch (_, stack) {
      Log.failure('setup.action', 'unexpected');
      state = AsyncError<void>(const Failure(FailureKind.unexpected), stack);
      return false;
    }
  }
}

final setupControllerProvider =
    NotifierProvider<SetupController, AsyncValue<void>>(SetupController.new);
