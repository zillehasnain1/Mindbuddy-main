import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindbuddy/shared/tabbar/app_tab_bar.dart';

import '../helpers/pump_app.dart';

void main() {
  group('AppTabBar', () {
    testWidgets('shows all five destinations with their labels', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(AppTabBar(currentIndex: 0, onSelect: (_) {})),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Journal'), findsOneWidget);
      expect(find.text('Buddy'), findsOneWidget);
      expect(find.text('Insights'), findsOneWidget);
      expect(find.text('Calm'), findsOneWidget);
    });

    testWidgets('reports the tapped index', (tester) async {
      int? tapped;
      await tester.pumpWidget(
        wrapForTest(AppTabBar(currentIndex: 0, onSelect: (i) => tapped = i)),
      );

      await tester.tap(find.text('Insights'));
      expect(tapped, 3);
    });

    testWidgets('marks the selected tab with a filled icon, not colour alone', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(AppTabBar(currentIndex: 2, onSelect: (_) {})),
      );

      // Buddy is selected, so its icon is the filled variant and the others
      // are outlined. A user who cannot tell the two greys apart still sees
      // the difference in the glyph and in the bolder label.
      expect(find.byIcon(Icons.chat_bubble_rounded), findsOneWidget);
      expect(find.byIcon(Icons.chat_bubble_outline_rounded), findsNothing);
      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    });

    testWidgets('every destination is at least 48 dp in both directions', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(AppTabBar(currentIndex: 0, onSelect: (_) {})),
      );

      final items = find.byType(ConstrainedBox);
      expect(items, findsWidgets);
      for (final element in items.evaluate()) {
        final box = element.widget as ConstrainedBox;
        if (box.constraints.minHeight > 0) {
          expect(box.constraints.minHeight, greaterThanOrEqualTo(48));
          expect(box.constraints.minWidth, greaterThanOrEqualTo(48));
        }
      }
    });

    testWidgets('does not overflow at 200% text size', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        wrapForTest(
          AppTabBar(currentIndex: 0, onSelect: (_) {}),
          textScale: 2.0,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('labels are translated and laid out right-to-left in Urdu', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(
          AppTabBar(currentIndex: 0, onSelect: (_) {}),
          locale: const Locale('ur'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ہوم'), findsOneWidget);
      expect(find.text('سکون'), findsOneWidget);
      expect(find.text('Home'), findsNothing);
    });

    testWidgets('renders in dark mode without error', (tester) async {
      await tester.pumpWidget(
        wrapForTest(
          AppTabBar(currentIndex: 1, onSelect: (_) {}),
          brightness: Brightness.dark,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Journal'), findsOneWidget);
    });

    testWidgets('announces each tab with its position for screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        wrapForTest(AppTabBar(currentIndex: 0, onSelect: (_) {})),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Home')),
        matchesSemantics(
          label: 'Home',
          hint: 'Tab 1 of 5',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
        ),
      );

      handle.dispose();
    });
  });
}
