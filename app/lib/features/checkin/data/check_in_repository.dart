import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/app_crypto.dart';
import '../../../core/crypto/encrypted_blob.dart';
import '../../../core/crypto/key_store.dart';
import '../../../core/demo/demo_seed.dart';
import '../../../core/env.dart';
import '../../../core/errors/failures.dart';
import '../../../core/logging.dart';
import '../../../core/theme/mood.dart';
import '../../../core/time/app_clock.dart';
import '../../profile/data/profile_repository.dart';
import '../domain/check_in.dart';

/// Reads and writes `users/{uid}/checkins` (spec §7.3, §11).
abstract interface class CheckInRepository {
  /// Every check-in on one of the user's days, newest first.
  Stream<List<CheckIn>> watchDay(String uid, String localDate);

  /// Every check-in from [fromLocalDate] to [toLocalDate] inclusive, oldest
  /// first — the shape Insights and the suggestion rules want.
  Stream<List<CheckIn>> watchRange(
    String uid,
    String fromLocalDate,
    String toLocalDate,
  );

  /// Saves a new check-in and returns its id.
  Future<String> add(String uid, CheckInDraft draft);

  /// Replaces the optional details of one that already exists.
  Future<void> update(String uid, String id, CheckInDraft draft);

  Future<void> delete(String uid, String id);

  /// Used by "delete my data" and account deletion (spec §11).
  Future<void> deleteAll(String uid);
}

/// The Firestore implementation.
///
/// **Offline is the normal case, not an error.** Firestore's local cache is on
/// (see `firestoreProvider`), so a write made with no signal lands in the cache
/// at once, appears in every snapshot stream immediately, and is sent when the
/// phone reconnects. That is why [add] and [update] do not await the server:
/// `set()` only completes when the write reaches Firestore, so awaiting it in
/// airplane mode would hang the sheet forever on a check-in that has in fact
/// been saved.
class FirestoreCheckInRepository implements CheckInRepository {
  FirestoreCheckInRepository({
    required FirebaseFirestore firestore,
    required KeyManager keys,
    required AppCrypto crypto,
    required AppClock clock,
  }) : this._(firestore, keys, crypto, clock);

  FirestoreCheckInRepository._(
    this._firestore,
    this._keys,
    this._crypto,
    this._clock,
  );

  final FirebaseFirestore _firestore;
  final KeyManager _keys;
  final AppCrypto _crypto;
  final AppClock _clock;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('checkins');

  static String documentPath(String uid, String id) =>
      'users/$uid/checkins/$id';

  @override
  Stream<List<CheckIn>> watchDay(String uid, String localDate) {
    return _collection(uid)
        .where('localDate', isEqualTo: localDate)
        .snapshots()
        .asyncMap((snapshot) => _decodeAll(uid, snapshot, newestFirst: true));
  }

  @override
  Stream<List<CheckIn>> watchRange(
    String uid,
    String fromLocalDate,
    String toLocalDate,
  ) {
    return _collection(uid)
        .where('localDate', isGreaterThanOrEqualTo: fromLocalDate)
        .where('localDate', isLessThanOrEqualTo: toLocalDate)
        .orderBy('localDate')
        .snapshots()
        .asyncMap((snapshot) => _decodeAll(uid, snapshot, newestFirst: false));
  }

  @override
  Future<String> add(String uid, CheckInDraft draft) async {
    // The id first, because the document path is the encryption's associated
    // data (spec §11) and the path needs the id.
    final document = _collection(uid).doc();
    final now = _clock.now();

    final data = await _toFirestore(
      uid: uid,
      id: document.id,
      draft: draft,
      at: now,
      localDate: _clock.localDate(now),
    );

    _fireAndForget('add', document.set(data));
    return document.id;
  }

  @override
  Future<void> update(String uid, String id, CheckInDraft draft) async {
    final document = _collection(uid).doc(id);
    final existing = await _guard('update.read', document.get);
    final stored = existing.data();
    if (stored == null) {
      throw const Failure(
        FailureKind.unexpected,
        retryable: false,
        debugHint: 'no such check-in',
      );
    }

    // The instant and the day stay as they were: editing the details of this
    // morning's check-in does not move it to now.
    final data = await _toFirestore(
      uid: uid,
      id: id,
      draft: draft,
      at: (stored['at'] as Timestamp?)?.toDate() ?? _clock.now(),
      localDate: stored['localDate'] as String? ?? _clock.localDate(),
      keepCreatedAt: true,
    );

    _fireAndForget('update', document.set(data));
  }

