import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// The app's source of "now".
///
/// Everything that needs the time goes through a clock so that tests can pin it
/// and demo mode can seed a believable history. Never call [DateTime.now]
/// directly outside this file.
abstract class AppClock {
  DateTime now();

  /// The user's day as `yyyy-MM-dd`.
  ///
  /// Stored alongside every check-in so that travelling across time zones does
  /// not shift which day an entry belongs to (spec §11).
  String localDate([DateTime? at]) => _dateFormat.format(at ?? now());

  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  /// True inside the late-night window, 00:00–05:00 (spec §7.14).
  bool get isLateNight {
    final h = now().hour;
    return h >= 0 && h < 5;
  }
}

class SystemClock extends AppClock {
  @override
  DateTime now() => DateTime.now();
}

/// A clock a test or demo mode can move.
class FixedClock extends AppClock {
  FixedClock(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  void set(DateTime value) => _now = value;
  void advance(Duration by) => _now = _now.add(by);
}

/// The clock the app reads. Overridden with a [FixedClock] in tests, so a
/// "today" that changes at midnight never makes a test flaky.
final appClockProvider = Provider<AppClock>((ref) => SystemClock());
