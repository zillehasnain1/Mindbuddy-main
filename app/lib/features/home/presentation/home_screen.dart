import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buddy/mood_picker.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../../../shared/cards/support_card.dart';
import '../../burnout/presentation/burnout_controller.dart';
import '../../checkin/domain/check_in.dart';
import '../../checkin/presentation/check_in_controller.dart';
import '../../checkin/presentation/check_in_sheet.dart';
import '../../profile/data/profile_repository.dart';
import '../../reminders/presentation/reminder_prompt.dart';
import '../../support/domain/safety.dart';
import '../../support/presentation/safety_controller.dart';
import '../../support/presentation/safety_sheet.dart';
import '../data/suggestion_repository.dart';
import '../domain/suggestion.dart';
import 'home_cards.dart';
import 'home_controller.dart';

/// Home (spec §7.2).
///
/// The hero colour, Buddy, the headline and the suggestion all follow the mood
/// the user last recorded today. Before the first check-in there is no mood to
/// follow, so the page sits on the plain ground colour and asks the question.
///
/// Cards that only sometimes apply — a letter that is ready, last month's
/// recap, a wind-down after midnight — hide themselves; see `home_cards.dart`.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    final todayAsync = ref.watch(todayCheckInsProvider);
    final today = ref.watch(todayCheckInProvider);
    final mood = today?.mood;
    final action = ref.watch(checkInControllerProvider);

    // The hero takes the mood's body colour, so Buddy sits on his own colour
    // and needs the white disc behind him (spec §4).
    final heroColor = mood == null ? colors.surface : colors.mood(mood).body;

    return AppScaffold(
      background: mood == null ? null : colors.mood(mood).tint,
      actions: [
        IconButton(
          onPressed: () => context.push(Routes.garden),
          icon: const Icon(Icons.local_florist_outlined),
          tooltip: l.gardenTitle,
        ),
        IconButton(
          onPressed: () => context.push(Routes.support),
          icon: const Icon(Icons.favorite_outline_rounded),
          tooltip: l.actionGetHelp,
        ),
        IconButton(
          onPressed: () => context.push(Routes.settings),
          icon: const Icon(Icons.settings_outlined),
          tooltip: l.settingsTitle,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpace.xs),
          _Greeting(),
          const SizedBox(height: AppSpace.sm),

          _Hero(mood: mood, color: heroColor, checkedInAt: today?.at),
          const SizedBox(height: AppSpace.md),

          // The whole check-in: one tap saves (spec §7.3).
          MoodPicker(
            selected: mood,
            onSelect: (chosen) => _recordMood(context, ref, chosen),
          ),

          if (action.hasError) ...[
            const SizedBox(height: AppSpace.sm),
            AppMessage(
              text: failureMessage(l, action.error),
              tone: AppMessageTone.problem,
            ),
          ],

          if (today != null) ...[
            const SizedBox(height: AppSpace.sm),
            _TodayRow(checkIn: today, count: todayAsync.value?.length ?? 1),
          ],

          // A mood note that matched layer 1. Nothing was sent anywhere: the
          // check ran on this phone (spec §8).
          if (ref.watch(noteSafetyControllerProvider)?.showSupport ??
              false) ...[
            const SizedBox(height: AppSpace.sm),
            SafetyNoticeCard(
              onDismiss: () =>
                  ref.read(noteSafetyControllerProvider.notifier).dismiss(),
            ),
          ],

          const SizedBox(height: AppSpace.md),
          const LateNightCard(),
          const LetterCard(),
          const _SuggestionSection(),

          const SizedBox(height: AppSpace.md),
          const ExamCard(),
          const SizedBox(height: AppSpace.md),
          const _BurnoutCard(),
          const WrappedCard(),

          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }

  /// Saves the mood, then offers the details sheet.
  Future<void> _recordMood(
    BuildContext context,
    WidgetRef ref,
    Mood mood,
  ) async {
    final controller = ref.read(checkInControllerProvider.notifier);
    final firstToday = ref.read(todayCheckInProvider) == null;
    final id = await controller.recordMood(mood);
    if (id == null || !context.mounted) return;

    final draft = await showCheckInSheet(
      context,
      initial: CheckInDraft(mood: mood),
      onDelete: () => controller.delete(id),
    );
    var needsHelp = false;
    if (draft != null) {
      await controller.saveDetails(id, draft);
      if (context.mounted) {
        needsHelp = await _checkNote(context, ref, draft.note);
      }
    }
    // Nothing cheerful and no permission request on top of a safety message.
    if (needsHelp || !context.mounted) return;

    // The check-in may have been deleted from the sheet.
    if (firstToday && ref.read(todayCheckInProvider) != null) {
      _announcePlant(context);
    }
    await offerReminders(context, ref);
  }

  /// "A new plant in the garden. No points." (spec §7.3)
  void _announcePlant(BuildContext context) {
    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l.gardenNewPlant),
        action: SnackBarAction(
          label: l.gardenSee,
          onPressed: () => context.push(Routes.garden),
        ),
      ),
    );
  }

  /// Runs the on-phone phrase layer over a mood note (spec §8).
  ///
  /// The note is saved either way — a safety match never costs the user their
  /// words, and never stops them writing. An `urgent` match opens the fixed
  /// message; anything else that wants attention becomes a card on Home.
  ///
  /// Returns true when support was offered.
  static Future<bool> _checkNote(
    BuildContext context,
    WidgetRef ref,
    String? note,
  ) async {
    final outcome = await ref
        .read(noteSafetyControllerProvider.notifier)
        .check(note);

    if (outcome.level == SafetyLevel.urgent && context.mounted) {
      await showUrgentSafetySheet(context);
    }
    return outcome.showSupport;
  }
}

