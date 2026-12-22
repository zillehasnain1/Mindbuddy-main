import 'package:material_ui/material_ui.dart';

/// The five moods a check-in can record.
///
/// The declaration order here is the *display* order used by Insights
/// (spec §7.6): stressed 1, low 2, meh 3, calm 4, great 5. That is a display
/// scale only — it is not a measurement of how "good" a day was, and the
/// Insights info sheet says so.
enum Mood {
  stressed,
  low,
  meh,
  calm,
  great;

  /// 1–5, for charts and averages. Display scale only. Never shown as a score
  /// to the user and never described as a measurement.
  int get displayValue => index + 1;

  /// The key used in Firestore and in content JSON. Stable — do not rename.
  String get key => name;

  static Mood fromKey(String key) =>
      Mood.values.firstWhere((m) => m.key == key, orElse: () => Mood.meh);
}

/// The four colours each mood owns (spec §4).
///
/// A mood colour is never used alone to carry meaning: it is always paired with
/// Buddy's face or a text label.
@immutable
class MoodColors {
  const MoodColors({
    required this.body,
    required this.deep,
    required this.tint,
    required this.cheek,
  });

  /// Buddy's body, and large mood blocks.
  final Color body;

  /// The darker edge of the same hue, for outlines inside the character and
  /// for text that must sit on [tint].
  final Color deep;

  /// A pale wash of the hue, for card backgrounds in light mode.
  final Color tint;

  /// The cheek blush — a deliberately different hue, so the five faces stay
  /// distinguishable to someone who cannot separate the body colours.
  final Color cheek;

  MoodColors lerpTo(MoodColors other, double t) => MoodColors(
    body: Color.lerp(body, other.body, t)!,
    deep: Color.lerp(deep, other.deep, t)!,
    tint: Color.lerp(tint, other.tint, t)!,
    cheek: Color.lerp(cheek, other.cheek, t)!,
  );
}

/// Mood palettes, light mode (spec §4).
const Map<Mood, MoodColors> moodColorsLight = {
  Mood.great: MoodColors(
    body: Color(0xFFFFC531),
    deep: Color(0xFFEFA511),
    tint: Color(0xFFFFE49A),
    cheek: Color(0xFFFF9A5C),
  ),
  Mood.calm: MoodColors(
    body: Color(0xFF6FD3AE),
    deep: Color(0xFF46B78E),
    tint: Color(0xFFCFF1E2),
    cheek: Color(0xFFF9A79A),
  ),
  Mood.meh: MoodColors(
    body: Color(0xFFB7A4F7),
    deep: Color(0xFF947DE3),
    tint: Color(0xFFDDD3FD),
    cheek: Color(0xFFE594D2),
  ),
  Mood.low: MoodColors(
    body: Color(0xFF7FB2FA),
    deep: Color(0xFF5A92E3),
    tint: Color(0xFFCFE0FF),
    cheek: Color(0xFFA99BF0),
  ),
  Mood.stressed: MoodColors(
    body: Color(0xFFFF8A6B),
    deep: Color(0xFFE9664A),
    tint: Color(0xFFFFD0C2),
    cheek: Color(0xFFE94F63),
  ),
};

/// Mood palettes, dark mode (spec §4).
///
/// Body, deep and cheek are unchanged — Buddy looks the same in both themes and
/// carries ink-coloured features. Only the tint changes, to a deep version that
/// carries light text.
final Map<Mood, MoodColors> moodColorsDark = {
  for (final e in moodColorsLight.entries)
    e.key: MoodColors(
      body: e.value.body,
      deep: e.value.deep,
      tint: _darkTints[e.key]!,
      cheek: e.value.cheek,
    ),
};

const Map<Mood, Color> _darkTints = {
  Mood.great: Color(0xFF4A3A14),
  Mood.calm: Color(0xFF1D4437),
  Mood.meh: Color(0xFF3A2F63),
  Mood.low: Color(0xFF22395F),
  Mood.stressed: Color(0xFF5A2B22),
};
