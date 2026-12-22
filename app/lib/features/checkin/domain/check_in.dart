import '../../../core/theme/mood.dart';
import 'check_in_tags.dart';

/// One check-in (spec §7.3, §11).
///
/// The mood is the whole of a check-in. Stress, sleep, tags and the note are
/// all optional, because the spec's first principle is that this takes about
/// ten seconds.
///
/// [note] and [customTags] are held **decrypted, in memory only**. On the way
/// to Firestore they go inside one encrypted blob; nothing in this class is
/// written in the clear except what spec §11's table already says is readable:
/// mood, stress, sleep and the preset tags.
class CheckIn {
  const CheckIn({
    required this.id,
    required this.at,
    required this.localDate,
    required this.tz,
    required this.mood,
    this.stress,
    this.sleepHours,
    this.tags = const [],
    this.note,
    this.customTags = const [],
    this.createdAt,
    this.updatedAt,
  });

  final String id;

  /// The instant it was recorded.
  final DateTime at;

  /// The user's own day, `yyyy-MM-dd` (spec §11). Stored, never derived from
  /// [at] at read time, so flying across time zones does not move an entry to
  /// another day.
  final String localDate;

  /// The IANA zone the check-in was made in, for the same reason.
  final String tz;

  final Mood mood;

  /// 0–10, or null if the user did not say. Null is not zero: zero means "no
  /// stress at all", null means "not asked".
  final int? stress;

  /// Hours, in half-hour steps, 0–24.
  final double? sleepHours;

  /// Preset tag ids only — see [CheckInTags]. These are stored in the clear,
  /// which spec §11's table allows for tags, so Insights can group by them
  /// without decrypting every document.
  final List<String> tags;

  /// Up to 500 characters (spec §7.3). Encrypted.
  final String? note;

  /// Tag names the user typed. **Encrypted**, because spec §11 lists custom
  /// tag names among the things the project owner cannot read — a custom tag
  /// can be a person's name.
  final List<String> customTags;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Every tag, preset and custom, for display on one row.
  List<String> get allTags => [...tags, ...customTags];

  bool get hasDetails =>
      stress != null ||
      sleepHours != null ||
      tags.isNotEmpty ||
      customTags.isNotEmpty ||
      (note != null && note!.trim().isNotEmpty);

  CheckIn copyWith({
    Mood? mood,
    int? stress,
    double? sleepHours,
    List<String>? tags,
    String? note,
    List<String>? customTags,
    DateTime? updatedAt,
    bool clearStress = false,
    bool clearSleep = false,
    bool clearNote = false,
  }) {
    return CheckIn(
      id: id,
      at: at,
      localDate: localDate,
      tz: tz,
      mood: mood ?? this.mood,
      stress: clearStress ? null : (stress ?? this.stress),
      sleepHours: clearSleep ? null : (sleepHours ?? this.sleepHours),
      tags: tags ?? this.tags,
      note: clearNote ? null : (note ?? this.note),
      customTags: customTags ?? this.customTags,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Says nothing about the note or the custom tags, so it is safe in a log
  /// line or an error report (spec §11).
  @override
  String toString() => 'CheckIn($localDate, ${mood.key})';
}

/// The optional details a check-in sheet collects.
///
/// Separate from [CheckIn] because a draft has no id yet, and the note has to
/// be encrypted against the document path — which only exists once the id does.
class CheckInDraft {
  const CheckInDraft({
    required this.mood,
    this.stress,
    this.sleepHours,
    this.tags = const [],
    this.note,
    this.customTags = const [],
  });

  final Mood mood;
  final int? stress;
  final double? sleepHours;
  final List<String> tags;
  final String? note;
  final List<String> customTags;

  CheckInDraft copyWith({
    Mood? mood,
    int? stress,
    double? sleepHours,
    List<String>? tags,
    String? note,
    List<String>? customTags,
    bool clearStress = false,
    bool clearSleep = false,
  }) {
    return CheckInDraft(
      mood: mood ?? this.mood,
      stress: clearStress ? null : (stress ?? this.stress),
      sleepHours: clearSleep ? null : (sleepHours ?? this.sleepHours),
      tags: tags ?? this.tags,
      note: note ?? this.note,
      customTags: customTags ?? this.customTags,
    );
  }

  static CheckInDraft fromCheckIn(CheckIn checkIn) => CheckInDraft(
    mood: checkIn.mood,
    stress: checkIn.stress,
    sleepHours: checkIn.sleepHours,
    tags: checkIn.tags,
    note: checkIn.note,
    customTags: checkIn.customTags,
  );

  @override
  String toString() => 'CheckInDraft(${mood.key})';
}
