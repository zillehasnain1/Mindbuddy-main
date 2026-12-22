import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/env.dart';
import '../../../core/errors/failures.dart';
import '../../../core/logging.dart';
import '../../../core/time/app_clock.dart';
import '../../profile/data/profile_repository.dart';
import '../domain/exam.dart';

/// Reads and writes `users/{uid}/exams` (spec §7.9, §11).
abstract interface class ExamRepository {
  /// Every exam, soonest first, past ones included.
  Stream<List<Exam>> watch(String uid);

  Future<void> add(
    String uid, {
    required String title,
    required DateTime at,
    required ExamType type,
  });

  Future<void> update(String uid, Exam exam);

  Future<void> delete(String uid, String id);

  /// Part of account deletion (spec §11).
  Future<void> deleteAll(String uid);
}

class FirestoreExamRepository implements ExamRepository {
  FirestoreExamRepository({required FirebaseFirestore firestore})
    : this._(firestore);

  FirestoreExamRepository._(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('exams');

  @override
  Stream<List<Exam>> watch(String uid) {
    return _collection(uid).orderBy('at').limit(200).snapshots().map((page) {
      final out = <Exam>[];
      for (final doc in page.docs) {
        final data = doc.data();
        final title = data['title'];
        final at = data['at'];
        if (title is! String || at is! Timestamp) continue;
        out.add(
          Exam(
            id: doc.id,
            title: title,
            at: at.toDate(),
            type: ExamType.fromKey(data['type'] as String?),
            createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
          ),
        );
      }
      return out;
    });
  }

  // Not awaited, like every other write here: set() only completes once the
  // server has it, and an exam added with no signal is already saved.
  @override
  Future<void> add(
    String uid, {
    required String title,
    required DateTime at,
    required ExamType type,
  }) async {
    unawaited(
      _collection(uid)
          .add({
            'title': title,
            'at': Timestamp.fromDate(at),
            'type': type.name,
            'createdAt': FieldValue.serverTimestamp(),
          })
          .then<void>((_) {})
          .catchError((Object error) => _log('exam.add', error)),
    );
  }

  @override
  Future<void> update(String uid, Exam exam) async {
    unawaited(
      _collection(uid)
          .doc(exam.id)
          .set({
            'title': exam.title,
            'at': Timestamp.fromDate(exam.at),
            'type': exam.type.name,
          }, SetOptions(merge: true))
          .catchError((Object error) => _log('exam.update', error)),
    );
  }

  @override
  Future<void> delete(String uid, String id) async {
    unawaited(
      _collection(uid)
          .doc(id)
          .delete()
          .catchError((Object e) => _log('exam.delete', e)),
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
      Log.failure('exam.deleteAll', error.code);
      throw Failure(FailureKind.unexpected, debugHint: error.code);
    }
  }

  static void _log(String where, Object error) => Log.failure(
    where,
    error is FirebaseException ? error.code : 'unexpected',
  );
}

/// In-memory exams, for demo mode and tests.
class FakeExamRepository implements ExamRepository {
  FakeExamRepository([List<Exam> seed = const []])
    : _exams = {for (final exam in seed) exam.id: exam};

  final Map<String, Exam> _exams;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _next = 0;

  Future<void> dispose() => _changes.close();

  List<Exam> _read() =>
      _exams.values.toList()..sort((a, b) => a.at.compareTo(b.at));

  @override
  Stream<List<Exam>> watch(String uid) async* {
    yield _read();
    yield* _changes.stream.map((_) => _read());
  }

  @override
  Future<void> add(
    String uid, {
    required String title,
    required DateTime at,
    required ExamType type,
  }) async {
    final id = 'exam-${_next++}';
    _exams[id] = Exam(id: id, title: title, at: at, type: type);
    _notify();
  }

  @override
  Future<void> update(String uid, Exam exam) async {
    _exams[exam.id] = exam;
    _notify();
  }

  @override
  Future<void> delete(String uid, String id) async {
    _exams.remove(id);
    _notify();
  }

  @override
  Future<void> deleteAll(String uid) async {
    _exams.clear();
    _notify();
  }

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }
}

final examRepositoryProvider = Provider<ExamRepository>((ref) {
  if (AppConfig.env.isDemo) {
    final now = ref.watch(appClockProvider).now();
    DateTime inDays(int days, int hour) =>
        DateTime(now.year, now.month, now.day + days, hour);

    final fake = FakeExamRepository([
      Exam(
        id: 'exam-seed-1',
        title: 'Data Structures final',
        at: inDays(5, 9),
        type: ExamType.exam,
      ),
      Exam(
        id: 'exam-seed-2',
        title: 'Software project demo',
        at: inDays(9, 11),
        type: ExamType.presentation,
      ),
    ]);
    ref.onDispose(fake.dispose);
    return fake;
  }
  return FirestoreExamRepository(firestore: ref.watch(firestoreProvider));
});