class _Greeting extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final nickname = ref.watch(currentProfileProvider).value?.nickname;

    return Text(
      nickname == null || nickname.isEmpty
          ? l.homeGreetingNoName
          : l.homeGreeting(nickname),
      style: context.text.bodyLarge?.copyWith(color: context.colors.inkMuted),
    );
  }
}

/// Buddy, on a block of the current mood's colour, with the headline.
class _Hero extends StatelessWidget {
  const _Hero({required this.mood, required this.color, this.checkedInAt});

  final Mood? mood;
  final Color color;
  final DateTime? checkedInAt;

  String _headline(AppLocalizations l) => switch (mood) {
    null => l.homeQuestion,
    Mood.great => l.homeHeadlineGreat,
    Mood.calm => l.homeHeadlineCalm,
    Mood.meh => l.homeHeadlineMeh,
    Mood.low => l.homeHeadlineLow,
    Mood.stressed => l.homeHeadlineStressed,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    return AnimatedContainer(
      duration: context.reduceMotion ? Duration.zero : AppMotion.moodChange,
      curve: AppMotion.moodChangeCurve,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.md + 4,
      ),
      decoration: ShapeDecoration(
        color: color,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.heroAll),
      ),
      child: Column(
        children: [
          Buddy(
            mood: mood ?? Mood.calm,
            size: 150,
            // On his own body colour Buddy needs the disc behind him (spec §4).
            onHaloBackground: mood != null,
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            _headline(l),
            textAlign: TextAlign.center,
            // The mood colours are the same light blocks in both themes, so the
            // text on them stays dark in both.
            style: context.text.headlineLarge?.copyWith(
              color: mood == null ? colors.ink : AppColors.light.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// What was recorded today, and the way back into the sheet.
class _TodayRow extends ConsumerWidget {
  const _TodayRow({required this.checkIn, required this.count});

  final CheckIn checkIn;
  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final time = DateFormat.jm(Localizations.localeOf(context).toLanguageTag())
        .format(checkIn.at);

    return AppCard(
      padding: const EdgeInsets.all(AppSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${moodLabel(l, checkIn.mood)} · $time',
                      style: context.text.titleMedium,
                    ),
                    if (count > 1)
                      Text(
                        l.homeCheckedInAgain(count),
                        style: context.text.bodySmall?.copyWith(
                          color: colors.inkMuted,
                        ),
                      ),
                  ],
                ),
              ),
              AppButton(
                label: l.homeUpdate,
                tone: AppButtonTone.secondary,
                expand: false,
                onPressed: () => _update(context, ref),
              ),
            ],
          ),
          if (checkIn.allTags.isNotEmpty) ...[
            const SizedBox(height: AppSpace.xs),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final tag in checkIn.allTags)
                  Text(
                    tagLabel(l, tag),
                    style: context.text.bodySmall?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _update(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(checkInControllerProvider.notifier);
    final draft = await showCheckInSheet(
      context,
      initial: CheckInDraft.fromCheckIn(checkIn),
      onDelete: () => controller.delete(checkIn.id),
    );
    if (draft == null) return;
    await controller.saveDetails(checkIn.id, draft);
    if (context.mounted) {
      await HomeScreen._checkNote(context, ref, draft.note);
    }
  }
}

/// Today's single suggestion (spec §10), with the gentle support card rule 5
/// can add beside it.
class _SuggestionSection extends ConsumerWidget {
  const _SuggestionSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(homeSuggestionProvider);

    return async.when(
      loading: () => const _SuggestionPlaceholder(),
      // A suggestion that cannot be read is not worth an error message: it is
      // an offer, and the rest of Home still works.
      error: (_, _) => const SizedBox.shrink(),
      data: (result) {
        if (result == null) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.homeSuggestionTitle, style: context.text.titleLarge),
            const SizedBox(height: AppSpace.xs),
            _SuggestionCard(suggestion: result.suggestion),
            if (result.offerCounsellor) ...[
              const SizedBox(height: AppSpace.sm),
              const SupportCard(),
            ],
          ],
        );
      },
    );
  }
}

