import 'package:material_ui/material_ui.dart';

import 'mood.dart';

export 'mood.dart';

/// Soft Pop colour tokens (spec §4).
///
/// Reached through `Theme.of(context).extension<AppColors>()!`, or more
/// conveniently `context.colors`. Never hard-code a hex value in a widget.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.ink,
    required this.inkMuted,
    required this.ground,
    required this.surface,
    required this.surfaceRaised,
    required this.onInk,
    required this.onInkMuted,
    required this.track,
    required this.safe,
    required this.moods,
  });

  /// Primary text, and the fill of primary buttons in light mode.
  final Color ink;

  /// Secondary text.
  final Color inkMuted;

  /// The page background.
  final Color ground;

  /// Cards sitting on [ground].
  final Color surface;

  /// Cards sitting on [surface] — only distinct in dark mode.
  final Color surfaceRaised;

  /// Text on an [ink] fill.
  final Color onInk;

  /// Secondary text on an [ink] fill.
  final Color onInkMuted;

  /// Progress bars and sliders, unfilled.
  final Color track;

  /// The one "this is fine / you are safe" green. Never a red alarm colour:
  /// spec §9 forbids alarm styling on burnout results.
  final Color safe;

  final Map<Mood, MoodColors> moods;

  MoodColors mood(Mood m) => moods[m]!;

  static const AppColors light = AppColors(
    ink: Color(0xFF2B1840),
    inkMuted: Color(0xFF5F4D75),
    ground: Color(0xFFFFF7E8),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    onInk: Color(0xFFFFF7E8),
    onInkMuted: Color(0xFFDDD0EE),
    track: Color(0xFFF1ECF6),
    safe: Color(0xFF1C6B50),
    moods: moodColorsLight,
  );

  /// Dark tokens (spec §4). The primary button inverts: an [onInk]-coloured
  /// fill carrying [ink] text.
  static final AppColors dark = AppColors(
    ink: const Color(0xFFFFF7E8),
    inkMuted: const Color(0xFFC9BADB),
    ground: const Color(0xFF1A1026),
    surface: const Color(0xFF2A1B3D),
    surfaceRaised: const Color(0xFF382650),
    onInk: const Color(0xFF2B1840),
    onInkMuted: const Color(0xFF5F4D75),
    track: const Color(0xFF382650),
    safe: const Color(0xFF6FD3AE),
    moods: moodColorsDark,
  );

  /// Late-night mode (spec §7.14): the dark tokens, dimmed. The text still
  /// clears 4.5:1 on every surface.
  static final AppColors lateNight = dark.copyWith(
    ink: const Color(0xFFD9CDB9),
    inkMuted: const Color(0xFFA698B6),
    ground: const Color(0xFF0E0816),
    surface: const Color(0xFF1B1128),
    surfaceRaised: const Color(0xFF261938),
    track: const Color(0xFF2C1E40),
  );

  @override
  AppColors copyWith({
    Color? ink,
    Color? inkMuted,
    Color? ground,
    Color? surface,
    Color? surfaceRaised,
    Color? onInk,
    Color? onInkMuted,
    Color? track,
    Color? safe,
    Map<Mood, MoodColors>? moods,
  }) {
    return AppColors(
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      ground: ground ?? this.ground,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      onInk: onInk ?? this.onInk,
      onInkMuted: onInkMuted ?? this.onInkMuted,
      track: track ?? this.track,
      safe: safe ?? this.safe,
      moods: moods ?? this.moods,
    );
  }

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      ground: Color.lerp(ground, other.ground, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      onInk: Color.lerp(onInk, other.onInk, t)!,
      onInkMuted: Color.lerp(onInkMuted, other.onInkMuted, t)!,
      track: Color.lerp(track, other.track, t)!,
      safe: Color.lerp(safe, other.safe, t)!,
      moods: {
        for (final m in Mood.values) m: moods[m]!.lerpTo(other.moods[m]!, t),
      },
    );
  }
}

/// Corner radii (spec §4). There are no outlines and no drop shadows anywhere
/// in Soft Pop — depth comes from flat colour blocks.
abstract final class AppRadius {
  /// The hero block on Welcome and Mood Wrapped.
  static const double hero = 44;
  static const double largeCard = 36;
  static const double card = 32;
  static const double cardTight = 28;
  static const double smallCard = 26;

  /// A text field or a small input. Softer than a card so a form does not read
  /// as a stack of cards.
  static const double field = 18;

  /// A pill's radius is half its height, so use [StadiumBorder] instead of a
  /// fixed value wherever the height can change.
  static const BorderRadius heroAll = BorderRadius.all(Radius.circular(hero));
  static const BorderRadius largeCardAll = BorderRadius.all(
    Radius.circular(largeCard),
  );
  static const BorderRadius cardAll = BorderRadius.all(Radius.circular(card));
  static const BorderRadius cardTightAll = BorderRadius.all(
    Radius.circular(cardTight),
  );
  static const BorderRadius smallCardAll = BorderRadius.all(
    Radius.circular(smallCard),
  );
}

/// Spacing (spec §4).
abstract final class AppSpace {
  /// Padding from the edge of the screen.
  static const double screen = 16;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;

  /// The smallest a tappable thing may be, in either direction.
  static const double minTouchTarget = 48;
}

/// Motion (spec §4).
abstract final class AppMotion {
  /// Background and mood colour changes.
  static const Duration moodChange = Duration(milliseconds: 400);
  static const Curve moodChangeCurve = Curves.ease;

  /// Buddy's idle bob: 8 logical pixels over 3.2 seconds.
  static const Duration buddyBob = Duration(milliseconds: 3200);
  static const double buddyBobDistance = 8;

  /// Buddy blinks on a random interval in this range.
  static const Duration blinkMin = Duration(seconds: 4);
  static const Duration blinkMax = Duration(seconds: 7);

  /// A pressed button scales to this, with a light haptic.
  static const double pressScale = 0.97;
  static const Duration press = Duration(milliseconds: 120);

  /// Used in place of a movement when the platform asks for reduced motion.
  static const Duration crossFade = Duration(milliseconds: 200);
}
