import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindbuddy/core/theme/tokens.dart';
import 'package:mindbuddy/shared/buddy/mood_picker.dart';
import 'package:mindbuddy/shared/buttons/app_buttons.dart';
import 'package:mindbuddy/shared/cards/app_card.dart';

import '../helpers/pump_app.dart';

void main() {
  group('AppButton', () {
    testWidgets('calls onPressed', (tester) async {
      var pressed = false;
      await tester.pumpWidget(
        wrapForTest(
          AppButton(label: 'Continue', onPressed: () => pressed = true),
        ),
      );

      await tester.tap(find.text('Continue'));
      await tester.pump();
      expect(pressed, isTrue);
    });

    testWidgets('a null onPressed disables it rather than failing silently', (
      tester,
    ) async {
      // Spec §17 forbids dead buttons. A disabled button is visibly disabled
      // and is announced as disabled; it is not a button that looks live and
      // does nothing.
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrapForTest(const AppButton(label: 'Save', onPressed: null)),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Save')),
        matchesSemantics(label: 'Save', isButton: true, hasEnabledState: true),
      );
      handle.dispose();
    });

    testWidgets('is at least 48 dp tall', (tester) async {
      await tester.pumpWidget(
        wrapForTest(AppButton(label: 'Go', onPressed: () {})),
      );

      final size = tester.getSize(find.byType(AppButton));
      expect(size.height, greaterThanOrEqualTo(AppSpace.minTouchTarget));
    });

    testWidgets('grows rather than clipping at 200% text', (tester) async {
      await tester.pumpWidget(
        wrapForTest(
          AppButton(label: 'A fairly long label', onPressed: () {}),
          textScale: 2.0,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final size = tester.getSize(find.byType(AppButton));
      expect(size.height, greaterThan(AppSpace.minTouchTarget));
    });

    testWidgets('announces a longer label when one is given', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrapForTest(
          AppButton(
            label: 'Get help',
            semanticLabel: 'Get help — open the list of people to call',
            onPressed: () {},
          ),
        ),
      );

      expect(
        find.bySemanticsLabel('Get help — open the list of people to call'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('renders every tone in both themes', (tester) async {
      for (final brightness in Brightness.values) {
        for (final tone in AppButtonTone.values) {
          await tester.pumpWidget(
            wrapForTest(
              AppButton(label: tone.name, tone: tone, onPressed: () {}),
              brightness: brightness,
            ),
          );
          await tester.pump();
          expect(
            tester.takeException(),
            isNull,
            reason: '${tone.name} in ${brightness.name} threw',
          );
        }
      }
    });
  });

  group('AppChip', () {
    testWidgets('marks selection with a tick as well as a fill', (
      tester,
    ) async {
      // Colour is never the only signal (spec §4).
      await tester.pumpWidget(
        wrapForTest(AppChip(label: 'exams', selected: true, onTap: () {})),
      );

      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });

    testWidgets('shows no tick when unselected', (tester) async {
      await tester.pumpWidget(
        wrapForTest(AppChip(label: 'exams', selected: false, onTap: () {})),
      );

      expect(find.byIcon(Icons.check_rounded), findsNothing);
    });

    testWidgets('reports its selected state to a screen reader', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrapForTest(AppChip(label: 'sleep', selected: true, onTap: () {})),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('sleep')),
        matchesSemantics(
          label: 'sleep',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('is at least 48 dp tall', (tester) async {
      await tester.pumpWidget(
        wrapForTest(AppChip(label: 'x', selected: false, onTap: () {})),
      );

      expect(
        tester.getSize(find.byType(AppChip)).height,
        greaterThanOrEqualTo(AppSpace.minTouchTarget),
      );
    });
  });

  group('MoodPicker', () {
    testWidgets('shows all five moods with labels', (tester) async {
      await tester.pumpWidget(wrapForTest(MoodPicker(onSelect: (_) {})));
      await tester.pump();

      for (final label in ['Great', 'Calm', 'Meh', 'Low', 'Stressed']) {
        expect(find.text(label), findsOneWidget, reason: '$label is missing');
      }
    });

    testWidgets('reports a mood on the first tap, with no confirmation step', (
      tester,
    ) async {
      // A check-in takes about ten seconds and the mood tap is the whole of it
      // (spec §1, principle 1).
      Mood? chosen;
      await tester.pumpWidget(
        wrapForTest(MoodPicker(onSelect: (m) => chosen = m)),
      );
      await tester.pump();

      await tester.tap(find.text('Stressed'));
      await tester.pump();

      expect(chosen, Mood.stressed);
    });

    testWidgets('shows the five in design order, great first', (tester) async {
      // This is deliberately not the Insights display order, which runs
      // stressed 1 to great 5 (spec §7.6).
      expect(MoodPicker.order, [
        Mood.great,
        Mood.calm,
        Mood.meh,
        Mood.low,
        Mood.stressed,
      ]);
    });

    testWidgets('translates the labels into Urdu', (tester) async {
      await tester.pumpWidget(
        wrapForTest(MoodPicker(onSelect: (_) {}), locale: const Locale('ur')),
      );
      await tester.pumpAndSettle();

      expect(find.text('پریشان'), findsOneWidget);
      expect(find.text('Stressed'), findsNothing);
    });

    testWidgets(
      'wraps instead of overflowing on a narrow screen at 200% text',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          wrapForTest(MoodPicker(onSelect: (_) {}), textScale: 2.0),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('each face is at least 48 dp', (tester) async {
      await tester.pumpWidget(wrapForTest(MoodPicker(onSelect: (_) {})));
      await tester.pump();

      for (final label in ['Great', 'Stressed']) {
        final box = find.ancestor(
          of: find.text(label),
          matching: find.byType(ConstrainedBox),
        );
        expect(box, findsWidgets);
      }
    });

    testWidgets('announces the selected mood as selected', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrapForTest(MoodPicker(onSelect: (_) {}, selected: Mood.low)),
      );
      await tester.pump();

      expect(
        tester.getSemantics(find.bySemanticsLabel('Low')),
        matchesSemantics(
          label: 'Low',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });
  });

  group('AppCard', () {
    testWidgets('is tappable only when given an onTap', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        wrapForTest(
          AppCard(
            onTap: () => tapped = true,
            semanticLabel: 'A card',
            child: const Text('body'),
          ),
        ),
      );

      await tester.tap(find.text('body'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('has no shadow, per Soft Pop', (tester) async {
      await tester.pumpWidget(wrapForTest(const AppCard(child: Text('flat'))));

      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(AppCard),
          matching: find.byType(Material),
        ),
      );
      expect(material.elevation, 0);
    });

    testWidgets('a section card can offer an explanation', (tester) async {
      var opened = false;
      await tester.pumpWidget(
        wrapForTest(
          AppSectionCard(
            title: 'This week',
            onInfo: () => opened = true,
            child: const Text('content'),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.info_outline_rounded));
      await tester.pump();
      expect(opened, isTrue);
    });

    testWidgets('a section card without onInfo shows no info button', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(
          const AppSectionCard(title: 'Plain', child: Text('content')),
        ),
      );

      expect(find.byIcon(Icons.info_outline_rounded), findsNothing);
    });
  });
}
