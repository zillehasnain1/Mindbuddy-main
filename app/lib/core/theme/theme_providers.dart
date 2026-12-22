import 'dart:async';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../local/local_prefs.dart';

/// Which theme the user has chosen.
///
/// Kept on the device, so the right theme is up on the first frame rather than
/// flashing light while the profile loads. Settings writes it to the profile
/// too, so a second phone starts in the same theme.
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    unawaited(_load());
    return ThemeMode.system;
  }

  Future<void> _load() async {
    final stored = await ref
        .read(localPrefsProvider)
        .getString(PrefKeys.themeMode);
    state = switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  void set(ThemeMode mode) {
    state = mode;
    unawaited(
      ref.read(localPrefsProvider).setString(PrefKeys.themeMode, mode.name),
    );
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

/// The interface language. `null` means "follow the phone".
///
/// Only English and Urdu are offered as interface languages (spec §5). Which
/// language Buddy replies in is a separate setting, and chat can be in any
/// language at all.
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    unawaited(_load());
    return null;
  }

  Future<void> _load() async {
    final stored = await ref
        .read(localPrefsProvider)
        .getString(PrefKeys.interfaceLocale);
    if (stored == 'en' || stored == 'ur') state = Locale(stored!);
  }

  void set(Locale? locale) {
    state = locale;
    final prefs = ref.read(localPrefsProvider);
    unawaited(
      locale == null
          ? prefs.remove(PrefKeys.interfaceLocale)
          : prefs.setString(PrefKeys.interfaceLocale, locale.languageCode),
    );
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);

/// True when the interface is being shown in Urdu script, which switches the
/// body font to Noto Nastaliq Urdu and lays the app out right-to-left.
final urduScriptProvider = Provider<bool>((ref) {
  final locale = ref.watch(localeProvider);
  if (locale != null) return locale.languageCode == 'ur';
  return PlatformDispatcher.instance.locale.languageCode == 'ur';
});
