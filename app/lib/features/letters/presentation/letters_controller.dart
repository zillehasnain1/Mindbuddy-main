import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/app_clock.dart';
import '../../home/presentation/home_controller.dart';
import '../data/letter_repository.dart';
import '../domain/letter.dart';

final lettersProvider = StreamProvider<List<Letter>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream<List<Letter>>.value(const []);
  return ref.watch(letterRepositoryProvider).watch(uid);
});

/// The letters that are ready to be offered right now (spec §7.5).
final waitingLettersProvider = Provider<List<Letter>>((ref) {
  final letters = ref.watch(lettersProvider).value ?? const <Letter>[];
  final today = ref.watch(appClockProvider).localDate();
  final mood = ref.watch(todayCheckInProvider)?.mood;
  return [
    for (final letter in letters)
      if (letter.isWaiting(today: today, mood: mood)) letter,
  ];
});
