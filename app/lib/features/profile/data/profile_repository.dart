import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/env.dart';
import '../../../core/errors/failures.dart';
import '../../../core/logging.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/auth_state.dart';
import '../domain/user_profile.dart';

/// Reads and writes `users/{uid}` (spec §11).
abstract interface class ProfileRepository {
  /// Emits the profile and every change to it. Emits null when there is none.
  Stream<UserProfile?> watch(String uid);

  Future<UserProfile?> read(String uid);

  /// Creates the profile. `ageConfirmed` must be true or the rules refuse it.
  Future<void> create(String uid, UserProfile profile);

  Future<void> update(String uid, UserProfile profile);

  Future<void> saveConsent(String uid, ConsentRecord consent);

  /// Records that an encryption key now exists for this account.
  ///
  /// The timestamp only — never the key and never the recovery code (§11).
  Future<void> markKeyCreated(String uid, DateTime at);

  /// Deletes the profile document itself. Account deletion walks every
  /// subcollection first (spec §11).
  Future<void> deleteProfileDocument(String uid);
}

class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _firestore.collection('users').doc(uid);

  @override
  Stream<UserProfile?> watch(String uid) {
    return _doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      return data == null ? null : _fromFirestore(data);
    });
  }

  @override
  Future<UserProfile?> read(String uid) {
    return _guard('read', () async {
      final snapshot = await _doc(uid).get();
      final data = snapshot.data();
      return data == null ? null : _fromFirestore(data);
    });
  }

  @override
  Future<void> create(String uid, UserProfile profile) {
    return _guard('create', () async {
      await _doc(uid).set({
        ..._toFirestore(profile),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> update(String uid, UserProfile profile) {
    return _guard('update', () async {
      await _doc(uid).set({
        ..._toFirestore(profile, deleteNulls: true),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  @override
  Future<void> saveConsent(String uid, ConsentRecord consent) {
    return _guard('saveConsent', () async {
      await _doc(uid).set({
        'consent': consent.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  @override
  Future<void> markKeyCreated(String uid, DateTime at) {
    return _guard('markKeyCreated', () async {
      await _doc(uid).set({
        'keyCreatedAt': Timestamp.fromDate(at),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  @override
  Future<void> deleteProfileDocument(String uid) {
    return _guard('deleteProfileDocument', () => _doc(uid).delete());
  }

  /// The document as the rules expect it.
  ///
  /// Only keys the rules allow may appear: an unknown field is rejected
  /// outright, which is deliberate — a typo then fails in a rules test instead
  /// of writing a field nothing reads. No date of birth and no age (§11).
  ///
  /// With [deleteNulls], a field that is null is asked to be deleted rather
  /// than left as it was. That is what a merge write needs in order to clear
  /// something the user has removed.
  static Map<String, Object?> _toFirestore(
    UserProfile profile, {
    bool deleteNulls = false,
  }) {
    // A merge write leaves out fields it does not mention, so clearing one —
    // removing a nickname, say — has to ask for it explicitly. On create there
    // is nothing to clear, so the absent fields are simply left out.
    Object? optional(Object? value) =>
        value ?? (deleteNulls ? FieldValue.delete() : null);

    final document = <String, Object?>{
      'ageConfirmed': profile.ageConfirmed,
      'schemaVersion': profile.schemaVersion,
      'nickname': optional(profile.nickname),
      'consent': optional(profile.consent?.toMap()),
      'locale': optional(profile.locale),
      'chatLanguage': optional(profile.chatLanguage),
      'theme': optional(profile.theme),
      'reminder': optional(profile.reminder?.toMap()),
      'universityId': optional(profile.universityId),
      'semesterEnd': optional(
        profile.semesterEnd == null
            ? null
            : Timestamp.fromDate(profile.semesterEnd!),
      ),
      'keyCreatedAt': optional(
        profile.keyCreatedAt == null
            ? null
            : Timestamp.fromDate(profile.keyCreatedAt!),
      ),
    };

    document.removeWhere((_, value) => value == null);
    return document;
  }

  static DateTime? _date(Object? value) => switch (value) {
    Timestamp() => value.toDate(),
    String() => DateTime.tryParse(value),
    _ => null,
  };

  static UserProfile _fromFirestore(Map<String, dynamic> data) {
    return UserProfile(
      ageConfirmed: data['ageConfirmed'] == true,
      schemaVersion: data['schemaVersion'] is int
          ? data['schemaVersion'] as int
          : UserProfile.currentSchemaVersion,
      nickname: data['nickname'] as String?,
      consent: ConsentRecord.tryFromMap(
        (data['consent'] as Map<Object?, Object?>?)?.cast<String, Object?>(),
      ),
      locale: data['locale'] as String?,
      chatLanguage: data['chatLanguage'] as String?,
      theme: data['theme'] as String?,
      reminder: ReminderSetting.tryFromMap(
        (data['reminder'] as Map<Object?, Object?>?)?.cast<String, Object?>(),
      ),
      universityId: data['universityId'] as String?,
      semesterEnd: _date(data['semesterEnd']),
      keyCreatedAt: _date(data['keyCreatedAt']),
      createdAt: _date(data['createdAt']),
      updatedAt: _date(data['updatedAt']),
    );
  }

  /// Turns a Firestore exception into a [Failure].
  ///
  /// The exception's message can contain the document path, and the path
  /// contains the uid, so it is never logged (§11) — only the plugin's code.
  Future<T> _guard<T>(String where, Future<T> Function() body) async {
    try {
      return await body();
    } on FirebaseException catch (error) {
      Log.failure('profile.$where', error.code);
      throw switch (error.code) {
        'unavailable' ||
        'deadline-exceeded' => const Failure(FailureKind.offline),
        'permission-denied' => const Failure(
          FailureKind.permissionDenied,
          retryable: false,
        ),
        _ => Failure(FailureKind.unexpected, debugHint: error.code),
      };
    }
  }
}

/// An in-memory profile store, for tests and demo mode.
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository([Map<String, UserProfile>? seed])
    : _profiles = {...?seed};

  final Map<String, UserProfile> _profiles;

  /// Emits the uid whose profile just changed.
  ///
  /// One controller for the whole fake, held in a field so [dispose] can close
  /// it; a controller created inside [watch] would leak.
  final StreamController<String> _changes =
      StreamController<String>.broadcast();

  @override
  Stream<UserProfile?> watch(String uid) async* {
    // What is there now, then every later write — the shape of a Firestore
    // snapshot stream.
    yield _profiles[uid];
    yield* _changes.stream
        .where((changed) => changed == uid)
        .map((_) => _profiles[uid]);
  }

  /// Closes the change stream. A test that calls [watch] closes it in tearDown.
  Future<void> dispose() => _changes.close();

  @override
  Future<UserProfile?> read(String uid) async => _profiles[uid];

  @override
  Future<void> create(String uid, UserProfile profile) async {
    if (!profile.ageConfirmed) {
      // The real rules refuse this, so the fake must too — otherwise a test
      // would pass against the fake and fail against Firestore.
      throw const Failure(
        FailureKind.unexpected,
        retryable: false,
        debugHint: 'ageConfirmed must be true',
      );
    }
    _profiles[uid] = profile;
    _notify(uid);
  }

  @override
  Future<void> update(String uid, UserProfile profile) async {
    _profiles[uid] = profile;
    _notify(uid);
  }

  @override
  Future<void> saveConsent(String uid, ConsentRecord consent) async {
    final existing = _profiles[uid];
    if (existing == null) {
      throw const Failure(
        FailureKind.unexpected,
        retryable: false,
        debugHint: 'no profile to consent against',
      );
    }
    _profiles[uid] = existing.copyWith(consent: consent);
    _notify(uid);
  }

  @override
  Future<void> markKeyCreated(String uid, DateTime at) async {
    final existing = _profiles[uid];
    if (existing == null) return;
    _profiles[uid] = existing.copyWith(keyCreatedAt: at);
    _notify(uid);
  }

  @override
  Future<void> deleteProfileDocument(String uid) async {
    _profiles.remove(uid);
    _notify(uid);
  }

  void _notify(String uid) {
    if (!_changes.isClosed) _changes.add(uid);
  }
}

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  final firestore = FirebaseFirestore.instance;
  // The offline cache is on, so a check-in made with no signal is kept and
  // syncs later (§3, and phase 3's airplane-mode check).
  // Copied rather than replaced: fresh Settings would drop the emulator host
  // set at startup, and dev would then write to the real project.
  firestore.settings = firestore.settings.copyWith(persistenceEnabled: true);
  return firestore;
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  if (AppConfig.env.isDemo) {
    return FakeProfileRepository({
      FakeAuthRepository.demoUid: UserProfile(
        ageConfirmed: true,
        nickname: 'Zara',
        keyCreatedAt: DateTime(2026, 10, 1),
        locale: 'en',
        chatLanguage: 'auto',
        consent: ConsentRecord(
          version: ConsentRecord.currentVersion,
          wellbeingData: true,
          aiChat: true,
          notifications: true,
          at: DateTime(2026, 10, 1),
        ),
      ),
    });
  }
  return FirestoreProfileRepository(ref.watch(firestoreProvider));
});

/// The signed-in user's profile, and every change to it.
///
/// Emits null when nobody is signed in, and also while the address is
/// unverified: the Firestore rules refuse that read, so asking for it would
/// only produce a permission error to swallow.
final currentProfileProvider = StreamProvider<UserProfile?>((ref) {
  final user = ref.watch(authStateChangesProvider).value;
  if (user == null || !user.emailVerified) {
    return Stream<UserProfile?>.value(null);
  }
  return ref.watch(profileRepositoryProvider).watch(user.uid);
});
