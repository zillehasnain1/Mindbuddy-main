import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buddy/mood_picker.dart';
import '../../burnout/domain/burnout_record.dart';
import '../domain/insight_range.dart';

/// The charts on Insights (spec §7.6).
///
/// Every one of them carries a text summary for screen readers: a chart with
/// no summary is a blank rectangle to anyone using TalkBack, and this screen
/// is where the app's whole point lives.

/// Mood by day, as bars, with Buddy's face on the tallest few (spec §7.6).
///
/// The 1-to-5 scale is a display scale and the info sheet says so — it is not
/// a measurement of how good a day was.
class MoodBarChart extends StatelessWidget {
  const MoodBarChart({super.key, required this.days});

  final List<DaySummary> days;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    // A week shows every day; a longer range would collide, so faces are left
    // to the week view and the bars stay plain.
    final showFaces = days.length <= 10;

    return Semantics(
      label: _summary(l),
      excludeSemantics: true,
      child: SizedBox(
        height: showFaces ? 196 : 160,
        child: BarChart(
          BarChartData(
            minY: 0,
            maxY: 5,
            alignment: BarChartAlignment.spaceAround,
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 1,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: colors.track, strokeWidth: 1),
            ),
            barTouchData: const BarTouchData(enabled: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: const AxisTitles(),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  // Room for the label at the user's own text size.
                  reservedSize:
                      (showFaces ? 28 : 6) +
                      MediaQuery.textScalerOf(context).scale(18),
                  getTitlesWidget: (value, meta) {
                    final index = value.round();
                    if (index < 0 || index >= days.length) {
                      return const SizedBox.shrink();
                    }
                    final day = days[index];
                    // On a month or a semester, label every fifth day only.
                    if (!showFaces && index % 5 != 0) {
                      return const SizedBox.shrink();
                    }

                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (showFaces && day.mood != null)
                            Buddy(
                              mood: day.mood!,
                              size: 22,
                              animate: false,
                              semanticLabel: '',
                            ),
                          Text(
                            showFaces
                                ? DateFormat.E(
                                    Localizations.localeOf(context).toString(),
                                  ).format(day.date)[0]
                                : DateFormat.d().format(day.date),
                            style: context.text.labelSmall?.copyWith(
                              color: colors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            barGroups: [
              for (var index = 0; index < days.length; index++)
                BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: days[index].moodValue ?? 0,
                      width: showFaces ? 18 : 6,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6),
                      ),
                      color: days[index].mood == null
                          ? colors.track
                          : colors.mood(days[index].mood!).body,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// What a screen reader is told instead of the bars.
  String _summary(AppLocalizations l) {
    final withCheckIn = days.where((day) => day.hasCheckIn).toList();
    if (withCheckIn.isEmpty) return l.insightsMoodChartEmpty;

    final mean =
        withCheckIn.map((day) => day.moodValue ?? 0).reduce((a, b) => a + b) /
        withCheckIn.length;

    return l.insightsMoodChartSummary(
      withCheckIn.length,
      days.length,
      mean.toStringAsFixed(1),
    );
  }
}

/// Stress as a line (spec §7.6). Days without a stress answer leave a gap
/// rather than a zero — "not said" is not "no stress".
class StressLineChart extends StatelessWidget {
  const StressLineChart({super.key, required this.days});

  final List<DaySummary> days;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    final spots = <FlSpot>[
      for (var index = 0; index < days.length; index++)
        if (days[index].stress case final stress?)
          FlSpot(index.toDouble(), stress),
    ];

    if (spots.isEmpty) {
      return Semantics(
        label: l.insightsStressChartEmpty,
        child: Text(
          l.insightsStressChartEmpty,
          style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
        ),
      );
    }

    final mean =
        spots.map((spot) => spot.y).reduce((a, b) => a + b) / spots.length;

    return Semantics(
      label: l.insightsStressChartSummary(
        spots.length,
        mean.toStringAsFixed(1),
      ),
      excludeSemantics: true,
      child: SizedBox(
        height: 140,
        child: LineChart(
          LineChartData(
            minY: 0,
            maxY: 10,
            minX: 0,
            maxX: (days.length - 1).toDouble(),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 5,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: colors.track, strokeWidth: 1),
            ),
            lineTouchData: const LineTouchData(enabled: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              bottomTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  interval: 5,
                  getTitlesWidget: (value, meta) => Text(
                    value.toStringAsFixed(0),
                    style: context.text.labelSmall?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
                ),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.2,
                barWidth: 3,
                color: colors.ink,
                dotData: FlDotData(
                  show: spots.length <= 14,
                  getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                    radius: 3,
                    color: colors.ink,
                    strokeWidth: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mood share as a donut (spec §7.6).
class MoodShareDonut extends StatelessWidget {
  const MoodShareDonut({super.key, required this.counts});

  final Map<Mood, int> counts;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    final total = counts.values.fold<int>(0, (sum, count) => sum + count);
    if (total == 0) {
      return Text(
        l.insightsShareEmpty,
        style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
      );
    }

    final parts = [
      for (final mood in MoodPicker.order)
        if ((counts[mood] ?? 0) > 0) (mood, counts[mood]!),
    ];

    return Semantics(
      label: parts
          .map(
            (part) => l.insightsSharePart(
              moodLabel(l, part.$1),
              ((part.$2 / total) * 100).round(),
            ),
          )
          .join(', '),
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox(
            height: 160,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 44,
                sectionsSpace: 2,
                sections: [
                  for (final part in parts)
                    PieChartSectionData(
                      value: part.$2.toDouble(),
                      color: colors.mood(part.$1).body,
                      radius: 28,
                      showTitle: false,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          // The colours never carry the meaning on their own (spec §4).
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.xs,
            alignment: WrapAlignment.center,
            children: [
              for (final part in parts)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: ShapeDecoration(
                        color: colors.mood(part.$1).body,
                        shape: const CircleBorder(),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${moodLabel(l, part.$1)} '
                      '${((part.$2 / total) * 100).round()}%',
                      style: context.text.labelSmall,
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A month at a glance, one square a day (spec §7.6).
class MoodCalendar extends StatelessWidget {
  const MoodCalendar({super.key, required this.days});

  final List<DaySummary> days;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    final shown = days.length <= 35 ? days : days.sublist(days.length - 35);

    return Semantics(
      label: l.insightsCalendarSummary(
        shown.where((day) => day.hasCheckIn).length,
        shown.length,
      ),
      excludeSemantics: true,
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final day in shown)
            Tooltip(
              message: DateFormat.MMMd(
                Localizations.localeOf(context).toString(),
              ).format(day.date),
              child: Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: day.mood == null
                      ? colors.track
                      : colors.mood(day.mood!).tint,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                ),
                child: Text(
                  DateFormat.d().format(day.date),
                  style: context.text.labelSmall?.copyWith(
                    color: day.mood == null ? colors.inkMuted : colors.ink,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Burnout overall scores over time (spec §7.6).
///
/// Points, not a line: two screenings a month apart are two moments, and
/// joining them up draws a trend that is not there.
class BurnoutHistoryChart extends StatelessWidget {
  const BurnoutHistoryChart({super.key, required this.records});

  final List<BurnoutRecord> records;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    if (records.isEmpty) {
      return Text(
        l.insightsBurnoutEmpty,
        style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
      );
    }

    final format = DateFormat.MMMd(Localizations.localeOf(context).toString());

    return Semantics(
      label: records
          .map(
            (record) => l.insightsBurnoutPoint(
              format.format(record.completedAt),
              record.result.overall.toStringAsFixed(0),
            ),
          )
          .join(', '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final record in records)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.xs),
              child: Row(
                children: [
                  SizedBox(
                    width: 72,
                    child: Text(
                      format.format(record.completedAt),
                      style: context.text.labelSmall?.copyWith(
                        color: colors.inkMuted,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(999),
                      ),
                      child: SizedBox(
                        height: 10,
                        child: ColoredBox(
                          color: colors.track,
                          child: FractionallySizedBox(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: (record.result.overall / 100).clamp(
                              0,
                              1,
                            ),
                            child: ColoredBox(color: colors.ink),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.xs),
                  Text(
                    record.result.overall.toStringAsFixed(0),
                    style: context.text.labelSmall,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
