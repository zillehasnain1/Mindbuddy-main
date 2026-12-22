import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/crypto/key_store.dart';
import '../../../core/logging.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/cards/app_scaffold.dart';

/// Shows the recovery code again, behind the device unlock (spec §7.13).
///
/// The code is the only way back into this account's encrypted data, so it has
/// to be re-showable — but anyone holding an unlocked phone could otherwise
/// read it, so the device unlock gates it. Where the phone has no lock set up
/// at all, the code is still shown, with a line saying the phone could not be
/// asked: refusing would lock the owner out of their own recovery code to
/// protect against someone already holding their unlocked phone.
class RecoverySettingsScreen extends ConsumerStatefulWidget {
  const RecoverySettingsScreen({super.key});

  @override
  ConsumerState<RecoverySettingsScreen> createState() =>
      _RecoverySettingsScreenState();
}

class _RecoverySettingsScreenState
    extends ConsumerState<RecoverySettingsScreen> {
  String? _code;
  bool _working = false;
  bool _unlockUnavailable = false;
  String? _problem;

  Future<void> _reveal() async {
    final l = AppLocalizations.of(context);

    setState(() {
      _working = true;
      _problem = null;
    });

    var unlocked = false;
    var unavailable = false;
    try {
      final auth = LocalAuthentication();
      if (await auth.isDeviceSupported()) {
        unlocked = await auth.authenticate(
          localizedReason: l.recoveryUnlockReason,
          // The device PIN or pattern is as good as a fingerprint here, and
          // not every phone has a sensor.
          biometricOnly: false,
          persistAcrossBackgrounding: true,
        );
      } else {
        unavailable = true;
      }
    } on Object catch (error) {
      // A phone with no lock, or a platform that refused. Never the code.
      Log.failure('recovery.unlock', error.runtimeType.toString());
      unavailable = true;
    }

    if (!unlocked && !unavailable) {
      if (mounted) {
        setState(() {
          _working = false;
          _problem = l.recoveryUnlockFailed;
        });
      }
      return;
    }

    final code = await ref.read(keyManagerProvider).revealRecoveryCode();
    if (!mounted) return;

    setState(() {
      _working = false;
      _unlockUnavailable = unavailable;
      _code = code;
      _problem = code == null ? l.recoveryNoCode : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final code = _code;

    return AppScaffold(
      title: l.settingsRecoveryCode,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.recoveryHeadline, style: context.text.headlineSmall),
          const SizedBox(height: AppSpace.xs),
          Text(
            l.recoveryBody,
            style: context.text.bodyMedium?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.md),

          if (_problem != null) ...[
            AppMessage(text: _problem!, tone: AppMessageTone.problem),
            const SizedBox(height: AppSpace.sm),
          ],

          if (_unlockUnavailable && code != null) ...[
            AppMessage(text: l.recoveryNoDeviceLock),
            const SizedBox(height: AppSpace.sm),
          ],

          if (code != null) ...[
            AppCard(
              color: colors.surfaceRaised,
              child: SelectableText(
                code,
                style: context.text.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            AppMessage(text: l.recoveryKeepItSafe),
          ] else
            AppButton(
              label: _working ? l.recoveryChecking : l.recoveryShow,
              onPressed: _working ? null : _reveal,
            ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }
}
