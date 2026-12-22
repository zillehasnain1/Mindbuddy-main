import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';

/// The standard page frame: flat ground colour, 16 dp side padding, and content
/// that scrolls rather than clips when the text size grows.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.child,
    this.title,
    this.actions,
    this.showBack = false,
    this.background,
    this.scrollable = true,
    this.padding,
  });

  final Widget child;
  final String? title;
  final List<Widget>? actions;
  final bool showBack;

  /// Overrides the ground colour — used by screens that take on the current
  /// mood's colour, such as Home and the check-in.
  final Color? background;

  final bool scrollable;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final content = Padding(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: AppSpace.screen),
      child: child,
    );

    return AnimatedContainer(
      duration: context.reduceMotion ? Duration.zero : AppMotion.moodChange,
      curve: AppMotion.moodChangeCurve,
      color: background ?? colors.ground,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: title == null && !showBack && actions == null
            ? null
            : AppBar(
                backgroundColor: Colors.transparent,
                automaticallyImplyLeading: showBack,
                title: title == null ? null : Text(title!),
                actions: actions,
              ),
        body: SafeArea(
          child: scrollable
              ? SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: content,
                )
              : content,
        ),
      ),
    );
  }
}

/// The empty state every list screen shows before there is anything in it.
///
/// Worded without guilt: it says what the screen is for, never that the user
/// has failed to use it (spec §1, principle 2).
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.headline,
    required this.body,
    this.action,
  });

  final String headline;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(headline, style: context.text.headlineMedium),
          const SizedBox(height: AppSpace.sm),
          Text(
            body,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.inkMuted,
            ),
          ),
          if (action != null) ...[const SizedBox(height: AppSpace.md), action!],
        ],
      ),
    );
  }
}
