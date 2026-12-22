import '../env.dart';

/// What a scheduled notification is for (spec §12).
///
/// Declared in priority order: when a day already holds two, the later kinds
/// are the ones dropped.
enum NotificationKind {
  examMorning,
  examEve,
  letter,
  burnout,
  wrapped,
  checkIn,
}

/// One notification the app has decided to send, before any plugin is involved.
class PlannedNotification {
  const PlannedNotification({
    required this.kind,
    required this.at,
    required this.route,
  });

  final NotificationKind kind;

  /// Local wall-clock time.
  final DateTime at;

  /// The screen a tap opens. A literal path, never anything the user wrote.
  final String route;
}

/// Everything the plan depends on.
class NotificationPlanInput {
  const NotificationPlanInput({
    required this.now,
    required this.checkedInToday,
    this.reminderHour,
    this.reminderMinute = 0,
    this.examMode = false,
    this.examTimes = const [],
    this.letterDays = const [],
    this.burnoutDueAt,
    this.wrappedMonth,
  });

  final DateTime now;
  final bool checkedInToday;

  /// Null when the daily reminder is off.
  final int? reminderHour;
  final int reminderMinute;

  /// Spec §7.9: reminders are fewer while exams are close.
  final bool examMode;

  final List<DateTime> examTimes;

  /// Midnight of each day an unopened letter becomes ready.
  final List<DateTime> letterDays;

  final DateTime? burnoutDueAt;

  /// The current month, if it already has enough check-in days for a recap.
  final DateTime? wrappedMonth;
}

/// Spec §12: at most two a day.
const int maxNotificationsPerDay = 2;

/// How far ahead the daily reminder is booked. It is rebooked each time the app
/// opens, so someone who stops using MindBuddy stops hearing from it: the app
/// does not nag (spec §1, principle 2).
const int reminderDaysAhead = 14;

/// iOS keeps at most 64 pending notifications.
const int maxPlannedNotifications = 50;

/// Decides what to send and when (spec §12). Pure, so it can be reasoned about
/// without a phone.
List<PlannedNotification> planNotifications(
  NotificationPlanInput input, {
  required String checkInRoute,
  required String burnoutRoute,
  required String examRoute,
  required String lettersRoute,
  required String Function(DateTime month) wrappedRoute,
}) {
  final now = input.now;
  final today = DateTime(now.year, now.month, now.day);
  final wanted = <PlannedNotification>[];

  void add(NotificationKind kind, DateTime at, String route) {
    if (!at.isAfter(now)) return;
    if (kind != NotificationKind.examMorning && _isQuiet(at)) return;
    wanted.add(PlannedNotification(kind: kind, at: at, route: route));
  }

  final reminderHour = input.reminderHour;
  if (reminderHour != null) {
    // A time chosen inside the quiet hours moves to the nearest edge.
    final (hour, minute) = switch (reminderHour) {
      >= AppConfig.quietStartHour => (AppConfig.quietStartHour - 1, 30),
      < AppConfig.quietEndHour => (AppConfig.quietEndHour, 0),
      _ => (reminderHour, input.reminderMinute),
    };
    final first = input.checkedInToday ? 1 : 0;
    // Every other day while exams are close.
    final step = input.examMode ? 2 : 1;
    for (var ahead = first; ahead < reminderDaysAhead; ahead += step) {
      add(
        NotificationKind.checkIn,
        DateTime(today.year, today.month, today.day + ahead, hour, minute),
        checkInRoute,
      );
    }
  }

  for (final exam in input.examTimes) {
    add(
      NotificationKind.examEve,
      DateTime(exam.year, exam.month, exam.day - 1, 20, 30),
      examRoute,
    );
    // Eight o'clock, or ninety minutes before an early paper.
    final eight = DateTime(exam.year, exam.month, exam.day, 8);
    final early = exam.subtract(const Duration(minutes: 90));
    final morning = early.isBefore(eight) ? early : eight;
    if (morning.hour >= 5 && morning.day == exam.day) {
      add(NotificationKind.examMorning, morning, examRoute);
    }
  }

  for (final day in input.letterDays) {
    add(
      NotificationKind.letter,
      DateTime(day.year, day.month, day.day, 17, 30),
      lettersRoute,
    );
  }

  if (input.burnoutDueAt case final due?) {
    add(
      NotificationKind.burnout,
      DateTime(due.year, due.month, due.day, 17),
      burnoutRoute,
    );
  }

  if (input.wrappedMonth case final month?) {
    add(
      NotificationKind.wrapped,
      DateTime(month.year, month.month + 1, 1, 11),
      wrappedRoute(month),
    );
  }

  return _capPerDay(wanted);
}

bool _isQuiet(DateTime at) =>
    at.hour >= AppConfig.quietStartHour || at.hour < AppConfig.quietEndHour;

List<PlannedNotification> _capPerDay(List<PlannedNotification> wanted) {
  final byDay = <DateTime, List<PlannedNotification>>{};
  for (final item in wanted) {
    final day = DateTime(item.at.year, item.at.month, item.at.day);
    byDay.putIfAbsent(day, () => []).add(item);
  }

  final kept = <PlannedNotification>[];
  for (final items in byDay.values) {
    items.sort((a, b) => a.kind.index.compareTo(b.kind.index));
    // One of each kind: two exams on one day are still one nudge.
    final seen = <NotificationKind>{};
    kept.addAll(
      items.where((i) => seen.add(i.kind)).take(maxNotificationsPerDay),
    );
  }

  kept.sort((a, b) => a.at.compareTo(b.at));
  return kept.take(maxPlannedNotifications).toList();
}
