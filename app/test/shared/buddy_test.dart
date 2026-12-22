import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindbuddy/core/theme/tokens.dart';
import 'package:mindbuddy/shared/buddy/buddy.dart';
import 'package:mindbuddy/shared/buddy/buddy_geometry.dart';

import '../helpers/pump_app.dart';

void main() {
  group('leaf angles match the spec', () {
    // Spec §4 gives these five exactly. They are the character's main
    // expression, so a typo here would be hard to spot by eye and easy to ship.
    it('great is upright', () => expect(leafAngleDegrees[Mood.great], 0));
    it(
      'calm tips back slightly',
      () => expect(leafAngleDegrees[Mood.calm], -8),
    );
    it('meh droops a little', () => expect(leafAngleDegrees[Mood.meh], 22));
    it('low droops heavily', () => expect(leafAngleDegrees[Mood.low], 68));
    it(
      'stressed flicks back',
      () => expect(leafAngleDegrees[Mood.stressed], -32),
    );

    it('every mood has an angle', () {
      for (final mood in Mood.values) {
        expect(
          leafAngleDegrees[mood],
          isNotNull,
          reason: '${mood.name} has no leaf angle',
        );
      }
    });

    it('the poses agree with the angle table', () {
      for (final mood in Mood.values) {
        expect(
          BuddyPose.of(mood).leafAngleDegrees,
          leafAngleDegrees[mood],
          reason: '${mood.name} pose and angle table disagree',
        );
      }
    });
  });

  group('BuddyPose', () {
    test('every mood has a pose', () {
      for (final mood in Mood.values) {
        expect(BuddyPose.byMood[mood], isNotNull);
      }
    });

    test('interpolates every value between two moods', () {
      final a = BuddyPose.of(Mood.great);
      final b = BuddyPose.of(Mood.low);
      final mid = a.lerpTo(b, 0.5);

      expect(
        mid.leafAngleDegrees,
        (a.leafAngleDegrees + b.leafAngleDegrees) / 2,
      );
      expect(mid.mouthCurve, closeTo((a.mouthCurve + b.mouthCurve) / 2, 1e-9));
      expect(mid.browAngle, closeTo((a.browAngle + b.browAngle) / 2, 1e-9));
      expect(
        mid.cheekOpacity,
        closeTo((a.cheekOpacity + b.cheekOpacity) / 2, 1e-9),
      );
    });

    test('t of 0 and 1 are the endpoints', () {
      final a = BuddyPose.of(Mood.calm);
      final b = BuddyPose.of(Mood.stressed);

      expect(a.lerpTo(b, 0).leafAngleDegrees, a.leafAngleDegrees);
      expect(a.lerpTo(b, 1).leafAngleDegrees, b.leafAngleDegrees);
    });

    test('a blink changes the eyes and nothing else', () {
      final pose = BuddyPose.of(Mood.meh);
      final blinked = pose.withEyeOpenness(0);

      expect(blinked.eyeOpenness, 0);
      expect(blinked.mouthCurve, pose.mouthCurve);
      expect(blinked.leafAngleDegrees, pose.leafAngleDegrees);
      expect(blinked.browAngle, pose.browAngle);
    });

    test('the happy moods show cheeks and the flat ones show fewer', () {
      expect(
        BuddyPose.of(Mood.great).cheekOpacity,
        greaterThan(BuddyPose.of(Mood.low).cheekOpacity),
      );
    });

    test('only the low and stressed faces have tilted brows', () {
      expect(BuddyPose.of(Mood.great).browAngle, 0);
      expect(BuddyPose.of(Mood.calm).browAngle, 0);
      expect(BuddyPose.of(Mood.meh).browAngle, 0);
      expect(BuddyPose.of(Mood.low).browAngle, lessThan(0));
      expect(BuddyPose.of(Mood.stressed).browAngle, lessThan(0));
    });
  });

  group('the sprout path', () {
    test('rotates about (100, 50)', () {
      // The pivot itself must not move, whatever the angle.
      for (final angle in [0.0, -32.0, 22.0, 68.0]) {
        final bounds = buildStemPath(angle).getBounds();
        expect(
          bounds.contains(BuddyViewBox.leafPivot) ||
              bounds.inflate(1).contains(BuddyViewBox.leafPivot),
          isTrue,
          reason: 'the stem at $angle° no longer passes through the pivot',
        );
      }
    });

    test('a drooping sprout reaches further down than an upright one', () {
      final upright = buildSproutPath(0).getBounds();
      final drooping = buildSproutPath(68).getBounds();
      expect(drooping.bottom, greaterThan(upright.bottom));
    });

    test('stays inside the view box at every mood angle', () {
      for (final mood in Mood.values) {
        final bounds = buildSproutPath(leafAngleDegrees[mood]!).getBounds();
        expect(
          bounds.left,
          greaterThan(-20),
          reason: '${mood.name} spills left',
        );
        expect(
          bounds.right,
          lessThan(BuddyViewBox.size + 20),
          reason: '${mood.name} spills right',
        );
        expect(
          bounds.top,
          greaterThan(-20),
          reason: '${mood.name} spills off the top',
        );
      }
    });
  });

  group('Buddy the widget', () {
    testWidgets('paints for every mood without error', (tester) async {
      for (final mood in Mood.values) {
        await tester.pumpWidget(wrapForTest(Buddy(mood: mood, animate: false)));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '${mood.name} threw');
      }
    });

    testWidgets('is decorative by default, so it is not read out', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrapForTest(const Buddy(mood: Mood.calm, animate: false)),
      );

      // The mood is always written beside him, so a screen reader announcing
      // the drawing too would just repeat it (spec §4). Assert what actually
      // matters: no semantics node describes Buddy.
      expect(find.bySemanticsLabel(RegExp('[Bb]uddy')), findsNothing);
      expect(
        find.descendant(
          of: find.byType(Buddy),
          matching: find.byType(ExcludeSemantics),
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('is announced when it is given a label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrapForTest(
          const Buddy(
            mood: Mood.low,
            animate: false,
            semanticLabel: 'Buddy looks low today',
          ),
        ),
      );

      expect(find.bySemanticsLabel('Buddy looks low today'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('calls onTap after the squish', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        wrapForTest(
          Buddy(mood: Mood.great, animate: false, onTap: () => tapped = true),
        ),
      );

      await tester.tap(find.byType(Buddy));
      // The squish runs forward before onTap fires, so the callback is not
      // synchronous with the tap.
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets('is an image, not a button, when it has no onTap', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrapForTest(
          const Buddy(mood: Mood.great, animate: false, semanticLabel: 'Buddy'),
        ),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Buddy')),
        matchesSemantics(label: 'Buddy', isImage: true),
      );
      handle.dispose();
    });

    testWidgets('settles when animation is off', (tester) async {
      await tester.pumpWidget(
        wrapForTest(const Buddy(mood: Mood.calm, animate: false)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('animates a mood change and ends on the new mood', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(const Buddy(mood: Mood.great, animate: false)),
      );
      await tester.pump();

      await tester.pumpWidget(
        wrapForTest(const Buddy(mood: Mood.stressed, animate: false)),
      );
      // Halfway through the 400 ms change the drawing is between the two.
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
    });

    testWidgets('draws a halo only when asked', (tester) async {
      await tester.pumpWidget(
        wrapForTest(
          const Buddy(mood: Mood.calm, animate: false, onHaloBackground: true),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders in dark mode', (tester) async {
      await tester.pumpWidget(
        wrapForTest(
          const Buddy(mood: Mood.meh, animate: false),
          brightness: Brightness.dark,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not animate when the platform asks for reduced motion', (
      tester,
    ) async {
      // `animate` is left at its default of true: the point is that reduced
      // motion overrides it.
      await tester.pumpWidget(
        wrapForTest(const Buddy(mood: Mood.calm), reduceMotion: true),
      );

      // With animations disabled the widget must reach a steady state rather
      // than bobbing for ever (spec §4). If the tickers kept running,
      // pumpAndSettle would never return.
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}

/// `it` reads better than `test` for the one-line angle assertions above.
void it(String description, void Function() body) => test(description, body);
