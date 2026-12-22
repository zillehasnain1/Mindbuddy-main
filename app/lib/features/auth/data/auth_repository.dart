import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/env.dart';
import '../../../core/errors/failures.dart';
import '../../../core/logging.dart';
import '../domain/auth_state.dart';

/// Signing up, signing in, verifying and deleting (spec §7.1, §11).
abstract interface class AuthRepository {
  /// Emits whenever the signed-in user changes. Never completes.
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  Future<AppUser> signUp({required String email, required String password});

  Future<AppUser> signIn({required String email, required String password});

  Future<void> signOut();

  /// Sends the verification email. Safe to call again — the UI rate-limits it
  /// so a user cannot spam themselves.
  Future<void> sendVerificationEmail();

  /// Re-reads the user from the server, to pick up a verification that happened
  /// in an email client rather than in the app.
  Future<AppUser?> reload();

  Future<void> sendPasswordReset(String email);

  /// A fresh Firebase ID token, for the `Authorization` header on a Worker
  /// call (spec §8).
  ///
  /// Null when nobody is signed in. The token is the **only** thing that
  /// identifies the user to the Worker: the request body never carries a uid,
  /// a name or an email address.
  Future<String?> idToken({bool forceRefresh = false});

  /// Required before deleting an account (spec §11). Firebase refuses to delete
  /// a user whose sign-in is more than a few minutes old.
  Future<void> reauthenticate(String password);

  /// Deletes the Auth user. Called **last**, after every subcollection, local
  /// file, key and scheduled notification is gone — so a failure part-way
  /// through can be resumed rather than leaving an account with no data.
  Future<void> deleteAccount();
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final fb.FirebaseAuth _auth;

  AppUser? _map(fb.User? user) => user == null
      ? null
      : AppUser(uid: user.uid, emailVerified: user.emailVerified);

  @override
  Stream<AppUser?> authStateChanges() =>
      _auth.userChanges().asyncMap((user) async {
        if (user != null && user.emailVerified) await _refreshStaleToken(user);
        return _map(user);
      });

  /// Swaps a token issued before the address was verified for a new one.
  ///
  /// `reload()` marks the user verified, but the ID token keeps its old
  /// `email_verified: false` claim for up to an hour, and the claim is what the
  /// Firestore rules and the Worker check. Reading the profile with the old
  /// token is refused, so this must finish before anyone hears about the user.
  Future<void> _refreshStaleToken(fb.User user) async {
    const limit = Duration(seconds: 10);
    try {
      final token = await user.getIdTokenResult().timeout(limit);
      if (token.claims?['email_verified'] == true) return;
      await user.getIdToken(true).timeout(limit);
    } on Object catch (error) {
      // Offline, most likely. The user is still let through, so the offline
      // cache works; the splash screen offers a retry if the read is refused.
      Log.failure('auth.refreshToken', error.runtimeType.toString());
    }
  }

  @override
  Future<String?> idToken({bool forceRefresh = false}) =>
      _guard('idToken', () async {
        final user = _auth.currentUser;
        if (user == null) return null;
        return user.getIdToken(forceRefresh);
      });

  @override
  AppUser? get currentUser => _map(_auth.currentUser);

  @override
  Future<AppUser> signUp({
    required String email,
    required String password,
  }) async {
    return _guard('signUp', () async {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.sendEmailVerification();
      return _map(credential.user)!;
    });
  }

