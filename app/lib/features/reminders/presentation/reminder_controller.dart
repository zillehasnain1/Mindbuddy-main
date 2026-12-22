import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../../core/notifications/local_notifications.dart';
import '../../../core/notifications/notification_plan.dart';
import '../../../core/theme/theme_providers.dart';
import '../../../core/time/app_clock.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/domain/auth_state.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../burnout/presentation/burnout_controller.dart';
import '../../checkin/domain/check_in.dart';
import '../../exam/domain/exam.dart';
import '../../exam/presentation/exam_controller.dart';
import '../../home/presentation/home_controller.dart';
import '../../letters/domain/letter.dart';
import '../../letters/presentation/letters_controller.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/domain/user_profile.dart';
import '../../wrapped/domain/wrapped_summary.dart';

/// The reminder used when the user agreed to reminders but never picked a time.
const ReminderSetting defaultReminder = ReminderSetting(
  enabled: true,
  hour: 20,
  minute: 0,
);

/// Everything that should be booked right now, in the user's language, or null
/// while it is not yet known (spec §12).
///
/// It watches the things it depends on, so checking in, adding an exam or
/// changing a setting rebooks by itself. `AppEffects` hands the result to the
/// phone, and asks again when the app comes back to the front, which covers
/// reboots, updates and time zone changes.
final reminderMessagesProvider = Provider<List<NotificationMessage>?>((ref) {
  switch (ref.watch(authSnapshotProvider).stage) {
    case AuthStage.signedOut:
      return const [];
    case AuthStage.ready:
      break;
    case _:
      return null;
  }

  final profile = ref.watch(currentProfileProvider).value;
  if (profile == null) return null;
  // Agreed to on the consent screen, and changeable in Settings.
  if (!(profile.consent?.notifications ?? false)) return const [];

  final today = ref.watch(todayCheckInsProvider);
  final month = ref.watch(recentCheckInsProvider(31));
  final exams = ref.watch(examsProvider);
  final letters = ref.watch(lettersProvider);
  final burnout = ref.watch(burnoutHistoryProvider);
  // Planning on half the facts would cancel what is already booked.
  if ([
    today,
    month,
    exams,
    letters,
    burnout,
  ].any((value) => value.isLoading && !value.hasValue)) {
    return null;
  }

  final now = ref.watch(appClockProvider).now();
  final thisMonth = DateTime(now.year, now.month);
  final daysThisMonth = {
    for (final checkIn in month.value ?? const <CheckIn>[])
      if (checkIn.localDate.startsWith(monthKey(thisMonth))) checkIn.localDate,
  };
  final reminder = profile.reminder ?? defaultReminder;

  final plan = planNotifications(
    NotificationPlanInput(
      now: now,
      checkedInToday: (today.value ?? const <CheckIn>[]).isNotEmpty,
      reminderHour: reminder.enabled ? reminder.hour : null,
      reminderMinute: reminder.minute,
      examMode: ref.watch(examModeProvider).active,
      examTimes: [for (final exam in exams.value ?? const <Exam>[]) exam.at],
      letterDays: [
        for (final letter in letters.value ?? const <Letter>[])
          if (!letter.isOpened) ?DateTime.tryParse(letter.openOn ?? ''),
      ],
      burnoutDueAt: ref.watch(burnoutNextDueProvider),
      wrappedMonth: daysThisMonth.length >= WrappedSummary.minDays
          ? thisMonth
          : null,
    ),
    checkInRoute: Routes.home,
    burnoutRoute: Routes.burnout,
    examRoute: Routes.exam,
    lettersRoute: Routes.letters,
    wrappedRoute: (month) => Routes.wrapped(monthKey(month)),
  );

  final code = (ref.watch(localeProvider) ?? PlatformDispatcher.instance.locale)
      .languageCode;
  final l = lookupAppLocalizations(Locale(code == 'ur' ? 'ur' : 'en'));
  return [for (final item in plan) _say(l, item)];
});

/// None of these may hint at how the user is doing (spec §12).
NotificationMessage _say(AppLocalizations l, PlannedNotification item) {
  final (title, body) = switch (item.kind) {
    NotificationKind.checkIn => (
      l.notificationCheckInTitle,
      l.notificationCheckInBody,
    ),
    NotificationKind.burnout => (
      l.notificationMonthlyTitle,
      l.notificationMonthlyBody,
    ),
    NotificationKind.examEve => (
      l.notificationExamEveTitle,
      l.notificationExamEveBody,
    ),
    NotificationKind.examMorning => (
      l.notificationExamMorningTitle,
      l.notificationExamMorningBody,
    ),
    NotificationKind.letter => (
      l.notificationLetterTitle,
      l.notificationLetterBody,
    ),
    NotificationKind.wrapped => (
      l.notificationWrappedTitle,
      l.notificationWrappedBody,
    ),
  };
  return NotificationMessage(
    at: item.at,
    title: title,
    body: body,
    route: item.route,
  );
}

/// Whether the phone itself allows notifications.
final notificationsAllowedProvider = FutureProvider<bool>(
  (ref) => ref.watch(localNotificationsProvider).isAllowed(),
);
