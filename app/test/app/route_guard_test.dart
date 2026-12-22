import 'package:flutter_test/flutter_test.dart';
import 'package:mindbuddy/app/router.dart';
import 'package:mindbuddy/app/routes.dart';
import 'package:mindbuddy/features/auth/domain/auth_state.dart';

void main() {
  group('the route guard', () {
    test('every stage names exactly one screen to be on', () {
      // If a stage is ever added without a home, the guard would send the user
      // to null and leave them wherever they happened to be.
      for (final stage in AuthStage.values) {
        expect(
          stageHome[stage],
          isNotNull,
          reason: 'AuthStage.${stage.name} has no screen',
        );
      }
    });

    test('Support is never redirected, at any stage', () {
      for (final stage in AuthStage.values) {
        expect(
          routeGuard(stage, Routes.support),
          isNull,
          reason: 'Support was redirected while ${stage.name}',
        );
      }
    });

    test('a signed-out visitor may only open the signed-out screens', () {
      for (final route in signedOutRoutes) {
        expect(routeGuard(AuthStage.signedOut, route), isNull);
      }

      expect(routeGuard(AuthStage.signedOut, Routes.home), Routes.welcome);
      expect(routeGuard(AuthStage.signedOut, Routes.journal), Routes.welcome);
      expect(routeGuard(AuthStage.signedOut, Routes.settings), Routes.welcome);
      expect(routeGuard(AuthStage.signedOut, Routes.consent), Routes.welcome);
    });

    test('an unverified address can reach only the verification screen', () {
      const stage = AuthStage.needsEmailVerification;
      expect(routeGuard(stage, Routes.verifyEmail), isNull);
      expect(routeGuard(stage, Routes.home), Routes.verifyEmail);
      expect(routeGuard(stage, Routes.consent), Routes.verifyEmail);
      expect(routeGuard(stage, Routes.login), Routes.verifyEmail);
    });

    test('consent comes before anything can be written', () {
      const stage = AuthStage.needsConsent;
      expect(routeGuard(stage, Routes.consent), isNull);
      expect(routeGuard(stage, Routes.home), Routes.consent);
      expect(routeGuard(stage, Routes.journalNew), Routes.consent);
      expect(routeGuard(stage, Routes.setupRecovery), Routes.consent);
    });

    test('the recovery code comes before the first encrypted write', () {
      const stage = AuthStage.needsRecoveryCode;
      expect(routeGuard(stage, Routes.setupRecovery), isNull);
      expect(routeGuard(stage, Routes.home), Routes.setupRecovery);
      expect(routeGuard(stage, Routes.journal), Routes.setupRecovery);
    });

    test('a phone without the key is sent to restore, not to a new key', () {
      const stage = AuthStage.needsKeyRestore;
      expect(routeGuard(stage, Routes.setupRestore), isNull);
      expect(routeGuard(stage, Routes.home), Routes.setupRestore);
      // Crucially not the "make a key" screen: that would orphan everything
      // the other phone wrote.
      expect(routeGuard(stage, Routes.setupRecovery), Routes.setupRestore);
    });

    test('a set-up user is kept out of the setup screens', () {
      for (final route in setupRoutes) {
        expect(
          routeGuard(AuthStage.ready, route),
          Routes.home,
          reason: '$route should not be open once setup is finished',
        );
      }
    });

    test('a set-up user may open the app proper', () {
      for (final route in [
        ...Routes.tabs,
        Routes.settings,
        Routes.burnout,
        Routes.garden,
        Routes.letters,
        // Skippable, and reachable again from Settings.
        Routes.setupSemester,
      ]) {
        expect(routeGuard(AuthStage.ready, route), isNull, reason: route);
      }
    });

    test('the splash screen is only for the checking stage', () {
      expect(routeGuard(AuthStage.checking, Routes.splash), isNull);
      expect(routeGuard(AuthStage.checking, Routes.home), Routes.splash);
      expect(routeGuard(AuthStage.ready, Routes.splash), Routes.home);
      expect(routeGuard(AuthStage.signedOut, Routes.splash), Routes.welcome);
    });
  });
}
