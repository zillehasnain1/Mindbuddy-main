import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buttons/app_buttons.dart';

/// Welcome: three swipeable panels, then the two ways in (spec §7.1).
///
/// "Need help now?" is here, before any account exists, because Support must
/// never be behind a sign-in.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    final panels = <_WelcomePanel>[
      _WelcomePanel(
        mood: Mood.calm,
        title: l.welcomeCheckInTitle,
        body: l.welcomeCheckInBody,
      ),
      _WelcomePanel(
        mood: Mood.great,
        title: l.welcomeTalkTitle,
        body: l.welcomeTalkBody,
      ),
      _WelcomePanel(
        mood: Mood.meh,
        title: l.welcomeUnderstandTitle,
        body: l.welcomeUnderstandBody,
      ),
    ];

    return Scaffold(
      backgroundColor: colors.ground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  itemCount: panels.length,
                  onPageChanged: (index) => setState(() => _index = index),
                  itemBuilder: (context, index) => Semantics(
                    label: l.welcomePanelOf(index + 1, panels.length),
                    container: true,
                    child: panels[index],
                  ),
                ),
              ),
              _PageDots(count: panels.length, index: _index),
              const SizedBox(height: AppSpace.md),
              AppButton(
                label: l.welcomeCreateAccount,
                onPressed: () => context.go(Routes.signup),
              ),
              const SizedBox(height: AppSpace.xs),
              AppButton(
                label: l.welcomeHaveAccount,
                tone: AppButtonTone.secondary,
                onPressed: () => context.go(Routes.login),
              ),
              const SizedBox(height: AppSpace.xs),
              AppButton(
                label: l.welcomeNeedHelpNow,
                tone: AppButtonTone.quiet,
                onPressed: () => context.push(Routes.support),
              ),
              const SizedBox(height: AppSpace.sm),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel({
    required this.mood,
    required this.title,
    required this.body,
  });

  final Mood mood;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    // Scrolls rather than clips: at 200% text the body alone is taller than a
    // small phone's screen.
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpace.md),
          Center(child: Buddy(mood: mood, size: 180)),
          const SizedBox(height: AppSpace.md),
          Text(title, style: context.text.displaySmall),
          const SizedBox(height: AppSpace.sm),
          Text(
            body,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.inkMuted,
            ),
          ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }
}

/// The dots under the panels. Hidden from screen readers: the panel itself
/// already announces "panel 2 of 3", so the dots would only repeat it.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Container(
                width: i == index ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == index ? colors.ink : colors.track,
                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
