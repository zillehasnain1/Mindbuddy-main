import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/mood_picker.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../../checkin/presentation/check_in_sheet.dart' show tagLabel;
import '../../wrapped/domain/wrapped_summary.dart';
import '../../wrapped/presentation/wrapped_controller.dart';
import '../domain/insight_headline.dart';
import '../domain/insight_pattern.dart';
import '../domain/insight_range.dart';
import 'insight_charts.dart';
import 'insights_controller.dart';

/// Insights (spec §7.6).
///
/// Everything here is computed on the phone from the user's own check-ins
/// (spec §3). The 1-to-5 mood scale is a display scale, the patterns only
/// appear once there is enough behind them, and no finding is worded as a
/// cause.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final range = ref.watch(insightRangeProvider);
    final checkIns = ref.watch(rangeCheckInsProvider);
    final days = ref.watch(daySummariesProvider);
    final dayCount = ref.watch(checkInDayCountProvider);
    final headline = ref.watch(insightHeadlineProvider);
    final patterns = ref.watch(insightPatternsProvider);
    final burnout = ref.watch(burnoutHistoryInRangeProvider);

    return AppScaffold(
      actions: [
        IconButton(
          onPressed: () => _showInfo(context, l),
          icon: const Icon(Icons.info_outline_rounded),
          tooltip: l.insightsAboutTitle,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpace.xs),
          Text(l.insightsTitle, style: context.text.displaySmall),
          const SizedBox(height: AppSpace.sm),

          // Week, month, semester (spec §7.6).
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final option in InsightRange.values) ...[
                  AppChip(
                    label: _rangeLabel(l, option),
                    selected: option == range,
                    onTap: () =>
                        ref.read(insightRangeProvider.notifier).select(option),
                  ),
                  const SizedBox(width: AppSpace.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          if (checkIns.isLoading && days.every((day) => !day.hasCheckIn)) ...[
            const AppLoadingBlock(height: 180),
            const SizedBox(height: AppSpace.sm),
          ] else if (checkIns.hasError) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.insightsErrorHeadline, style: context.text.titleSmall),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    l.insightsErrorBody,
                    style: context.text.bodySmall?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.sm),
          ],

          // The headline states the finding (spec §7.6).
          AppCard(
            color: colors.surfaceRaised,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _headlineText(l, headline),
                  style: context.text.titleMedium,
                ),
                if (headline.kind == HeadlineKind.needMore) ...[
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    l.insightsNeedMoreBody,
                    style: context.text.bodySmall?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),

          if (dayCount == 0) ...[
            AppEmptyState(
              headline: l.insightsEmptyHeadline,
              body: l.insightsEmptyBody,
              action: AppButton(
                label: l.insightsGoCheckIn,
                onPressed: () => context.go(Routes.home),
              ),
            ),
            const SizedBox(height: AppSpace.md),
          ] else ...[
            AppSectionCard(
              title: l.insightsMoodByDay,
              child: MoodBarChart(days: days),
            ),
            const SizedBox(height: AppSpace.sm),

            AppSectionCard(
              title: l.insightsStress,
              child: StressLineChart(days: days),
            ),
            const SizedBox(height: AppSpace.sm),

            AppSectionCard(
              title: l.insightsMoodShare,
              child: MoodShareDonut(counts: ref.watch(moodShareProvider)),
            ),
            const SizedBox(height: AppSpace.sm),

            if (range != InsightRange.week) ...[
              AppSectionCard(
                title: l.insightsCalendar,
                child: MoodCalendar(days: days),
              ),
              const SizedBox(height: AppSpace.sm),
            ],

            AppSectionCard(
              title: l.insightsPatterns,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (patterns.isEmpty)
                    Text(
                      dayCount < PatternRules.minCheckInDays
                          ? l.insightsPatternsNeedDays(
                              PatternRules.minCheckInDays - dayCount,
                            )
                          : l.insightsPatternsNone,
                      style: context.text.bodySmall?.copyWith(
                        color: colors.inkMuted,
                      ),
                    )
                  else
                    for (final pattern in patterns)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.xs),
                        child: Text(
                          _patternText(context, l, pattern),
                          style: context.text.bodyMedium,
                        ),
                      ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.sm),

            AppSectionCard(
              title: l.insightsBurnoutHistory,
              trailing: TextButton(
                onPressed: () => context.push(Routes.burnout),
                child: Text(l.burnoutTitle),
              ),
              child: BurnoutHistoryChart(records: burnout),
            ),
            const SizedBox(height: AppSpace.md),
          ],
          const _WrappedSection(),
        ],
      ),
    );
  }

  String _rangeLabel(AppLocalizations l, InsightRange range) => switch (range) {
    InsightRange.week => l.insightsRangeWeek,
    InsightRange.month => l.insightsRangeMonth,
    InsightRange.semester => l.insightsRangeSemester,
  };

  String _headlineText(AppLocalizations l, InsightHeadline headline) =>
      switch (headline.kind) {
        HeadlineKind.needMore => l.insightsNeedMore(headline.moreNeeded),
        HeadlineKind.liftedLater => l.insightsLiftedLater,
        HeadlineKind.dippedLater => l.insightsDippedLater,
        HeadlineKind.brightestWeekday => l.insightsBrightestWeekday(
          _weekdayName(headline.weekday ?? DateTime.monday),
        ),
        HeadlineKind.heaviestWeekday => l.insightsHeaviestWeekday(
          _weekdayName(headline.weekday ?? DateTime.monday),
        ),
        HeadlineKind.stressEased => l.insightsStressEased,
        HeadlineKind.stressRose => l.insightsStressRose,
        HeadlineKind.mostlyOneMood => l.insightsMostlyOneMood(
          moodLabel(l, headline.mood ?? MoodPicker.order.first).toLowerCase(),
        ),
        HeadlineKind.steady => l.insightsSteady,
      };

  /// Always "tend to", never "because" (spec §7.6).
  String _patternText(
    BuildContext context,
    AppLocalizations l,
    InsightPattern pattern,
  ) {
    return switch (pattern.kind) {
      PatternKind.shortSleep =>
        pattern.better
            ? l.insightsPatternShortSleepBetter
            : l.insightsPatternShortSleepWorse,
      PatternKind.tag =>
        pattern.better
            ? l.insightsPatternTagBetter(tagLabel(l, pattern.subject))
            : l.insightsPatternTagWorse(tagLabel(l, pattern.subject)),
      PatternKind.examWeek =>
        pattern.better
            ? l.insightsPatternExamBetter
            : l.insightsPatternExamWorse,
      PatternKind.weekday =>
        pattern.better
            ? l.insightsPatternWeekdayBetter(
                _weekdayName(int.tryParse(pattern.subject) ?? DateTime.monday),
              )
            : l.insightsPatternWeekdayWorse(
                _weekdayName(int.tryParse(pattern.subject) ?? DateTime.monday),
              ),
    };
  }

  static String _weekdayName(int weekday) {
    // 2024-01-01 was a Monday, so this lands on the right day name in the
    // app's locale without a lookup table.
    return DateFormat.EEEE().format(DateTime(2024, 1, weekday));
  }

  /// The info sheet. Spec §7.6 requires it to say the mood scale is a display
  /// scale, and spec §9 that the overall burnout number is this app's own.
  void _showInfo(BuildContext context, AppLocalizations l) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.screen,
            0,
            AppSpace.screen,
            AppSpace.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.insightsAboutTitle, style: sheetContext.text.titleLarge),
              const SizedBox(height: AppSpace.sm),
              Text(l.insightsAboutScale, style: sheetContext.text.bodyMedium),
              const SizedBox(height: AppSpace.sm),
              Text(
                l.insightsAboutPatterns,
                style: sheetContext.text.bodyMedium,
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                l.insightsAboutOnDevice,
                style: sheetContext.text.bodyMedium,
              ),
              const SizedBox(height: AppSpace.md),
              AppButton(
                label: l.actionClose,
                tone: AppButtonTone.secondary,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Every month that has a recap (spec §7.11). Absent until there is one.
class _WrappedSection extends ConsumerWidget {
  const _WrappedSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final months = ref.watch(wrappedMonthsProvider).value ?? const [];
    if (months.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final format = DateFormat.yMMMM(
      Localizations.localeOf(context).toLanguageTag(),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: AppSectionCard(
        title: l.wrappedTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final summary in months)
              AppButton(
                label: format.format(summary.month),
                icon: Icons.auto_awesome_outlined,
                tone: AppButtonTone.quiet,
                onPressed: () =>
                    context.push(Routes.wrapped(monthKey(summary.month))),
              ),
          ],
        ),
      ),
    );
  }
}
