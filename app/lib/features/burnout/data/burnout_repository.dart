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
import '../../../core/theme/theme_providers.dart';
import '../../../core/time/app_clock.dart';
import '../../profile/data/profile_repository.dart';
import '../domain/burnout_questionnaire.dart';
import '../domain/burnout_record.dart';
import '../domain/burnout_score.dart';

/// Loads the instrument from `assets/content/cbi_s.json` (spec §9).
abstract interface class BurnoutQuestionnaireRepository {
  Future<BurnoutQuestionnaire> load({required String language});
}

class AssetBurnoutQuestionnaireRepository
    implements BurnoutQuestionnaireRepository {
  const AssetBurnoutQuestionnaireRepository();

  @override
  Future<BurnoutQuestionnaire> load({required String language}) async {
    final raw = await rootBundle.loadString('assets/content/cbi_s.json');
    return parseQuestionnaire(
      jsonDecode(raw) as Map<String, dynamic>,
      language: language,
    );
  }
}

/// Parses the asset. Kept separate from the loader so the shape can be checked
/// without a bundle.
BurnoutQuestionnaire parseQuestionnaire(
  Map<String, dynamic> json, {
  required String language,
}) {
  String pick(Map<String, dynamic> node) {
    final wanted = node[language];
    if (wanted is String && wanted.isNotEmpty) return wanted;
    final english = node['en'];
    return english is String ? english : '';
  }

  final reversed = <int>{
    for (final number in (json['reversedItems'] as List<dynamic>? ?? const []))
      if (number is int) number,
  };

  final items = <BurnoutItem>[];
  for (final entry in (json['items'] as List<dynamic>? ?? const [])) {
    if (entry is! Map<String, dynamic>) continue;
    final number = entry['number'];
    final scale = BurnoutScale.tryFromKey('${entry['scale']}');
    final text = pick(entry);
    if (number is! int || scale == null || text.isEmpty) continue;

    items.add(
      BurnoutItem(
        number: number,
        scale: scale,
        text: text,
        // Either the item says so or the instrument's list does. Spec §9 names
        // item 10; honouring both means a corrected asset cannot silently drop
        // the reversal.
        reversed: entry['reversed'] == true || reversed.contains(number),
      ),
    );
  }
  items.sort((a, b) => a.number.compareTo(b.number));

  final steps = <BurnoutScale, List<BurnoutStep>>{};
  final rawSteps = json['steps'];
  if (rawSteps is Map<String, dynamic>) {
    for (final entry in rawSteps.entries) {
      final scale = BurnoutScale.tryFromKey(entry.key);
      if (scale == null || entry.value is! List) continue;
      steps[scale] = [
        for (final step in entry.value as List<dynamic>)
          if (step is Map<String, dynamic> && step['id'] is String)
            BurnoutStep(id: step['id'] as String, text: pick(step)),
      ];
    }
  }

  final version = json['instrumentVersion'];

  return BurnoutQuestionnaire(
    instrumentVersion: version is int ? version : 1,
    source: json['source'] as String? ?? '',
    // Absent means not verified. Never the other way round.
    wordingVerified: json['wordingVerified'] == true,
    wordingNote: json['wordingNote'] as String? ?? '',
    items: items,
    steps: steps,
    language: language,
  );
}

/// Reads and writes `users/{uid}/burnout` (spec §7.8, §11).
abstract interface class BurnoutRepository {
  /// Completed checks, newest first.
  Stream<List<BurnoutRecord>> watch(String uid, {int limit = 50});

  Future<BurnoutRecord?> read(String uid, String id);

  /// Saves a finished check and returns its id.
  Future<String> add(String uid, BurnoutRecord record);

  /// Part of account deletion (spec §11).
  Future<void> deleteAll(String uid);
}

class FirestoreBurnoutRepository implements BurnoutRepository {
  FirestoreBurnoutRepository({
    required FirebaseFirestore firestore,
    required KeyManager keys,
    required AppCrypto crypto,
  }) : this._(firestore, keys, crypto);

  FirestoreBurnoutRepository._(this._firestore, this._keys, this._crypto);

  final FirebaseFirestore _firestore;
  final KeyManager _keys;
  final AppCrypto _crypto;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('burnout');

  static String documentPath(String uid, String id) => 'users/$uid/burnout/$id';

  @override
  Stream<List<BurnoutRecord>> watch(String uid, {int limit = 50}) {
    return _collection(uid)
        .orderBy('completedAt', descending: true)
        .limit(limit)
        .snapshots()
        .asyncMap((snapshot) async {
          final out = <BurnoutRecord>[];
          for (final doc in snapshot.docs) {
            final record = await _decode(uid, doc.id, doc.data());
            if (record != null) out.add(record);
          }
          return out;
        });
  }

  @override
  Future<BurnoutRecord?> read(String uid, String id) async {
    final doc = await _collection(uid).doc(id).get();
    final data = doc.data();
    if (data == null) return null;
    return _decode(uid, id, data);
  }

