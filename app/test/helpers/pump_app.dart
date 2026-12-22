import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindbuddy/core/theme/app_theme.dart';
import 'package:mindbuddy/l10n/generated/app_localizations.dart';

/// The localisation delegates every test needs.
///
/// All four are required. Leaving out the Cupertino one makes any test that
/// pumps with `Locale('ur')` fail with a warning rather than an assertion,
/// which is easy to misread as a problem with the widget under test.
const List<LocalizationsDelegate<Object>> testLocalizationDelegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

/// Wraps a widget in the app's real theme and localisations.
///
/// Use this rather than a bare `MaterialApp` so that a test exercises the same
/// fonts, colours and text directions the app ships with — a widget that looks
/// fine under the default Material theme can still clip under Soft Pop's type
/// scale, or lay out wrongly in Urdu.
Widget wrapForTest(
  Widget child, {
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('en'),
  double textScale = 1.0,
  bool reduceMotion = false,
  EdgeInsets padding = const EdgeInsets.all(16),
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: testLocalizationDelegates,
    theme: buildAppTheme(
      brightness: brightness,
      urduScript: locale.languageCode == 'ur',
    ),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reduceMotion,
        ),
        child: Scaffold(
          body: SingleChildScrollView(
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    ),
  );
}

/// The two screen sizes every screen is designed against (spec §4).
extension TestScreenSizes on WidgetTester {
  /// The smallest screen the app supports.
  void useSmallScreen() {
    view.physicalSize = const Size(360, 640);
    view.devicePixelRatio = 1.0;
    addTearDown(view.reset);
  }

  /// A large modern phone.
  void useLargeScreen() {
    view.physicalSize = const Size(430, 932);
    view.devicePixelRatio = 1.0;
    addTearDown(view.reset);
  }
}

/// Wraps a whole screen — one that brings its own `Scaffold` — in the app's
/// theme and localisations.
///
/// [wrapForTest] adds a `Scaffold` and a scroll view of its own, which is what
/// a single component wants and exactly what a screen must not be given: a
/// `Scaffold` inside an unbounded scroll view cannot lay out.
Widget wrapScreenForTest(
  Widget screen, {
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('en'),
  double textScale = 1.0,
  bool reduceMotion = false,
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: testLocalizationDelegates,
    theme: buildAppTheme(
      brightness: brightness,
      urduScript: locale.languageCode == 'ur',
    ),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reduceMotion,
        ),
        child: screen,
      ),
    ),
  );
}
