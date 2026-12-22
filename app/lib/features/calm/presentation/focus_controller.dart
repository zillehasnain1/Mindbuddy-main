import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../../core/notifications/local_notifications.dart';
import '../../../core/time/app_clock.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'exercise_controller.dart';

enum FocusPhase { focus, rest }

enum FocusStatus {
  /// Nothing started yet.
  ready,
  running,
  paused,

  /// The phase ran out; waiting for a tap to start the next one.
  finished,
}

class FocusTimerState {
  const FocusTimerState({
    this.focusMinutes = 25,
    this.restMinutes = 5,
    this.phase = FocusPhase.focus,
    this.status = FocusStatus.ready,
    this.endsAt,
    this.left,
    this.rounds = 0,
  });

  final int focusMinutes;
  final int restMinutes;
  final FocusPhase phase;
  final FocusStatus status;

  /// While running. A moment, not a countdown, so the time stays right while
  /// the phone is asleep or the app is in the background.
  final DateTime? endsAt;

  /// While paused.
  final Duration? left;

  /// Focus rounds finished this session.
  final int rounds;

  Duration get length =>
      Duration(minutes: phase == FocusPhase.focus ? focusMinutes : restMinutes);

  Duration remaining(DateTime now) => switch (status) {
    FocusStatus.ready => length,
    FocusStatus.paused => left ?? length,
    FocusStatus.finished => Duration.zero,
    FocusStatus.running =>
      endsAt!.isAfter(now) ? endsAt!.difference(now) : Duration.zero,
  };

  FocusTimerState copyWith({
    int? focusMinutes,
    int? restMinutes,
    FocusPhase? phase,
    FocusStatus? status,
    DateTime? endsAt,
    Duration? left,
    int? rounds,
  }) => FocusTimerState(
    focusMinutes: focusMinutes ?? this.focusMinutes,
    restMinutes: restMinutes ?? this.restMinutes,
    phase: phase ?? this.phase,
    status: status ?? this.status,
    endsAt: endsAt ?? this.endsAt,
    left: left ?? this.left,
    rounds: rounds ?? this.rounds,
  );
}

/// The focus timer (spec §7.7): 25 and 5 by default, adjustable, and it goes on
/// in the background, where a notification says when the round is over.
class FocusTimerController extends Notifier<FocusTimerState> {
  Timer? _end;

  /// Set by the screen, which knows the language.
  AppLocalizations? _words;

  @override
  FocusTimerState build() {
    ref.onDispose(() => _end?.cancel());
    return const FocusTimerState();
  }

  void setFocusMinutes(int minutes) =>
      state = state.copyWith(focusMinutes: minutes);

  void setRestMinutes(int minutes) =>
      state = state.copyWith(restMinutes: minutes);

  Future<void> start(AppLocalizations l) async {
    _words = l;
    final now = ref.read(appClockProvider).now();
    final left = state.remaining(now);
    final endsAt = now.add(left);
    state = state.copyWith(status: FocusStatus.running, endsAt: endsAt);
    _end?.cancel();
    _end = Timer(left, _finish);

    final notifications = ref.read(localNotificationsProvider);
    // Asked here because this is the moment it is useful. A "no" costs only
    // the notification: the timer still runs.
    if (!await notifications.isAllowed()) await notifications.askPermission();
    if (state.status != FocusStatus.running || state.endsAt != endsAt) return;

    final focus = state.phase == FocusPhase.focus;
    await notifications.scheduleTimer(
      NotificationMessage(
        at: endsAt,
        title: focus ? l.focusNotifyFocusTitle : l.focusNotifyRestTitle,
        body: focus ? l.focusNotifyFocusBody : l.focusNotifyRestBody,
        route: Routes.calmExercise('focus'),
      ),
    );
  }

  void pause() {
    if (state.status != FocusStatus.running) return;
    final left = state.remaining(ref.read(appClockProvider).now());
    _stopClock();
    state = state.copyWith(status: FocusStatus.paused, left: left);
  }

  /// Moves on to the break, or back to focus, and starts it.
  Future<void> startNext() async {
    state = state.copyWith(
      phase: state.phase == FocusPhase.focus
          ? FocusPhase.rest
          : FocusPhase.focus,
      status: FocusStatus.ready,
    );
    final words = _words;
    if (words != null) await start(words);
  }

  /// Ends the session. Rounds already finished are already recorded.
  void stop() {
    _stopClock();
    state = FocusTimerState(
      focusMinutes: state.focusMinutes,
      restMinutes: state.restMinutes,
    );
  }

  void _stopClock() {
    _end?.cancel();
    _end = null;
    unawaited(ref.read(localNotificationsProvider).cancelTimer());
  }

  /// Ends the round if its time is up. A phone that slept can hold [Timer] back,
  /// so the screen asks as well.
  void check() {
    if (state.status != FocusStatus.running) return;
    final left = state.remaining(ref.read(appClockProvider).now());
    if (left > Duration.zero) return;
    _end?.cancel();
    _finish();
  }

  void _finish() {
    final wasFocus = state.phase == FocusPhase.focus;
    state = state.copyWith(
      status: FocusStatus.finished,
      rounds: wasFocus ? state.rounds + 1 : state.rounds,
    );
    if (wasFocus) {
      unawaited(
        ref
            .read(exerciseRecorderProvider.notifier)
            .record(exercise: 'focus-timer', seconds: state.length.inSeconds),
      );
    }
  }
}

final focusTimerProvider =
    NotifierProvider<FocusTimerController, FocusTimerState>(
      FocusTimerController.new,
    );
