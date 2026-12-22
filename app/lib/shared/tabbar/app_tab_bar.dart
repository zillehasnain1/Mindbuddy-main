import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/generated/app_localizations.dart';

/// One destination in the bottom tab bar.
class AppTabDestination {
  const AppTabDestination({
    required this.route,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final String route;
  final IconData icon;
  final IconData selectedIcon;

  /// Resolved from the ARB files, so it is translated and read out correctly.
  final String Function(AppLocalizations) label;
}

/// The five destinations, in the order the design shows them (spec §6).
const List<AppTabDestination> appTabDestinations = [
  AppTabDestination(
    route: Routes.home,
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
    label: _homeLabel,
  ),
  AppTabDestination(
    route: Routes.journal,
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book_rounded,
    label: _journalLabel,
  ),
  AppTabDestination(
    route: Routes.chat,
    icon: Icons.chat_bubble_outline_rounded,
    selectedIcon: Icons.chat_bubble_rounded,
    label: _buddyLabel,
  ),
  AppTabDestination(
    route: Routes.insights,
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights_rounded,
    label: _insightsLabel,
  ),
  AppTabDestination(
    route: Routes.calm,
    icon: Icons.spa_outlined,
    selectedIcon: Icons.spa_rounded,
    label: _calmLabel,
  ),
];

String _homeLabel(AppLocalizations l) => l.tabHome;
String _journalLabel(AppLocalizations l) => l.tabJournal;
String _buddyLabel(AppLocalizations l) => l.tabBuddy;
String _insightsLabel(AppLocalizations l) => l.tabInsights;
String _calmLabel(AppLocalizations l) => l.tabCalm;

/// Soft Pop bottom tab bar: a flat ink-coloured pill, no outline and no shadow.
///
/// The selected tab is marked by a filled icon *and* a visible label, never by
/// colour alone. Each item is at least 48×48 dp and is announced to TalkBack
/// and VoiceOver as a tab with its position.
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.currentIndex,
    required this.onSelect,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = AppLocalizations.of(context);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.screen,
        0,
        AppSpace.screen,
        bottomInset > 0 ? bottomInset * 0.5 + AppSpace.xs : AppSpace.md,
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.ink,
          shape: const StadiumBorder(),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.xs,
            vertical: AppSpace.xs,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < appTabDestinations.length; i++)
                Expanded(
                  child: _TabItem(
                    destination: appTabDestinations[i],
                    label: appTabDestinations[i].label(l),
                    selected: i == currentIndex,
                    position: i + 1,
                    total: appTabDestinations.length,
                    onTap: () => onSelect(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.destination,
    required this.label,
    required this.selected,
    required this.position,
    required this.total,
    required this.onTap,
  });

  final AppTabDestination destination;
  final String label;
  final bool selected;
  final int position;
  final int total;
  final VoidCallback onTap;

  void _activate() {
    HapticFeedback.selectionClick();
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = selected ? colors.onInk : colors.onInkMuted;

    // The tab is announced as one thing: the outer Semantics supplies the label
    // and the position, the InkWell supplies the tap and focus actions, and the
    // icon and text inside are excluded so they are not read out twice.
    // `excludeSemantics` on the outer node would also drop the InkWell's
    // actions, leaving a TalkBack or VoiceOver user able to hear the tab but
    // not open it, and a switch-access user unable to reach it at all.
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        hint: 'Tab $position of $total',
        child: InkWell(
          onTap: _activate,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpace.minTouchTarget,
              minWidth: AppSpace.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
              child: ExcludeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      selected ? destination.selectedIcon : destination.icon,
                      color: fg,
                      size: 24,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: context.text.labelSmall?.copyWith(
                        color: fg,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
