import 'package:flutter_test/flutter_test.dart';
import 'package:mindbuddy/core/time/app_clock.dart';

void main() {
  group('AppClock.localDate', () {
    test('formats the user’s day as yyyy-MM-dd', () {
      final clock = FixedClock(DateTime(2026, 3, 7, 14, 30));
      expect(clock.localDate(), '2026-03-07');
    });

    test('pads single-digit months and days', () {
      final clock = FixedClock(DateTime(2026, 1, 2));
      expect(clock.localDate(), '2026-01-02');
    });

    test('a day does not shift when the clock crosses midnight', () {
      final clock = FixedClock(DateTime(2026, 3, 7, 23, 59));
      expect(clock.localDate(), '2026-03-07');
      clock.advance(const Duration(minutes: 2));
      expect(clock.localDate(), '2026-03-08');
    });

    test('an explicit instant overrides now', () {
      final clock = FixedClock(DateTime(2026, 3, 7));
      expect(clock.localDate(DateTime(2025, 12, 31)), '2025-12-31');
    });
  });

  group('AppClock.isLateNight', () {
    test('is true from midnight until 05:00', () {
      for (final hour in [0, 1, 3, 4]) {
        expect(
          FixedClock(DateTime(2026, 3, 7, hour)).isLateNight,
          isTrue,
          reason: '$hour:00 should be late night',
        );
      }
    });

    test('is false from 05:00 onwards', () {
      for (final hour in [5, 9, 17, 22, 23]) {
        expect(
          FixedClock(DateTime(2026, 3, 7, hour)).isLateNight,
          isFalse,
          reason: '$hour:00 should not be late night',
        );
      }
    });
  });
}
