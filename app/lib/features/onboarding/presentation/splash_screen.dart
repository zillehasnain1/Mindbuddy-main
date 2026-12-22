import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure_messages.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_message.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../profile/data/profile_repository.dart';

/// Shown while the app works out who is signed in and loads their profile.
///
/// If either fails it says so and offers a way forward, rather than waiting for
/// something that is not coming.
///
/// It says what is happening rather than showing a bare spinner, and it is the
/// one screen the router moves away from without the user doing anything.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final error =
        ref.watch(authStateChangesProvider).error ??
        ref.watch(currentProfileProvider).error ??
        ref.watch(hasEncryptionKeyProvider).error;

    return Scaffold(
      backgroundColor: context.colors.ground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Buddy(mood: Mood.calm, size: 120),
                const SizedBox(height: AppSpace.md),
                if (error == null)
                  Text(l.splashSettingUp, style: context.text.bodyLarge)
                else ...[
                  AppMessage(
                    text: failureMessage(l, error),
                    tone: AppMessageTone.problem,
                  ),
                  const SizedBox(height: AppSpace.md),
                  AppButton(
                    label: l.actionRetry,
                    onPressed: () {
                      ref.invalidate(authStateChangesProvider);
                      ref.invalidate(currentProfileProvider);
                      ref.invalidate(hasEncryptionKeyProvider);
                    },
                  ),
                  const SizedBox(height: AppSpace.xs),
                  AppButton(
                    label: l.verifyUseAnotherAccount,
                    tone: AppButtonTone.quiet,
                    onPressed: () =>
                        ref.read(authControllerProvider.notifier).signOut(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
