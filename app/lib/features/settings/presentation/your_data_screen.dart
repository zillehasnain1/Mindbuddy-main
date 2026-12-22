import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/routes.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../../../shared/forms/app_text_field.dart';
import '../../auth/data/auth_repository.dart';
import '../../home/presentation/home_controller.dart';
import '../data/account_deletion_service.dart';
import '../data/data_export_service.dart';

/// Export and deletion (spec §7.13, §11).
///
/// "Delete my data" and "delete account" are both here, and both are the same
/// walk through every collection — the only difference is whether the sign-in
/// itself goes too. Both re-authenticate first, both say exactly what will
/// happen before anything is touched, and both can be run again if they fail
/// part way.
class YourDataScreen extends ConsumerStatefulWidget {
  const YourDataScreen({super.key});

  @override
  ConsumerState<YourDataScreen> createState() => _YourDataScreenState();
}

class _YourDataScreenState extends ConsumerState<YourDataScreen> {
  final TextEditingController _password = TextEditingController();

  File? _exported;
  bool _exporting = false;
  Object? _exportError;

  DeletionProgress? _progress;
  bool _deleting = false;
  Object? _deleteError;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final progress = _progress;

    return AppScaffold(
      title: l.settingsYourData,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ---- export ------------------------------------------------
          AppSectionCard(
            title: l.dataExportTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.dataExportBody,
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),

                // Spec §11 requires this warning. The file really is plain
                // JSON with the journal in it.
                AppMessage(text: l.dataExportWarning),
                const SizedBox(height: AppSpace.sm),

                if (_exportError != null) ...[
                  AppMessage(
                    text: failureMessage(l, _exportError),
                    tone: AppMessageTone.problem,
                  ),
                  const SizedBox(height: AppSpace.sm),
                ],

                if (_exported case final file?) ...[
                  AppMessage(
                    text: l.dataExportDone(file.path.split('/').last),
                    tone: AppMessageTone.done,
                  ),
                  const SizedBox(height: AppSpace.xs),
                  AppButton(
                    label: l.dataExportShare,
                    tone: AppButtonTone.secondary,
                    onPressed: () => SharePlus.instance.share(
                      ShareParams(files: [XFile(file.path)]),
                    ),
                  ),
                  const SizedBox(height: AppSpace.xs),
                ],

                AppButton(
                  label: _exporting ? l.dataExporting : l.dataExportAction,
                  tone: AppButtonTone.secondary,
                  onPressed: _exporting ? null : _export,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),

          // ---- deletion ------------------------------------------------
          AppSectionCard(
            title: l.dataDeleteTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.dataDeleteBody,
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),

                // Re-authentication, as spec §11 requires. Asked for before
                // either button, not after a confirmation dialog.
                AppTextField(
                  label: l.dataDeletePassword,
                  controller: _password,
                  obscureText: true,
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  l.dataDeletePasswordNote,
                  style: context.text.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),

                if (progress != null) ...[
                  _DeletionProgressView(progress: progress),
                  const SizedBox(height: AppSpace.sm),
                ],

                if (_deleteError != null) ...[
                  AppMessage(
                    text: failureMessage(l, _deleteError),
                    tone: AppMessageTone.problem,
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    // Spec §11: it must be safe to resume after a failure.
                    l.dataDeleteResumable,
                    style: context.text.bodySmall?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpace.sm),
                ],

                AppButton(
                  label: l.dataDeleteDataOnly,
                  tone: AppButtonTone.secondary,
                  onPressed: _deleting
                      ? null
                      : () => _confirmThenDelete(keepAccount: true),
                ),
                const SizedBox(height: AppSpace.xs),
                AppButton(
                  label: l.dataDeleteAccount,
                  tone: AppButtonTone.secondary,
                  onPressed: _deleting
                      ? null
                      : () => _confirmThenDelete(keepAccount: false),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }

  Future<void> _export() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    setState(() {
      _exporting = true;
      _exportError = null;
    });

    try {
      final file = await ref.read(dataExportServiceProvider).export(uid);
      if (!mounted) return;
      setState(() {
        _exported = file;
        _exporting = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _exportError = error;
        _exporting = false;
      });
    }
  }

  /// Says plainly what is about to go, then does it. No typed confirmation
  /// word: the password above is the confirmation, and asking someone to type
  /// DELETE adds friction without adding safety.
  Future<void> _confirmThenDelete({required bool keepAccount}) async {
    final l = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(keepAccount ? l.dataDeleteDataOnly : l.dataDeleteAccount),
        content: Text(
          keepAccount ? l.dataDeleteDataConfirm : l.dataDeleteAccountConfirm,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l.dataDeleteGoAhead),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await _delete(keepAccount: keepAccount);
  }

  Future<void> _delete({required bool keepAccount}) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    setState(() {
      _deleting = true;
      _deleteError = null;
    });

    try {
      await ref.read(authRepositoryProvider).reauthenticate(_password.text);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _deleteError = error;
        _deleting = false;
      });
      return;
    }

    final result = await ref
        .read(accountDeletionServiceProvider)
        .run(
          uid: uid,
          keepAccount: keepAccount,
          onProgress: (progress) {
            if (mounted) setState(() => _progress = progress);
          },
        );

    if (!mounted) return;
    setState(() {
      _deleting = false;
      _deleteError = result.failure;
    });

    if (result.finished && mounted) {
      _password.clear();
      // Signed out either way: the key is gone, so even a kept account has
      // nothing it can read until a new key is made.
      await ref.read(authRepositoryProvider).signOut();
      if (mounted) context.go(Routes.welcome);
    }
  }
}

/// What is being deleted, step by step.
class _DeletionProgressView extends StatelessWidget {
  const _DeletionProgressView({required this.progress});

  final DeletionProgress progress;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final step = progress.current ?? progress.failedAt;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(999)),
          child: LinearProgressIndicator(
            value: progress.fraction,
            minHeight: 8,
            backgroundColor: colors.track,
            valueColor: AlwaysStoppedAnimation<Color>(colors.ink),
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        Text(
          progress.finished
              ? l.dataDeleteFinished
              : l.dataDeleteStep(_stepLabel(l, step)),
          style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
        ),
      ],
    );
  }

  String _stepLabel(AppLocalizations l, DeletionStep? step) => switch (step) {
    DeletionStep.checkIns => l.dataStepCheckIns,
    DeletionStep.journal => l.dataStepJournal,
    DeletionStep.letters => l.dataStepLetters,
    DeletionStep.chat => l.dataStepChat,
    DeletionStep.burnout => l.dataStepBurnout,
    DeletionStep.exams => l.dataStepExams,
    DeletionStep.exercises => l.dataStepExercises,
    DeletionStep.profileDocument => l.dataStepProfile,
    DeletionStep.localData => l.dataStepLocal,
    DeletionStep.encryptionKey => l.dataStepKey,
    DeletionStep.authUser => l.dataStepAccount,
    null => '',
  };
}
