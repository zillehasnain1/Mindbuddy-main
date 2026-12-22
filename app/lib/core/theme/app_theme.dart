import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';
import 'typography.dart';

/// Builds the app's [ThemeData] for a brightness and locale.
///
/// Soft Pop has no outlines and no drop shadows, so every elevation is zero and
/// every surface tint is off.
ThemeData buildAppTheme({
  required Brightness brightness,
  required bool urduScript,
  bool lateNight = false,
}) {
  final colors = switch (brightness) {
    Brightness.dark => lateNight ? AppColors.lateNight : AppColors.dark,
    Brightness.light => AppColors.light,
  };
  final textTheme = buildTextTheme(ink: colors.ink, urduScript: urduScript);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: colors.ground,
    canvasColor: colors.ground,
    extensions: <ThemeExtension<dynamic>>[colors],
    textTheme: textTheme,
    fontFamily: urduScript ? AppFonts.urduBody : AppFonts.body,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: const Color(0xFF2B1840),
          brightness: brightness,
        ).copyWith(
          surface: colors.surface,
          onSurface: colors.ink,
          primary: colors.ink,
          onPrimary: colors.onInk,
        ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    cardTheme: CardThemeData(
      color: colors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardAll),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.ground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.headlineMedium,
      iconTheme: IconThemeData(color: colors.ink),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      showDragHandle: true,
      dragHandleColor: colors.track,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.largeCard),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardAll),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: colors.ink,
      inactiveTrackColor: colors.track,
      thumbColor: colors.ink,
      overlayShape: SliderComponentShape.noOverlay,
      trackHeight: 10,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.ink,
      linearTrackColor: colors.track,
      circularTrackColor: colors.track,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colors.ink,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: colors.onInk),
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.smallCardAll),
    ),
    dividerTheme: DividerThemeData(color: colors.track, thickness: 1, space: 1),
    visualDensity: VisualDensity.standard,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}

/// Convenience accessors so widgets never reach for a raw hex value.
extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;

  /// True when the platform asks for reduced motion. Every animation in the app
  /// checks this and falls back to a cross-fade (spec §4).
  bool get reduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;
}
