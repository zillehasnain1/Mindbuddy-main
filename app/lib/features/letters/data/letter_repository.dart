import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/app_crypto.dart';
import '../../../core/crypto/encrypted_blob.dart';
import '../../../core/crypto/key_store.dart';
import '../../../core/env.dart';
import '../../../core/errors/failures.dart';
import '../../../core/logging.dart';
import '../../../core/time/app_clock.dart';
import '../../profile/data/profile_repository.dart';
import '../domain/letter.dart';

/// Reads and writes `users/{uid}/letters` (spec §7.5, §11).
abstract interface class LetterRepository {
  /// Every letter, newest first. Decrypted on the phone as it arrives.
  Stream<List<Letter>> watch(String uid);

  Future<void> add(
    String uid, {
    required String text,
    required LetterRule rule,
    String? openOn,
  });

  Future<void> markOpened(String uid, String id, DateTime at);

  Future<void> delete(String uid, String id);

  /// Part of account deletion (spec §11).
  Future<void> deleteAll(String uid);
}

class FirestoreLetterRepository implements LetterRepository {
  FirestoreLetterRepository({
    required FirebaseFirestore firestore,
    required KeyManager keys,
    required AppCrypto crypto,
  }) : this._(firestore, keys, crypto);

  FirestoreLetterRepository._(this._firestore, this._keys, this._crypto);

  final FirebaseFirestore _firestore;
  final KeyManager _keys;
  final AppCrypto _crypto;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('letters');

  static String documentPath(String uid, String id) => 'users/$uid/letters/$id';

  @override
  Stream<List<Letter>> watch(String uid) {
    return _collection(uid)
        .orderBy('createdAt', descending: true)
        .limit(200)
        .snapshots()
        .asyncMap((snapshot) async {
          final out = <Letter>[];
          var unreadable = 0;
          for (final doc in snapshot.docs) {
            final letter = await _decode(uid, doc.id, doc.data());
            letter == null ? unreadable++ : out.add(letter);
          }
          if (unreadable > 0) {
            Log.failure('letter.decrypt', 'unreadable_$unreadable');
          }
          return out;
        });
  }

  @override
  Future<void> add(
    String uid, {
    required String text,
    required LetterRule rule,
    String? openOn,
  }) async {
    // The id first: the document path is the encryption's associated data.
    final document = _collection(uid).doc();
    final blob = await _crypto.encryptJson(
      payload: {'text': text},
      key: await _keys.requireKey(),
      documentPath: documentPath(uid, document.id),
    );

    unawaited(
      document
          .set({
            'openRule': rule.name,
            'openOn': ?openOn,
            'payload': blob.toMap(),
            'createdAt': FieldValue.serverTimestamp(),
          })
          .catchError((Object error) => _log('letter.add', error)),
    );
  }

  @override
  Future<void> markOpened(String uid, String id, DateTime at) async {
    unawaited(
      _collection(uid)
          .doc(id)
          .set({'openedAt': Timestamp.fromDate(at)}, SetOptions(merge: true))
          .catchError((Object error) => _log('letter.open', error)),
    );
  }

  @override
  Future<void> delete(String uid, String id) async {
    unawaited(
      _collection(uid)
          .doc(id)
          .delete()
          .catchError((Object e) => _log('letter.delete', e)),
    );
  }

  @override
  Future<void> deleteAll(String uid) async {
    try {
      while (true) {
        final page = await _collection(uid).limit(200).get();
        if (page.docs.isEmpty) return;

        final batch = _firestore.batch();
        for (final doc in page.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }
    } on FirebaseException catch (error) {
      Log.failure('letter.deleteAll', error.code);
      throw Failure(FailureKind.unexpected, debugHint: error.code);
    }
  }

  Future<Letter?> _decode(
    String uid,
    String id,
    Map<String, dynamic> data,
  ) async {
    final blob = EncryptedBlob.tryFromMap(
      (data['payload'] as Map<Object?, Object?>?)?.cast<String, Object?>(),
    );
    if (blob == null) return null;

    try {
      final payload = await _crypto.decryptJson(
        blob: blob,
        key: await _keys.requireKey(),
        documentPath: documentPath(uid, id),
      );
      return Letter(
        id: id,
        text: payload['text'] as String? ?? '',
        rule: data['openRule'] == LetterRule.hardDay.name
            ? LetterRule.hardDay
            : LetterRule.date,
        openOn: data['openOn'] as String?,
        openedAt: (data['openedAt'] as Timestamp?)?.toDate(),
        createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      );
    } on Failure {
      return null;
    }
  }

  static void _log(String where, Object error) => Log.failure(
    where,
    error is FirebaseException ? error.code : 'unexpected',
  );
}

/// In-memory letters, for demo mode and tests.
class FakeLetterRepository implements LetterRepository {
  FakeLetterRepository([List<Letter> seed = const []]) : _letters = [...seed];

  final List<Letter> _letters;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _next = 0;

  Future<void> dispose() => _changes.close();

  @override
  Stream<List<Letter>> watch(String uid) async* {
    yield [..._letters];
    yield* _changes.stream.map((_) => [..._letters]);
  }

  @override
  Future<void> add(
    String uid, {
    required String text,
    required LetterRule rule,
    String? openOn,
  }) async {
    _letters.insert(
      0,
      Letter(id: 'letter-${_next++}', text: text, rule: rule, openOn: openOn),
    );
    _notify();
  }

  @override
  Future<void> markOpened(String uid, String id, DateTime at) async {
    final index = _letters.indexWhere((letter) => letter.id == id);
    if (index < 0) return;
    final old = _letters[index];
    _letters[index] = Letter(
      id: old.id,
      text: old.text,
      rule: old.rule,
      openOn: old.openOn,
      createdAt: old.createdAt,
      openedAt: at,
    );
    _notify();
  }

  @override
  Future<void> delete(String uid, String id) async {
    _letters.removeWhere((letter) => letter.id == id);
    _notify();
  }

  @override
  Future<void> deleteAll(String uid) async {
    _letters.clear();
    _notify();
  }

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }
}

final letterRepositoryProvider = Provider<LetterRepository>((ref) {
  if (AppConfig.env.isDemo) {
    final now = ref.watch(appClockProvider).now();
    final fake = FakeLetterRepository([
      Letter(
        id: 'letter-seed-1',
        text:
            'You are reading this because today was hard. It was hard in '
            'October too, and you got through that week one lecture at a time. '
            'Eat something. Message Ayesha. It does not have to be fixed '
            'tonight.',
        rule: LetterRule.hardDay,
        createdAt: now.subtract(const Duration(days: 12)),
      ),
    ]);
    ref.onDispose(fake.dispose);
    return fake;
  }

  return FirestoreLetterRepository(
    firestore: ref.watch(firestoreProvider),
    keys: ref.watch(keyManagerProvider),
    crypto: ref.watch(appCryptoProvider),
  );
});
