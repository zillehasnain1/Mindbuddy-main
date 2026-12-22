import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';

/// Soft Pop buttons (spec §4).
///
/// A pill with a flat fill, no outline and no shadow. Pressing scales it to
/// 0.97 with a light haptic — unless the platform asks for reduced motion, in
/// which case it cross-fades instead.
///
/// Every button is at least 48 dp tall and grows with the text size rather than
/// clipping.
enum AppButtonTone {
  /// The one obvious action on the screen. Ink fill, ground-coloured text.
  primary,

  /// A secondary action. Surface fill, ink text.
  secondary,

  /// A quiet action. No fill at all.
  quiet,
}

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.tone = AppButtonTone.primary,
    this.icon,
    this.expand = true,
    this.semanticLabel,
  });

  final String label;

  /// Null disables the button. There are no dead buttons in this app
  /// (spec §17): if an action is not available, say why beside it.
  final VoidCallback? onPressed;

  final AppButtonTone tone;
  final IconData? icon;

  /// Fill the available width. Primary actions do; chips and inline ones do not.
  final bool expand;

  /// Overrides what a screen reader announces, when the visible label is
  /// shorter than the action it performs.
  final String? semanticLabel;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  void _handleTap() {
    // Fired, not awaited — see the note in Buddy._handleTap.
    unawaited(HapticFeedback.lightImpact());
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = widget.onPressed != null;
    final reduceMotion = context.reduceMotion;

    final (Color background, Color foreground) = switch (widget.tone) {
      AppButtonTone.primary => (colors.ink, colors.onInk),
      AppButtonTone.secondary => (colors.surface, colors.ink),
      AppButtonTone.quiet => (Colors.transparent, colors.ink),
    };

    final content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: widget.expand ? AppSpace.md : 20,
        vertical: 14,
      ),
      child: Row(
        mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.icon != null) ...[
            Icon(widget.icon, size: 20, color: foreground),
            const SizedBox(width: AppSpace.xs),
          ],
          Flexible(
            child: Text(
              widget.label,
              textAlign: TextAlign.center,
              style: context.text.labelLarge?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );

    final button = Opacity(
      opacity: enabled ? 1 : 0.45,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: background,
          shape: const StadiumBorder(),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpace.minTouchTarget),
          child: content,
        ),
      ),
    );

    final scaled = reduceMotion
        ? button
        : AnimatedScale(
            scale: _pressed && enabled ? AppMotion.pressScale : 1,
            duration: AppMotion.press,
            curve: Curves.easeOut,
            child: button,
          );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel ?? widget.label,
      onTap: enabled ? _handleTap : null,
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled ? (_) => _setPressed(false) : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        onTap: enabled ? _handleTap : null,
        behavior: HitTestBehavior.opaque,
        child: scaled,
      ),
    );
  }
}

/// A small pill used for tags and quick replies.
///
/// Selection is shown by the fill *and* a tick, never by colour alone
/// (spec §4).
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.semanticLabel,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final background = selected ? colors.ink : colors.surface;
    final foreground = selected ? colors.onInk : colors.ink;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel ?? label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () {
          unawaited(HapticFeedback.selectionClick());
          onTap();
        },
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: background,
            // Without an outline an unselected chip vanishes on a card.
            shape: StadiumBorder(
              side: selected
                  ? BorderSide.none
                  : BorderSide(color: colors.track, width: 1.5),
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpace.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    Icon(Icons.check_rounded, size: 18, color: foreground),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: context.text.labelMedium?.copyWith(
                        color: foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
