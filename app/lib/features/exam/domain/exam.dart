/// What kind of thing is coming up (spec §7.9: "name, date and time, type").
enum ExamType {
  exam,
  quiz,
  assignment,
  project,
  presentation;

  static ExamType fromKey(String? key) => ExamType.values.firstWhere(
    (type) => type.name == key,
    orElse: () => ExamType.exam,
  );
}

/// One exam or deadline.
///
/// Stored readable, not encrypted: the privacy screen lists exam names and
/// dates among the things the project's owner could see.
class Exam {
  const Exam({
    required this.id,
    required this.title,
    required this.at,
    required this.type,
    this.createdAt,
  });

  final String id;
  final String title;
  final DateTime at;
  final ExamType type;
  final DateTime? createdAt;

  static const int maxTitleLength = 120;

  DateTime get day => DateTime(at.year, at.month, at.day);

  @override
  String toString() => 'Exam(${type.name})';
}

/// Whole calendar days from [now] to [at]. Today is 0, tomorrow 1.
int daysUntil(DateTime at, DateTime now) {
  // UTC, so a clock change does not turn one day into 23 hours and round it
  // away.
  final to = DateTime.utc(at.year, at.month, at.day);
  final from = DateTime.utc(now.year, now.month, now.day);
  return to.difference(from).inDays;
}
