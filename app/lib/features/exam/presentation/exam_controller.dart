import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/local/local_prefs.dart';
import '../../../core/time/app_clock.dart';
import '../../home/presentation/home_controller.dart';
import '../data/exam_repository.dart';
import '../domain/exam.dart';
import '../domain/exam_mode.dart';

/// Every exam and deadline, soonest first.
final examsProvider = StreamProvider<List<Exam>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream<List<Exam>>.value(const []);
  return ref.watch(examRepositoryProvider).watch(uid);
});

/// The by-hand switch. Kept on the phone: it is about this phone's reminders.
class ExamModeOverride extends Notifier<String?> {
  @override
  String? build() {
    unawaited(_load());
    return null;
  }

  Future<void> _load() async {
    final stored = await ref
        .read(localPrefsProvider)
        .getString(PrefKeys.examMode);
    if (ref.mounted && stored != null) state = stored;
  }

  void set({required bool on, required List<Exam> upcoming}) {
    final value = on ? ExamMode.overrideOn : ExamMode.overrideOff(upcoming);
    state = value;
    unawaited(ref.read(localPrefsProvider).setString(PrefKeys.examMode, value));
  }
}

final examModeOverrideProvider = NotifierProvider<ExamModeOverride, String?>(
  ExamModeOverride.new,
);

final examModeProvider = Provider<ExamMode>((ref) {
  return ExamMode.from(
    exams: ref.watch(examsProvider).value ?? const [],
    now: ref.watch(appClockProvider).now(),
    override: ref.watch(examModeOverrideProvider),
  );
});
