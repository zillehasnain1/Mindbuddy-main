import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../env.dart';
import '../logging.dart';

/// Small on-device flags that survive a restart.
///
/// Only flags live here — never journal text, never a nickname, never an email
/// address, never anything derived from a date of birth. It is backed by the
/// same secure storage as the data key simply because the app already depends
/// on it; nothing in here is a secret.
abstract interface class LocalPrefs {
  Future<bool> getFlag(String name);

  Future<void> setFlag(String name, {required bool value});

  /// A short string, for a small amount of local state that is not a flag —
  /// which suggestion was last shown, say. Same rule as the flags: nothing
  /// sensitive, nothing the user wrote.
  Future<String?> getString(String name);

  Future<void> setString(String name, String value);

  Future<void> remove(String name);

  /// Used by account deletion and by "sign out", which must not leave one
  /// user's answers sitting there for the next person to sign in (§11).
  Future<void> clearAll();
}

/// The flag names. Keep them here so nothing invents a key by hand.
abstract final class PrefKeys {
  /// Set when the user confirms they are 18 or over at sign-up.
  ///
  /// It is needed between sign-up and the consent step, because the Firestore
  /// rules refuse every write until the email address is verified — so the
  /// profile document, where `ageConfirmed` really lives, cannot be created
  /// until later, possibly after the app has been closed and reopened.
  ///
  /// It records *that* the user confirmed, never when they were born (§7.1).
  static const String ageConfirmed = 'mindbuddy.ageConfirmed';

  /// Set once the user has seen the "your data stays on this phone" note on
  /// first launch, so it is not shown again.
  static const String privacyNoteSeen = 'mindbuddy.privacyNoteSeen';

  /// Which suggestions were shown on which day, and which were marked helpful
  /// (spec §10: prefer helpful items, avoid repeats within three days).
  ///
  /// Suggestion **ids** only — never the user's own words.
  static const String suggestionHistory = 'mindbuddy.suggestionHistory';

  /// The date the counsellor suggestion was last made, so rule 5 can hold to
  /// "at most once a week".
  static const String counsellorOfferedOn = 'mindbuddy.counsellorOfferedOn';

  /// Set when the user has been asked for notification permission, so the app
  /// asks in context once and then leaves it to Settings (spec §12).
  static const String notificationsAsked = 'mindbuddy.notificationsAsked';

  /// A part-finished burnout check, kept for 7 days (spec §7.8).
  ///
  /// Answers to a screening questionnaire, so it stays on the phone: a
  /// half-finished check is never synced.
  static const String burnoutProgress = 'mindbuddy.burnoutProgress';

  /// `system`, `light` or `dark`. Kept on the device as well as in the
  /// profile, so the right theme is up before the profile has loaded.
  static const String themeMode = 'mindbuddy.themeMode';

  /// `en`, `ur`, or absent for "follow the phone".
  static const String interfaceLocale = 'mindbuddy.interfaceLocale';

  /// Set when the user has asked the app to hold still, independently of the
  /// phone's own accessibility setting (spec §7.13).
  static const String reducedMotion = 'mindbuddy.reducedMotion';

  /// The date the burnout check was last offered, so the 28-day prompt does
  /// not nag (spec §7.8).
  static const String burnoutOfferedOn = 'mindbuddy.burnoutOfferedOn';

  /// The by-hand Exam Mode switch: `on`, or `off:` and the last exam's day.
  static const String examMode = 'mindbuddy.examMode';

  /// Set when the user turns late-night mode off (spec §7.14).
  static const String lateNightOff = 'mindbuddy.lateNightOff';

  /// Set once the user has read who processes their speech (spec §7.4).
  static const String voiceExplained = 'mindbuddy.voiceExplained';

  static const List<String> all = [
    ageConfirmed,
    privacyNoteSeen,
    suggestionHistory,
    counsellorOfferedOn,
    notificationsAsked,
    burnoutProgress,
    burnoutOfferedOn,
    reducedMotion,
    themeMode,
    interfaceLocale,
    examMode,
    lateNightOff,
    voiceExplained,
  ];
}

class SecureLocalPrefs implements LocalPrefs {
  SecureLocalPrefs({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            // Same reasoning as the key store: the default `resetOnError: true`
            // silently wipes the store, which here would quietly un-confirm a
            // user's age.
            aOptions: AndroidOptions(resetOnError: false),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
              synchronizable: false,
            ),
          );

  final FlutterSecureStorage _storage;

  @override
  Future<bool> getFlag(String name) async {
    try {
      return await _storage.read(key: name) == 'true';
    } on Object catch (_) {
      // A flag that cannot be read is treated as not set. The caller then asks
      // the user again, which is the safe direction for an age confirmation.
      Log.failure('prefs.read', 'unreadable');
      return false;
    }
  }

  @override
  Future<void> setFlag(String name, {required bool value}) async {
    await _storage.write(key: name, value: value ? 'true' : 'false');
  }

  @override
  Future<String?> getString(String name) async {
    try {
      return await _storage.read(key: name);
    } on Object catch (_) {
      Log.failure('prefs.readString', 'unreadable');
      return null;
    }
  }

  @override
  Future<void> setString(String name, String value) =>
      _storage.write(key: name, value: value);

  @override
  Future<void> remove(String name) => _storage.delete(key: name);

  @override
  Future<void> clearAll() async {
    // Deleting the app's own keys one by one, rather than `deleteAll()`, so
    // this can never take the data key with it.
    for (final name in PrefKeys.all) {
      await _storage.delete(key: name);
    }
  }
}

class InMemoryLocalPrefs implements LocalPrefs {
  InMemoryLocalPrefs([Map<String, bool>? seed]) : _flags = {...?seed};

  final Map<String, bool> _flags;
  final Map<String, String> _strings = {};

  @override
  Future<bool> getFlag(String name) async => _flags[name] ?? false;

  @override
  Future<void> setFlag(String name, {required bool value}) async {
    _flags[name] = value;
  }

  @override
  Future<String?> getString(String name) async => _strings[name];

  @override
  Future<void> setString(String name, String value) async {
    _strings[name] = value;
  }

  @override
  Future<void> remove(String name) async {
    _flags.remove(name);
    _strings.remove(name);
  }

  @override
  Future<void> clearAll() async {
    _flags.clear();
    _strings.clear();
  }
}

final localPrefsProvider = Provider<LocalPrefs>((ref) {
  if (AppConfig.env.isDemo) {
    // Demo mode is already past sign-up.
    return InMemoryLocalPrefs({PrefKeys.ageConfirmed: true});
  }
  return SecureLocalPrefs();
});
