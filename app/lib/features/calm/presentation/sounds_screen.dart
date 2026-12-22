import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/cards/app_scaffold.dart';
import 'breathing_screen.dart' show DidThatHelpCard;
import 'sound_controller.dart';

/// Looped sounds with a sleep timer (spec §7.7).
class SoundsScreen extends ConsumerWidget {
  const SoundsScreen({super.key});

  static const List<int?> _sleepChoices = [null, 10, 20, 30, 60];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final sound = ref.watch(soundProvider);
    final controller = ref.read(soundProvider.notifier);

    return AppScaffold(
      title: l.soundsTitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.soundsSubtitle,
            style: context.text.bodyLarge?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.md),
          if (sound.failed) ...[
            AppMessage(text: l.soundsFailed, tone: AppMessageTone.problem),
            const SizedBox(height: AppSpace.sm),
          ],

          for (final (option, label, icon, mood) in [
            (CalmSound.rain, l.soundRain, Icons.water_drop_outlined, Mood.low),
            (CalmSound.waves, l.soundWaves, Icons.waves_rounded, Mood.calm),
            (
              CalmSound.night,
              l.soundNight,
              Icons.nightlight_outlined,
              Mood.meh,
            ),
            (
              CalmSound.brown,
              l.soundBrown,
              Icons.graphic_eq_rounded,
              Mood.great,
            ),
          ]) ...[
            _SoundCard(
              label: label,
              icon: icon,
              color: colors.mood(mood).tint,
              playing: sound.playing == option,
              onTap: () => controller.toggle(option),
            ),
            const SizedBox(height: AppSpace.sm),
          ],

          if (sound.justStopped) ...[
            const DidThatHelpCard(),
            const SizedBox(height: AppSpace.sm),
          ],

          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.soundsVolume, style: context.text.labelLarge),
                const SizedBox(height: AppSpace.sm),
                Semantics(
                  label: l.soundsVolume,
                  child: Slider(
                    value: sound.volume,
                    onChanged: controller.setVolume,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Text(l.soundsSleepTimer, style: context.text.labelLarge),
                const SizedBox(height: AppSpace.xs),
                Wrap(
                  spacing: AppSpace.xs,
                  runSpacing: AppSpace.xs,
                  children: [
                    for (final minutes in _sleepChoices)
                      AppChip(
                        label: minutes == null
                            ? l.soundsTimerOff
                            : l.calmMinutes(minutes),
                        selected: sound.sleepMinutes == minutes,
                        onTap: () => controller.setSleepTimer(minutes),
                      ),
                  ],
                ),
                if (sound.stopsAt case final at?) ...[
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    l.soundsStopsAt(
                      DateFormat.jm(
                        Localizations.localeOf(context).toLanguageTag(),
                      ).format(at),
                    ),
                    style: context.text.bodySmall?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }
}

class _SoundCard extends StatelessWidget {
  const _SoundCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.playing,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    return AppCard(
      color: playing ? color : null,
      onTap: onTap,
      semanticLabel: '$label. ${playing ? l.soundsPlaying : l.soundsPlay}',
      child: Row(
        children: [
          Icon(icon, color: colors.ink),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.text.titleMedium),
                if (playing)
                  Text(
                    l.soundsPlaying,
                    style: context.text.bodySmall?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
          Icon(
            playing
                ? Icons.pause_circle_filled_rounded
                : Icons.play_circle_outline_rounded,
            size: 36,
            color: colors.ink,
          ),
        ],
      ),
    );
  }
}
