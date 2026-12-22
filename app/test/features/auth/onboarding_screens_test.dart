import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindbuddy/core/crypto/key_store.dart';
import 'package:mindbuddy/core/crypto/recovery_code.dart';
import 'package:mindbuddy/core/local/local_prefs.dart';
import 'package:mindbuddy/core/time/app_clock.dart';
import 'package:mindbuddy/features/auth/data/auth_repository.dart';
import 'package:mindbuddy/features/auth/domain/auth_state.dart';
import 'package:mindbuddy/features/auth/presentation/log_in_screen.dart';
import 'package:mindbuddy/features/auth/presentation/sign_up_screen.dart';
import 'package:mindbuddy/features/auth/presentation/verify_email_screen.dart';
import 'package:mindbuddy/features/onboarding/presentation/consent_screen.dart';
import 'package:mindbuddy/features/onboarding/presentation/recovery_code_screen.dart';
import 'package:mindbuddy/features/onboarding/presentation/restore_key_screen.dart';
import 'package:mindbuddy/features/onboarding/presentation/welcome_screen.dart';
import 'package:mindbuddy/features/profile/data/profile_repository.dart';
import 'package:mindbuddy/features/profile/domain/user_profile.dart';
import 'package:mindbuddy/l10n/generated/app_localizations.dart';
import 'package:mindbuddy/shared/buttons/app_buttons.dart';

import '../../helpers/pump_app.dart';

const _uid = 'user-1';

final _clock = FixedClock(DateTime(2026, 12, 22, 10));

/// Pumps a screen with every outside dependency replaced by a fake.
Future<ProviderContainer> _pumpScreen(
  WidgetTester tester,
  Widget screen, {
  AppUser? user = const AppUser(uid: _uid, emailVerified: true),
  UserProfile? profile,
  bool hasKey = false,
  bool ageConfirmed = true,
  double textScale = 1.0,
  Locale locale = const Locale('en'),
}) async {
  final auth = FakeAuthRepository(initialUser: user);
  addTearDown(auth.dispose);

  final profiles = FakeProfileRepository(
    profile == null ? null : {_uid: profile},
  );
  addTearDown(profiles.dispose);

  final container = ProviderContainer(
    overrides: [
      appClockProvider.overrideWithValue(_clock),
      authRepositoryProvider.overrideWithValue(auth),
      profileRepositoryProvider.overrideWithValue(profiles),
      keyStoreProvider.overrideWithValue(
        InMemoryKeyStore(hasKey ? SecretKey(List<int>.filled(32, 3)) : null),
      ),
      localPrefsProvider.overrideWithValue(
        InMemoryLocalPrefs({PrefKeys.ageConfirmed: ageConfirmed}),
      ),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: wrapScreenForTest(screen, textScale: textScale, locale: locale),
    ),
  );
  await tester.pump();
  return container;
}

AppLocalizations _l(WidgetTester tester, Type screen) =>
    AppLocalizations.of(tester.element(find.byType(screen)));

