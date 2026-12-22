import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindbuddy/core/crypto/key_store.dart';
import 'package:mindbuddy/features/auth/data/auth_repository.dart';
import 'package:mindbuddy/features/auth/domain/auth_state.dart';
import 'package:mindbuddy/features/auth/presentation/auth_controller.dart';
import 'package:mindbuddy/features/profile/data/profile_repository.dart';
import 'package:mindbuddy/features/profile/domain/user_profile.dart';

const _uid = 'user-1';

final _currentConsent = ConsentRecord(
  version: ConsentRecord.currentVersion,
  wellbeingData: true,
  aiChat: false,
  notifications: false,
  at: DateTime(2026, 12, 1),
);

/// Builds a container with every input to the snapshot pinned.
///
/// [hasKey] is "this phone holds the data key"; `profile.keyCreatedAt` is
/// "this account has a key somewhere". The two together are what separate
/// first-time setup from restoring on a new phone.
({ProviderContainer container, FakeAuthRepository auth}) _harness({
  AppUser? user,
  UserProfile? profile,
  bool hasKey = false,
}) {
  final auth = FakeAuthRepository(initialUser: user);
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(auth),
      keyStoreProvider.overrideWithValue(
        InMemoryKeyStore(hasKey ? SecretKey(List<int>.filled(32, 7)) : null),
      ),
      profileRepositoryProvider.overrideWithValue(
        FakeProfileRepository(profile == null ? null : {_uid: profile}),
      ),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(auth.dispose);
  return (container: container, auth: auth);
}

/// Reads the snapshot once every asynchronous input has had a turn.
Future<AuthSnapshot> _settled(ProviderContainer container) async {
  container.listen(authSnapshotProvider, (_, _) {});
  for (var i = 0; i < 8; i++) {
    await Future<void>.delayed(Duration.zero);
    final snapshot = container.read(authSnapshotProvider);
    if (snapshot.stage != AuthStage.checking) return snapshot;
  }
  return container.read(authSnapshotProvider);
}

void main() {
  group('the session snapshot', () {
    test('starts out checking, before Firebase has answered', () {
      final harness = _harness();
      // Read without letting the stream deliver: this is the first frame.
      expect(
        harness.container.read(authSnapshotProvider).stage,
        AuthStage.checking,
      );
    });

    test('is signed out when nobody is signed in', () async {
      final snapshot = await _settled(_harness().container);
      expect(snapshot.stage, AuthStage.signedOut);
      expect(snapshot.isSignedIn, isFalse);
    });

    test('asks for verification before reading anything', () async {
      final snapshot = await _settled(
        _harness(
          user: const AppUser(uid: _uid, emailVerified: false),
          // A profile exists, but the rules would refuse to read it, so the
          // stage must not depend on having read it.
          profile: UserProfile(ageConfirmed: true, consent: _currentConsent),
          hasKey: true,
        ).container,
      );
      expect(snapshot.stage, AuthStage.needsEmailVerification);
    });

    test('asks for consent when there is no profile yet', () async {
      final snapshot = await _settled(
        _harness(user: const AppUser(uid: _uid, emailVerified: true)).container,
      );
      expect(snapshot.stage, AuthStage.needsConsent);
    });

    test('asks again when the consent wording has moved on', () async {
      final old = ConsentRecord(
        version: ConsentRecord.currentVersion - 1,
        wellbeingData: true,
        aiChat: true,
        notifications: true,
        at: DateTime(2026, 1, 1),
      );
      final snapshot = await _settled(
        _harness(
          user: const AppUser(uid: _uid, emailVerified: true),
          profile: UserProfile(ageConfirmed: true, consent: old),
          hasKey: true,
        ).container,
      );
      expect(snapshot.stage, AuthStage.needsConsent);
    });

    test('asks for a recovery code when no key exists anywhere', () async {
      final snapshot = await _settled(
        _harness(
          user: const AppUser(uid: _uid, emailVerified: true),
          profile: UserProfile(ageConfirmed: true, consent: _currentConsent),
        ).container,
      );
      expect(snapshot.stage, AuthStage.needsRecoveryCode);
      expect(snapshot.hasEncryptionKey, isFalse);
    });

    test('asks again when a key was made but never confirmed', () async {
      // The key is on the phone, but `keyCreatedAt` was never written — the
      // app was closed between creating the code and writing it down. Showing
      // Home here would leave the user with a key they have never seen.
      final snapshot = await _settled(
        _harness(
          user: const AppUser(uid: _uid, emailVerified: true),
          profile: UserProfile(ageConfirmed: true, consent: _currentConsent),
          hasKey: true,
        ).container,
      );
      expect(snapshot.stage, AuthStage.needsRecoveryCode);
      expect(snapshot.hasEncryptionKey, isTrue);
    });

    test('asks for the code when the key is on another phone', () async {
      final snapshot = await _settled(
        _harness(
          user: const AppUser(uid: _uid, emailVerified: true),
          profile: UserProfile(
            ageConfirmed: true,
            consent: _currentConsent,
            keyCreatedAt: DateTime(2026, 11, 1),
          ),
        ).container,
      );
      expect(snapshot.stage, AuthStage.needsKeyRestore);
    });

    test('is ready once consent and the key are both in place', () async {
      final snapshot = await _settled(
        _harness(
          user: const AppUser(uid: _uid, emailVerified: true),
          profile: UserProfile(
            ageConfirmed: true,
            consent: _currentConsent,
            keyCreatedAt: DateTime(2026, 11, 1),
          ),
          hasKey: true,
        ).container,
      );
      expect(snapshot.stage, AuthStage.ready);
      expect(snapshot.hasEncryptionKey, isTrue);
      expect(snapshot.user?.uid, _uid);
    });

    test('reports that chat is off until it is consented to', () async {
      final harness = _harness(
        user: const AppUser(uid: _uid, emailVerified: true),
        profile: UserProfile(
          ageConfirmed: true,
          consent: _currentConsent,
          keyCreatedAt: DateTime(2026, 11, 1),
        ),
        hasKey: true,
      );
      final snapshot = await _settled(harness.container);
      expect(snapshot.stage, AuthStage.ready);
      // AI chat is off by default (spec §7.1), and the rest of the app works.
      expect(snapshot.aiChatAllowed, isFalse);
    });

    test('signing out drops straight back to signed out', () async {
      final harness = _harness(
        user: const AppUser(uid: _uid, emailVerified: true),
        profile: UserProfile(
          ageConfirmed: true,
          consent: _currentConsent,
          keyCreatedAt: DateTime(2026, 11, 1),
        ),
        hasKey: true,
      );
      expect((await _settled(harness.container)).stage, AuthStage.ready);

      await harness.auth.signOut();
      for (var i = 0; i < 8; i++) {
        await Future<void>.delayed(Duration.zero);
        if (harness.container.read(authSnapshotProvider).stage ==
            AuthStage.signedOut) {
          break;
        }
      }
      expect(
        harness.container.read(authSnapshotProvider).stage,
        AuthStage.signedOut,
      );
    });
  });
}
