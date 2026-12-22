import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/app_crypto.dart';
import '../../../core/crypto/encrypted_blob.dart';
import '../../../core/crypto/key_store.dart';
import '../../../core/env.dart';
import '../../../core/errors/failures.dart';
import '../../../core/logging.dart';
import '../../../core/theme/mood.dart';
import '../../../core/time/app_clock.dart';
import '../../profile/data/profile_repository.dart';
import '../domain/journal_entry.dart';

/// Reads and writes `users/{uid}/journal` (spec §7.5, §11).
abstract interface class JournalRepository {
  /// Every entry, newest first. Decrypted on the phone as it arrives.
  Stream<List<JournalEntry>> watch(String uid, {int limit = 500});

  Future<JournalEntry?> read(String uid, String id);

  /// Creates an entry and returns its id.
  Future<String> add(String uid, JournalEntry entry);

  Future<void> update(String uid, JournalEntry entry);

  Future<void> delete(String uid, String id);

  /// Part of account deletion (spec §11).
  Future<void> deleteAll(String uid);
}

class FirestoreJournalRepository implements JournalRepository {
  FirestoreJournalRepository({
    required FirebaseFirestore firestore,
    required KeyManager keys,
    required AppCrypto crypto,
  }) : this._(firestore, keys, crypto);

  FirestoreJournalRepository._(this._firestore, this._keys, this._crypto);

  final FirebaseFirestore _firestore;
  final KeyManager _keys;
  final AppCrypto _crypto;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('journal');

  static String documentPath(String uid, String id) => 'users/$uid/journal/$id';

  @override
  Stream<List<JournalEntry>> watch(String uid, {int limit = 500}) {
    return _collection(uid)
        .orderBy('localDate', descending: true)
        .limit(limit)
        .snapshots()
        .asyncMap((snapshot) async {
          final out = <JournalEntry>[];
          var unreadable = 0;

          for (final doc in snapshot.docs) {
            final entry = await _decode(uid, doc.id, doc.data());
            if (entry == null) {
              unreadable++;
              continue;
            }
            out.add(entry);
          }

          if (unreadable > 0) {
            // Entries written with a different key — a recovery code from
            // another account, most likely. The list says so rather than
            // silently showing fewer entries; see JournalState.unreadable.
            Log.failure('journal.decrypt', 'unreadable_$unreadable');
          }

          out.sort((a, b) {
            final byDate = b.localDate.compareTo(a.localDate);
            if (byDate != 0) return byDate;
            return (b.updatedAt ?? DateTime(2000)).compareTo(
              a.updatedAt ?? DateTime(2000),
            );
          });
          return out;
        });
  }

  @override
  Future<JournalEntry?> read(String uid, String id) async {
    final doc = await _collection(uid).doc(id).get();
    final data = doc.data();
    if (data == null) return null;
    return _decode(uid, id, data);
  }

  @override
  Future<String> add(String uid, JournalEntry entry) async {
    // The id first: the document path is the encryption's associated data.
    final document = _collection(uid).doc();
    final data = await _encode(uid, document.id, entry);

    unawaited(
      document
          .set({...data, 'createdAt': FieldValue.serverTimestamp()})
          .catchError((Object error) {
            Log.failure(
              'journal.add',
              error is FirebaseException ? error.code : 'unexpected',
            );
          }),
    );
    return document.id;
  }

  @override
  Future<void> update(String uid, JournalEntry entry) async {
    final data = await _encode(uid, entry.id, entry);
    unawaited(
      _collection(uid)
          .doc(entry.id)
          .set(data, SetOptions(merge: true))
          .catchError((Object error) {
            Log.failure(
              'journal.update',
              error is FirebaseException ? error.code : 'unexpected',
            );
          }),
    );
  }

  @override
  Future<void> delete(String uid, String id) async {
    try {
      await _collection(uid).doc(id).delete();
    } on FirebaseException catch (error) {
      Log.failure('journal.delete', error.code);
      throw Failure(FailureKind.unexpected, debugHint: error.code);
    }
  }