  @override
  Future<AppUser> signIn({required String email, required String password}) {
    return _guard('signIn', () async {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _map(credential.user)!;
    });
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> sendVerificationEmail() {
    return _guard('sendVerificationEmail', () async {
      await _auth.currentUser?.sendEmailVerification();
    });
  }

  @override
  Future<AppUser?> reload() {
    return _guard('reload', () async {
      await _auth.currentUser?.reload();
      return _map(_auth.currentUser);
    });
  }

  @override
  Future<void> sendPasswordReset(String email) {
    return _guard('sendPasswordReset', () async {
      await _auth.sendPasswordResetEmail(email: email.trim());
    });
  }

  @override
  Future<void> reauthenticate(String password) {
    return _guard('reauthenticate', () async {
      final user = _auth.currentUser;
      final email = user?.email;
      if (user == null || email == null) {
        throw const Failure(FailureKind.notSignedIn);
      }

      await user.reauthenticateWithCredential(
        fb.EmailAuthProvider.credential(email: email, password: password),
      );
    });
  }

  @override
  Future<void> deleteAccount() {
    return _guard('deleteAccount', () async {
      await _auth.currentUser?.delete();
    });
  }

  /// Turns a Firebase exception into a [Failure] without logging anything
  /// about it.
  ///
  /// A `FirebaseAuthException` message can contain the email address that was
  /// tried, so neither the exception nor its message is ever logged or shown
  /// (spec §11). Only the code is used, and only to choose a sentence.
  Future<T> _guard<T>(String where, Future<T> Function() body) async {
    try {
      return await body();
    } on fb.FirebaseAuthException catch (error) {
      Log.failure('auth.$where', error.code);
      throw _failureFor(error.code);
    } on Failure {
      rethrow;
    } catch (error) {
      Log.failure('auth.$where', error.runtimeType.toString());
      throw const Failure(FailureKind.unexpected);
    }
  }

  static Failure _failureFor(String code) => switch (code) {
    'network-request-failed' => const Failure(FailureKind.offline),
    'too-many-requests' => const Failure(
      FailureKind.serverUnavailable,
      debugHint: 'throttled',
    ),
    'requires-recent-login' => const Failure(
      FailureKind.notSignedIn,
      debugHint: 'needs reauth',
    ),
    'user-disabled' ||
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' ||
    'invalid-email' ||
    'email-already-in-use' ||
    'weak-password' => Failure(
      FailureKind.unexpected,
      retryable: false,
      debugHint: code,
    ),
    _ => Failure(FailureKind.unexpected, debugHint: code),
  };
}

/// An in-memory account store, for tests and demo mode.
///
/// Demo mode signs in instantly as a made-up, already-verified user so the app
/// can be shown without an account or a network (spec §3).
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? initialUser, this.emailAlreadyInUse = false})
    : _user = initialUser;

  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? _user;

  /// Lets a test exercise the "this address is already registered" path.
  final bool emailAlreadyInUse;

  /// The password the fake accepts. Anything else is rejected.
  static const String validPassword = 'demo-password';

  /// The uid demo mode signs in as. The fakes that seed demo data key off it.
  static const String demoUid = 'demo-uid';

  @override
  Stream<AppUser?> authStateChanges() async* {
    // The current user first, then every change. A broadcast controller drops
    // anything added before someone is listening, so emitting the initial
    // value from the constructor would be lost — and demo mode, which starts
    // already signed in, would sit on the splash screen for ever.
    yield _user;
    yield* _controller.stream;
  }

  @override
  AppUser? get currentUser => _user;

  @override
  Future<String?> idToken({bool forceRefresh = false}) async {
    // Demo mode never reaches the Worker, so the value only has to be
    // non-null. It is deliberately not token-shaped: nothing should be tempted
    // to send it anywhere.
    return _user == null ? null : 'demo-mode-no-token';
  }

  @override
  Future<AppUser> signUp({
    required String email,
    required String password,
  }) async {
    if (emailAlreadyInUse) {
      throw const Failure(
        FailureKind.unexpected,
        retryable: false,
        debugHint: 'email-already-in-use',
      );
    }
    return _set(const AppUser(uid: demoUid, emailVerified: false));
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    if (password != validPassword) {
      throw const Failure(
        FailureKind.unexpected,
        retryable: false,
        debugHint: 'wrong-password',
      );
    }
    return _set(const AppUser(uid: demoUid, emailVerified: true));
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }

  @override
  Future<void> sendVerificationEmail() async {}

  @override
  Future<AppUser?> reload() async {
    // Pretend the user went and clicked the link.
    final user = _user;
    if (user != null && !user.emailVerified) {
      return _set(AppUser(uid: user.uid, emailVerified: true));
    }
    return user;
  }

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> reauthenticate(String password) async {
    if (password != validPassword) {
      throw const Failure(
        FailureKind.unexpected,
        retryable: false,
        debugHint: 'wrong-password',
      );
    }
  }

  @override
  Future<void> deleteAccount() async {
    _user = null;
    _controller.add(null);
  }

  AppUser _set(AppUser user) {
    _user = user;
    _controller.add(user);
    return user;
  }

  void dispose() => _controller.close();
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (AppConfig.env.isDemo) {
    // Demo mode starts already signed in and already verified, so the app can
    // be opened and shown with no account and no network.
    final fake = FakeAuthRepository(
      initialUser: const AppUser(
        uid: FakeAuthRepository.demoUid,
        emailVerified: true,
      ),
    );
    ref.onDispose(fake.dispose);
    return fake;
  }
  return FirebaseAuthRepository(fb.FirebaseAuth.instance);
});

final authStateChangesProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});
