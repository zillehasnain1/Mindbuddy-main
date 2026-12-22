import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_message.dart';
import 'auth_controller.dart';

/// Email verification, with resend and a cooldown (spec §7.1).
///
/// The Firestore rules refuse every read and write until the address is
/// verified, so this screen says that plainly rather than letting the user
/// write a check-in that would be rejected.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen>
    with WidgetsBindingObserver {
  /// Long enough that a mail server has a chance, short enough not to feel
  /// like a punishment for tapping too early.
  static const Duration _cooldown = Duration(seconds: 60);

  /// How often the screen quietly re-reads the user, so that verifying in a
  /// mail app and coming back just works.
  static const Duration _pollEvery = Duration(seconds: 5);

  Timer? _cooldownTimer;
  Timer? _pollTimer;
  int _secondsLeft = 0;
  bool _sentOnce = false;
  bool _notVerifiedYet = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startPolling();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cooldownTimer?.cancel();
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // No point polling a backgrounded app, and it is the return to the
    // foreground — from the mail app — that matters most.
    if (state == AppLifecycleState.resumed) {
      _startPolling();
      unawaited(_poll());
    } else {
      _pollTimer?.cancel();
      _pollTimer = null;
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(_pollEvery, (_) => unawaited(_poll()));
  }

  Future<void> _poll() async {
    // The router moves the user on as soon as the auth state reports verified,
    // so there is nothing to do here with the answer.
    await ref.read(authControllerProvider.notifier).pollVerification();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _secondsLeft = _cooldown.inSeconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  Future<void> _resend() async {
    final sent = await ref
        .read(authControllerProvider.notifier)
        .resendVerificationEmail();
    if (!mounted || !sent) return;
    setState(() => _sentOnce = true);
    _startCooldown();
  }

  Future<void> _checkNow() async {
    final verified = await ref
        .read(authControllerProvider.notifier)
        .refreshVerification();
    if (!mounted) return;
    setState(() => _notVerifiedYet = !verified);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final action = ref.watch(authControllerProvider);
    final busy = action.isLoading;
    final cooling = _secondsLeft > 0;

    return Scaffold(
      backgroundColor: context.colors.ground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpace.md),
              const Center(child: Buddy(mood: Mood.meh, size: 140)),
              const SizedBox(height: AppSpace.md),
              Text(l.verifyTitle, style: context.text.displaySmall),
              const SizedBox(height: AppSpace.sm),
              Text(l.verifyBody, style: context.text.bodyLarge),
              const SizedBox(height: AppSpace.sm),
              Text(
                l.verifyCheckSpam,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.inkMuted,
                ),
              ),
              const SizedBox(height: AppSpace.md),

              if (action.hasError) ...[
                AppMessage(
                  text: failureMessage(l, action.error),
                  tone: AppMessageTone.problem,
                ),
                const SizedBox(height: AppSpace.md),
              ] else if (_notVerifiedYet) ...[
                AppMessage(text: l.verifyNotYet, tone: AppMessageTone.note),
                const SizedBox(height: AppSpace.md),
              ] else if (_sentOnce) ...[
                AppMessage(text: l.verifySent, tone: AppMessageTone.done),
                const SizedBox(height: AppSpace.md),
              ],

              AppButton(
                label: l.verifyCheckAgain,
                onPressed: busy ? null : _checkNow,
              ),
              const SizedBox(height: AppSpace.xs),
              AppButton(
                label: cooling
                    ? l.verifyResendIn(_secondsLeft)
                    : l.verifyResend,
                tone: AppButtonTone.secondary,
                onPressed: busy || cooling ? null : _resend,
              ),
              const SizedBox(height: AppSpace.xs),
              AppButton(
                label: l.verifyUseAnotherAccount,
                tone: AppButtonTone.quiet,
                onPressed: busy
                    ? null
                    : () async {
                        await ref
                            .read(authControllerProvider.notifier)
                            .signOut();
                        if (context.mounted) context.go(Routes.welcome);
                      },
              ),
              const SizedBox(height: AppSpace.md),
            ],
          ),
        ),
      ),
    );
  }
}
