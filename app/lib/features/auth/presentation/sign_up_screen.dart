import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/time/app_clock.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/cards/support_card.dart';
import '../../../shared/forms/app_text_field.dart';
import '../../onboarding/presentation/setup_controller.dart';
import 'auth_controller.dart';

/// How strong a password looks, for the hint under the field (spec §7.1).
///
/// A hint, not a gate: the only hard rule is Firebase's own six characters,
/// and this app asks for eight. It never refuses a password for lacking a
/// symbol, which only pushes people towards ones they cannot remember.
enum PasswordStrength { weak, fair, strong }

PasswordStrength passwordStrength(String password) {
  if (password.length < 10) return PasswordStrength.weak;

  final variety = [
    RegExp(r'[a-z]'),
    RegExp(r'[A-Z]'),
    RegExp(r'[0-9]'),
    RegExp(r'[^A-Za-z0-9]'),
  ].where((pattern) => pattern.hasMatch(password)).length;

  if (password.length >= 14 || variety >= 3) return PasswordStrength.strong;
  return PasswordStrength.fair;
}

/// Whether an address is worth sending to Firebase.
///
/// Deliberately loose: it catches a missing @ or a stray space, and leaves the
/// rest to the server. A stricter pattern rejects real addresses.
bool looksLikeEmail(String value) {
  final trimmed = value.trim();
  if (trimmed.length < 5 || trimmed.contains(' ')) return false;
  final at = trimmed.indexOf('@');
  if (at <= 0 || at != trimmed.lastIndexOf('@')) return false;
  final domain = trimmed.substring(at + 1);
  return domain.contains('.') &&
      !domain.startsWith('.') &&
      !domain.endsWith('.');
}

/// The minimum age, checked on the phone and never stored (spec §7.1).
const int minimumAge = 18;

