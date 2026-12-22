import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/domain/auth_state.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/log_in_screen.dart';
import '../features/auth/presentation/sign_up_screen.dart';
import '../features/auth/presentation/verify_email_screen.dart';
import '../features/burnout/presentation/burnout_intro_screen.dart';
import '../features/burnout/presentation/burnout_questions_screen.dart';
import '../features/burnout/presentation/burnout_result_screen.dart';
import '../features/calm/domain/breathing_pattern.dart';
import '../features/calm/presentation/breathing_screen.dart';
import '../features/calm/presentation/calm_screen.dart';
import '../features/calm/presentation/focus_screen.dart';
import '../features/calm/presentation/grounding_screen.dart';
import '../features/calm/presentation/guided_steps_screen.dart';
import '../features/calm/presentation/sounds_screen.dart';
import '../features/chat/presentation/chat_screen.dart';
import '../features/exam/presentation/exam_screen.dart';
import '../features/gallery/presentation/gallery_screen.dart';
import '../features/garden/presentation/garden_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/insights/presentation/insights_screen.dart';
import '../features/journal/presentation/journal_entry_screen.dart';
import '../features/journal/presentation/journal_screen.dart';
import '../features/letters/presentation/letters_screen.dart';
import '../features/onboarding/presentation/consent_screen.dart';
import '../features/onboarding/presentation/recovery_code_screen.dart';
import '../features/onboarding/presentation/restore_key_screen.dart';
import '../features/onboarding/presentation/semester_setup_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/reminders/presentation/reminders_screen.dart';
import '../features/settings/presentation/about_screen.dart';
import '../features/settings/presentation/language_settings_screen.dart';
import '../features/settings/presentation/privacy_screen.dart';
import '../features/settings/presentation/recovery_settings_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/settings/presentation/your_data_screen.dart';
import '../features/support/presentation/support_screen.dart';
import '../features/support/presentation/trusted_contact_screen.dart';
import '../features/wrapped/presentation/wrapped_screen.dart';
import '../shared/tabbar/tab_shell.dart';
import 'routes.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Where each stage of setup sends the user (spec §6, §7.1).
///
/// Kept beside [routeGuard] so the two cannot drift: every stage names exactly
/// one screen, and that screen is the only one reachable while the stage lasts.
const Map<AuthStage, String> stageHome = {
  AuthStage.checking: Routes.splash,
  AuthStage.signedOut: Routes.welcome,
  AuthStage.needsEmailVerification: Routes.verifyEmail,
  AuthStage.needsConsent: Routes.consent,
  AuthStage.needsRecoveryCode: Routes.setupRecovery,
  AuthStage.needsKeyRestore: Routes.setupRestore,
  AuthStage.ready: Routes.home,
};

/// The screens a signed-out visitor may open.
const Set<String> signedOutRoutes = {
  Routes.welcome,
  Routes.signup,
  Routes.login,
  Routes.forgotPassword,
};

/// The screens that belong to getting set up, and that a fully set-up user has
/// no reason to be looking at.
const Set<String> setupRoutes = {
  Routes.splash,
  Routes.verifyEmail,
  Routes.consent,
  Routes.setupRecovery,
  Routes.setupRestore,
  ...signedOutRoutes,
};

/// Where [location] should be redirected to, or null to let it through.
///
/// Pulled out of the router so it can be tested directly, one stage at a time,
/// without building a navigator.
///
/// Support is never redirected, at any stage. That is the whole point of it:
/// nothing in this app — not being signed out, not an unverified address, not
/// a missing key — may stand between a student and a phone number.
String? routeGuard(AuthStage stage, String location) {
  if (location == Routes.support) return null;
  if (kDebugMode && location == Routes.gallery) return null;

  return switch (stage) {
    AuthStage.signedOut =>
      signedOutRoutes.contains(location) ? null : Routes.welcome,
    // Finished setting up: everything is open except setup itself.
    AuthStage.ready => setupRoutes.contains(location) ? Routes.home : null,
    // Mid-setup: exactly one screen, because any other would write data the
    // rules refuse, or encrypt with a key that is not there yet.
    _ => location == stageHome[stage] ? null : stageHome[stage],
  };
}

