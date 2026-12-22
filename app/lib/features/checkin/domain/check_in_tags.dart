/// The preset check-in tags (spec §7.3).
///
/// The ids are stored in Firestore in the clear and must never be renamed — an
/// old document would stop matching. The label shown to the user comes from the
/// ARB files, so adding a language does not touch this list.
///
/// Anything the user types instead goes in `customTags`, which is encrypted:
/// a custom tag can carry a person's name (spec §11).
abstract final class CheckInTags {
  static const String exams = 'exams';
  static const String assignments = 'assignments';
  static const String gpa = 'gpa';
  static const String groupProject = 'group_project';
  static const String classes = 'classes';
  static const String hostel = 'hostel';
  static const String homesick = 'homesick';
  static const String family = 'family';
  static const String friends = 'friends';
  static const String relationship = 'relationship';
  static const String money = 'money';
  static const String career = 'career';
  static const String health = 'health';
  static const String sleep = 'sleep';
  static const String faith = 'faith';
  static const String outdoors = 'outdoors';

  /// In the order the sheet offers them.
  static const List<String> all = [
    exams,
    assignments,
    gpa,
    groupProject,
    classes,
    hostel,
    homesick,
    family,
    friends,
    relationship,
    money,
    career,
    health,
    sleep,
    faith,
    outdoors,
  ];

  static bool isPreset(String id) => all.contains(id);

  /// The Firestore rules cap the stored list at ten (spec §11), so the sheet
  /// caps the whole selection at ten too, custom tags included.
  static const int maxTags = 10;

  /// Long enough to be useful, short enough that a note has not been pasted
  /// into the tag field by mistake.
  static const int maxCustomTagLength = 24;
}
