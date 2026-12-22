import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/notifications/local_notifications.dart';
import '../core/theme/late_night.dart';
import '../core/time/app_clock.dart';
import '../features/auth/domain/auth_state.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/calm/presentation/focus_controller.dart';
import '../features/exam/presentation/exam_controller.dart';
import '../features/home/presentation/home_controller.dart';
import '../features/reminders/presentation/reminder_controller.dart';
import 'router.dart';
import 'routes.dart';

/// The things the app does that no single screen owns: booking reminders,
/// opening the screen a tapped notification names, and noticing that the day or
/// the hour has changed.
class AppEffects extends ConsumerStatefulWidget {
  const AppEffects({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppEffects> createState() => _AppEffectsState();
}

class _AppEffectsState extends ConsumerState<AppEffects>
    with WidgetsBindingObserver {
  Timer? _minute;
  late String _today;

  /// A tapped notification can start the app, long before anyone knows who is
  /// signed in. Its route waits here until the app is ready for it.
  String? _pendingRoute;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _today = ref.read(appClockProvider).localDate();
    _minute = Timer.periodic(const Duration(minutes: 1), (_) => _checkTime());

    unawaited(ref.read(localNotificationsProvider).start(_open));
    ref
      ..listenManual(reminderMessagesProvider, (_, messages) {
        if (messages == null) return;
        unawaited(
          ref.read(localNotificationsProvider).replacePlanned(messages),
        );
      }, fireImmediately: true)
      ..listenManual(authSnapshotProvider, (_, next) {
        if (next.stage == AuthStage.ready) _openPending();
      });
  }

  @override
  void dispose() {
    _minute?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _checkTime();
    // A new time zone, or a permission changed in the phone's settings.
    ref
      ..invalidate(notificationsAllowedProvider)
      ..invalidate(reminderMessagesProvider);
  }

  void _checkTime() {
    ref.read(lateNightHoursProvider.notifier).refresh();
    ref.read(focusTimerProvider.notifier).check();

    final today = ref.read(appClockProvider).localDate();
    if (today == _today) return;
    _today = today;
    // "Today" was worked out when these were first read.
    ref
      ..invalidate(todayCheckInsProvider)
      ..invalidate(recentCheckInsProvider)
      ..invalidate(examModeProvider);
  }

  void _open(String route) {
    _pendingRoute = route;
    _openPending();
  }

  void _openPending() {
    if (ref.read(authSnapshotProvider).stage != AuthStage.ready) return;
    final route = _pendingRoute;
    if (route == null) return;
    _pendingRoute = null;

    // After this frame, so the router has already left the splash screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final router = ref.read(routerProvider)..go(Routes.home);
      if (route != Routes.home) unawaited(router.push<void>(route));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