  @override
  Future<void> delete(String uid, String id) {
    return _guard('delete', () => _collection(uid).doc(id).delete());
  }

  @override
  Future<void> deleteAll(String uid) async {
    // In batches, so a large history does not exceed Firestore's limits and a
    // failure part-way can be resumed by running it again (spec §11).
    while (true) {
      final batchDocs = await _guard(
        'deleteAll.read',
        () => _collection(uid).limit(200).get(),
      );
      if (batchDocs.docs.isEmpty) return;

      final batch = _firestore.batch();
      for (final doc in batchDocs.docs) {
        batch.delete(doc.reference);
      }
      await _guard('deleteAll.commit', batch.commit);
    }
  }

  /// Builds the document, encrypting the note and the custom tag names.
  ///
  /// Both go inside the single `note` blob the Firestore rules allow. The blob
  /// is opaque to the rules and to the project owner, so putting the custom tag
  /// names in it is what makes spec §11's claim true — the owner can read the
  /// preset tags and nothing else.
  Future<Map<String, Object?>> _toFirestore({
    required String uid,
    required String id,
    required CheckInDraft draft,
    required DateTime at,
    required String localDate,
    bool keepCreatedAt = false,
  }) async {
    final note = draft.note?.trim();
    final hasPrivate =
        (note != null && note.isNotEmpty) || draft.customTags.isNotEmpty;

    EncryptedBlob? blob;
    if (hasPrivate) {
      final key = await _keys.requireKey();
      blob = await _crypto.encryptJson(
        payload: {
          if (note != null && note.isNotEmpty) 'note': note,
          if (draft.customTags.isNotEmpty) 'customTags': draft.customTags,
        },
        key: key,
        documentPath: documentPath(uid, id),
      );
    }

    return <String, Object?>{
      'at': Timestamp.fromDate(at),
      'localDate': localDate,
      'tz': at.timeZoneName,
      'mood': draft.mood.key,
      if (draft.stress != null) 'stress': draft.stress,
      if (draft.sleepHours != null) 'sleepHours': draft.sleepHours,
      if (draft.tags.isNotEmpty) 'tags': draft.tags,
      if (blob != null) 'note': blob.toMap(),
      if (!keepCreatedAt) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Future<List<CheckIn>> _decodeAll(
    String uid,
    QuerySnapshot<Map<String, dynamic>> snapshot, {
    required bool newestFirst,
  }) async {
    final out = <CheckIn>[];
    for (final doc in snapshot.docs) {
      out.add(await _fromFirestore(uid, doc.id, doc.data()));
    }
    out.sort(
      (a, b) => newestFirst ? b.at.compareTo(a.at) : a.at.compareTo(b.at),
    );
    return out;
  }

  Future<CheckIn> _fromFirestore(
    String uid,
    String id,
    Map<String, dynamic> data,
  ) async {
    String? note;
    var customTags = const <String>[];

    final blob = EncryptedBlob.tryFromMap(
      (data['note'] as Map<Object?, Object?>?)?.cast<String, Object?>(),
    );
    if (blob != null) {
      // A note that cannot be opened on this phone is not an error the user
      // needs to see here: it means this device does not hold the key, which
      // the Home screen and Settings already say plainly. The mood, stress and
      // sleep are readable either way, so the entry is still shown.
      try {
        final key = await _keys.requireKey();
        final payload = await _crypto.decryptJson(
          blob: blob,
          key: key,
          documentPath: documentPath(uid, id),
        );
        note = payload['note'] as String?;
        customTags = [
          for (final tag
              in (payload['customTags'] as List<Object?>? ?? const []))
            if (tag is String) tag,
        ];
      } on Failure catch (failure) {
        Log.failure('checkin.decrypt', failure.kind.name);
      }
    }

    return CheckIn(
      id: id,
      at: (data['at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      localDate: data['localDate'] as String? ?? '',
      tz: data['tz'] as String? ?? '',
      mood: Mood.fromKey(data['mood'] as String? ?? Mood.meh.key),
      stress: data['stress'] as int?,
      sleepHours: (data['sleepHours'] as num?)?.toDouble(),
      tags: [
        for (final tag in (data['tags'] as List<Object?>? ?? const []))
          if (tag is String) tag,
      ],
      note: note,
      customTags: customTags,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Starts a write and does not wait for the server.
  ///
  /// See the class comment: waiting would break offline check-ins. The future
  /// is still watched, so a refusal is logged by code — never with the path,
  /// which contains the uid.
  void _fireAndForget(String where, Future<void> write) {
    unawaited(
      write.catchError((Object error) {
        if (error is FirebaseException) {
          Log.failure('checkin.$where', error.code);
        } else {
          Log.failure('checkin.$where', 'unexpected');
        }
      }),
    );
  }

  Future<T> _guard<T>(String where, Future<T> Function() body) async {
    try {
      return await body();
    } on FirebaseException catch (error) {
      Log.failure('checkin.$where', error.code);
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

/// An in-memory store, for demo mode and tests.
///
/// It encrypts nothing, because there is nowhere to send it: the point of the
/// fake is that it behaves like the real one from the feature's side — same
/// streams, same ordering, same "a write appears immediately".
class FakeCheckInRepository implements CheckInRepository {
  FakeCheckInRepository({List<CheckIn>? seed, AppClock? clock})
    : _clock = clock ?? SystemClock() {
    for (final checkIn in seed ?? const <CheckIn>[]) {
      _byId[checkIn.id] = checkIn;
    }
  }

  final AppClock _clock;
  final Map<String, CheckIn> _byId = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _nextId = 0;

  Future<void> dispose() => _changes.close();

  List<CheckIn> get all => _byId.values.toList();

  @override
  Stream<List<CheckIn>> watchDay(String uid, String localDate) {
    return _emit(
      () =>
          _byId.values.where((c) => c.localDate == localDate).toList()
            ..sort((a, b) => b.at.compareTo(a.at)),
    );
  }

  @override
  Stream<List<CheckIn>> watchRange(
    String uid,
    String fromLocalDate,
    String toLocalDate,
  ) {
    return _emit(
      () =>
          _byId.values
              .where(
                (c) =>
                    c.localDate.compareTo(fromLocalDate) >= 0 &&
                    c.localDate.compareTo(toLocalDate) <= 0,
              )
              .toList()
            ..sort((a, b) => a.at.compareTo(b.at)),
    );
  }

  Stream<List<CheckIn>> _emit(List<CheckIn> Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  @override
  Future<String> add(String uid, CheckInDraft draft) async {
    final now = _clock.now();
    final id = 'demo-${_nextId++}';
    _byId[id] = CheckIn(
      id: id,
      at: now,
      localDate: _clock.localDate(now),
      tz: now.timeZoneName,
      mood: draft.mood,
      stress: draft.stress,
      sleepHours: draft.sleepHours,
      tags: draft.tags,
      note: draft.note,
      customTags: draft.customTags,
      createdAt: now,
      updatedAt: now,
    );
    _notify();
    return id;
  }

  @override
  Future<void> update(String uid, String id, CheckInDraft draft) async {
    final existing = _byId[id];
    if (existing == null) return;
    _byId[id] = existing.copyWith(
      mood: draft.mood,
      stress: draft.stress,
      sleepHours: draft.sleepHours,
      tags: draft.tags,
      note: draft.note,
      customTags: draft.customTags,
      updatedAt: _clock.now(),
      clearStress: draft.stress == null,
      clearSleep: draft.sleepHours == null,
      clearNote: draft.note == null || draft.note!.trim().isEmpty,
    );
    _notify();
  }

  @override
  Future<void> delete(String uid, String id) async {
    _byId.remove(id);
    _notify();
  }

  @override
  Future<void> deleteAll(String uid) async {
    _byId.clear();
    _notify();
  }

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }
}

/// Demo mode's seeded history, built from [DemoSeed].
FakeCheckInRepository buildDemoCheckInRepository(AppClock clock) {
  final seeded = DemoSeed(clock).checkIns();
  final now = clock.now();

  return FakeCheckInRepository(
    clock: clock,
    seed: [
      for (final (index, entry) in seeded.indexed)
        CheckIn(
          id: 'seed-$index',
          // Mid-evening, so the entry sits believably inside its own day.
          at: DateTime.parse('${entry.localDate} 19:30:00'),
          localDate: entry.localDate,
          tz: now.timeZoneName,
          mood: entry.mood,
          stress: entry.stress,
          sleepHours: entry.sleepHours,
          tags: entry.tags,
          note: entry.note,
        ),
    ],
  );
}

final checkInRepositoryProvider = Provider<CheckInRepository>((ref) {
  final clock = ref.watch(appClockProvider);

  if (AppConfig.env.isDemo) {
    final fake = buildDemoCheckInRepository(clock);
    ref.onDispose(fake.dispose);
    return fake;
  }

  return FirestoreCheckInRepository(
    firestore: ref.watch(firestoreProvider),
    keys: ref.watch(keyManagerProvider),
    crypto: ref.watch(appCryptoProvider),
    clock: clock,
  );
});
