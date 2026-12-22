// Adds, or removes, about five weeks of SAMPLE data on the signed-in account.
//
// Everything written here is invented. It is a separate entry point, so none of
// it is part of the real app. Entries go through the app's own repositories, so
// notes, journal text and burnout answers are encrypted as usual.
//
//   flutter run -t tool/sample_data.dart --dart-define=APP_ENV=prod
//   ... add --dart-define=SAMPLE=remove to take it all out again
//
// Sample entries are all dated before [_firstRealDay], the day the account was
// created, so removing them never touches a real entry.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindbuddy/core/crypto/key_store.dart';
import 'package:mindbuddy/core/demo/demo_seed.dart';
import 'package:mindbuddy/core/theme/mood.dart';
import 'package:mindbuddy/core/time/app_clock.dart';
import 'package:mindbuddy/features/burnout/data/burnout_repository.dart';
import 'package:mindbuddy/features/burnout/domain/burnout_questionnaire.dart';
import 'package:mindbuddy/features/burnout/domain/burnout_record.dart';
import 'package:mindbuddy/features/burnout/domain/burnout_score.dart';
import 'package:mindbuddy/features/calm/data/exercise_repository.dart';
import 'package:mindbuddy/features/checkin/data/check_in_repository.dart';
import 'package:mindbuddy/features/checkin/domain/check_in.dart';
import 'package:mindbuddy/features/journal/data/journal_repository.dart';
import 'package:mindbuddy/features/journal/domain/journal_entry.dart';
import 'package:mindbuddy/features/profile/data/profile_repository.dart';
import 'package:mindbuddy/firebase_options.dart';

final DateTime _firstRealDay = DateTime(2026, 12, 22);
const bool _remove = String.fromEnvironment('SAMPLE') == 'remove';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final status = ValueNotifier<String>('Working…');
  runApp(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: ValueListenableBuilder<String>(
            valueListenable: status,
            builder: (_, text, _) => Text(text, textAlign: TextAlign.center),
          ),
        ),
      ),
    ),
  );

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    final user = await FirebaseAuth.instance.authStateChanges().first;
    if (user == null) throw StateError('nobody is signed in');

    final container = ProviderContainer();
    status.value = _remove
        ? await _removeAll(container, user.uid)
        : await _addAll(container, user.uid);
  } on Object catch (error) {
    // Codes and types only: a Firebase message can carry the uid.
    final kind = error is FirebaseException
        ? error.code
        : error is StateError
        ? error.message
        : '${error.runtimeType}';
    status.value = 'FAILED: $kind';
  }
  debugPrint('SAMPLE_DATA ${status.value}');
}

CollectionReference<Map<String, dynamic>> _collection(
  ProviderContainer c,
  String uid,
  String name,
) => c.read(firestoreProvider).collection('users').doc(uid).collection(name);

/// The sample documents of each kind, read from the server and not the cache.
Future<Map<String, List<DocumentReference<Object?>>>> _existing(
  ProviderContainer c,
  String uid,
) async {
  final day = SystemClock().localDate(_firstRealDay);
  final queries = <String, Query<Map<String, dynamic>>>{
    for (final name in ['checkins', 'journal'])
      name: _collection(c, uid, name).where('localDate', isLessThan: day),
    'burnout': _collection(
      c,
      uid,
      'burnout',
    ).where('completedAt', isLessThan: Timestamp.fromDate(_firstRealDay)),
    'exercises': _collection(
      c,
      uid,
      'exercises',
    ).where('at', isLessThan: Timestamp.fromDate(_firstRealDay)),
  };
  return {
    for (final entry in queries.entries)
      entry.key: [
        for (final doc in (await entry.value.get(
          const GetOptions(source: Source.server),
        )).docs)
          doc.reference,
      ],
  };
}

String _counts(Map<String, List<Object?>> found) =>
    found.entries.map((e) => '${e.key}=${e.value.length}').join(' ');

Future<String> _removeAll(ProviderContainer c, String uid) async {
  final found = await _existing(c, uid);
  final batch = c.read(firestoreProvider).batch();
  found.values.expand((refs) => refs).forEach(batch.delete);
  await batch.commit();
  return 'REMOVED ${_counts(found)}';
}

