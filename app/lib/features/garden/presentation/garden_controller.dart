import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../home/presentation/home_controller.dart';
import '../domain/garden.dart';

/// How far back the garden and Mood Wrapped look: about two years of terms.
const int historyDays = 730;

/// Every semester's garden, computed on the phone from the check-ins.
final gardenProvider =
    Provider<AsyncValue<Map<GardenSemester, List<GardenPlant>>>>(
      (ref) =>
          ref.watch(recentCheckInsProvider(historyDays)).whenData(growGarden),
    );
