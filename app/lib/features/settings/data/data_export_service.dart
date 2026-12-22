import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/errors/failures.dart';
import '../../../core/logging.dart';
import '../../../core/time/app_clock.dart';
import '../../burnout/data/burnout_repository.dart';
import '../../chat/data/chat_repository.dart';
import '../../checkin/data/check_in_repository.dart';
import '../../exam/data/exam_repository.dart';
import '../../journal/data/journal_repository.dart';
import '../../letters/data/letter_repository.dart';
import '../../profile/data/profile_repository.dart';

/// Builds the "export my data" file on the phone (spec §11).
///
/// Everything in it is decrypted, because an export the user cannot read is
/// not an export. That makes the file itself unprotected, and both the screen
/// and the file's own header say so: it is a plain JSON file in the user's
/// documents folder, and anything that can read the user's files can read it.
///
/// Media is not included because media is not built. The file says that too,
/// rather than quietly omitting it.
class DataExportService {
  DataExportService({
    required ProfileRepository profiles,
    required CheckInRepository checkIns,
    required JournalRepository journal,
    required ChatRepository chat,
    required BurnoutRepository burnout,
    required LetterRepository letters,
    required ExamRepository exams,
    required AppClock clock,
  }) : this._(
         profiles,
         checkIns,
         journal,
         chat,
         burnout,
         letters,
         exams,
         clock,
       );

  DataExportService._(
    this._profiles,
    this._checkIns,
    this._journal,
    this._chat,
    this._burnout,
    this._letters,
    this._exams,
    this._clock,
  );

  final ProfileRepository _profiles;
  final CheckInRepository _checkIns;
  final JournalRepository _journal;
  final ChatRepository _chat;
  final BurnoutRepository _burnout;
  final LetterRepository _letters;
  final ExamRepository _exams;
  final AppClock _clock;

  /// Writes the export and returns the file.
  Future<File> export(String uid) async {
    try {
      final profile = await _profiles.read(uid);
      // Everything, not a window: an export that silently stops at a date is
      // not the user's data. 2020 predates the app by years.
      final checkIns = await _checkIns
          .watchRange(uid, '2020-01-01', _clock.localDate(_clock.now()))
          .first;
      final journal = await _journal.watch(uid, limit: 5000).first;
      final chat = await _chat.watch(uid, limit: 5000).first;
      final burnout = await _burnout.watch(uid, limit: 500).first;
      final letters = await _letters.watch(uid).first;
      final exams = await _exams.watch(uid).first;

      final payload = <String, Object?>{
        'app': 'MindBuddy',
        'exportedAt': _clock.now().toIso8601String(),
        'warning':
            'This file is NOT encrypted. Everything you wrote is readable in '
            'it, including your journal and your messages. Anything that can '
            'read your files can read this. Delete it when you are done with '
            'it.',
        'notIncluded': [
          'Your encryption key and recovery code. They never leave the phone and are not exportable, by design.',
          'Photos and voice notes. Media is not built in this version.',
          'Your email address and password, which belong to your sign-in, not to this app.',
        ],
        'profile': {
          'nickname': profile?.nickname,
          'locale': profile?.locale,
          'chatLanguage': profile?.chatLanguage,
          'theme': profile?.theme,
          'universityId': profile?.universityId,
          'semesterEnd': profile?.semesterEnd?.toIso8601String(),
          'ageConfirmed': profile?.ageConfirmed,
          // Deliberately no date of birth and no age: neither is ever stored
          // (hard rule, spec §7.1).
        },
        'checkIns': [
          for (final checkIn in checkIns)
            {
              'localDate': checkIn.localDate,
              'at': checkIn.at.toIso8601String(),
              'mood': checkIn.mood.key,
              'stress': checkIn.stress,
              'sleepHours': checkIn.sleepHours,
              'tags': checkIn.tags,
              'customTags': checkIn.customTags,
              'note': checkIn.note,
            },
        ],
        'journal': [
          for (final entry in journal)
            {
              'localDate': entry.localDate,
              'title': entry.title,
              'text': entry.text,
              'mood': entry.mood?.key,
              'tags': entry.tags,
            },
        ],
        'chat': [
          for (final message in chat)
            {
              'at': message.at.toIso8601String(),
              'role': message.role.name,
              'text': message.text,
            },
        ],
        'letters': [
          for (final letter in letters)
            {
              'text': letter.text,
              'openRule': letter.rule.name,
              'openOn': letter.openOn,
              'openedAt': letter.openedAt?.toIso8601String(),
              'createdAt': letter.createdAt?.toIso8601String(),
            },
        ],
        'exams': [
          for (final exam in exams)
            {
              'title': exam.title,
              'at': exam.at.toIso8601String(),
              'type': exam.type.name,
            },
        ],
        'burnout': [
          for (final record in burnout)
            {
              'completedAt': record.completedAt.toIso8601String(),
              'instrumentVersion': record.result.instrumentVersion,
              'overall': record.result.overall,
              'scales': {
                for (final scale in record.result.scales)
                  scale.scale.key: scale.score,
              },
            },
        ],
      };

      final directory = await getApplicationDocumentsDirectory();
      final stamp = _clock
          .now()
          .toIso8601String()
          .replaceAll(':', '-')
          .split('.')
          .first;
      final file = File('${directory.path}/mindbuddy-export-$stamp.json');

      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(payload),
      );

      // The count, not the contents. Nothing the user wrote goes to a log.
      Log.event('export.written', {'bytes': await file.length()});
      return file;
    } on Failure {
      rethrow;
    } on Object catch (error) {
      Log.failure('export', error.runtimeType.toString());
      throw const Failure(FailureKind.unexpected);
    }
  }
}

final dataExportServiceProvider = Provider<DataExportService>((ref) {
  return DataExportService(
    profiles: ref.watch(profileRepositoryProvider),
    checkIns: ref.watch(checkInRepositoryProvider),
    journal: ref.watch(journalRepositoryProvider),
    chat: ref.watch(chatRepositoryProvider),
    burnout: ref.watch(burnoutRepositoryProvider),
    letters: ref.watch(letterRepositoryProvider),
    exams: ref.watch(examRepositoryProvider),
    clock: ref.watch(appClockProvider),
  );
});
