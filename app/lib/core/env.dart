import 'dart:ui' show Size;

/// Which environment this build talks to (spec §3).
enum AppEnv {
  /// No Firebase, no Worker, seeded fakes. Runs on a fresh clone with no
  /// accounts and no internet, and is the backup for a live presentation.
  demo,

  /// Firebase emulators and a locally-running Worker.
  dev,

  /// Real Firebase and the deployed Worker.
  prod;

  static const String _raw = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'demo',
  );

  /// Resolved once from `--dart-define=APP_ENV=…`. Defaults to [demo] so that a
  /// plain `flutter run` never silently reaches for a backend that is not set up.
  static final AppEnv current = AppEnv.values.firstWhere(
    (e) => e.name == _raw,
    orElse: () => AppEnv.demo,
  );

  bool get isDemo => this == AppEnv.demo;
  bool get usesFirebase => this != AppEnv.demo;
}

/// Build-time configuration. Nothing secret lives here: the Worker URL is
/// public, and Firebase client config is not a secret (spec §11).
abstract final class AppConfig {
  static AppEnv get env => AppEnv.current;

  /// Base URL of the Cloudflare Worker, e.g. `https://x.workers.dev`.
  /// Empty in demo mode, where no network call is ever made.
  static const String workerUrl = String.fromEnvironment(
    'WORKER_URL',
    defaultValue: '',
  );

  /// Host and ports for the Firebase emulators in [AppEnv.dev].
  static const String emulatorHost = String.fromEnvironment(
    'EMULATOR_HOST',
    defaultValue: '10.0.2.2',
  );
  static const int authEmulatorPort = 9099;
  static const int firestoreEmulatorPort = 8080;

  /// Every screen is designed against these two sizes (spec §4).
  static const Size smallestSupportedScreen = Size(360, 640);
  static const Size referenceScreen = Size(390, 844);

  /// The window in which the app switches to late-night mode (spec §7.14).
  static const int lateNightStartHour = 0;
  static const int lateNightEndHour = 5;

  /// Notifications are never sent inside this window, except the exam-morning
  /// nudge (spec §12).
  static const int quietStartHour = 23;
  static const int quietEndHour = 8;
}