void main() {
  group('Welcome', () {
    testWidgets('offers Support before any account exists', (tester) async {
      await _pumpScreen(tester, const WelcomeScreen(), user: null);
      final l = _l(tester, WelcomeScreen);

      // Spec §6: nothing may stand between a student and a phone number.
      expect(find.text(l.welcomeNeedHelpNow), findsOneWidget);
      expect(find.text(l.welcomeCreateAccount), findsOneWidget);
      expect(find.text(l.welcomeHaveAccount), findsOneWidget);
    });

    testWidgets('announces which panel is showing', (tester) async {
      await _pumpScreen(tester, const WelcomeScreen(), user: null);
      final l = _l(tester, WelcomeScreen);

      expect(
        find.bySemanticsLabel(RegExp(RegExp.escape(l.welcomePanelOf(1, 3)))),
        findsOneWidget,
      );
    });

    testWidgets('survives 200% text on a small screen', (tester) async {
      tester.useSmallScreen();
      await _pumpScreen(
        tester,
        const WelcomeScreen(),
        user: null,
        textScale: 2.0,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('sign-up', () {
    testWidgets('says plainly that the date of birth is not stored', (
      tester,
    ) async {
      await _pumpScreen(tester, const SignUpScreen(), user: null);
      final l = _l(tester, SignUpScreen);
      expect(find.text(l.fieldDateOfBirthHelp), findsOneWidget);
    });

    testWidgets('asks for a date of birth before it creates anything', (
      tester,
    ) async {
      await _pumpScreen(tester, const SignUpScreen(), user: null);
      final l = _l(tester, SignUpScreen);

      await tester.enterText(find.byType(TextField).at(1), 'zara@uni.edu.pk');
      await tester.enterText(find.byType(TextField).at(2), 'a-good-password');
      await tester.tap(find.text(l.signUpAction));
      await tester.pump();

      expect(find.text(l.errorDateOfBirthMissing), findsOneWidget);
    });

    testWidgets('reports a bad email without saying who is registered', (
      tester,
    ) async {
      await _pumpScreen(tester, const SignUpScreen(), user: null);
      final l = _l(tester, SignUpScreen);

      await tester.enterText(find.byType(TextField).at(1), 'zara');
      await tester.tap(find.text(l.signUpAction));
      await tester.pump();

      expect(find.text(l.errorEmailInvalid), findsOneWidget);
    });

    testWidgets('shows a strength hint as the password is typed', (
      tester,
    ) async {
      await _pumpScreen(tester, const SignUpScreen(), user: null);
      final l = _l(tester, SignUpScreen);

      await tester.enterText(find.byType(TextField).at(2), 'abc');
      await tester.pump();
      expect(find.text(l.passwordStrengthWeak), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(2), 'Chai1234567');
      await tester.pump();
      expect(find.text(l.passwordStrengthStrong), findsOneWidget);
    });
  });

  group('log in', () {
    testWidgets('keeps Support reachable', (tester) async {
      await _pumpScreen(tester, const LogInScreen(), user: null);
      final l = _l(tester, LogInScreen);
      expect(find.text(l.welcomeNeedHelpNow), findsOneWidget);
    });

    testWidgets('a wrong password says the same thing as a wrong email', (
      tester,
    ) async {
      await _pumpScreen(tester, const LogInScreen(), user: null);
      final l = _l(tester, LogInScreen);

      await tester.enterText(find.byType(TextField).first, 'zara@uni.edu.pk');
      await tester.enterText(find.byType(TextField).at(1), 'wrong');
      await tester.tap(find.text(l.logInAction));
      await tester.pumpAndSettle();

      // Spec §7.1: the screen must never reveal whether an address has an
      // account here, so both failures give one sentence.
      expect(find.text(l.errorSignInFailed), findsOneWidget);
    });
  });

  group('email verification', () {
    testWidgets('says why nothing can be saved yet', (tester) async {
      await _pumpScreen(
        tester,
        const VerifyEmailScreen(),
        user: const AppUser(uid: _uid, emailVerified: false),
      );
      final l = _l(tester, VerifyEmailScreen);

      expect(find.text(l.verifyBody), findsOneWidget);
      expect(find.text(l.verifyResend), findsOneWidget);
      expect(find.text(l.verifyCheckAgain), findsOneWidget);
    });

    testWidgets('a resend starts a cooldown rather than allowing a flood', (
      tester,
    ) async {
      await _pumpScreen(
        tester,
        const VerifyEmailScreen(),
        user: const AppUser(uid: _uid, emailVerified: false),
      );
      final l = _l(tester, VerifyEmailScreen);

      await tester.tap(find.text(l.verifyResend));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));

      expect(find.text(l.verifySent), findsOneWidget);
      expect(find.text(l.verifyResend), findsNothing);
      expect(find.textContaining('60'), findsOneWidget);

      // Let the screen's timers finish so the test does not leave one running.
      await tester.pump(const Duration(seconds: 61));
    });
  });

  group('consent', () {
    testWidgets('has AI chat off to start with', (tester) async {
      await _pumpScreen(tester, const ConsentScreen());

      final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
      expect(switches.length, 3);
      // Spec §7.1: all three start off, and AI chat especially.
      for (final toggle in switches) {
        expect(toggle.value, isFalse);
      }
    });

    testWidgets('cannot be agreed to until the required switch is on', (
      tester,
    ) async {
      await _pumpScreen(tester, const ConsentScreen());
      final l = _l(tester, ConsentScreen);

      // A null onPressed disables rather than hides: the reason sits beside
      // the switch it belongs to (spec §17, no dead buttons).
      final agree = find.widgetWithText(AppButton, l.consentAgree);
      expect(tester.widget<AppButton>(agree).onPressed, isNull);

      await tester.tap(find.byType(Switch).first);
      await tester.pump();

      expect(tester.widget<AppButton>(agree).onPressed, isNotNull);
    });

    testWidgets('says where everything goes, in plain words', (tester) async {
      await _pumpScreen(tester, const ConsentScreen());
      final l = _l(tester, ConsentScreen);

      // "Only you can see this" may appear only beside encrypted items
      // (spec §11), so it is checked here against the encrypted block.
      expect(find.text(l.consentWhereEncryptedTitle), findsOneWidget);
      expect(find.text(l.consentWhereEncryptedBody), findsOneWidget);
      expect(find.text(l.consentWherePlainBody), findsOneWidget);
      expect(find.text(l.consentWhereChatBody), findsOneWidget);
      expect(find.text(l.consentNoUniversity), findsOneWidget);
    });

    testWidgets('works in Urdu at 200% text', (tester) async {
      tester.useSmallScreen();
      await _pumpScreen(
        tester,
        const ConsentScreen(),
        textScale: 2.0,
        locale: const Locale('ur'),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(Switch), findsNWidgets(3));
    });
  });

  group('the recovery code', () {
    final profile = UserProfile(
      ageConfirmed: true,
      consent: ConsentRecord(
        version: ConsentRecord.currentVersion,
        wellbeingData: true,
        aiChat: false,
        notifications: false,
        at: DateTime(2026, 12, 1),
      ),
    );

    testWidgets('warns that a lost code cannot be recovered', (tester) async {
      await _pumpScreen(tester, const RecoveryCodeScreen(), profile: profile);
      await tester.pumpAndSettle();
      final l = _l(tester, RecoveryCodeScreen);

      expect(find.text(l.recoveryWarn), findsOneWidget);
      expect(find.text(l.recoveryWhy), findsOneWidget);
    });

    testWidgets('shows the code in groups, and asks for two of them', (
      tester,
    ) async {
      await _pumpScreen(tester, const RecoveryCodeScreen(), profile: profile);
      await tester.pumpAndSettle();
      final l = _l(tester, RecoveryCodeScreen);

      await tester.ensureVisible(find.text(l.recoveryIveSavedIt));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.recoveryIveSavedIt));
      await tester.pumpAndSettle();

      // Two groups, so a user who has not written it down cannot simply tap on.
      expect(find.byType(TextField), findsNWidgets(2));
    });

    testWidgets('rejects the wrong groups', (tester) async {
      await _pumpScreen(tester, const RecoveryCodeScreen(), profile: profile);
      await tester.pumpAndSettle();
      final l = _l(tester, RecoveryCodeScreen);

      await tester.ensureVisible(find.text(l.recoveryIveSavedIt));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.recoveryIveSavedIt));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'ZZZZ');
      await tester.enterText(find.byType(TextField).at(1), 'ZZZZ');

      final confirm = find.text(l.recoveryConfirmAction);
      await tester.ensureVisible(confirm);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(find.text(l.recoveryConfirmWrong), findsOneWidget);
    });
  });

  group('restoring on a new phone', () {
    testWidgets('reports a typo as a typo, not as lost data', (tester) async {
      await _pumpScreen(tester, const RestoreKeyScreen());
      final l = _l(tester, RestoreKeyScreen);

      await tester.enterText(find.byType(TextField).first, 'NOT-A-CODE');
      await tester.tap(find.text(l.restoreAction));
      await tester.pumpAndSettle();

      expect(find.text(l.restoreInvalid), findsOneWidget);
    });

    testWidgets('accepts a real code and puts the key on this phone', (
      tester,
    ) async {
      final container = await _pumpScreen(tester, const RestoreKeyScreen());
      final l = _l(tester, RestoreKeyScreen);

      final code = RecoveryCode.encode(
        Uint8List.fromList(List<int>.generate(32, (i) => i)),
      );
      await tester.enterText(find.byType(TextField).first, code);
      await tester.tap(find.text(l.restoreAction));
      await tester.pumpAndSettle();

      expect(find.text(l.restoreInvalid), findsNothing);
      expect(await container.read(keyStoreProvider).exists(), isTrue);
    });

    testWidgets('offers Support, and a way on without the code', (
      tester,
    ) async {
      await _pumpScreen(tester, const RestoreKeyScreen());
      final l = _l(tester, RestoreKeyScreen);

      expect(find.text(l.restoreStartFresh), findsOneWidget);
      expect(find.text(l.welcomeNeedHelpNow), findsOneWidget);
    });
  });
}
