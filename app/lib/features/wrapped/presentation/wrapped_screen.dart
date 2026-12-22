import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/routes.dart';
import '../../../core/logging.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buddy/mood_picker.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../../garden/presentation/garden_controller.dart';
import '../../garden/presentation/plant_painter.dart';
import '../../home/presentation/home_controller.dart';
import '../domain/wrapped_summary.dart';
import 'wrapped_controller.dart';

/// The numbers a shared picture may carry. Notes, chat, tags and burnout
/// scores are not on this list and cannot be added to it (spec §7.11).
enum _Fact { days, commonMood, lightestWeekday, sleep, garden }

/// Mood Wrapped (spec §7.11).
class WrappedScreen extends ConsumerStatefulWidget {
  const WrappedScreen({super.key, required this.month});

  /// `yyyy-MM`.
  final String month;

  @override
  ConsumerState<WrappedScreen> createState() => _WrappedScreenState();
}

class _WrappedScreenState extends ConsumerState<WrappedScreen> {
  final GlobalKey _picture = GlobalKey();
  final GlobalKey _shareButton = GlobalKey();
  Set<_Fact>? _shown;
  bool _sharing = false;
  bool _failed = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final months = ref.watch(wrappedMonthsProvider);
    final summary = months.value
        ?.where((s) => monthKey(s.month) == widget.month)
        .firstOrNull;

    return AppScaffold(
      title: l.wrappedTitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (summary != null)
            ..._content(context, l, summary)
          else if (months.hasError)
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
          else if (months.isLoading)
            AppLoadingBlock(height: 320, label: l.loading)
          else
            AppEmptyState(
              headline: l.wrappedNotReadyHeadline,
              body: l.wrappedNotReadyBody,
              action: AppButton(
                label: l.insightsGoCheckIn,
                onPressed: () => context.go(Routes.home),
              ),
            ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    AppLocalizations l,
    WrappedSummary summary,
  ) {
    final available = <_Fact>[
      _Fact.days,
      _Fact.commonMood,
      // In a hard month a "lightest weekday" reads as a consolation prize.
      if (summary.lightestWeekday != null && !summary.isHardMonth)
        _Fact.lightestWeekday,
      if (summary.averageSleep != null) _Fact.sleep,
      _Fact.garden,
    ];
    // In a hard month the picture starts with the effort and nothing else. The
    // user can still add the rest.
    final shown =
        _shown ??
        (summary.isHardMonth ? {_Fact.days, _Fact.garden} : available.toSet());

    return [
      RepaintBoundary(
        key: _picture,
        child: _WrappedCard(summary: summary, shown: shown),
      ),
      const SizedBox(height: AppSpace.md),
      AppSectionCard(
        title: l.wrappedChoose,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpace.xs,
              runSpacing: AppSpace.xs,
              children: [
                for (final fact in available)
                  AppChip(
                    label: _factLabel(l, fact),
                    selected: shown.contains(fact),
                    onTap: () => setState(() {
                      final next = {...shown};
                      if (!next.remove(fact)) next.add(fact);
                      _shown = next;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              l.wrappedNeverIncluded,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.inkMuted,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpace.sm),
      if (_failed) ...[
        AppMessage(text: l.wrappedShareFailed, tone: AppMessageTone.problem),
        const SizedBox(height: AppSpace.sm),
      ],
      AppButton(
        key: _shareButton,
        label: _sharing ? l.wrappedMaking : l.wrappedShare,
        icon: Icons.ios_share_rounded,
        onPressed: _sharing ? null : _share,
      ),
    ];
  }

  String _factLabel(AppLocalizations l, _Fact fact) => switch (fact) {
    _Fact.days => l.wrappedFactDays,
    _Fact.commonMood => l.wrappedFactMood,
    _Fact.lightestWeekday => l.wrappedFactWeekday,
    _Fact.sleep => l.wrappedFactSleep,
    _Fact.garden => l.wrappedFactGarden,
  };

  /// Draws the card above to a picture on this phone and hands it to the
  /// phone's own share sheet. It is not uploaded by MindBuddy.
  Future<void> _share() async {
    setState(() {
      _sharing = true;
      _failed = false;
    });

    File? file;
    try {
      final boundary =
          _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      final directory = await getTemporaryDirectory();
      file = File('${directory.path}/mindbuddy-${widget.month}.png');
      await file.writeAsBytes(bytes!.buffer.asUint8List());

      // An iPad needs to know where the sheet points.
      final box = _shareButton.currentContext?.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } on Object catch (error) {
      Log.failure('wrapped.share', error.runtimeType.toString());
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }
}

/// The picture. What is on screen is exactly what is shared.
class _WrappedCard extends StatelessWidget {
  const _WrappedCard({required this.summary, required this.shown});

  final WrappedSummary summary;
  final Set<_Fact> shown;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    // Always the light colours, so the picture looks the same wherever it is
    // opened. A hard month is drawn in calm, not in the colour of the hard
    // part.
    const colors = AppColors.light;
    final face = summary.isHardMonth ? Mood.calm : summary.commonMood;
    final palette = colors.mood(face);
    final title = context.text.headlineLarge?.copyWith(color: colors.ink);
    final body = context.text.bodyLarge?.copyWith(color: colors.ink);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.tint,
        borderRadius: AppRadius.heroAll,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md + 4),
        child: Column(
          children: [
            Buddy(mood: face, size: 120, animate: false),
            const SizedBox(height: AppSpace.sm),
            Text(
              l.wrappedMonthTitle(
                DateFormat.yMMMM(locale).format(summary.month),
              ),
              textAlign: TextAlign.center,
              style: title,
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              summary.isHardMonth ? l.wrappedHardMonth : l.wrappedGoodMonth,
              textAlign: TextAlign.center,
              style: body,
            ),
            const SizedBox(height: AppSpace.md),

            if (shown.contains(_Fact.days))
              _FactRow(
                value: '${summary.daysShownUp}',
                label: l.wrappedDaysLine(summary.daysShownUp),
              ),
            if (shown.contains(_Fact.commonMood))
              _FactRow(
                value: moodLabel(l, summary.commonMood),
                label: l.wrappedMoodLine,
              ),
            if (shown.contains(_Fact.lightestWeekday) &&
                summary.lightestWeekday != null)
              _FactRow(
                // 1 January 2024 was a Monday.
                value: DateFormat.EEEE(locale)
                    .format(DateTime(2024, 1, summary.lightestWeekday!)),
                label: l.wrappedWeekdayLine,
              ),
            if (shown.contains(_Fact.sleep) && summary.averageSleep != null)
              _FactRow(
                value: l.wrappedHours(
                  NumberFormat('0.#', locale).format(summary.averageSleep),
                ),
                label: l.wrappedSleepLine,
              ),
            if (shown.contains(_Fact.garden)) ...[
              const SizedBox(height: AppSpace.xs),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  for (final (day, mood) in summary.dayMoods)
                    Plant(
                      mood: mood,
                      colors: colors.mood(mood),
                      seed: day.year * 400 + day.month * 31 + day.day,
                      size: const Size(34, 50),
                    ),
                ],
              ),
            ],
            const SizedBox(height: AppSpace.sm),
            Text(
              l.wrappedFooter,
              style: context.text.labelMedium?.copyWith(color: colors.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    const colors = AppColors.light;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.xs),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.md,
          vertical: AppSpace.sm,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadius.smallCardAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: context.text.headlineMedium?.copyWith(color: colors.ink),
            ),
            Text(
              label,
              style: context.text.bodyMedium?.copyWith(color: colors.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}
