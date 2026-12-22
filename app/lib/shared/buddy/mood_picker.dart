import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/generated/app_localizations.dart';
import 'buddy.dart';

/// The translated label for a mood. Colour is never the only signal (spec §4).
String moodLabel(AppLocalizations l, Mood mood) => switch (mood) {
  Mood.great => l.moodGreat,
  Mood.calm => l.moodCalm,
  Mood.meh => l.moodMeh,
  Mood.low => l.moodLow,
  Mood.stressed => l.moodStressed,
};

/// The five faces, tapped to record a mood (spec §7.3).
///
/// This is the whole of a check-in. Everything after it — stress, sleep, tags,
/// a note — is optional, so this widget calls [onSelect] on the first tap and
/// does not wait for a confirmation.
///
/// Order runs great → stressed, left to right, which is the order the designs
/// show. That is **not** the Insights display order (stressed 1 … great 5), and
/// the two are deliberately separate.
class MoodPicker extends StatelessWidget {
  const MoodPicker({
    super.key,
    required this.onSelect,
    this.selected,
    this.faceSize = 64,
    this.animate = false,
  });

  final ValueChanged<Mood> onSelect;
  final Mood? selected;
  final double faceSize;

  /// Idle animation on all five faces at once is busy, so it is off by default.
  final bool animate;

  static const List<Mood> order = [
    Mood.great,
    Mood.calm,
    Mood.meh,
    Mood.low,
    Mood.stressed,
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        // At 200% text size five labels will not sit side by side on a 360 dp
        // screen, so the row becomes a wrap rather than clipping (spec §4).
        final perItem = constraints.maxWidth / order.length;
        final tight = perItem < faceSize + 8;

        final items = [
          for (final mood in order)
            _MoodOption(
              mood: mood,
              label: moodLabel(l, mood),
              selected: selected == mood,
              faceSize: faceSize,
              animate: animate,
              onTap: () => onSelect(mood),
            ),
        ];

        if (tight) {
          return Wrap(
            spacing: AppSpace.xs,
            runSpacing: AppSpace.sm,
            alignment: WrapAlignment.center,
            children: items,
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [for (final item in items) Flexible(child: item)],
        );
      },
    );
  }
}

class _MoodOption extends StatelessWidget {
  const _MoodOption({
    required this.mood,
    required this.label,
    required this.selected,
    required this.faceSize,
    required this.animate,
    required this.onTap,
  });

  final Mood mood;
  final String label;
  final bool selected;
  final double faceSize;
  final bool animate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () {
          unawaited(HapticFeedback.lightImpact());
          onTap();
        },
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: AppSpace.minTouchTarget,
            minHeight: AppSpace.minTouchTarget + faceSize * 0.3,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 2,
              vertical: AppSpace.xs,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // The selected face sits in a disc of its own tint, so the
                // choice is visible as a shape as well as a colour.
                DecoratedBox(
                  decoration: ShapeDecoration(
                    color: selected
                        ? colors.mood(mood).tint
                        : Colors.transparent,
                    shape: const CircleBorder(),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Buddy(mood: mood, size: faceSize, animate: animate),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelMedium?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: colors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
