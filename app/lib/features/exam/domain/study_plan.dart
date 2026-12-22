import 'exam.dart';

enum StudyBlockKind { focus, shortBreak, longBreak }

class StudyBlock {
  const StudyBlock(this.kind, this.start, this.end);

  final StudyBlockKind kind;
  final DateTime start;
  final DateTime end;
}

/// A simple study-and-break plan for the rest of today (spec §7.9).
///
/// Arithmetic, not advice about the subject. It always ends: the evening before
/// an exam it stops at nine so there is time to sleep.
class StudyPlan {
  const StudyPlan({required this.blocks, required this.stopAt});

  /// Empty when there is no sensible time left today.
  final List<StudyBlock> blocks;
  final DateTime stopAt;

  int get focusRounds =>
      blocks.where((b) => b.kind == StudyBlockKind.focus).length;

  static StudyPlan forToday({required DateTime now, required Exam next}) {
    final days = daysUntil(next.at, now);

    final (rounds, stopAt) = switch (days) {
      0 => (2, next.at.subtract(const Duration(hours: 1))),
      1 => (4, DateTime(now.year, now.month, now.day, 21)),
      <= 3 => (6, DateTime(now.year, now.month, now.day, 22)),
      _ => (4, DateTime(now.year, now.month, now.day, 22)),
    };

    // Nothing is planned before seven: at three in the morning the useful plan
    // is sleep.
    final earliest = DateTime(now.year, now.month, now.day, 7);
    final from = now.isBefore(earliest) ? earliest : now;
    // Start on the next quarter hour, so the times are ones a person would
    // write down.
    var cursor = DateTime(
      from.year,
      from.month,
      from.day,
      from.hour,
      (from.minute / 15).ceil() * 15,
    );

    final blocks = <StudyBlock>[];
    for (var round = 1; round <= rounds; round++) {
      final end = cursor.add(const Duration(minutes: 25));
      if (end.isAfter(stopAt)) break;
      blocks.add(StudyBlock(StudyBlockKind.focus, cursor, end));
      cursor = end;
      if (round == rounds) break;

      final long = round % 4 == 0;
      final rest = cursor.add(Duration(minutes: long ? 20 : 5));
      blocks.add(
        StudyBlock(
          long ? StudyBlockKind.longBreak : StudyBlockKind.shortBreak,
          cursor,
          rest,
        ),
      );
      cursor = rest;
    }

    // A break with nothing after it is just the end.
    if (blocks.isNotEmpty && blocks.last.kind != StudyBlockKind.focus) {
      blocks.removeLast();
    }
    return StudyPlan(blocks: blocks, stopAt: stopAt);
  }
}