  @override
  Future<void> deleteAll(String uid) async {
    while (true) {
      final page = await _collection(uid).limit(200).get();
      if (page.docs.isEmpty) return;

      final batch = _firestore.batch();
      for (final doc in page.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  Future<Map<String, Object?>> _encode(
    String uid,
    String id,
    JournalEntry entry,
  ) async {
    final key = await _keys.requireKey();
    final blob = await _crypto.encryptJson(
      payload: entry.toPayload(),
      key: key,
      documentPath: documentPath(uid, id),
    );

    return {
      'localDate': entry.localDate,
      'payload': blob.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Future<JournalEntry?> _decode(
    String uid,
    String id,
    Map<String, dynamic> data,
  ) async {
    final blob = EncryptedBlob.tryFromMap(
      (data['payload'] as Map<Object?, Object?>?)?.cast<String, Object?>(),
    );
    if (blob == null) return null;

    try {
      final key = await _keys.requireKey();
      final payload = await _crypto.decryptJson(
        blob: blob,
        key: key,
        documentPath: documentPath(uid, id),
      );
      return JournalEntry.fromPayload(
        id: id,
        localDate: data['localDate'] as String? ?? '',
        payload: payload,
        createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
        updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      );
    } on Failure {
      return null;
    }
  }
}

/// In-memory journal, for demo mode and tests.
class FakeJournalRepository implements JournalRepository {
  FakeJournalRepository([List<JournalEntry>? seed]) {
    for (final entry in seed ?? const <JournalEntry>[]) {
      _entries[entry.id] = entry;
    }
  }

  final Map<String, JournalEntry> _entries = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _next = 0;

  Future<void> dispose() => _changes.close();

  List<JournalEntry> _read() =>
      _entries.values.toList()
        ..sort((a, b) => b.localDate.compareTo(a.localDate));

  @override
  Stream<List<JournalEntry>> watch(String uid, {int limit = 500}) async* {
    yield _read();
    yield* _changes.stream.map((_) => _read());
  }

  @override
  Future<JournalEntry?> read(String uid, String id) async => _entries[id];

  @override
  Future<String> add(String uid, JournalEntry entry) async {
    final id = 'journal-${_next++}';
    _entries[id] = entry.copyWith()._withId(id);
    _notify();
    return id;
  }

  @override
  Future<void> update(String uid, JournalEntry entry) async {
    _entries[entry.id] = entry;
    _notify();
  }

  @override
  Future<void> delete(String uid, String id) async {
    _entries.remove(id);
    _notify();
  }

  @override
  Future<void> deleteAll(String uid) async {
    _entries.clear();
    _notify();
  }

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }
}

extension on JournalEntry {
  /// The fake assigns ids the way Firestore does, after the object exists.
  JournalEntry _withId(String id) => JournalEntry(
    id: id,
    localDate: localDate,
    text: text,
    title: title,
    mood: mood,
    tags: tags,
    promptId: promptId,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

/// Reads the bundled prompt list (spec §7.5).
abstract interface class JournalPromptRepository {
  Future<List<JournalPrompt>> load();
}

class AssetJournalPromptRepository implements JournalPromptRepository {
  const AssetJournalPromptRepository();

  @override
  Future<List<JournalPrompt>> load() async {
    final raw = await rootBundle.loadString(
      'assets/content/journal_prompts.json',
    );
    final json = jsonDecode(raw) as Map<String, dynamic>;

    return [
      for (final item in (json['prompts'] as List<dynamic>? ?? const []))
        if (item is Map<String, dynamic> &&
            item['id'] is String &&
            item['text'] is String)
          JournalPrompt(
            id: item['id'] as String,
            text: item['text'] as String,
            moods: {
              for (final key in (item['moods'] as List<dynamic>? ?? const []))
                if (key is String) Mood.fromKey(key),
            },
          ),
    ];
  }
}

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  if (AppConfig.env.isDemo) {
    final clock = ref.watch(appClockProvider);
    final today = clock.now();
    final fake = FakeJournalRepository([
      JournalEntry(
        id: 'journal-seed-1',
        localDate: clock.localDate(today.subtract(const Duration(days: 2))),
        title: 'Library, 9pm',
        text:
            'Third day in a row in the same corner seat. The work is getting '
            'done but I have barely spoken to anyone since Monday. Going to '
            'message Ayesha tomorrow and see if she wants to study together.',
        mood: Mood.meh,
        tags: ['assignments', 'friends'],
      ),
      JournalEntry(
        id: 'journal-seed-2',
        localDate: clock.localDate(today.subtract(const Duration(days: 6))),
        text:
            'Presentation went fine. I was sure I would freeze and I did not. '
            'Worth remembering next time I am certain something will go badly.',
        mood: Mood.great,
        tags: ['classes'],
        promptId: 'jp-great-credit',
      ),
    ]);
    ref.onDispose(fake.dispose);
    return fake;
  }

  return FirestoreJournalRepository(
    firestore: ref.watch(firestoreProvider),
    keys: ref.watch(keyManagerProvider),
    crypto: ref.watch(appCryptoProvider),
  );
});

final journalPromptRepositoryProvider = Provider<JournalPromptRepository>(
  (ref) => const AssetJournalPromptRepository(),
);

final journalPromptsProvider = FutureProvider<List<JournalPrompt>>(
  (ref) => ref.watch(journalPromptRepositoryProvider).load(),
);
