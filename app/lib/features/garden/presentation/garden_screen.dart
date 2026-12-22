import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/time/app_clock.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buddy/mood_picker.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../../checkin/domain/check_in.dart';
import '../../checkin/presentation/check_in_sheet.dart' show tagLabel;
import '../../home/presentation/home_controller.dart';
import '../domain/garden.dart';
import 'garden_controller.dart';
import 'plant_painter.dart';

/// The mood garden (spec §7.10). One plant for each day with a check-in.
class GardenScreen extends ConsumerStatefulWidget {
  const GardenScreen({super.key});

  @override
  ConsumerState<GardenScreen> createState() => _GardenScreenState();
}

class _GardenScreenState extends ConsumerState<GardenScreen> {
  GardenSemester? _chosen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final garden = ref.watch(gardenProvider);
    final data = garden.value;
    final semesters = (data?.keys.toList() ?? [])..sort();
    final current = GardenSemester.of(ref.watch(appClockProvider).now());
    final shown = _chosen ?? (semesters.isEmpty ? current : semesters.last);
    final plants = data?[shown] ?? const <GardenPlant>[];

    return AppScaffold(
      title: l.gardenTitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.gardenSubtitle,
            style: context.text.bodyLarge?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.md),

          if (data == null && garden.hasError)
            AppEmptyState(
              headline: l.gardenErrorHeadline,
              body: l.gardenErrorBody,
              action: AppButton(
                label: l.actionRetry,
                tone: AppButtonTone.secondary,
                onPressed: () =>
                    ref.invalidate(recentCheckInsProvider(historyDays)),
              ),
            )
          else if (data == null)
            AppLoadingBlock(height: 260, label: l.loading)
          else if (semesters.isEmpty)
            AppEmptyState(
              headline: l.gardenEmptyHeadline,
              body: l.gardenEmptyBody,
              action: AppButton(
                label: l.insightsGoCheckIn,
                onPressed: () => context.go(Routes.home),
              ),
            )
          else ...[
            if (semesters.length > 1) ...[
              Wrap(
                spacing: AppSpace.xs,
                runSpacing: AppSpace.xs,
                children: [
                  for (final semester in semesters.reversed)
                    AppChip(
                      label: _semesterLabel(l, semester),
                      selected: semester == shown,
                      onTap: () => setState(() => _chosen = semester),
                    ),
                ],
              ),
              const SizedBox(height: AppSpace.sm),
            ] else ...[
              Text(_semesterLabel(l, shown), style: context.text.titleLarge),
              const SizedBox(height: AppSpace.xs),
            ],
            _Plot(
              season: shown.season,
              plants: plants,
              onTap: (plant) => _showDay(context, plant),
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              l.gardenCount(plants.length),
              textAlign: TextAlign.center,
              style: context.text.titleMedium,
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              l.gardenHint,
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
            ),
          ],
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }

  String _semesterLabel(AppLocalizations l, GardenSemester semester) {
    final year = '${semester.year}';
    return switch (semester.season) {
      GardenSeason.spring => l.gardenSpring(year),
      GardenSeason.summer => l.gardenSummer(year),
      GardenSeason.autumn => l.gardenAutumn(year),
    };
  }

  /// "Tap one to see that day."
  Future<void> _showDay(BuildContext context, GardenPlant plant) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.screen,
              0,
              AppSpace.screen,
              AppSpace.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Plant(
                    mood: plant.mood,
                    colors: sheetContext.colors.mood(plant.mood),
                    seed: plant.seed,
                    size: const Size(110, 140),
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  DateFormat.yMMMMEEEEd(
                    Localizations.localeOf(sheetContext).toLanguageTag(),
                  ).format(plant.day),
                  textAlign: TextAlign.center,
                  style: sheetContext.text.titleLarge,
                ),
                const SizedBox(height: AppSpace.sm),
                for (final checkIn in plant.checkIns) ...[
                  _DayEntry(checkIn: checkIn),
                  const SizedBox(height: AppSpace.xs),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DayEntry extends StatelessWidget {
  const _DayEntry({required this.checkIn});

  final CheckIn checkIn;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final muted = context.text.bodySmall?.copyWith(color: colors.inkMuted);
    final sleep = checkIn.sleepHours;
    final note = checkIn.note?.trim() ?? '';

    return AppCard(
      color: colors.mood(checkIn.mood).tint,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Buddy(mood: checkIn.mood, size: 44, animate: false),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  moodLabel(l, checkIn.mood),
                  style: context.text.titleMedium,
                ),
                if (checkIn.stress != null)
                  Text(l.gardenStress(checkIn.stress!), style: muted),
                if (sleep != null)
                  Text(
                    l.gardenSleep(NumberFormat('0.#').format(sleep)),
                    style: muted,
                  ),
                if (checkIn.allTags.isNotEmpty)
                  Text(
                    checkIn.allTags.map((t) => tagLabel(l, t)).join(' · '),
                    style: muted,
                  ),
                if (note.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(note, style: context.text.bodyMedium),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The plot itself: sky and hills, then terraces of plants.
class _Plot extends StatelessWidget {
  const _Plot({
    required this.season,
    required this.plants,
    required this.onTap,
  });

  final GardenSeason season;
  final List<GardenPlant> plants;
  final ValueChanged<GardenPlant> onTap;

  static const double _rowHeight = 88;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scenery = _Scenery.of(season, dark: dark);
    final locale = Localizations.localeOf(context).toLanguageTag();

    return ClipRRect(
      borderRadius: AppRadius.largeCardAll,
      child: ColoredBox(
        color: scenery.ground,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final perRow = (constraints.maxWidth / 62).floor().clamp(4, 8);
            final width = constraints.maxWidth / perRow;
            final rows = <List<GardenPlant>>[
              for (var i = 0; i < plants.length; i += perRow)
                plants.sublist(i, (i + perRow).clamp(0, plants.length)),
            ];

            return Column(
              children: [
                CustomPaint(
                  size: Size(constraints.maxWidth, 120),
                  painter: _SkyPainter(scenery),
                ),
                for (final (index, row) in rows.indexed)
                  ColoredBox(
                    color: index.isEven ? scenery.ground : scenery.groundAlt,
                    child: SizedBox(
                      height: _rowHeight,
                      width: double.infinity,
                      child: Row(
                        children: [
                          for (final plant in row)
                            Semantics(
                              button: true,
                              label:
                                  '${DateFormat.MMMMd(locale).format(plant.day)}, '
                                  '${moodLabel(l, plant.mood)}',
                              onTap: () => onTap(plant),
                              excludeSemantics: true,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => onTap(plant),
                                child: Plant(
                                  mood: plant.mood,
                                  colors: context.colors.mood(plant.mood),
                                  seed: plant.seed,
                                  size: Size(width, _rowHeight - 6),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpace.md),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The colours of one season's scenery.
class _Scenery {
  const _Scenery({
    required this.sky,
    required this.sun,
    required this.farHill,
    required this.ground,
    required this.groundAlt,
  });

  final Color sky;
  final Color sun;
  final Color farHill;
  final Color ground;
  final Color groundAlt;

  static _Scenery of(GardenSeason season, {required bool dark}) {
    final day = switch (season) {
      GardenSeason.spring => const _Scenery(
        sky: Color(0xFFD9EFFF),
        sun: Color(0xFFFFE08A),
        farHill: Color(0xFFA9DDB9),
        ground: Color(0xFFCBEBC8),
        groundAlt: Color(0xFFBCE3BB),
      ),
      GardenSeason.summer => const _Scenery(
        sky: Color(0xFFBFE6F7),
        sun: Color(0xFFFFC531),
        farHill: Color(0xFFD6DB8D),
        ground: Color(0xFFE9E7AE),
        groundAlt: Color(0xFFDFDD9C),
      ),
      GardenSeason.autumn => const _Scenery(
        sky: Color(0xFFFFE3C7),
        sun: Color(0xFFFFB169),
        farHill: Color(0xFFE2B98C),
        ground: Color(0xFFF1DDB4),
        groundAlt: Color(0xFFE8D1A2),
      ),
    };
    if (!dark) return day;

    // The same place after sunset.
    Color night(Color color) =>
        Color.lerp(color, const Color(0xFF1A1026), 0.72)!;
    return _Scenery(
      sky: night(day.sky),
      sun: const Color(0xFFF3E9C9),
      farHill: night(day.farHill),
      ground: night(day.ground),
      groundAlt: night(day.groundAlt),
    );
  }
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter(this.scenery);

  final _Scenery scenery;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = scenery.sky)
      ..drawCircle(
        Offset(w * 0.78, h * 0.34),
        20,
        Paint()..color = scenery.sun,
      );

    final far = Path()
      ..moveTo(0, h * 0.72)
      ..quadraticBezierTo(w * 0.25, h * 0.38, w * 0.55, h * 0.70)
      ..quadraticBezierTo(w * 0.80, h * 0.92, w, h * 0.60)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    final near = Path()
      ..moveTo(0, h * 0.90)
      ..quadraticBezierTo(w * 0.40, h * 0.66, w, h * 0.92)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas
      ..drawPath(far, Paint()..color = scenery.farHill)
      ..drawPath(near, Paint()..color = scenery.ground);
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.scenery.sky != scenery.sky;
}
