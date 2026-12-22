import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/crypto/recovery_code.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/forms/app_text_field.dart';
import 'setup_controller.dart';

/// Recovery code setup: explain, show once, confirm two groups (spec §7.1).
///
/// The code is this account's data key. It is created on the phone, shown here,
/// and never uploaded — so the warning on this screen is the literal truth and
/// is worded that way (spec §11).
class RecoveryCodeScreen extends ConsumerStatefulWidget {
  const RecoveryCodeScreen({super.key});

  @override
  ConsumerState<RecoveryCodeScreen> createState() => _RecoveryCodeScreenState();
}

class _RecoveryCodeScreenState extends ConsumerState<RecoveryCodeScreen> {
  final _firstGroup = TextEditingController();
  final _secondGroup = TextEditingController();

  String? _code;
  bool _confirming = false;
  bool _copied = false;
  bool _wrong = false;

  /// Which two groups to ask for. Chosen once, when the code appears, so the
  /// question does not change under the user while they are typing.
  late final int _firstIndex;
  late final int _secondIndex;

  @override
  void initState() {
    super.initState();
    // Any two different groups. `Random()` is fine here — this is a usability
    // check that the user has the code in front of them, not a secret.
    final random = Random();
    _firstIndex = random.nextInt(4);
    _secondIndex = 4 + random.nextInt(4);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadCode());
  }

  @override
  void dispose() {
    _firstGroup.dispose();
    _secondGroup.dispose();
    super.dispose();
  }

  Future<void> _loadCode() async {
    final code = await ref
        .read(setupControllerProvider.notifier)
        .createRecoveryCode();
    if (!mounted || code == null) return;
    setState(() => _code = code);
  }

  Future<void> _copy(AppLocalizations l) async {
    final code = _code;
    if (code == null) return;
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    setState(() => _copied = true);
  }

  Future<void> _confirm() async {
    final code = _code;
    if (code == null) return;

    final groups = RecoveryCode.groupsOf(code);
    final firstOk =
        RecoveryCode.normalise(_firstGroup.text) == groups[_firstIndex];
    final secondOk =
        RecoveryCode.normalise(_secondGroup.text) == groups[_secondIndex];

    if (!firstOk || !secondOk) {
      setState(() => _wrong = true);
      return;
    }

    setState(() => _wrong = false);
    await ref.read(setupControllerProvider.notifier).confirmRecoveryCodeSaved();
    // The router moves on once the profile records that a key exists.
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final action = ref.watch(setupControllerProvider);
    final busy = action.isLoading;
    final code = _code;

    return Scaffold(
      backgroundColor: context.colors.ground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpace.md),
              Text(l.recoveryTitle, style: context.text.displaySmall),
              const SizedBox(height: AppSpace.sm),
              Text(l.recoveryWhy, style: context.text.bodyLarge),
              const SizedBox(height: AppSpace.sm),
              Text(l.recoveryWarn, style: context.text.bodyLarge),
              const SizedBox(height: AppSpace.md),

              if (code == null)
                _CodeLoading(failed: action.hasError)
              else
                _CodeBlock(code: code),
              const SizedBox(height: AppSpace.sm),

              if (code != null) ...[
                Text(
                  l.recoverySaveSomewhere,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                AppButton(
                  label: _copied ? l.actionCopied : l.actionCopy,
                  tone: AppButtonTone.secondary,
                  icon: Icons.copy_outlined,
                  onPressed: () => _copy(l),
                ),
                const SizedBox(height: AppSpace.md),
              ],

              if (action.hasError) ...[
                AppMessage(
                  text: failureMessage(l, action.error),
                  tone: AppMessageTone.problem,
                ),
                const SizedBox(height: AppSpace.md),
              ],

              if (code != null && !_confirming)
                AppButton(
                  label: l.recoveryIveSavedIt,
                  onPressed: busy
                      ? null
                      : () => setState(() => _confirming = true),
                ),

              if (code != null && _confirming) ...[
                Text(l.recoveryConfirmTitle, style: context.text.headlineSmall),
                const SizedBox(height: AppSpace.xs),
                Text(
                  l.recoveryConfirmBody(_firstIndex + 1, _secondIndex + 1),
                  style: context.text.bodyLarge,
                ),
                const SizedBox(height: AppSpace.sm),
                AppTextField(
                  label: l.recoveryGroupLabel(_firstIndex + 1),
                  controller: _firstGroup,
                  enabled: !busy,
                  maxLength: 8,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpace.sm),
                AppTextField(
                  label: l.recoveryGroupLabel(_secondIndex + 1),
                  controller: _secondGroup,
                  enabled: !busy,
                  maxLength: 8,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  onSubmitted: busy ? null : (_) => _confirm(),
                ),
                const SizedBox(height: AppSpace.sm),
                if (_wrong) ...[
                  AppMessage(
                    text: l.recoveryConfirmWrong,
                    tone: AppMessageTone.problem,
                  ),
                  const SizedBox(height: AppSpace.sm),
                ],
                AppButton(
                  label: l.recoveryConfirmAction,
                  onPressed: busy ? null : _confirm,
                ),
              ],
              const SizedBox(height: AppSpace.md),
            ],
          ),
        ),
      ),
    );
  }
}

/// The code itself, in groups, large enough to copy off the screen by hand.
class _CodeBlock extends StatelessWidget {
  const _CodeBlock({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final groups = RecoveryCode.groupsOf(code);

    return AppCard(
      color: context.colors.surfaceRaised,
      child: Semantics(
        // Read out group by group, with pauses, so it can be written down.
        label: groups.join(', '),
        child: ExcludeSemantics(
          child: Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.xs,
            children: [
              for (final group in groups)
                Text(
                  group,
                  style: context.text.titleLarge?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                    letterSpacing: 2,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CodeLoading extends StatelessWidget {
  const _CodeLoading({required this.failed});

  final bool failed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return AppCard(
      color: context.colors.surface,
      child: Text(
        failed ? l.errorSomethingWentWrong : l.loading,
        style: context.text.bodyLarge,
      ),
    );
  }
}
