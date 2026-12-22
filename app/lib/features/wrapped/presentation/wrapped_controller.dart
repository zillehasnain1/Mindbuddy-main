import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/app_clock.dart';
import '../../garden/presentation/garden_controller.dart';
import '../../home/presentation/home_controller.dart';
import '../domain/wrapped_summary.dart';

/// Every finished month with enough check-in days, newest first.
///
/// This month is not included: a recap is ready on the 1st (spec §7.11).
final wrappedMonthsProvider = Provider<AsyncValue<List<WrappedSummary>>>((ref) {
  final now = ref.watch(appClockProvider).now();
  return ref.watch(recentCheckInsProvider(historyDays)).whenData((checkIns) {
    final months = <String>{
      for (final checkIn in checkIns)
        if (checkIn.localDate.length >= 7) checkIn.localDate.substring(0, 7),
    }..remove(monthKey(now));

    return [
      for (final key in months.toList()..sort((a, b) => b.compareTo(a)))
        if (monthFromKey(key) case final month?)
          ?WrappedSummary.from(month, checkIns),
    ];
  });
});
