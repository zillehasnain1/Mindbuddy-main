import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/forms/app_text_field.dart';
import 'setup_controller.dart';

/// Entering the recovery code on a phone that does not hold the key (spec §11).
///
/// Reached when the account already has a key — made on another phone — and
/// this one does not. The app does not quietly make a second key here, because
/// that would leave everything already written unreadable without saying so.
class RestoreKeyScreen extends ConsumerStatefulWidget {
  const RestoreKeyScreen({super.key});

  @override
  ConsumerState<RestoreKeyScreen> createState() => _RestoreKeyScreenState();
}

class _RestoreKeyScreenState extends ConsumerState<RestoreKeyScreen> {
  final _code = TextEditingController();
  bool _invalid = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _restore() async {
    final restored = await ref
        .read(setupControllerProvider.notifier)
        .restoreWithRecoveryCode(_code.text);
    if (!mounted) return;
    setState(() => _invalid = !restored);
    // On success the router moves on: the key is now on this device.
  }

  Future<void> _startFresh(AppLocalizations l) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.restoreStartFreshTitle),
        content: Text(l.restoreStartFreshBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.restoreStartFreshConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await ref.read(setupControllerProvider.notifier).startFresh();
    // The new code is shown by the recovery screen, which the router sends the
    // user to next — it reveals the key already on the device rather than
    // making another one.
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final action = ref.watch(setupControllerProvider);
    final busy = action.isLoading;

    return Scaffold(
      backgroundColor: context.colors.ground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpace.md),
              Text(l.restoreTitle, style: context.text.displaySmall),
              const SizedBox(height: AppSpace.sm),
              Text(l.restoreBody, style: context.text.bodyLarge),
              const SizedBox(height: AppSpace.md),

              AppTextField(
                label: l.recoveryTitle,
                controller: _code,
                enabled: !busy,
                autofocus: true,
                maxLength: 80,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.done,
                onSubmitted: busy ? null : (_) => _restore(),
                errorText: _invalid ? l.restoreInvalid : null,
              ),
              const SizedBox(height: AppSpace.md),

              if (action.hasError) ...[
                AppMessage(
                  text: failureMessage(l, action.error),
                  tone: AppMessageTone.problem,
                ),
                const SizedBox(height: AppSpace.md),
              ],

              AppButton(
                label: l.restoreAction,
                onPressed: busy ? null : _restore,
              ),
              const SizedBox(height: AppSpace.xs),
              AppButton(
                label: l.restoreStartFresh,
                tone: AppButtonTone.quiet,
                onPressed: busy ? null : () => _startFresh(l),
              ),
              const SizedBox(height: AppSpace.xs),
              AppButton(
                label: l.welcomeNeedHelpNow,
                tone: AppButtonTone.quiet,
                onPressed: () => context.push(Routes.support),
              ),
              const SizedBox(height: AppSpace.md),
            ],
          ),
        ),
      ),
    );
  }
}
