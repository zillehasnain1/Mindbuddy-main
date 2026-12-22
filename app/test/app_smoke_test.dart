import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindbuddy/app/app.dart';
import 'package:mindbuddy/app/router.dart';
import 'package:mindbuddy/app/routes.dart';
import 'package:mindbuddy/core/env.dart';
import 'package:mindbuddy/features/calm/presentation/calm_screen.dart';
import 'package:mindbuddy/features/chat/presentation/chat_screen.dart';
import 'package:mindbuddy/features/home/presentation/home_screen.dart';
import 'package:mindbuddy/features/insights/presentation/insights_screen.dart';
import 'package:mindbuddy/features/journal/presentation/journal_screen.dart';
import 'package:mindbuddy/features/support/data/support_repository.dart';
import 'package:mindbuddy/features/support/presentation/support_screen.dart';
import 'package:mindbuddy/shared/tabbar/tab_shell.dart';

/// Pumps a bounded number of frames instead of `pumpAndSettle`.
///
/// Buddy's idle bob is a repeating animation (spec §4: 8 logical pixels over
/// 3.2 seconds), and `pumpAndSettle` waits for *no* frames to be scheduled, so
/// it can never return on a screen Buddy is on. This pumps long enough for the
/// routing, the fake repositories and the asset loads to come through, and
/// then stops.
Future<void> _settle(WidgetTester tester) async {
  for (var frame = 0; frame < 40; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: MindBuddyApp()));
  await _settle(tester);
}

/// Opens Support with the real contact file, loaded synchronously.
///
/// The screen itself reads the file from the asset bundle, which is
/// asynchronous, and the screen cannot be driven from a bundle that is not
/// there. So the repository is replaced by its fake, built from the
/// very same JSON file read off disk. The asset path and the parsing of the
/// shipped file are covered directly in
/// `test/features/support/support_repository_test.dart`.
Future<ProviderContainer> _openSupport(WidgetTester tester) async {
  final json = jsonDecode(
    File('assets/content/support_pk.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  final container = ProviderContainer(
    overrides: [
      supportRepositoryProvider.overrideWithValue(
        FakeSupportRepository(parseSupportDirectory(json)),
      ),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MindBuddyApp(),
    ),
  );
  await _settle(tester);

  container.read(routerProvider).go(Routes.support);
  await _settle(tester);

  return container;
}

void main() {
  group('the app starts', () {
    testWidgets('opens on Home with the tab bar in place', (tester) async {
      await _pumpApp(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(TabShell), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('says plainly that demo mode is sample data', (tester) async {
      // `flutter test` sets no APP_ENV, so this is the demo build — the same one
      // a fresh clone gets. Nothing on screen may be mistaken for real data.
      expect(AppConfig.env.isDemo, isTrue);

      await _pumpApp(tester);

      expect(find.byType(DemoBanner), findsOneWidget);
      expect(find.text('Demo mode'), findsOneWidget);
    });

    testWidgets('moves between all five tabs', (tester) async {
      await _pumpApp(tester);

      Future<void> openTab(String label, Type screen) async {
        await tester.tap(find.bySemanticsLabel(label));
        await _settle(tester);
        expect(
          find.byType(screen),
          findsOneWidget,
          reason: '$label did not open',
        );
      }

      await openTab('Journal', JournalScreen);
      await openTab('Buddy', ChatScreen);
      await openTab('Insights', InsightsScreen);
      await openTab('Calm', CalmScreen);
      await openTab('Home', HomeScreen);

      expect(tester.takeException(), isNull);
    });
  });

  group('Support', () {
    testWidgets('opens with no account and no network', (tester) async {
      // Nothing here signs in and nothing is stubbed: Support reads a bundled
      // asset, so it must open exactly like this on a phone with no signal and
      // no account (spec §6). It is a root route, outside every guard.
      await _openSupport(tester);

      expect(find.byType(SupportScreen), findsOneWidget);
      expect(find.text('Talk to someone'), findsOneWidget);
    });

    testWidgets('offers the emergency number beside the helpline', (
      tester,
    ) async {
      await _openSupport(tester);

      expect(find.text('Rescue and ambulance'), findsOneWidget);
      expect(find.text('1122'), findsOneWidget);
      expect(find.text('Umang mental health helpline'), findsOneWidget);
    });

    testWidgets('shows no opening hours while they are unconfirmed', (
      tester,
    ) async {
      // Directories disagree on the Umang helpline's hours, so the app claims
      // none at all — and never "24/7" (spec §13).
      await _openSupport(tester);

      expect(find.textContaining('24/7'), findsNothing);
      expect(find.textContaining('9 to 5'), findsNothing);
    });

    testWidgets(
      'leaves out the campus counsellor until the owner fills it in',
      (tester) async {
        await _openSupport(tester);

        // No bracketed placeholder from the designs reaches the screen.
        expect(find.textContaining('['), findsNothing);
        expect(find.textContaining('counsellor'), findsNothing);
      },
    );
  });

  group('the whole app at extremes', () {
    testWidgets('survives 200% text on a 360x640 screen', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await _pumpApp(tester);

      expect(tester.takeException(), isNull);
    });

    testWidgets('renders in dark mode', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await _pumpApp(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });
}
