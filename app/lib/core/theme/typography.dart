import 'package:material_ui/material_ui.dart';

/// The Soft Pop type scale (spec §4).
///
/// Sizes are given in logical pixels at the system default text scale. Every
/// screen must still work at 200% text size by scrolling, not by clipping, so
/// nothing here may be combined with a fixed height.
abstract final class AppTypeScale {
  static const double hero = 54;
  static const double h1 = 38;
  static const double h1Compact = 34;
  static const double question = 32;
  static const double h2 = 22;
  static const double cardTitle = 20;
  static const double body = 16;
  static const double small = 14;
  static const double tabLabel = 12;
}

abstract final class AppFonts {
  /// Display face. Covers Latin and Arabic script, so Urdu headings use it too.
  static const String display = 'BalooBhaijaan2';

  /// Body face, Latin only.
  static const String body = 'Figtree';

  /// Body face for Urdu script. Needs roughly double line height to breathe.
  static const String urduBody = 'NotoNastaliqUrdu';

  /// Line height multiplier for [urduBody] (spec §4).
  static const double urduBodyHeight = 2.0;
}

/// Builds the text theme for a locale.
///
/// For Urdu, body text switches to Noto Nastaliq Urdu with its taller line
/// height while headings stay on Baloo Bhaijaan 2, which covers Arabic script.
TextTheme buildTextTheme({required Color ink, required bool urduScript}) {
  final bodyFamily = urduScript ? AppFonts.urduBody : AppFonts.body;
  final bodyHeight = urduScript ? AppFonts.urduBodyHeight : 1.45;

  TextStyle display(double size, FontWeight weight) => TextStyle(
    fontFamily: AppFonts.display,
    fontSize: size,
    fontWeight: weight,
    color: ink,
    height: urduScript ? 1.6 : 1.1,
  );

  TextStyle body_(double size, FontWeight weight) => TextStyle(
    fontFamily: bodyFamily,
    fontSize: size,
    fontWeight: weight,
    color: ink,
    height: bodyHeight,
  );

  return TextTheme(
    displayLarge: display(AppTypeScale.hero, FontWeight.w800),
    displayMedium: display(AppTypeScale.h1, FontWeight.w800),
    displaySmall: display(AppTypeScale.h1Compact, FontWeight.w700),
    headlineLarge: display(AppTypeScale.question, FontWeight.w700),
    headlineMedium: display(AppTypeScale.h2, FontWeight.w700),
    titleLarge: display(AppTypeScale.cardTitle, FontWeight.w700),
    bodyLarge: body_(AppTypeScale.body, FontWeight.w400),
    bodyMedium: body_(AppTypeScale.body, FontWeight.w400),
    bodySmall: body_(AppTypeScale.small, FontWeight.w400),
    labelLarge: body_(AppTypeScale.body, FontWeight.w700),
    labelMedium: body_(AppTypeScale.small, FontWeight.w600),
    labelSmall: body_(AppTypeScale.tabLabel, FontWeight.w600),
  );
}
