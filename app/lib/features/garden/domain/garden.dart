import '../../../core/theme/mood.dart';
import '../../checkin/domain/check_in.dart';

/// The three teaching terms at universities in Pakistan. Each has its own
/// scenery (spec §7.10: "new scenery each semester").
enum GardenSeason { spring, summer, autumn }

/// One semester's garden.
class GardenSemester implements Comparable<GardenSemester> {
  const GardenSemester(this.year, this.season);

  /// The year the semester started: January belongs to the autumn before it.
  final int year;
  final GardenSeason season;

  static GardenSemester of(DateTime day) => switch (day.month) {
    1 => GardenSemester(day.year - 1, GardenSeason.autumn),
    <= 6 => GardenSemester(day.year, GardenSeason.spring),
    <= 8 => GardenSemester(day.year, GardenSeason.summer),
    _ => GardenSemester(day.year, GardenSeason.autumn),
  };

  @override
  int compareTo(GardenSemester other) => year != other.year
      ? year.compareTo(other.year)
      : season.index.compareTo(other.season.index);

  @override
  bool operator ==(Object other) =>
      other is GardenSemester && other.year == year && other.season == season;

  @override
  int get hashCode => Object.hash(year, season);
}

/// One plant: one day with at least one check-in.
///
/// There is no plant for a missed day and no gap where one would have been:
/// nothing here counts what the user did not do (spec §1, principle 2).
class GardenPlant {
  const GardenPlant({required this.day, required this.checkIns});

  final DateTime day;

  /// That day's check-ins, oldest first. Never empty.
  final List<CheckIn> checkIns;

  /// The day's latest mood colours the plant.
  Mood get mood => checkIns.last.mood;

  /// Varies height and lean, and stays the same every time it is drawn.
  int get seed => day.year * 400 + day.month * 31 + day.day;
}

/// Groups check-ins into gardens. Derived every time and never stored
/// (spec §11).
Map<GardenSemester, List<GardenPlant>> growGarden(List<CheckIn> checkIns) {
  final byDay = <String, List<CheckIn>>{};
  for (final checkIn in checkIns) {
    byDay.putIfAbsent(checkIn.localDate, () => []).add(checkIn);
  }

  final out = <GardenSemester, List<GardenPlant>>{};
  for (final key in byDay.keys.toList()..sort()) {
    final day = DateTime.tryParse(key);
    if (day == null) continue;
    final entries = byDay[key]!..sort((a, b) => a.at.compareTo(b.at));
    out
        .putIfAbsent(GardenSemester.of(day), () => [])
        .add(GardenPlant(day: day, checkIns: entries));
  }
  return out;
}
