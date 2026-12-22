import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';

/// What an [AppMessage] is telling the user.
enum AppMessageTone {
  /// Something went wrong. Never styled as an alarm — no red, no shouting
  /// (spec §4): the app does not frighten a stressed student over a typo.
  problem,

  /// Something worked.
  done,

  /// Context the user needs before they act.
  note,
}

/// A short message about what just happened, in the flow of the page.
///
/// Used instead of a snack bar wherever the message must stay on screen long
/// enough to read at 200% text, and wherever a screen reader should find it
/// next to the thing it is about.
class AppMessage extends StatelessWidget {
  const AppMessage({
    super.key,
    required this.text,
    this.tone = AppMessageTone.note,
    this.action,
  });

  final String text;
  final AppMessageTone tone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final background = switch (tone) {
      AppMessageTone.problem => colors.moods[Mood.stressed]!.tint,
      AppMessageTone.done => colors.moods[Mood.calm]!.tint,
      AppMessageTone.note => colors.surface,
    };

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: background,
          borderRadius: AppRadius.cardTightAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: context.text.bodyMedium),
            if (action != null) ...[
              const SizedBox(height: AppSpace.sm),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
