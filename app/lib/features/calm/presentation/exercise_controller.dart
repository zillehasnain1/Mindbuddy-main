import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/app_clock.dart';
import '../../home/presentation/home_controller.dart';
import '../data/exercise_repository.dart';

/// Records a finished exercise and, if the user answers, whether it helped
/// (spec §7.7).
///
/// Signed out or offline this quietly does nothing rather than failing: the
/// exercise itself is the point and it works either way.
class ExerciseRecorder extends Notifier<String?> {
  @override
  String? build() => null;

  /// Call when an exercise finishes. Keeps the new document's id so a later
  /// "did that help?" can be attached to it.
  Future<void> record({required String exercise, required int seconds}) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) {
      state = null;
      return;
    }

    state = await ref
        .read(exerciseRepositoryProvider)
        .record(
          uid,
          CompletedExercise(
            exercise: exercise,
            at: ref.read(appClockProvider).now(),
            seconds: seconds,
          ),
        );
  }

  Future<void> setHelped(ExerciseHelped helped) async {
    final uid = ref.read(currentUidProvider);
    final id = state;
    if (uid == null || id == null) return;
    await ref.read(exerciseRepositoryProvider).setHelped(uid, id, helped);
  }

  void reset() => state = null;
}

final exerciseRecorderProvider = NotifierProvider<ExerciseRecorder, String?>(
  ExerciseRecorder.new,
);
