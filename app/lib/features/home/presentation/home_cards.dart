import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/late_night.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/time/app_clock.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../exam/domain/exam.dart';
import '../../exam/presentation/exam_controller.dart';
import '../../letters/presentation/letters_controller.dart';
import '../../wrapped/domain/wrapped_summary.dart';
import '../../wrapped/presentation/wrapped_controller.dart';

/// A one-line card on Home that opens a screen.
class HomeLinkCard extends StatelessWidget {
  const HomeLinkCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.color,
    this.actions = const [],
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? color;

  /// Extra buttons under the line. They sit outside the tappable part so a
  /// screen reader can still reach them.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final row = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.titleMedium),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
              ),
            ],
          ),
        ),
        Icon(Icons.chevron_right_rounded, color: colors.inkMuted),
      ],
    );

    if (actions.isEmpty) {
      return AppCard(
        color: color,
        onTap: onTap,
        semanticLabel: '$title. $subtitle',
        child: row,
      );
    }
    return AppCard(
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            label: '$title. $subtitle',
            onTap: onTap,
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: row,
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.xs,
            runSpacing: AppSpace.xs,
            children: actions,
          ),
        ],
      ),
    );
  }
}

/// Days to the next exam, or "Add your exams" (spec §7.2, §7.9).
class ExamCard extends ConsumerWidget {
  const ExamCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final mode = ref.watch(examModeProvider);
    final now = ref.watch(appClockProvider).now();
    void open() => context.push(Routes.exam);

    final next = mode.next;
    if (next == null) {
      final finished = mode.justFinished;
      return finished == null
          ? HomeLinkCard(
              title: l.examTitle,
              subtitle: l.examCardAdd,
              onTap: open,
            )
          : HomeLinkCard(
              title: l.examHowFeel,
              subtitle: l.examFinished(finished.title),
              onTap: open,
            );
    }

    return HomeLinkCard(
      title: l.examCardNext(daysUntil(next.at, now), next.title),
      subtitle: mode.active ? l.examModeOn : l.examCardFar,
      color: mode.active ? context.colors.mood(Mood.meh).tint : null,
      onTap: open,
      actions: [
        if (mode.active) ...[
          AppButton(
            label: l.examReset,
            tone: AppButtonTone.secondary,
            expand: false,
            onPressed: () => context.push(Routes.calmExercise('reset')),
          ),
          AppButton(
            label: l.focusTitle,
            tone: AppButtonTone.secondary,
            expand: false,
            onPressed: () => context.push(Routes.calmExercise('focus')),
          ),
        ],
      ],
    );
  }
}

/// A letter that is ready. Offered, never opened by itself (spec §7.5).
class LetterCard extends ConsumerWidget {
  const LetterCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(waitingLettersProvider).isEmpty) {
      return const SizedBox.shrink();
    }
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: HomeLinkCard(
        title: l.lettersHomeTitle,
        subtitle: l.lettersHomeBody,
        color: context.colors.mood(Mood.great).tint,
        onTap: () => context.push(Routes.letters),
      ),
    );
  }
}

/// Last month's recap, for the first week of a new month (spec §7.11).
class WrappedCard extends ConsumerWidget {
  const WrappedCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(appClockProvider).now();
    if (now.day > 7) return const SizedBox.shrink();

    final last = monthKey(DateTime(now.year, now.month - 1));
    final ready = (ref.watch(wrappedMonthsProvider).value ?? const [])
        .where((summary) => monthKey(summary.month) == last)
        .firstOrNull;
    if (ready == null) return const SizedBox.shrink();

    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: HomeLinkCard(
        title: l.wrappedMonthTitle(
          DateFormat.MMMM(Localizations.localeOf(context).toLanguageTag())
              .format(ready.month),
        ),
        subtitle: l.wrappedReady,
        color: context.colors.mood(Mood.calm).tint,
        onTap: () => context.push(Routes.wrapped(last)),
      ),
    );
  }
}

/// Between midnight and five, a way to wind down (spec §7.14). An offer: the
/// rest of Home stays exactly where it was.
class LateNightCard extends ConsumerWidget {
  const LateNightCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(lateNightProvider)) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: HomeLinkCard(
        title: l.lateNightTitle,
        subtitle: l.lateNightBody,
        onTap: () => context.push(Routes.calmExercise('wind-down')),
      ),
    );
  }
}
