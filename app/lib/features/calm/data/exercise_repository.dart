import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/env.dart';
import '../../../core/logging.dart';
import '../../profile/data/profile_repository.dart';

/// Whether a finished exercise helped (spec §7.7).
enum ExerciseHelped {
  yes,
  aBit,
  no;

  /// Stored as a bool or left out: spec §11's `exercises` document has
  /// `helped?` as an optional boolean, and the rules enforce that. "A bit" is
  /// therefore stored as true — the three-way answer is for the user's sake,
  /// and inventing a field the rules reject would simply fail to write.
  bool get asBool => this != ExerciseHelped.no;
}

/// One completed exercise, as stored in `users/{uid}/exercises/{id}`
/// (spec §11).
///
/// There is nothing private in here: an exercise id, a timestamp, a duration
/// and an optional "did that help". It is stored in the clear, like mood, and
/// the privacy screen says so.
class CompletedExercise {
  const CompletedExercise({
    required this.exercise,
    required this.at,
    required this.seconds,
    this.helped,
  });

  final String exercise;
  final DateTime at;
  final int seconds;
  final ExerciseHelped? helped;
}

abstract interface class ExerciseRepository {
  /// Records a finished exercise and returns its id, so the "did that help?"
  /// answer can be attached afterwards.
  Future<String?> record(String uid, CompletedExercise exercise);

  Future<void> setHelped(String uid, String id, ExerciseHelped helped);

  /// How many exercises were finished in the last [days] days, for the Calm
  /// Corner's quiet "you have done this before" line.
  Future<int> countSince(String uid, int days);

  /// Part of account deletion (spec §11).
  Future<void> deleteAll(String uid);
}

class FirestoreExerciseRepository implements ExerciseRepository {
  FirestoreExerciseRepository({required FirebaseFirestore firestore})
    : this._(firestore);

  FirestoreExerciseRepository._(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('exercises');

  @override
  Future<String?> record(String uid, CompletedExercise exercise) async {
    final document = _collection(uid).doc();

    // Not awaited: breathing must work with no signal (spec §7.7), and
    // Firestore's set() only completes once the write reaches the server.
    unawaited(
      document
          .set({
            'exercise': exercise.exercise,
            'at': Timestamp.fromDate(exercise.at),
            'seconds': exercise.seconds,
            if (exercise.helped != null) 'helped': exercise.helped!.asBool,
          })
          .catchError((Object error) {
            Log.failure(
              'exercise.record',
              error is FirebaseException ? error.code : 'unexpected',
            );
          }),
    );
    return document.id;
  }

  @override
  Future<void> setHelped(String uid, String id, ExerciseHelped helped) async {
    unawaited(
      _collection(uid)
          .doc(id)
          .set({'helped': helped.asBool}, SetOptions(merge: true))
          .catchError((Object error) {
            Log.failure(
              'exercise.setHelped',
              error is FirebaseException ? error.code : 'unexpected',
            );
          }),
    );
  }

  @override
  Future<int> countSince(String uid, int days) async {
    try {
      final from = DateTime.now().subtract(Duration(days: days));
      final page = await _collection(uid)
          .where('at', isGreaterThan: Timestamp.fromDate(from))
          .limit(200)
          .get();
      return page.docs.length;
    } on FirebaseException catch (error) {
      Log.failure('exercise.count', error.code);
      return 0;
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
}

/// In-memory, for demo mode and tests.
class FakeExerciseRepository implements ExerciseRepository {
  final Map<String, CompletedExercise> _done = {};
  int _next = 0;

  @override
  Future<String?> record(String uid, CompletedExercise exercise) async {
    final id = 'exercise-${_next++}';
    _done[id] = exercise;
    return id;
  }

  @override
  Future<void> setHelped(String uid, String id, ExerciseHelped helped) async {
    final existing = _done[id];
    if (existing == null) return;
    _done[id] = CompletedExercise(
      exercise: existing.exercise,
      at: existing.at,
      seconds: existing.seconds,
      helped: helped,
    );
  }

  @override
  Future<int> countSince(String uid, int days) async {
    final from = DateTime.now().subtract(Duration(days: days));
    return _done.values.where((e) => e.at.isAfter(from)).length;
  }

  @override
  Future<void> deleteAll(String uid) async => _done.clear();
}

final exerciseRepositoryProvider = Provider<ExerciseRepository>((ref) {
  if (AppEnv.current == AppEnv.demo) return FakeExerciseRepository();
  return FirestoreExerciseRepository(firestore: ref.watch(firestoreProvider));
});
