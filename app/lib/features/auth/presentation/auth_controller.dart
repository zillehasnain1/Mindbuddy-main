import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/key_store.dart';
import '../../../core/errors/failures.dart';
import '../../../core/local/local_prefs.dart';
import '../../../core/logging.dart';
import '../../profile/data/profile_repository.dart';
import '../data/auth_repository.dart';
import '../domain/auth_state.dart';

/// Whether this device holds the account's data key.
///
/// Invalidated by the setup flow after a key is created or restored, so the
/// router re-reads it rather than holding a stale "no key" and bouncing the
/// user back to the recovery screen they just finished.
final hasEncryptionKeyProvider = FutureProvider<bool>((ref) {
  return ref.watch(keyManagerProvider).hasKey();
});

/// Where the user is in signing in and setting up (spec §6, §7.1).
///
/// Everything the router guards on is derived here, in one place, so no screen
/// has to work it out for itself. The order of the checks is the order of the
/// flow, and each one is a state some screen handles.
final authSnapshotProvider = Provider<AuthSnapshot>((ref) {
  final userAsync = ref.watch(authStateChangesProvider);

  // No answer yet from Firebase Auth about who, if anyone, is signed in.
  if (!userAsync.hasValue) return const AuthSnapshot.checking();

  final user = userAsync.requireValue;
  if (user == null) return const AuthSnapshot.signedOut();

  // The Firestore rules refuse every read and write until the address is
  // verified, so there is no point reading the profile yet.
  if (!user.emailVerified) {
    return AuthSnapshot(stage: AuthStage.needsEmailVerification, user: user);
  }

  final profileAsync = ref.watch(currentProfileProvider);
  if (!profileAsync.hasValue) {
    return AuthSnapshot(stage: AuthStage.checking, user: user);
  }

  final profile = profileAsync.requireValue;
  final consent = profile?.consent;

  // No profile document yet, or the wording has changed since they agreed.
  if (profile == null || consent == null || !consent.isCurrent) {
    return AuthSnapshot(
      stage: AuthStage.needsConsent,
      user: user,
      consent: consent,
    );
  }

  final hasKeyAsync = ref.watch(hasEncryptionKeyProvider);
  if (!hasKeyAsync.hasValue) {
    return AuthSnapshot(
      stage: AuthStage.checking,
      user: user,
      consent: consent,
    );
  }

  final hasKey = hasKeyAsync.requireValue;

  // A key exists for the account but not on this phone: the recovery code is
  // the only way in. Making a new key here would orphan everything the other
  // phone wrote, so the app does not offer that.
  if (!hasKey && profile.hasKeyOnSomeDevice) {
    return AuthSnapshot(
      stage: AuthStage.needsKeyRestore,
      user: user,
      consent: consent,
    );
  }

  // `keyCreatedAt` is written only once the user has confirmed they wrote the
  // code down, so a key made and then abandoned mid-setup lands back here
  // rather than leaving them with a code they have never seen.
  if (!hasKey || !profile.hasKeyOnSomeDevice) {
    return AuthSnapshot(
      stage: AuthStage.needsRecoveryCode,
      user: user,
      consent: consent,
      hasEncryptionKey: hasKey,
    );
  }

  return AuthSnapshot(
    stage: AuthStage.ready,
    user: user,
    consent: consent,
    hasEncryptionKey: true,
  );
});

/// Signing up, signing in, verifying and signing out.
///
/// The state is the state of the *action* in flight, not of the session — the
/// session is [authSnapshotProvider]. A screen shows a spinner while this is
/// loading and a sentence while it holds a [Failure].
class AuthController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData<void>(null);

  AuthRepository get _auth => ref.read(authRepositoryProvider);
  LocalPrefs get _prefs => ref.read(localPrefsProvider);

  /// Creates the account and sends the verification email.
  ///
  /// It does **not** write anything to Firestore: the rules refuse every write
  /// until the address is verified. The profile document is created at the
  /// consent step instead.
  ///
  /// [ageConfirmed] must be true. Only the fact is kept — never a date of
  /// birth and never an age (§7.1).
  Future<bool> signUp({
    required String email,
    required String password,
    required bool ageConfirmed,
  }) {
    assert(ageConfirmed, 'sign-up must not be reachable without the age check');
    return _run(() async {
      await _auth.signUp(email: email, password: password);
      await _prefs.setFlag(PrefKeys.ageConfirmed, value: true);
      await _auth.sendVerificationEmail();
    });
  }

  Future<bool> signIn({required String email, required String password}) {
    return _run(() => _auth.signIn(email: email, password: password));
  }

  /// Signs out and forgets this device's flags.
  ///
  /// The data key is deliberately **kept**: signing out is not deleting the
  /// account, and a user who signs back in on the same phone should not have to
  /// find their recovery code. Deletion is the thing that removes the key.
  Future<bool> signOut() {
    return _run(() async {
      await _auth.signOut();
      await _prefs.clearAll();
    });
  }

  Future<bool> resendVerificationEmail() {
    return _run(_auth.sendVerificationEmail);
  }

  /// Re-reads the user, to pick up a verification done in a mail app.
  ///
  /// Returns whether the address is verified now, so the screen can say
  /// "not yet — check your inbox" instead of silently doing nothing.
  Future<bool> refreshVerification() async {
    state = const AsyncLoading<void>();
    try {
      final user = await _auth.reload();
      state = const AsyncData<void>(null);
      return user?.emailVerified ?? false;
    } on Failure catch (failure, stack) {
      state = AsyncError<void>(failure, stack);
      return false;
    }
  }

  /// Re-reads the user without touching [state].
  ///
  /// Used by the verification screen's quiet poll, so a user who taps the link
  /// in their mail app and comes back finds the app has already moved on —
  /// without a spinner flickering over the buttons every few seconds.
  Future<bool> pollVerification() async {
    try {
      final user = await _auth.reload();
      return user?.emailVerified ?? false;
    } on Object catch (_) {
      // A poll that fails is not worth reporting: the user has a button.
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) {
    return _run(() => _auth.sendPasswordReset(email));
  }

  /// Clears a failure so a screen can re-enable its button.
  void clearError() {
    if (state.hasError) state = const AsyncData<void>(null);
  }

  /// Runs [action], reporting it through [state]. Returns whether it worked.
  ///
  /// A [Failure] is expected and is shown to the user. Anything else is a bug:
  /// it is logged by kind only — never the exception's message, which can
  /// contain an email address — and reported as "something went wrong".
  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncLoading<void>();
    try {
      await action();
      state = const AsyncData<void>(null);
      return true;
    } on Failure catch (failure, stack) {
      state = AsyncError<void>(failure, stack);
      return false;
    } on Object catch (_, stack) {
      Log.failure('auth.action', 'unexpected');
      state = AsyncError<void>(const Failure(FailureKind.unexpected), stack);
      return false;
    }
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AsyncValue<void>>(AuthController.new);
