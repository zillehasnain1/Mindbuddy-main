import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/env.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/generated/app_localizations.dart';
import 'app_tab_bar.dart';

/// Wraps the five tab destinations so the tab bar stays put while the body
/// changes, and each tab keeps its own navigation stack.
class TabShell extends StatelessWidget {
  const TabShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.ground,
      body: Column(
        children: [
          if (AppConfig.env.isDemo) const DemoBanner(),
          Expanded(child: navigationShell),
        ],
      ),
      bottomNavigationBar: AppTabBar(
        currentIndex: navigationShell.currentIndex,
        onSelect: (index) => navigationShell.goBranch(
          index,
          // Tapping the tab you are already on returns to the top of it.
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}

/// Says plainly that nothing on screen is real (spec §4, change 5).
///
/// Shown whenever the build is in demo mode, including during a presentation,
/// so no sample number can be mistaken for the user's own data.
class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.screen,
          AppSpace.xs,
          AppSpace.screen,
          0,
        ),
        child: Semantics(
          liveRegion: true,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: colors.moods[Mood.meh]!.tint,
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.smallCardAll,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.md,
                vertical: AppSpace.sm,
              ),
              child: Row(
                children: [
                  Icon(Icons.science_outlined, size: 18, color: colors.ink),
                  const SizedBox(width: AppSpace.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.demoBannerTitle,
                          style: context.text.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(l.demoBannerBody, style: context.text.bodySmall),
                      ],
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
