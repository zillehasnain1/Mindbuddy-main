import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/errors/failures.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/forms/app_text_field.dart';
import 'auth_controller.dart';
import 'sign_up_screen.dart' show looksLikeEmail;

/// Log in (spec §7.1).
///
/// Wrong email and wrong password give the same sentence, so the screen never
/// tells a stranger whether an address has an account here.
class LogInScreen extends ConsumerStatefulWidget {
  const LogInScreen({super.key});

  @override
  ConsumerState<LogInScreen> createState() => _LogInScreenState();
}

class _LogInScreenState extends ConsumerState<LogInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _obscure = true;
  String? _emailError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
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

    await ref
        .read(authControllerProvider.notifier)
        .signIn(email: email, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final action = ref.watch(authControllerProvider);
    final busy = action.isLoading;

    // Offline is worth saying plainly; anything else is "those details didn't
    // work", which is true and reveals nothing about who has an account.
    final error = action.error;
    final errorText = error == null
        ? null
        : (error is Failure && error.kind == FailureKind.offline
              ? failureMessage(l, error)
              : l.errorSignInFailed);

    return Scaffold(
      backgroundColor: context.colors.ground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: BackButton(onPressed: () => context.go(Routes.welcome)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.logInTitle, style: context.text.displaySmall),
                const SizedBox(height: AppSpace.md),

                AppTextField(
                  label: l.fieldEmail,
                  controller: _email,
                  enabled: !busy,
                  errorText: _emailError,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                ),
                const SizedBox(height: AppSpace.md),

                AppTextField(
                  label: l.fieldPassword,
                  controller: _password,
                  enabled: !busy,
                  obscureText: _obscure,
                  onToggleObscure: () => setState(() => _obscure = !_obscure),
                  obscureToggleLabel: _obscure
                      ? l.passwordShow
                      : l.passwordHide,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onSubmitted: busy ? null : (_) => _submit(l),
                ),
                const SizedBox(height: AppSpace.sm),

                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppButton(
                    label: l.logInForgot,
                    tone: AppButtonTone.quiet,
                    expand: false,
                    onPressed: busy
                        ? null
                        : () => context.push(Routes.forgotPassword),
                  ),
                ),
                const SizedBox(height: AppSpace.md),

                if (errorText != null) ...[
                  AppMessage(text: errorText, tone: AppMessageTone.problem),
                  const SizedBox(height: AppSpace.md),
                ],

                AppButton(
                  label: l.logInAction,
                  onPressed: busy ? null : () => _submit(l),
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
      ),
    );
  }
}
