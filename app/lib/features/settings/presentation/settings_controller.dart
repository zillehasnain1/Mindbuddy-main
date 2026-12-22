import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/local/local_prefs.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/auth_state.dart';
import '../../home/presentation/home_controller.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/domain/user_profile.dart';

/// The signed-in user's profile, for Settings.
final settingsProfileProvider = FutureProvider<UserProfile?>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Future<UserProfile?>.value();
  return ref.watch(profileRepositoryProvider).read(uid);
});

/// Whether the interface should hold still.
///
/// Spec §7.13 lists reduced motion as a setting. It starts from the phone's
/// own accessibility setting and the user can turn it on here regardless —
/// someone who wants the app to stop moving should not have to change a system
/// preference to get it.
class ReducedMotionController extends Notifier<bool> {
  @override
  bool build() {
    unawaited(_load());
    return false;
  }

  Future<void> _load() async {
    final stored = await ref
        .read(localPrefsProvider)
        .getString(PrefKeys.reducedMotion);
    if (stored != null) state = stored == 'true';
  }

  Future<void> set({required bool value}) async {
    state = value;
    await ref
        .read(localPrefsProvider)
        .setString(PrefKeys.reducedMotion, '$value');
  }
}

final reducedMotionProvider = NotifierProvider<ReducedMotionController, bool>(
  ReducedMotionController.new,
);

/// Saves one field of the profile at a time (spec §7.13).
class SettingsController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<void> _save(UserProfile Function(UserProfile) change) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    final repository = ref.read(profileRepositoryProvider);
    final current = await repository.read(uid);
    if (current == null) return;

    state = const AsyncValue.loading();
    try {
      await repository.update(uid, change(current));
      state = const AsyncValue.data(null);
      ref.invalidate(settingsProfileProvider);
    } on Object catch (error, stack) {
      state = AsyncValue.error(error, stack);
    }
  }

  Future<void> setNickname(String? nickname) {
    final trimmed = nickname?.trim();
    return _save(
      (profile) => profile.copyWith(
        nickname: trimmed == null || trimmed.isEmpty ? null : trimmed,
      ),
    );
  }

  Future<void> setSemesterEnd(DateTime? when) =>
      _save((profile) => profile.copyWith(semesterEnd: when));

  Future<void> setChatLanguage(String? language) =>
      _save((profile) => profile.copyWith(chatLanguage: language));

  Future<void> setInterfaceLocale(String? locale) =>
      _save((profile) => profile.copyWith(locale: locale));

  Future<void> setTheme(String theme) =>
      _save((profile) => profile.copyWith(theme: theme));

  Future<void> setReminder(ReminderSetting reminder) =>
      _save((profile) => profile.copyWith(reminder: reminder));

  /// Turning AI chat off stops the Worker being called at all (spec §7.4).
  /// The chat screen then shows the consent view, and nothing is sent.
  Future<void> setAiConsent({required bool allowed}) =>
      _saveConsent(aiChat: allowed);

  /// Turning this off cancels every reminder already booked.
  Future<void> setNotificationConsent({required bool allowed}) =>
      _saveConsent(notifications: allowed);

  Future<void> _saveConsent({bool? aiChat, bool? notifications}) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    final repository = ref.read(profileRepositoryProvider);
    final current = await repository.read(uid);
    final consent = current?.consent;
    if (consent == null) return;

    state = const AsyncValue.loading();
    try {
      await repository.saveConsent(
        uid,
        ConsentRecord(
          version: ConsentRecord.currentVersion,
          wellbeingData: consent.wellbeingData,
          aiChat: aiChat ?? consent.aiChat,
          notifications: notifications ?? consent.notifications,
          at: DateTime.now(),
        ),
      );
      state = const AsyncValue.data(null);
      ref.invalidate(settingsProfileProvider);
    } on Object catch (error, stack) {
      state = AsyncValue.error(error, stack);
    }
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    try {
      await ref.read(authRepositoryProvider).signOut();
      state = const AsyncValue.data(null);
    } on Object catch (error, stack) {
      state = AsyncValue.error(error, stack);
    }
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, AsyncValue<void>>(
      SettingsController.new,
    );