/// Whole years between [birthDate] and [now].
int ageInYears(DateTime birthDate, DateTime now) {
  var age = now.year - birthDate.year;
  final hadBirthday =
      now.month > birthDate.month ||
      (now.month == birthDate.month && now.day >= birthDate.day);
  if (!hadBirthday) age--;
  return age;
}

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _nickname = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _obscure = true;
  DateTime? _dateOfBirth;

  String? _emailError;
  String? _passwordError;
  String? _dateOfBirthError;

  /// Set when the date of birth is under 18. Nothing is created, nothing is
  /// sent, and the form is replaced by a kind stop with Support.
  bool _underAge = false;

  @override
  void dispose() {
    _nickname.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _pickDateOfBirth(AppLocalizations l) async {
    final now = ref.read(appClockProvider).now();
    final picked = await showDatePicker(
      context: context,
      helpText: l.fieldDateOfBirthChoose,
      // Opens on a plausible student birthday rather than today, so nobody has
      // to scroll back eighteen years.
      initialDate: _dateOfBirth ?? DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(now.year - 100),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() {
      _dateOfBirth = picked;
      _dateOfBirthError = null;
    });
  }

  Future<void> _submit(AppLocalizations l) async {
    final now = ref.read(appClockProvider).now();
    final email = _email.text.trim();
    final password = _password.text;
    final birthDate = _dateOfBirth;

    setState(() {
      _emailError = looksLikeEmail(email)
          ? null
          : (email.isEmpty ? l.errorEmailMissing : l.errorEmailInvalid);
      _passwordError = password.length >= 8 ? null : l.errorPasswordTooShort;
      _dateOfBirthError = birthDate == null ? l.errorDateOfBirthMissing : null;
    });

    if (_emailError != null || _passwordError != null || birthDate == null) {
      return;
    }

    // The age check happens here, on the phone, before anything is sent.
    if (ageInYears(birthDate, now) < minimumAge) {
      setState(() => _underAge = true);
      return;
    }

    final created = await ref
        .read(authControllerProvider.notifier)
        .signUp(email: email, password: password, ageConfirmed: true);
    if (!created || !mounted) return;

    // The nickname is kept until the profile document can be created — the
    // Firestore rules refuse writes until the address is verified.
    final nickname = _nickname.text.trim();
    if (nickname.isNotEmpty) {
      ref.read(pendingNicknameProvider.notifier).remember(nickname);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final action = ref.watch(authControllerProvider);
    final busy = action.isLoading;

    if (_underAge) {
      return _UnderAgeStop(onBack: () => context.go(Routes.welcome));
    }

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
                Text(l.signUpTitle, style: context.text.displaySmall),
                const SizedBox(height: AppSpace.md),

                AppTextField(
                  label: l.fieldNickname,
                  helpText: l.fieldNicknameHelp,
                  controller: _nickname,
                  enabled: !busy,
                  maxLength: 40,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                ),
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
                  errorText: _passwordError,
                  obscureText: _obscure,
                  onToggleObscure: () => setState(() => _obscure = !_obscure),
                  obscureToggleLabel: _obscure
                      ? l.passwordShow
                      : l.passwordHide,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  onChanged: (_) => setState(() {}),
                  helpText: _password.text.isEmpty
                      ? null
                      : switch (passwordStrength(_password.text)) {
                          PasswordStrength.weak => l.passwordStrengthWeak,
                          PasswordStrength.fair => l.passwordStrengthFair,
                          PasswordStrength.strong => l.passwordStrengthStrong,
                        },
                ),
                const SizedBox(height: AppSpace.md),

                _DateOfBirthField(
                  value: _dateOfBirth,
                  errorText: _dateOfBirthError,
                  enabled: !busy,
                  onPressed: busy ? null : () => _pickDateOfBirth(l),
                ),
                const SizedBox(height: AppSpace.md),

                if (action.hasError) ...[
                  AppMessage(
                    text: l.errorSignUpFailed,
                    tone: AppMessageTone.problem,
                  ),
                  const SizedBox(height: AppSpace.md),
                ],

                AppButton(
                  label: l.signUpAction,
                  onPressed: busy ? null : () => _submit(l),
                ),
                const SizedBox(height: AppSpace.xs),
                AppButton(
                  label: l.welcomeHaveAccount,
                  tone: AppButtonTone.quiet,
                  onPressed: busy ? null : () => context.go(Routes.login),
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

/// The date of birth, as a button rather than a text field.
///
/// A typed date invites every format there is; the picker gives one. The value
/// lives in the widget only — it is never written anywhere (spec §7.1).
class _DateOfBirthField extends StatelessWidget {
  const _DateOfBirthField({
    required this.value,
    required this.errorText,
    required this.enabled,
    required this.onPressed,
  });

  final DateTime? value;
  final String? errorText;
  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final shown = value == null
        ? '—'
        : MaterialLocalizations.of(context).formatCompactDate(value!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.fieldDateOfBirth, style: context.text.labelLarge),
        const SizedBox(height: 6),
        Semantics(
          button: true,
          enabled: enabled,
          label: '${l.fieldDateOfBirth}: $shown',
          child: ExcludeSemantics(
            child: OutlinedButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(shown),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSpace.minTouchTarget),
                side: BorderSide(color: colors.track),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppRadius.field),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l.fieldDateOfBirthHelp,
          style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Text(
            errorText!,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.moods[Mood.stressed]!.deep,
            ),
          ),
        ],
      ],
    );
  }
}

/// The under-18 stop (spec §7.1).
///
/// No account was created and nothing was sent. It says so, does not lecture,
/// and puts Support in front of them rather than a closed door.
class _UnderAgeStop extends StatelessWidget {
  const _UnderAgeStop({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: context.colors.ground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpace.md),
              const Center(child: Buddy(mood: Mood.calm, size: 140)),
              const SizedBox(height: AppSpace.md),
              Text(l.underAgeTitle, style: context.text.headlineMedium),
              const SizedBox(height: AppSpace.sm),
              Text(l.underAgeBody, style: context.text.bodyLarge),
              const SizedBox(height: AppSpace.md),
              Text(l.underAgeHelpBody, style: context.text.bodyLarge),
              const SizedBox(height: AppSpace.sm),
              const SupportCard(),
              const SizedBox(height: AppSpace.md),
              AppButton(
                label: l.actionBack,
                tone: AppButtonTone.secondary,
                onPressed: onBack,
              ),
              const SizedBox(height: AppSpace.md),
            ],
          ),
        ),
      ),
    );
  }
}
