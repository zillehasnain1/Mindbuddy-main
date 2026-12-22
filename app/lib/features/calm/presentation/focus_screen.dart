import 'dart:async';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/time/app_clock.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_scaffold.dart';
import 'breathing_screen.dart' show DidThatHelpCard;
import 'focus_controller.dart';

/// The focus timer's screen (spec §7.7). Leaving it does not stop the timer.
class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key});

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  /// Only redraws the numbers; the controller owns the time.
  Timer? _redraw;

  @override
  void initState() {
    super.initState();
    _redraw = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (ref.read(focusTimerProvider).status != FocusStatus.running) return;
      ref.read(focusTimerProvider.notifier).check();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _redraw?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final timer = ref.watch(focusTimerProvider);
    final controller = ref.read(focusTimerProvider.notifier);
    final left = timer.remaining(ref.watch(appClockProvider).now());
    final resting = timer.phase == FocusPhase.rest;
    final mood = resting ? Mood.calm : Mood.great;

    ref.listen(focusTimerProvider, (previous, next) {
      if (next.status == FocusStatus.finished &&
          previous?.status != FocusStatus.finished) {
        unawaited(HapticFeedback.mediumImpact());
      }
    });

    final progress =
        1 - left.inMilliseconds / timer.length.inMilliseconds.clamp(1, 1 << 40);

    return AppScaffold(
      title: l.focusTitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpace.sm),
          Center(
            child: SizedBox.square(
              dimension: 250,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CircularProgressIndicator(
                      value: progress.clamp(0, 1).toDouble(),
                      strokeWidth: 14,
                      strokeCap: StrokeCap.round,
                      color: colors.mood(mood).body,
                      backgroundColor: colors.track,
                    ),
                  ),
                  Buddy(mood: mood, size: 150, animate: false),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            switch (timer.status) {
              FocusStatus.finished =>
                resting ? l.focusRestDone : l.focusRoundDone,
              _ => resting ? l.focusRest : l.focusFocus,
            },
            textAlign: TextAlign.center,
            style: context.text.titleLarge,
          ),
          Semantics(
            label: l.focusMinutesLeft((left.inSeconds / 60).ceil()),
            excludeSemantics: true,
            child: Text(
              _clock(left),
              textAlign: TextAlign.center,
              style: context.text.displayLarge,
            ),
          ),
          if (timer.rounds > 0)
            Text(
              l.focusRounds(timer.rounds),
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(color: colors.inkMuted),
            ),
          const SizedBox(height: AppSpace.md),

          switch (timer.status) {
            FocusStatus.ready || FocusStatus.paused => AppButton(
              label: timer.status == FocusStatus.paused
                  ? l.focusResume
                  : l.calmStart,
              onPressed: () => controller.start(l),
            ),
            FocusStatus.running => AppButton(
              label: l.calmPause,
              onPressed: controller.pause,
            ),
            FocusStatus.finished => AppButton(
              label: resting ? l.focusStartFocus : l.focusStartRest,
              onPressed: controller.startNext,
            ),
          },
          if (timer.status != FocusStatus.ready || timer.rounds > 0)
            AppButton(
              label: l.focusEnd,
              tone: AppButtonTone.quiet,
              onPressed: controller.stop,
            ),
          const SizedBox(height: AppSpace.sm),

          if (timer.status == FocusStatus.finished && !resting) ...[
            DidThatHelpCard(key: ValueKey(timer.rounds)),
            const SizedBox(height: AppSpace.sm),
          ],

          if (timer.status == FocusStatus.ready)
            AppCard(
              child: Column(
                children: [
                  _MinutesRow(
                    label: l.focusLength,
                    minutes: timer.focusMinutes,
                    min: 10,
                    max: 60,
                    onChanged: controller.setFocusMinutes,
                  ),
                  _MinutesRow(
                    label: l.focusBreakLength,
                    minutes: timer.restMinutes,
                    min: 5,
                    max: 30,
                    onChanged: controller.setRestMinutes,
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpace.sm),
          Text(
            l.focusBackgroundNote,
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }

  static String _clock(Duration left) {
    // Rounded up, so the first second shows 25:00 and the last shows 00:01.
    final seconds = (left.inMilliseconds / 1000).ceil();
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    return '$minutes:${(seconds % 60).toString().padLeft(2, '0')}';
  }
}

class _MinutesRow extends StatelessWidget {
  const _MinutesRow({
    required this.label,
    required this.minutes,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int minutes;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(child: Text(label, style: context.text.bodyLarge)),
        IconButton(
          onPressed: minutes - 5 < min ? null : () => onChanged(minutes - 5),
          tooltip: l.focusLess,
          icon: const Icon(Icons.remove_rounded),
        ),
        Text(l.calmMinutes(minutes), style: context.text.titleMedium),
        IconButton(
          onPressed: minutes + 5 > max ? null : () => onChanged(minutes + 5),
          tooltip: l.focusMore,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}
