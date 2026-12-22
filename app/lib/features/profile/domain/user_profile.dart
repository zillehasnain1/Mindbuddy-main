import '../../auth/domain/auth_state.dart';

/// The `users/{uid}` document (spec §11).
///
/// Everything here is stored **in the clear** and is technically readable by
/// whoever owns the Firebase project. The privacy screen says so. Anything the
/// user would not want read — notes, journal text, chat, burnout answers —
/// lives in a subcollection and is encrypted.
///
/// Note what is deliberately absent: no date of birth, no age. Spec §7.1 says
/// store only `ageConfirmed: true`.
class UserProfile {
  const UserProfile({
    required this.ageConfirmed,
    this.schemaVersion = currentSchemaVersion,
    this.nickname,
    this.consent,
    this.locale,
    this.chatLanguage,
    this.theme,
    this.reminder,
    this.universityId,
    this.semesterEnd,
    this.keyCreatedAt,
    this.createdAt,
    this.updatedAt,
  });

  /// Bump when the document's shape changes, so a migration can tell.
  static const int currentSchemaVersion = 1;

  /// Must be true for the profile to exist at all. The Firestore rules enforce
  /// it on create and refuse to let it be set back to false.
  final bool ageConfirmed;

  final int schemaVersion;

  /// What the user wants to be called. Optional — the app works without one and
  /// greets them without a name rather than demanding one.
  final String? nickname;

  final ConsentRecord? consent;

  /// Interface language: `en` or `ur`. Null follows the phone.
  final String? locale;

  /// What Buddy should reply in. Separate from [locale], because a student may
  /// want an English interface and Roman Urdu replies.
  final String? chatLanguage;

  /// `system`, `light` or `dark`.
  final String? theme;

  final ReminderSetting? reminder;

  /// The owner's own university, or `other` (spec §17).
  final String? universityId;

  /// When the current semester ends, for Exam Mode and the suggestions. Set by
  /// the skippable setup step.
  final DateTime? semesterEnd;

  /// When this account's encryption key was first created.
  ///
  /// Not sensitive — it is a timestamp, not the key, and the key is never
  /// uploaded (§11). It is stored so a second device can tell the difference
  /// between "no key yet, make one" and "a key exists, ask for the recovery
  /// code" — without it, signing in on a new phone would quietly make a second
  /// key and everything already written would stop opening.
  final DateTime? keyCreatedAt;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Whether a key has ever been set up for this account, on any device.
  bool get hasKeyOnSomeDevice => keyCreatedAt != null;

  bool get hasConsented => consent?.isCurrent ?? false;

  UserProfile copyWith({
    String? nickname,
    ConsentRecord? consent,
    String? locale,
    String? chatLanguage,
    String? theme,
    ReminderSetting? reminder,
    String? universityId,
    DateTime? semesterEnd,
    DateTime? keyCreatedAt,
    bool clearSemesterEnd = false,
    bool clearNickname = false,
  }) {
    return UserProfile(
      ageConfirmed: ageConfirmed,
      schemaVersion: schemaVersion,
      nickname: clearNickname ? null : (nickname ?? this.nickname),
      consent: consent ?? this.consent,
      locale: locale ?? this.locale,
      chatLanguage: chatLanguage ?? this.chatLanguage,
      theme: theme ?? this.theme,
      reminder: reminder ?? this.reminder,
      universityId: universityId ?? this.universityId,
      semesterEnd: clearSemesterEnd ? null : (semesterEnd ?? this.semesterEnd),
      keyCreatedAt: keyCreatedAt ?? this.keyCreatedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Never includes the nickname, so it is safe in a log line.
  @override
  String toString() => 'UserProfile(v$schemaVersion, consented: $hasConsented)';
}

/// The daily check-in reminder (spec §12).
class ReminderSetting {
  const ReminderSetting({
    required this.enabled,
    required this.hour,
    required this.minute,
  });

  /// Off until the user turns it on. Permission is asked for in context, after
  /// the first check-in, not during sign-up.
  static const ReminderSetting off = ReminderSetting(
    enabled: false,
    hour: 20,
    minute: 0,
  );

  final bool enabled;
  final int hour;
  final int minute;

  /// Notifications are never sent between 23:00 and 08:00 (spec §12), so a
  /// reminder time inside that window is not offered by the picker. This says
  /// whether a stored value falls in it, for an existing user whose settings
  /// predate the rule.
  bool get isInQuietHours => hour >= 23 || hour < 8;

  Map<String, Object?> toMap() => {
    'enabled': enabled,
    'time':
        '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}',
  };

  static ReminderSetting? tryFromMap(Map<String, Object?>? map) {
    if (map == null) return null;

    final time = map['time'];
    if (time is! String) return null;

    final parts = time.split(':');
    if (parts.length != 2) return null;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;

    return ReminderSetting(
      enabled: map['enabled'] == true,
      hour: hour,
      minute: minute,
    );
  }
}
