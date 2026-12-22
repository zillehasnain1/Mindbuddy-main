import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buddy/mood_picker.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/support_card.dart';
import '../../../shared/tabbar/app_tab_bar.dart';

/// Every shared component on one screen, for checking against the designs
/// side by side in light, dark and reduced motion (spec §14, phase 1).
///
/// Debug builds only: the route is not registered in release, so there is no
/// way to reach it from a shipped app.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  Mood _mood = Mood.calm;
  Mood? _picked;
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    assert(
      kDebugMode,
      'The gallery must never be reachable in a release build',
    );

    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.ground,
      appBar: AppBar(title: const Text('Components')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.screen),
        children: [
          const _Heading('Buddy — the five moods'),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final mood in Mood.values)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Buddy(mood: mood, size: 96),
                    Text(mood.name, style: context.text.labelMedium),
                  ],
                ),
            ],
          ),

          const _Heading('Buddy — transition, tap to squish'),
          Center(
            child: Buddy(
              mood: _mood,
              size: 150,
              onTap: () => setState(() {
                final next = (_mood.index + 1) % Mood.values.length;
                _mood = Mood.values[next];
              }),
              semanticLabel: 'Buddy, currently ${_mood.name}. Tap to change.',
            ),
          ),

          const _Heading('Buddy — on a background of his own colour'),
          AppCard(
            color: colors.mood(_mood).body,
            child: Center(
              child: Buddy(mood: _mood, size: 110, onHaloBackground: true),
            ),
          ),

          const _Heading('Mood picker'),
          MoodPicker(
            selected: _picked,
            onSelect: (mood) => setState(() => _picked = mood),
          ),

          const _Heading('Buttons'),
          AppButton(label: 'Primary', onPressed: () {}),
          const SizedBox(height: AppSpace.xs),
          AppButton(
            label: 'Secondary',
            tone: AppButtonTone.secondary,
            onPressed: () {},
          ),
          const SizedBox(height: AppSpace.xs),
          AppButton(
            label: 'Quiet',
            tone: AppButtonTone.quiet,
            onPressed: () {},
          ),
          const SizedBox(height: AppSpace.xs),
          const AppButton(label: 'Disabled', onPressed: null),

          const _Heading('Chips'),
          Wrap(
            spacing: AppSpace.xs,
            runSpacing: AppSpace.xs,
            children: [
              for (final tag in ['exams', 'sleep', 'homesick', 'money'])
                AppChip(label: tag, selected: tag == 'sleep', onTap: () {}),
            ],
          ),

          const _Heading('Cards'),
          const AppCard(child: Text('A plain card.')),
          const SizedBox(height: AppSpace.xs),
          AppSectionCard(
            title: 'A section card',
            onInfo: () {},
            child: const Text('With a heading and an info button.'),
          ),

          const _Heading('Support card'),
          const SupportCard(),

          const _Heading('Tab bar'),
          AppTabBar(
            currentIndex: _tab,
            onSelect: (i) => setState(() => _tab = i),
          ),

          const SizedBox(height: 48),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: AppSpace.sm),
      child: Text(text, style: context.text.headlineMedium),
    );
  }
}
