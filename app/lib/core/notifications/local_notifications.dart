import 'dart:io' show Platform;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../env.dart';
import '../logging.dart';

/// A notification with its words, ready to hand to the phone.
class NotificationMessage {
  const NotificationMessage({
    required this.at,
    required this.title,
    required this.body,
    required this.route,
  });

  final DateTime at;

  /// Shown on a lock screen, so neither line may reveal anything about how the
  /// user is doing (spec §12).
  final String title;
  final String body;
  final String route;
}

/// Notifications made by this phone, for this phone (spec §12). There is no
/// push service: nothing about the user goes anywhere to make these appear.
abstract interface class LocalNotifications {
  /// Sets up the plugin. [onOpen] receives the route of a tapped notification,
  /// including the one that launched the app.
  Future<void> start(void Function(String route) onOpen);

  Future<bool> isAllowed();

  /// Shows the phone's own permission prompt. Returns the answer.
  Future<bool> askPermission();

  /// Opens this app's page in the phone's own settings, for a user who said no
  /// and changed their mind.
  Future<void> openPhoneSettings();

  /// Replaces every planned notification with [messages].
  Future<void> replacePlanned(List<NotificationMessage> messages);

  /// The one notification the focus timer owns.
  Future<void> scheduleTimer(NotificationMessage message);

  Future<void> cancelTimer();

  /// Part of signing out and of account deletion (spec §11).
  Future<void> cancelAll();
}

class PluginLocalNotifications implements LocalNotifications {
  PluginLocalNotifications();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _timerId = 1;
  static const int _firstPlannedId = 1000;

  Future<void>? _started;

  /// Replacing is several plugin calls, so two at once could interleave.
  Future<void> _queue = Future<void>.value();

  static const NotificationDetails _reminderDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Reminders',
      channelDescription: 'Quiet reminders you turned on in Settings.',
    ),
    iOS: DarwinNotificationDetails(),
  );

  static const NotificationDetails _timerDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'timer',
      'Focus timer',
      channelDescription: 'Tells you when a focus round or a break is over.',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  @override
  Future<void> start(void Function(String route) onOpen) =>
      _started ??= _start(onOpen);

  Future<void> _start(void Function(String route) onOpen) async {
    void open(NotificationResponse? response) {
      final route = response?.payload;
      if (route != null && route.startsWith('/')) onOpen(route);
    }

    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_stat_buddy'),
          // Permission is asked for in context, never at launch (spec §12).
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: open,
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        open(launch?.notificationResponse);
      }
    } on Object catch (error) {
      Log.failure('notifications.start', error.runtimeType.toString());
    }
  }

  @override
  Future<bool> isAllowed() async {
    try {
      if (Platform.isIOS) {
        final options = await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.checkPermissions();
        return options?.isEnabled ?? false;
      }
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.areNotificationsEnabled() ??
          false;
    } on Object catch (error) {
      Log.failure('notifications.isAllowed', error.runtimeType.toString());
      return false;
    }
  }

  @override
  Future<bool> askPermission() async {
    try {
      if (Platform.isIOS) {
        return await _plugin
                .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin
                >()
                ?.requestPermissions(alert: true, sound: true) ??
            false;
      }
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    } on Object catch (error) {
      Log.failure('notifications.ask', error.runtimeType.toString());
      return false;
    }
  }

  @override
  Future<void> openPhoneSettings() async {
    try {
      if (Platform.isIOS) {
        await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.openAppNotificationSettings();
        return;
      }
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.openAppNotificationSettings();
    } on Object catch (error) {
      Log.failure('notifications.settings', error.runtimeType.toString());
    }
  }

  @override
  Future<void> replacePlanned(List<NotificationMessage> messages) =>
      _enqueue('replace', () async {
        final pending = await _plugin.pendingNotificationRequests();
        for (final request in pending) {
          if (request.id >= _firstPlannedId) {
            await _plugin.cancel(id: request.id);
          }
        }
        if (messages.isEmpty || !await isAllowed()) return;

        for (final (index, message) in messages.indexed) {
          await _schedule(_firstPlannedId + index, message, _reminderDetails);
        }
      });

  @override
  Future<void> scheduleTimer(NotificationMessage message) =>
      _enqueue('timer', () => _schedule(_timerId, message, _timerDetails));

  @override
  Future<void> cancelTimer() =>
      _enqueue('cancelTimer', () => _plugin.cancel(id: _timerId));

  @override
  Future<void> cancelAll() => _enqueue('cancelAll', _plugin.cancelAll);

  Future<void> _schedule(
    int id,
    NotificationMessage message,
    NotificationDetails details,
  ) async {
    await _useCurrentTimeZone();
    final at = tz.TZDateTime(
      tz.local,
      message.at.year,
      message.at.month,
      message.at.day,
      message.at.hour,
      message.at.minute,
      message.at.second,
    );
    if (!at.isAfter(tz.TZDateTime.now(tz.local))) return;

    await _plugin.zonedSchedule(
      id: id,
      title: message.title,
      body: message.body,
      scheduledDate: at,
      notificationDetails: details,
      payload: message.route,
      // Inexact on purpose: a reminder a few minutes late is fine, and exact
      // alarms need a permission this app has no good reason to hold.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static bool _zonesLoaded = false;

  /// Read every time rather than once, so a flight is noticed (spec §12).
  Future<void> _useCurrentTimeZone() async {
    if (!_zonesLoaded) {
      tz_data.initializeTimeZones();
      _zonesLoaded = true;
    }
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
  }

  Future<void> _enqueue(String what, Future<void> Function() action) {
    return _queue = _queue.then((_) async {
      try {
        await (_started ?? Future<void>.value());
        await action();
      } on Object catch (error) {
        // A reminder that cannot be booked must not break the screen that
        // asked for it.
        Log.failure('notifications.$what', error.runtimeType.toString());
      }
    });
  }
}

/// For demo mode and tests: remembers, and shows nothing.
class FakeLocalNotifications implements LocalNotifications {
  List<NotificationMessage> planned = const [];
  NotificationMessage? timer;
  bool allowed = true;

  @override
  Future<void> start(void Function(String route) onOpen) async {}

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> askPermission() async => allowed;

  @override
  Future<void> openPhoneSettings() async {}

  @override
  Future<void> replacePlanned(List<NotificationMessage> messages) async =>
      planned = messages;

  @override
  Future<void> scheduleTimer(NotificationMessage message) async =>
      timer = message;

  @override
  Future<void> cancelTimer() async => timer = null;

  @override
  Future<void> cancelAll() async {
    planned = const [];
    timer = null;
  }
}

final localNotificationsProvider = Provider<LocalNotifications>((ref) {
  if (AppConfig.env.isDemo) return FakeLocalNotifications();
  return PluginLocalNotifications();
});
