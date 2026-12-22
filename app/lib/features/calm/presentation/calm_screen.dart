import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../domain/breathing_pattern.dart';

/// Calm Corner (spec §7.7).
///
/// Everything here works with no signal: the exercises are code and the sounds
/// are bundled.
class CalmScreen extends ConsumerWidget {
  const CalmScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    return AppScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpace.xs),
          Text(l.calmTitle, style: context.text.displaySmall),
          const SizedBox(height: AppSpace.xs),
          Text(
            l.calmSubtitle,
            style: context.text.bodyLarge?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.md),

          _ExerciseCard(
            title: l.calmLongerExhale,
            body: l.calmLongerExhaleBody,
            minutes: 2,
            onTap: () => context.push(
              Routes.calmExercise(BreathingPattern.longerExhale.id),
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          _ExerciseCard(
            title: l.calmBoxBreathing,
            body: l.calmBoxBreathingBody,
            minutes: 2,
            onTap: () =>
                context.push(Routes.calmExercise(BreathingPattern.box.id)),
          ),
          const SizedBox(height: AppSpace.sm),

          _ExerciseCard(
            title: l.calmGrounding,
            body: l.calmGroundingBody,
            minutes: 3,
            onTap: () => context.push(Routes.calmExercise('grounding')),
          ),
          const SizedBox(height: AppSpace.sm),

          _ExerciseCard(
            title: l.stretchTitle,
            body: l.stretchCard,
            minutes: 3,
            onTap: () => context.push(Routes.calmExercise('stretch')),
          ),
          const SizedBox(height: AppSpace.sm),

          _ExerciseCard(
            title: l.focusTitle,
            body: l.focusCard,
            minutes: 25,
            onTap: () => context.push(Routes.calmExercise('focus')),
          ),
          const SizedBox(height: AppSpace.sm),

          _ExerciseCard(
            title: l.soundsTitle,
            body: l.soundsCard,
            onTap: () => context.push(Routes.calmExercise('sounds')),
          ),
          const SizedBox(height: AppSpace.sm),

          _ExerciseCard(
            title: l.windDownTitle,
            body: l.windDownCard,
            minutes: 3,
            onTap: () => context.push(Routes.calmExercise('wind-down')),
          ),
          const SizedBox(height: AppSpace.sm),

          Text(
            l.calmOffline,
            style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.title,
    required this.body,
    required this.onTap,
    this.minutes,
  });

  final String title;
  final String body;

  /// Null for something with no set length.
  final int? minutes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    return AppCard(
      onTap: onTap,
      semanticLabel: '$title. $body',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: context.text.titleMedium)),
              if (minutes case final minutes?)
                Text(
                  l.calmMinutes(minutes),
                  style: context.text.labelSmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            body,
            style: context.text.bodyMedium?.copyWith(color: colors.inkMuted),
          ),
        ],
      ),
    );
  }
}