/// The app's routing table (spec §6).
///
/// Support is deliberately a root route, outside the tab shell and outside
/// every guard, so that it opens signed out and offline.
final routerProvider = Provider<GoRouter>((ref) {
  // `redirect` reads the snapshot rather than watching it: rebuilding the
  // router on every auth change would throw away the navigation stack. The
  // listenable is what tells go_router to run the guard again.
  final refresh = _AuthRefreshListenable(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.splash,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: refresh,
    redirect: (context, state) =>
        routeGuard(ref.read(authSnapshotProvider).stage, state.matchedLocation),
    routes: [
      GoRoute(
        path: Routes.splash,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.welcome,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: Routes.signup,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: Routes.login,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const LogInScreen(),
      ),
      GoRoute(
        path: Routes.forgotPassword,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: Routes.verifyEmail,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: Routes.consent,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const ConsentScreen(),
      ),
      GoRoute(
        path: Routes.setupRecovery,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const RecoveryCodeScreen(),
      ),
      GoRoute(
        path: Routes.setupRestore,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const RestoreKeyScreen(),
      ),
      GoRoute(
        path: Routes.setupSemester,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const SemesterSetupScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => TabShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.journal,
                builder: (context, state) => const JournalScreen(),
                routes: [
                  // Nested, so writing an entry keeps the tab bar's stack and
                  // the back button lands on the list.
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => JournalEntryScreen(
                      promptId: state.uri.queryParameters['prompt'],
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) =>
                        JournalEntryScreen(entryId: state.pathParameters['id']),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.chat,
                builder: (context, state) => const ChatScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.insights,
                builder: (context, state) => const InsightsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.calm,
                builder: (context, state) => const CalmScreen(),
                routes: [
                  // One route for every exercise, so a suggestion card can
                  // link straight to one. An id that is not built falls
                  // through to the Calm Corner rather than to an error page:
                  // a stored suggestion can outlive a build.
                  GoRoute(
                    path: ':exercise',
                    builder: (context, state) {
                      final id = state.pathParameters['exercise'] ?? '';
                      if (id == 'grounding' || id == 'grounding-5-senses') {
                        return const GroundingScreen();
                      }
                      // 'breathing' is what the suggestion content asks for.
                      // It means the gentler of the two: a suggestion fires
                      // when someone is already stressed, and the longer
                      // exhale is the one to reach for then.
                      if (id == 'breathing') {
                        return const BreathingScreen(
                          pattern: BreathingPattern.longerExhale,
                        );
                      }
                      switch (id) {
                        case 'focus':
                          return const FocusScreen();
                        case 'stretch':
                          return const GuidedStepsScreen.stretch();
                        case 'wind-down':
                          return const GuidedStepsScreen.windDown();
                        case 'sounds':
                          return const SoundsScreen();
                      }
                      final pattern = BreathingPattern.tryFromId(id);
                      if (pattern != null) {
                        return BreathingScreen(pattern: pattern);
                      }
                      return const CalmScreen();
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      // Outside the shell and outside every guard, on purpose.
      GoRoute(
        path: Routes.support,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const SupportScreen(),
      ),

      // The burnout check sits outside the tab bar: it is a sitting-down task
      // and the tab bar would invite the user to wander off mid-questionnaire
      // (spec §7.8).
      GoRoute(
        path: Routes.burnout,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const BurnoutIntroScreen(),
      ),
      GoRoute(
        path: Routes.burnoutQuestions,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const BurnoutQuestionsScreen(),
      ),
      GoRoute(
        path: Routes.burnoutResultPattern,
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            BurnoutResultScreen(id: state.pathParameters['id'] ?? ''),
      ),

      GoRoute(
        path: Routes.exam,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const ExamScreen(),
      ),
      GoRoute(
        path: Routes.garden,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const GardenScreen(),
      ),
      GoRoute(
        path: Routes.letters,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const LettersScreen(),
      ),
      GoRoute(
        path: Routes.wrappedPattern,
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            WrappedScreen(month: state.pathParameters['month'] ?? ''),
      ),

      // Settings and its sub-pages. Outside the shell: a settings page is a
      // detour, and the tab bar underneath it invites the user to lose their
      // place half way through deleting an account.
      GoRoute(
        path: Routes.settings,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: Routes.settingsLanguage,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const LanguageSettingsScreen(),
      ),
      GoRoute(
        path: Routes.settingsReminders,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const RemindersScreen(),
      ),
      GoRoute(
        path: Routes.settingsPrivacy,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const PrivacyScreen(),
      ),
      GoRoute(
        path: Routes.settingsRecovery,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const RecoverySettingsScreen(),
      ),
      GoRoute(
        path: Routes.settingsData,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const YourDataScreen(),
      ),
      GoRoute(
        path: Routes.settingsAbout,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const AboutScreen(),
      ),

      // The trusted contact is part of Support's job, so it lives here rather
      // than waiting for the Settings screen to exist.
      GoRoute(
        path: Routes.settingsTrustedContact,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const TrustedContactScreen(),
      ),

      // Debug builds only — there is no way to reach this from a release app.
      if (kDebugMode)
        GoRoute(
          path: Routes.gallery,
          parentNavigatorKey: _rootKey,
          builder: (context, state) => const GalleryScreen(),
        ),
    ],
    errorBuilder: (context, state) => const _RouteNotFound(),
  );
});

/// Nudges go_router to re-run its guard whenever the session changes.
class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(Ref ref) {
    _subscription = ref.listen<AuthSnapshot>(authSnapshotProvider, (
      previous,
      next,
    ) {
      if (previous?.stage != next.stage) notifyListeners();
    }, fireImmediately: true);
  }

  late final ProviderSubscription<AuthSnapshot> _subscription;

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}

/// Shown if a notification payload or a deep link names a screen that does not
/// exist. It says what happened and offers the way back, rather than a blank
/// page or a raw error.
class _RouteNotFound extends StatelessWidget {
  const _RouteNotFound();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'We couldn’t find that screen',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Nothing is lost. Go back to Home and carry on.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go(Routes.home),
                child: const Text('Go to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
