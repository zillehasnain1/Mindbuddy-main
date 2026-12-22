import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../buttons/app_buttons.dart';
import 'app_card.dart';

/// The card that offers a real person (spec §8).
///
/// It appears beside a caring reply when the safety check returns `concern`,
/// beside a journal entry or mood note whose on-phone check matched, and on the
/// burnout result when any scale is high.
///
/// It is never hidden by a rate limit, a quota error or an offline state — the
/// route it opens reads a bundled file and needs no network at all.
class SupportCard extends StatelessWidget {
  const SupportCard({
    super.key,
    this.headline = 'Would it help to talk to someone?',
    this.body = 'You do not have to explain everything. These are real people, not the app.',
  });

  final String headline;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      color: colors.moods[Mood.calm]!.tint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            headline,
            style: context.text.titleLarge?.copyWith(color: colors.ink),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            body,
            style: context.text.bodyMedium?.copyWith(color: colors.ink),
          ),
          const SizedBox(height: AppSpace.sm),
          AppButton(
            label: 'Get help',
            icon: Icons.favorite_outline_rounded,
            onPressed: () => context.push(Routes.support),
            semanticLabel: 'Get help — open the list of people to call',
          ),
        ],
      ),
    );
  }
}
