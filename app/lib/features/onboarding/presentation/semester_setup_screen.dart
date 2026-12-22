import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/time/app_clock.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/forms/app_text_field.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/data/university_repository.dart';
import '../../profile/domain/user_profile.dart';
import 'setup_controller.dart';

/// Semester setup — every field optional (spec §7.1).
///
/// Reached once setup is finished, and skippable from the first tap. Exams and
/// deadlines are added in Exam Mode (phase 9), where they can be edited and
/// seen in context, rather than typed blind during sign-up.
class SemesterSetupScreen extends ConsumerStatefulWidget {
  const SemesterSetupScreen({super.key});

  @override
  ConsumerState<SemesterSetupScreen> createState() =>
      _SemesterSetupScreenState();
}

class _SemesterSetupScreenState extends ConsumerState<SemesterSetupScreen> {
  final _nickname = TextEditingController();

  String? _universityId;
  DateTime? _semesterEnd;
  String _chatLanguage = 'auto';
  TimeOfDay? _reminderAt;
  bool _loadedFromProfile = false;

  @override
  void dispose() {
    _nickname.dispose();
    super.dispose();
  }

  /// Fills the form from the profile once, so reopening the screen from
  /// Settings shows what is already saved instead of blank fields.
  void _loadOnce(UserProfile? profile) {
    if (_loadedFromProfile || profile == null) return;
    _loadedFromProfile = true;
    _nickname.text = profile.nickname ?? '';
    _universityId = profile.universityId;
    _semesterEnd = profile.semesterEnd;
    // An earlier build saved Roman Urdu under a different name than the rest of
    // the app reads.
    final language = profile.chatLanguage ?? 'auto';
    _chatLanguage = language == 'roman-ur' ? 'ur-roman' : language;
    final reminder = profile.reminder;
    _reminderAt = reminder == null || !reminder.enabled
        ? null
        : TimeOfDay(hour: reminder.hour, minute: reminder.minute);
  }

  Future<void> _pickSemesterEnd(AppLocalizations l) async {
    final now = ref.read(appClockProvider).now();
    final picked = await showDatePicker(
      context: context,
      helpText: l.fieldSemesterEnd,
      initialDate: _semesterEnd ?? now.add(const Duration(days: 60)),
      firstDate: now,
      lastDate: DateTime(now.year + 3),
    );
    if (picked == null || !mounted) return;
    setState(() => _semesterEnd = picked);
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderAt ?? const TimeOfDay(hour: 20, minute: 0),
    );
    if (picked == null || !mounted) return;
    setState(() => _reminderAt = picked);
  }

  Future<void> _save() async {
    final time = _reminderAt;
    final saved = await ref
        .read(setupControllerProvider.notifier)
        .saveSemesterDetails(
          nickname: _nickname.text,
          universityId: _universityId,
          semesterEnd: _semesterEnd,
          chatLanguage: _chatLanguage,
          reminder: time == null
              ? ReminderSetting.off
              : ReminderSetting(
                  enabled: true,
                  hour: time.hour,
                  minute: time.minute,
                ),
        );
    if (!mounted || !saved) return;

    // Nothing here is a gate, so finishing simply goes Home.
    context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final action = ref.watch(setupControllerProvider);
    final busy = action.isLoading;
    final universities = ref.watch(universitiesProvider).value ?? const [];

    _loadOnce(ref.watch(currentProfileProvider).value);

    return Scaffold(
      backgroundColor: context.colors.ground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpace.md),
              Text(l.setupSemesterTitle, style: context.text.displaySmall),
              const SizedBox(height: AppSpace.sm),
              Text(
                l.setupSemesterBody,
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.inkMuted,
                ),
              ),
              const SizedBox(height: AppSpace.md),

              AppTextField(
                label: l.fieldNickname,
                helpText: l.fieldNicknameHelp,
                controller: _nickname,
                enabled: !busy,
                maxLength: 40,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: AppSpace.md),

              // Left out entirely while the bundled list is empty: a dropdown
              // whose only entry is "Other" asks a question with one answer.
              if (universities.isNotEmpty) ...[
                _LabelledRow(
                  label: l.fieldUniversity,
                  child: DropdownButtonFormField<String>(
                    initialValue: _universityId,
                    items: [
                      for (final university in universities)
                        DropdownMenuItem(
                          value: university.id,
                          child: Text(university.name),
                        ),
                      DropdownMenuItem(
                        value: University.otherId,
                        child: Text(l.universityOther),
                      ),
                    ],
                    onChanged: busy
                        ? null
                        : (value) => setState(() => _universityId = value),
                  ),
                ),
                const SizedBox(height: AppSpace.md),
              ],

              _LabelledRow(
                label: l.fieldSemesterEnd,
                helpText: l.fieldSemesterEndHelp,
                child: _PickerButton(
                  icon: Icons.event_outlined,
                  text: _semesterEnd == null
                      ? l.actionSkipForNow
                      : MaterialLocalizations.of(context)
                            .formatMediumDate(_semesterEnd!),
                  semanticLabel: l.fieldSemesterEnd,
                  onPressed: busy ? null : () => _pickSemesterEnd(l),
                ),
              ),
              const SizedBox(height: AppSpace.md),

              _LabelledRow(
                label: l.fieldChatLanguage,
                child: DropdownButtonFormField<String>(
                  initialValue: _chatLanguage,
                  items: [
                    DropdownMenuItem(
                      value: 'auto',
                      child: Text(l.chatLanguageAuto),
                    ),
                    DropdownMenuItem(
                      value: 'en',
                      child: Text(l.chatLanguageEnglish),
                    ),
                    DropdownMenuItem(
                      value: 'ur',
                      child: Text(l.chatLanguageUrdu),
                    ),
                    DropdownMenuItem(
                      value: 'ur-roman',
                      child: Text(l.chatLanguageRomanUrdu),
                    ),
                  ],
                  onChanged: busy
                      ? null
                      : (value) =>
                            setState(() => _chatLanguage = value ?? 'auto'),
                ),
              ),
              const SizedBox(height: AppSpace.md),

              _LabelledRow(
                label: l.fieldReminderTime,
                child: _PickerButton(
                  icon: Icons.schedule_outlined,
                  text: _reminderAt == null
                      ? l.reminderOff
                      : _reminderAt!.format(context),
                  semanticLabel: l.fieldReminderTime,
                  onPressed: busy ? null : _pickReminderTime,
                ),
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
                label: l.setupSemesterSave,
                onPressed: busy ? null : _save,
              ),
              const SizedBox(height: AppSpace.xs),
              AppButton(
                label: l.actionSkipForNow,
                tone: AppButtonTone.quiet,
                onPressed: busy ? null : () => context.go(Routes.home),
              ),
              const SizedBox(height: AppSpace.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabelledRow extends StatelessWidget {
  const _LabelledRow({required this.label, required this.child, this.helpText});

  final String label;
  final Widget child;
  final String? helpText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.text.labelLarge),
        const SizedBox(height: 6),
        child,
        if (helpText != null) ...[
          const SizedBox(height: 6),
          Text(
            helpText!,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.inkMuted,
            ),
          ),
        ],
      ],
    );
  }
}

class _PickerButton extends StatelessWidget {
  const _PickerButton({
    required this.icon,
    required this.text,
    required this.semanticLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String text;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: '$semanticLabel: $text',
      child: ExcludeSemantics(
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon),
          label: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(text),
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSpace.minTouchTarget),
            side: BorderSide(color: context.colors.track),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(AppRadius.field)),
            ),
          ),
        ),
      ),
    );
  }
}
