import 'package:flutter_test/flutter_test.dart';
import 'package:mindbuddy/core/env.dart';

void main() {
  group('AppEnv', () {
    test('defaults to demo so a plain run never reaches a backend', () {
      // No --dart-define is set when `flutter test` runs, which is exactly the
      // situation of a fresh clone.
      expect(AppEnv.current, AppEnv.demo);
      expect(AppConfig.env.isDemo, isTrue);
    });

    test('demo mode does not use Firebase', () {
      expect(AppEnv.demo.usesFirebase, isFalse);
      expect(AppEnv.dev.usesFirebase, isTrue);
      expect(AppEnv.prod.usesFirebase, isTrue);
    });

    test('the Worker URL is empty unless it was supplied at build time', () {
      expect(AppConfig.workerUrl, isEmpty);
    });

    test('the quiet window matches spec §12', () {
      expect(AppConfig.quietStartHour, 23);
      expect(AppConfig.quietEndHour, 8);
    });

    test('the late-night window matches spec §7.14', () {
      expect(AppConfig.lateNightStartHour, 0);
      expect(AppConfig.lateNightEndHour, 5);
    });
  });
}
