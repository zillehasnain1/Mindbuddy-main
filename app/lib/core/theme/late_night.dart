import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../local/local_prefs.dart';
import '../time/app_clock.dart';

/// Whether the user lets the app quieten itself between midnight and five
/// (spec §7.14: "can be switched off"). On unless they say otherwise.
class LateNightSetting extends Notifier<bool> {
  @override
  bool build() {
    unawaited(_load());
    return true;
  }

  Future<void> _load() async {
    final off = await ref
        .read(localPrefsProvider)
        .getFlag(PrefKeys.lateNightOff);
    if (ref.mounted && off) state = false;
  }

  Future<void> set({required bool on}) async {
    state = on;
    await ref
        .read(localPrefsProvider)
        .setFlag(PrefKeys.lateNightOff, value: !on);
  }
}

final lateNightSettingProvider = NotifierProvider<LateNightSetting, bool>(
  LateNightSetting.new,
);

/// Whether it is between 00:00 and 05:00 where the user is.
///
/// `AppEffects` asks again every minute, so the theme changes at midnight
/// without the app being reopened.
class LateNightHours extends Notifier<bool> {
  @override
  bool build() => ref.watch(appClockProvider).isLateNight;

  void refresh() => state = ref.read(appClockProvider).isLateNight;
}

final lateNightHoursProvider = NotifierProvider<LateNightHours, bool>(
  LateNightHours.new,
);

/// Late-night mode: dimmer colours, slower movement and a wind-down on Home.
/// It never blocks anything (spec §7.14).
final lateNightProvider = Provider<bool>(
  (ref) =>
      ref.watch(lateNightSettingProvider) && ref.watch(lateNightHoursProvider),
);

/// Tells widgets with no provider access, like Buddy, to move more softly.
class LateNightScope extends InheritedWidget {
  const LateNightScope({super.key, required this.on, required super.child});

  final bool on;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LateNightScope>()?.on ?? false;

  @override
  bool updateShouldNotify(LateNightScope oldWidget) => oldWidget.on != on;
}