  @override
  Future<String> add(String uid, BurnoutRecord record) async {
    // The id first: the document path is the encryption's associated data.
    final document = _collection(uid).doc();
    final key = await _keys.requireKey();
    final blob = await _crypto.encryptJson(
      payload: record.toPayload(),
      key: key,
      documentPath: documentPath(uid, document.id),
    );

    // Not awaited: Firestore's set() only completes once the write reaches the
    // server, so awaiting it would leave the result screen waiting forever on
    // a plane. The write is queued and the local cache already has it.
    unawaited(
      document
          .set({
            'completedAt': Timestamp.fromDate(record.completedAt),
            'payload': blob.toMap(),
          })
          .catchError((Object error) {
            Log.failure(
              'burnout.add',
              error is FirebaseException ? error.code : 'unexpected',
            );
          }),
    );
    return document.id;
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

  Future<BurnoutRecord?> _decode(
    String uid,
    String id,
    Map<String, dynamic> data,
  ) async {
    final blob = EncryptedBlob.tryFromMap(
      (data['payload'] as Map<Object?, Object?>?)?.cast<String, Object?>(),
    );
    final completedAt = (data['completedAt'] as Timestamp?)?.toDate();
    if (blob == null || completedAt == null) return null;

    try {
      final key = await _keys.requireKey();
      final payload = await _crypto.decryptJson(
        blob: blob,
        key: key,
        documentPath: documentPath(uid, id),
      );
      return BurnoutRecord.tryFromPayload(
        id: id,
        completedAt: completedAt,
        payload: payload,
      );
    } on Failure {
      // Written with another key. The history screen shows what it can read.
      Log.failure('burnout.decrypt', 'unreadable');
      return null;
    }
  }
}

/// In-memory checks, for demo mode and tests.
class FakeBurnoutRepository implements BurnoutRepository {
  FakeBurnoutRepository([List<BurnoutRecord>? seed]) {
    for (final record in seed ?? const <BurnoutRecord>[]) {
      _records[record.id] = record;
    }
  }

  final Map<String, BurnoutRecord> _records = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _next = 0;

  Future<void> dispose() => _changes.close();

  List<BurnoutRecord> _read() =>
      _records.values.toList()
        ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

  @override
  Stream<List<BurnoutRecord>> watch(String uid, {int limit = 50}) async* {
    yield _read();
    yield* _changes.stream.map((_) => _read());
  }

  @override
  Future<BurnoutRecord?> read(String uid, String id) async => _records[id];

  @override
  Future<String> add(String uid, BurnoutRecord record) async {
    final id = 'burnout-${_next++}';
    _records[id] = BurnoutRecord(
      id: id,
      completedAt: record.completedAt,
      answers: record.answers,
      result: record.result,
    );
    if (!_changes.isClosed) _changes.add(null);
    return id;
  }

  @override
  Future<void> deleteAll(String uid) async {
    _records.clear();
    if (!_changes.isClosed) _changes.add(null);
  }
}

final burnoutQuestionnaireRepositoryProvider =
    Provider<BurnoutQuestionnaireRepository>(
      (ref) => const AssetBurnoutQuestionnaireRepository(),
    );

/// The instrument in the app's current language, falling back to English.
final burnoutQuestionnaireProvider = FutureProvider<BurnoutQuestionnaire>((
  ref,
) {
  final locale = ref.watch(localeProvider);
  final language = locale?.languageCode == 'ur' ? 'ur' : 'en';
  return ref
      .watch(burnoutQuestionnaireRepositoryProvider)
      .load(language: language);
});

final burnoutRepositoryProvider = Provider<BurnoutRepository>((ref) {
  if (AppEnv.current == AppEnv.demo) {
    final clock = ref.watch(appClockProvider);
    final fake = FakeBurnoutRepository([
      // One earlier result, so "previous result" and the history have
      // something to show in demo mode (spec §7.8).
      BurnoutRecord(
        id: 'burnout-demo',
        completedAt: clock.now().subtract(const Duration(days: 34)),
        answers: const {},
        result: const BurnoutResult(
          scales: [
            BurnoutScaleScore(scale: BurnoutScale.personal, score: 62.5),
            BurnoutScaleScore(scale: BurnoutScale.studies, score: 71.4),
            BurnoutScaleScore(scale: BurnoutScale.classmates, score: 41.7),
            BurnoutScaleScore(scale: BurnoutScale.teachers, score: 54.2),
          ],
          overall: 58,
          instrumentVersion: 1,
        ),
      ),
    ]);
    ref.onDispose(fake.dispose);
    return fake;
  }

  return FirestoreBurnoutRepository(
    firestore: ref.watch(firestoreProvider),
    keys: ref.watch(keyManagerProvider),
    crypto: ref.watch(appCryptoProvider),
  );
});
