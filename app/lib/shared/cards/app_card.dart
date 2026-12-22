import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';

/// A Soft Pop card: a flat colour block with a large radius, no outline and no
/// shadow (spec §4).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.color,
    this.radius = AppRadius.card,
    this.padding = const EdgeInsets.all(AppSpace.md),
    this.onTap,
    this.semanticLabel,
    this.raised = false,
  });

  final Widget child;

  /// Defaults to the theme's surface, or surfaceRaised when [raised].
  final Color? color;

  final double radius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Set when the whole card is one tappable thing, so it is announced as one.
  final String? semanticLabel;

  /// Sitting on another card rather than on the page.
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
    );

    final body = Padding(padding: padding, child: child);

    final card = Material(
      color: color ?? (raised ? colors.surfaceRaised : colors.surface),
      shape: shape,
      child: onTap == null
          ? body
          : InkWell(onTap: onTap, customBorder: shape, child: body),
    );

    if (semanticLabel == null) return card;

    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: card,
    );
  }
}

/// A card with a heading, for the sections on Home and Insights.
class AppSectionCard extends StatelessWidget {
  const AppSectionCard({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.color,
    this.onInfo,
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final Color? color;

  /// Opens an explanation sheet. Insights uses this to say plainly what a
  /// number does and does not mean (spec §7.6).
  final VoidCallback? onInfo;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: context.text.titleLarge)),
              if (onInfo != null)
                IconButton(
                  onPressed: onInfo,
                  icon: const Icon(Icons.info_outline_rounded, size: 20),
                  tooltip: 'What this means',
                  constraints: const BoxConstraints(
                    minWidth: AppSpace.minTouchTarget,
                    minHeight: AppSpace.minTouchTarget,
                  ),
                ),
              ?trailing,
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          child,
        ],
      ),
    );
  }
}

/// A card-shaped placeholder for something still loading.
///
/// Deliberately **static**: Soft Pop has no spinners, depth comes from flat
/// colour blocks (spec §4), and a never-ending animation is exactly what
/// reduced motion asks the app not to do. It also means a screen holding one of
/// these can settle, so the app can be driven in a test without a spinner that
/// never stops.
class AppLoadingBlock extends StatelessWidget {
  const AppLoadingBlock({super.key, this.height = 72, this.label});

  final double height;

  /// What a screen reader says. Defaults to the app's "loading" string.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final block = AppCard(
      color: context.colors.track,
      child: SizedBox(height: height, width: double.infinity),
    );

    // Without a label it is decoration, and a screen reader should skip it
    // rather than announce an empty box.
    if (label == null) return ExcludeSemantics(child: block);

    return Semantics(label: label, excludeSemantics: true, child: block);
  }
}