class _SuggestionPlaceholder extends StatelessWidget {
  const _SuggestionPlaceholder();

  @override
  Widget build(BuildContext context) =>
      AppLoadingBlock(label: AppLocalizations.of(context).loading);
}

class _SuggestionCard extends ConsumerStatefulWidget {
  const _SuggestionCard({required this.suggestion});

  final Suggestion suggestion;

  @override
  ConsumerState<_SuggestionCard> createState() => _SuggestionCardState();
}

class _SuggestionCardState extends ConsumerState<_SuggestionCard> {
  String? _feedback;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final suggestion = widget.suggestion;

    final route = suggestion.route;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(suggestion.title, style: context.text.titleLarge),
              ),
              if (suggestion.minutes != null)
                Text(
                  l.homeSuggestionMinutes(suggestion.minutes!),
                  style: context.text.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          Text(suggestion.text, style: context.text.bodyLarge),
          if (route != null) ...[
            const SizedBox(height: AppSpace.sm),
            AppButton(
              label: l.homeSuggestionDoIt,
              tone: AppButtonTone.secondary,
              expand: false,
              onPressed: () => context.push(route),
            ),
          ],
          const SizedBox(height: AppSpace.sm),
          if (_feedback == null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.homeSuggestionHelpful,
                    style: context.text.bodySmall?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _rate(helpful: true),
                  child: Text(l.homeSuggestionYes),
                ),
                TextButton(
                  onPressed: () => _rate(helpful: false),
                  child: Text(l.homeSuggestionNo),
                ),
              ],
            )
          else
            Text(
              _feedback!,
              style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
            ),
        ],
      ),
    );
  }

  Future<void> _rate({required bool helpful}) async {
    final l = AppLocalizations.of(context);
    await ref
        .read(suggestionHistoryStoreProvider)
        .setHelpful(widget.suggestion.id, helpful: helpful);

    if (!mounted) return;
    setState(() {
      _feedback = helpful ? l.homeSuggestionThanks : l.homeSuggestionNoted;
    });
  }
}

/// Home's burnout card (spec §7.2): "Ready when you are", "Continue" for a
/// part-finished check, or the next date.
///
/// It is the only visible way into the check, so it is never a dead button: it
/// always opens the intro screen, which decides what to say about timing.
class _BurnoutCard extends ConsumerWidget {
  const _BurnoutCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final due = ref.watch(burnoutDueProvider);
    final nextDue = ref.watch(burnoutNextDueProvider);
    final session = ref.watch(burnoutSessionProvider);
    final partFinished =
        session.answers.isNotEmpty && session.answers.length < session.total;

    final String subtitle;
    if (partFinished) {
      subtitle = l.burnoutCardContinue;
    } else if (due || nextDue == null) {
      subtitle = l.burnoutCardReady;
    } else {
      subtitle = l.burnoutCardNext(
        DateFormat.yMMMd(Localizations.localeOf(context).toString())
            .format(nextDue),
      );
    }

    return AppCard(
      onTap: () => context.push(Routes.burnout),
      semanticLabel: '${l.burnoutTitle}. $subtitle',
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.burnoutTitle, style: context.text.titleMedium),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: context.text.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: colors.inkMuted),
        ],
      ),
    );
  }
}