Future<String> _addAll(ProviderContainer c, String uid) async {
  final before = await _existing(c, uid);
  if (before.values.any((refs) => refs.isNotEmpty)) {
    return 'ALREADY THERE ${_counts(before)}';
  }
  await c.read(keyManagerProvider).requireKey();

  DateTime at(int daysAgo, int hour, [int minute = 0]) => DateTime(
    _firstRealDay.year,
    _firstRealDay.month,
    _firstRealDay.day - daysAgo,
    hour,
    minute,
  );

  final clock = FixedClock(_firstRealDay);
  final checkIns = FirestoreCheckInRepository(
    firestore: c.read(firestoreProvider),
    keys: c.read(keyManagerProvider),
    crypto: c.read(appCryptoProvider),
    clock: clock,
  );
  final firstRealDay = clock.localDate();
  // DemoSeed treats its "today" and six days before it as the weekend, so it is
  // given a Saturday. Anything from the first real day on is left out.
  final seed = DemoSeed(FixedClock(DateTime(2026, 12, 26)));
  for (final (i, day) in seed.checkIns(days: 40).indexed) {
    if (day.localDate.compareTo(firstRealDay) >= 0) continue;
    final date = DateTime.parse(day.localDate);
    clock.set(
      DateTime(date.year, date.month, date.day, 17 + i % 5, (i * 17) % 60),
    );
    await checkIns.add(
      uid,
      CheckInDraft(
        mood: day.mood,
        stress: day.stress,
        sleepHours: day.sleepHours,
        tags: [
          for (final tag in day.tags)
            tag == 'group project' ? 'group_project' : tag,
        ],
        note: day.note,
      ),
    );
  }

  final journal = c.read(journalRepositoryProvider);
  for (final (daysAgo, mood, title, text) in _journal) {
    await journal.add(
      uid,
      JournalEntry(
        id: '',
        localDate: clock.localDate(at(daysAgo, 21)),
        title: title,
        text: text,
        mood: mood,
      ),
    );
  }

  final questionnaire = await const AssetBurnoutQuestionnaireRepository().load(
    language: 'en',
  );
  const often = BurnoutAnswer.often;
  const sometimes = BurnoutAnswer.sometimes;
  const rarely = BurnoutAnswer.rarely;
  // Before exams, during exams, and after them.
  const checks = {
    33: [sometimes, rarely, sometimes, sometimes, rarely],
    16: [often, sometimes, often, sometimes, often],
    5: [sometimes, rarely, rarely, sometimes, rarely],
  };
  for (final MapEntry(key: daysAgo, value: cycle) in checks.entries) {
    final answers = {
      for (final item in questionnaire.items)
        item.number: item.reversed
            ? sometimes
            : cycle[item.number % cycle.length],
    };
    await c
        .read(burnoutRepositoryProvider)
        .add(
          uid,
          BurnoutRecord(
            id: '',
            completedAt: at(daysAgo, 20, 10),
            answers: answers,
            result: scoreBurnout(
              questionnaire: questionnaire,
              answers: answers,
            ),
          ),
        );
  }

  const exercises = [
    (30, 'breathing-box', 120),
    (20, 'breathing-longer-exhale', 180),
    (18, 'grounding-5-senses', 240),
    (15, 'breathing-longer-exhale', 180),
    (9, 'breathing-box', 120),
    (4, 'grounding-5-senses', 210),
    (1, 'breathing-longer-exhale', 180),
  ];
  for (final (daysAgo, name, seconds) in exercises) {
    await c
        .read(exerciseRepositoryProvider)
        .record(
          uid,
          CompletedExercise(
            exercise: name,
            at: at(daysAgo, 22, 15),
            seconds: seconds,
            helped: ExerciseHelped.yes,
          ),
        );
  }

  // The repositories do not wait for the server, so wait here, then count what
  // it actually accepted.
  await c
      .read(firestoreProvider)
      .waitForPendingWrites()
      .timeout(const Duration(seconds: 60));
  return 'ADDED ${_counts(await _existing(c, uid))}';
}

const List<(int, Mood, String, String)> _journal = [
  (
    34,
    Mood.calm,
    'Starting this',
    'Trying to write a little a few times a week. Classes are steady and I '
        'actually ate breakfast today.',
  ),
  (
    30,
    Mood.great,
    'Good day with friends',
    'Chai after the lab turned into two hours of laughing. I needed that more '
        'than I realised.',
  ),
  (
    27,
    Mood.meh,
    'Assignments piling up',
    'Three deadlines in one week. Made a list, which helped a bit. Doing the '
        'smallest one first.',
  ),
  (
    20,
    Mood.stressed,
    'Exam week begins',
    'Slept about five hours. The first paper was fair but I ran out of time on '
        'the last question. The breathing exercise helped before I went in.',
  ),
  (
    17,
    Mood.low,
    'Tired',
    'Could not focus in the library. Went for a walk instead of forcing it and '
        'got more done after.',
  ),
  (
    13,
    Mood.great,
    'Done with papers!',
    'Last exam finished. Slept ten hours. The world looks normal again.',
  ),
  (
    9,
    Mood.calm,
    'Slow Sunday',
    'Called home, cooked with my roommate, no laptop until evening.',
  ),
  (
    7,
    Mood.meh,
    'Group project',
    'We finally split the work properly. It should have happened two weeks ago, '
        'but at least it is clear now.',
  ),
  (
    4,
    Mood.calm,
    'Three good things',
    'Sun in the courtyard. A friend saved me a seat. I understood the lecture '
        'the first time.',
  ),
  (
    1,
    Mood.great,
    'Looking back',
    'My sleep is better than it was last month and so is my mood. Keeping the '
        'evening walks.',
  ),
];
