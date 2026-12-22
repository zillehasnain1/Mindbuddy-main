import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/late_night.dart';
import '../core/theme/theme_providers.dart';
import '../features/settings/presentation/settings_controller.dart';
import '../l10n/generated/app_localizations.dart';
import 'app_effects.dart';
import 'router.dart';

/// The root widget.
///
/// Theme and locale come from providers so that Settings can change them
/// without a restart, and so a test can pin either one.
class MindBuddyApp extends ConsumerWidget {
  const MindBuddyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final urduScript = ref.watch(urduScriptProvider);
    final reducedMotion = ref.watch(reducedMotionProvider);
    final lateNight = ref.watch(lateNightProvider);

    return MaterialApp.router(
      title: 'MindBuddy',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      // Dim between midnight and five, whatever the theme (spec §7.14).
      themeMode: lateNight ? ThemeMode.dark : themeMode,
      theme: buildAppTheme(
        brightness: Brightness.light,
        urduScript: urduScript,
      ),
      darkTheme: buildAppTheme(
        brightness: Brightness.dark,
        urduScript: urduScript,
        lateNight: lateNight,
      ),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        // Every screen must survive 200% text size by scrolling rather than
        // clipping (spec §4). Flutter's own cap is higher than anything we have
        // designed against, so the scale is clamped and the layouts scroll.
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 2.0,
            ),
            // Settings' "hold still" switch, on top of whatever the phone
            // already asks for (spec §7.13). Buddy and the breathing screen
            // both read this, so the switch is not decorative.
            disableAnimations: media.disableAnimations || reducedMotion,
          ),
          child: LateNightScope(
            on: lateNight,
            child: AppEffects(child: child ?? const SizedBox.shrink()),
          ),
        );
      },
    );
  }
}
