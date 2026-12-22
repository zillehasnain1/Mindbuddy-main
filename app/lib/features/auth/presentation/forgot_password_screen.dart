import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/forms/app_text_field.dart';
import 'auth_controller.dart';
import 'sign_up_screen.dart' show looksLikeEmail;

/// Forgot password (spec §7.1).
///
/// The same message is shown whether or not the address has an account, so the
/// screen cannot be used to find out who is registered.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _email = TextEditingController();

  String? _emailError;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l) async {
    final email = _email.text.trim();
    setState(() {
      _emailError = looksLikeEmail(email)
          ? null
          : (email.isEmpty ? l.errorEmailMissing : l.errorEmailInvalid);
    });
    if (_emailError != null) return;

    final ok = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordReset(email);
    if (!mounted) return;

    // Firebase reports an unknown address as an error. Showing that would
    // answer "is this person registered?", so only a real failure to reach
    // Firebase is surfaced — an unknown address looks exactly like a sent one.
    setState(() => _sent = ok);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final busy = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      backgroundColor: context.colors.ground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: BackButton(onPressed: () => context.pop()),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.forgotTitle, style: context.text.displaySmall),
              const SizedBox(height: AppSpace.sm),
              Text(
                l.forgotBody,
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.inkMuted,
                ),
              ),
              const SizedBox(height: AppSpace.md),

              AppTextField(
                label: l.fieldEmail,
                controller: _email,
                enabled: !busy,
                errorText: _emailError,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                onSubmitted: busy ? null : (_) => _submit(l),
              ),
              const SizedBox(height: AppSpace.md),

              if (_sent) ...[
                AppMessage(text: l.forgotSent, tone: AppMessageTone.done),
                const SizedBox(height: AppSpace.md),
              ],

              AppButton(
                label: l.forgotAction,
                onPressed: busy ? null : () => _submit(l),
              ),
              const SizedBox(height: AppSpace.md),
            ],
          ),
        ),
      ),
    );
  }
}
