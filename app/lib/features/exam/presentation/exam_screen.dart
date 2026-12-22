import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/time/app_clock.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../../../shared/forms/app_text_field.dart';
import '../../home/presentation/home_controller.dart';
import '../data/exam_repository.dart';
import '../domain/exam.dart';
import '../domain/exam_mode.dart';
import '../domain/study_plan.dart';
import 'exam_controller.dart';

String examTypeLabel(AppLocalizations l, ExamType type) => switch (type) {
  ExamType.exam => l.examTypeExam,
  ExamType.quiz => l.examTypeQuiz,
  ExamType.assignment => l.examTypeAssignment,
  ExamType.project => l.examTypeProject,
  ExamType.presentation => l.examTypePresentation,
};

/// Exam Mode (spec §7.9).
class ExamScreen extends ConsumerWidget {
  const ExamScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final exams = ref.watch(examsProvider);
    final mode = ref.watch(examModeProvider);
    final now = ref.watch(appClockProvider).now();
    final all = exams.value ?? const <Exam>[];
    final past = all
        .where((e) => daysUntil(e.at, now) < 0)
        .toList()
        .reversed
        .toList();

    return AppScaffold(
      title: l.examTitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.examSubtitle,
            style: context.text.bodyLarge?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.md),

          if (mode.justFinished case final finished?) ...[
            _HowDidItFeel(exam: finished),
            const SizedBox(height: AppSpace.sm),
          ],

          if (mode.upcoming.isNotEmpty) ...[
            _ModeCard(mode: mode),
            const SizedBox(height: AppSpace.sm),
          ],

          if (mode.active) ...[
            if (mode.next case final next?) ...[
              _PlanCard(
                plan: StudyPlan.forToday(now: now, next: next),
              ),
              const SizedBox(height: AppSpace.sm),
            ],
            AppButton(
              label: l.examReset,
              tone: AppButtonTone.secondary,
              icon: Icons.air_rounded,
              onPressed: () => context.push(Routes.calmExercise('reset')),
            ),
            const SizedBox(height: AppSpace.xs),
            AppButton(
              label: l.focusTitle,
              tone: AppButtonTone.secondary,
              icon: Icons.timer_outlined,
              onPressed: () => context.push(Routes.calmExercise('focus')),
            ),
            const SizedBox(height: AppSpace.md),
          ],

          if (exams.hasError && all.isEmpty)
            AppEmptyState(
              headline: l.examErrorHeadline,
              body: l.examErrorBody,
              action: AppButton(
                label: l.actionRetry,
                tone: AppButtonTone.secondary,
                onPressed: () => ref.invalidate(examsProvider),
              ),
            )
          else if (exams.isLoading && all.isEmpty)
            AppLoadingBlock(label: l.loading)
          else if (all.isEmpty)
            AppEmptyState(headline: l.examEmptyHeadline, body: l.examEmptyBody),

          if (mode.upcoming.isNotEmpty) ...[
            Text(l.examComingUp, style: context.text.titleLarge),
            const SizedBox(height: AppSpace.xs),
            for (final exam in mode.upcoming) ...[
              _ExamRow(exam: exam, now: now),
              const SizedBox(height: AppSpace.xs),
            ],
            const SizedBox(height: AppSpace.xs),
          ],

          AppButton(
            label: l.examAdd,
            icon: Icons.add_rounded,
            onPressed: () => _edit(context, null),
          ),

          if (past.isNotEmpty) ...[
            const SizedBox(height: AppSpace.md),
            Text(l.examBehindYou, style: context.text.titleLarge),
            const SizedBox(height: AppSpace.xs),
            for (final exam in past) ...[
              _ExamRow(exam: exam, now: now),
              const SizedBox(height: AppSpace.xs),
            ],
          ],
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }
}

Future<void> _edit(BuildContext context, Exam? exam) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _ExamSheet(exam: exam),
    );

class _ModeCard extends ConsumerWidget {
  const _ModeCard({required this.mode});

  final ExamMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    return AppCard(
      color: mode.active ? colors.mood(Mood.meh).tint : null,
      child: SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        title: Text(
          mode.active ? l.examModeOn : l.examModeOff,
          style: context.text.titleMedium,
        ),
        subtitle: Text(
          mode.active ? l.examModeOnBody : l.examModeOffBody,
          style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
        ),
        value: mode.active,
        onChanged: (on) => ref
            .read(examModeOverrideProvider.notifier)
            .set(on: on, upcoming: mode.upcoming),
      ),
    );
  }
}

/// "How did it feel?", never "How did you do?" (spec §7.9).
class _HowDidItFeel extends StatelessWidget {
  const _HowDidItFeel({required this.exam});

  final Exam exam;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return AppCard(
      color: context.colors.mood(Mood.calm).tint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.examFinished(exam.title), style: context.text.bodyMedium),
          const SizedBox(height: 4),
          Text(l.examHowFeel, style: context.text.headlineMedium),
          const SizedBox(height: AppSpace.sm),
          AppButton(
            label: l.examWriteAboutIt,
            tone: AppButtonTone.secondary,
            onPressed: () => context.push(Routes.journalNew),
          ),
          const SizedBox(height: AppSpace.xs),
          AppButton(
            label: l.examTellBuddy,
            tone: AppButtonTone.secondary,
            onPressed: () => context.go(Routes.chat),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan});

  final StudyPlan plan;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final time = DateFormat.jm(Localizations.localeOf(context).toLanguageTag());

    return AppSectionCard(
      title: l.examPlanTitle,
      child: plan.blocks.isEmpty
          ? Text(l.examPlanRest, style: context.text.bodyLarge)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final block in plan.blocks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Icon(
                          block.kind == StudyBlockKind.focus
                              ? Icons.menu_book_rounded
                              : Icons.local_cafe_outlined,
                          size: 18,
                          color: block.kind == StudyBlockKind.focus
                              ? colors.ink
                              : colors.inkMuted,
                        ),
                        const SizedBox(width: AppSpace.xs),
                        Expanded(
                          child: Text(
                            '${time.format(block.start)}  '
                            '${_label(l, block)}',
                            style: block.kind == StudyBlockKind.focus
                                ? context.text.bodyLarge
                                : context.text.bodyMedium?.copyWith(
                                    color: colors.inkMuted,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  l.examPlanStop(time.format(plan.blocks.last.end)),
                  style: context.text.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
              ],
            ),
    );
  }

  String _label(AppLocalizations l, StudyBlock block) {
    final minutes = block.end.difference(block.start).inMinutes;
    return switch (block.kind) {
      StudyBlockKind.focus => l.examPlanFocus(minutes),
      StudyBlockKind.shortBreak => l.examPlanBreak(minutes),
      StudyBlockKind.longBreak => l.examPlanLongBreak(minutes),
    };
  }
}

class _ExamRow extends StatelessWidget {
  const _ExamRow({required this.exam, required this.now});

  final Exam exam;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final days = daysUntil(exam.at, now);
    final when = DateFormat.MMMEd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_jm().format(exam.at);

    return AppCard(
      onTap: () => _edit(context, exam),
      semanticLabel:
          '${exam.title}. ${examTypeLabel(l, exam.type)}. $when. ${l.examEdit}',
      padding: const EdgeInsets.all(AppSpace.sm + 2),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exam.title, style: context.text.titleMedium),
                Text(
                  '${examTypeLabel(l, exam.type)} · $when',
                  style: context.text.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          if (days >= 0) ...[
            const SizedBox(width: AppSpace.xs),
            Flexible(
              flex: 0,
              child: Text(l.examInDays(days), style: context.text.labelLarge),
            ),
          ],
          Icon(Icons.chevron_right_rounded, color: colors.inkMuted),
        ],
      ),
    );
  }
}

class _ExamSheet extends ConsumerStatefulWidget {
  const _ExamSheet({this.exam});

  final Exam? exam;

  @override
  ConsumerState<_ExamSheet> createState() => _ExamSheetState();
}

class _ExamSheetState extends ConsumerState<_ExamSheet> {
  late final TextEditingController _title = TextEditingController(
    text: widget.exam?.title,
  );
  late ExamType _type = widget.exam?.type ?? ExamType.exam;
  late DateTime _at = widget.exam?.at ?? _nextWeek();

  DateTime _nextWeek() {
    final now = ref.read(appClockProvider).now();
    return DateTime(now.year, now.month, now.day + 7, 9);
  }

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final editing = widget.exam != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  editing ? l.examEdit : l.examAdd,
                  style: context.text.headlineMedium,
                ),
                const SizedBox(height: AppSpace.sm),
                AppTextField(
                  label: l.examName,
                  helpText: l.examNameHelp,
                  controller: _title,
                  maxLength: Exam.maxTitleLength,
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: AppSpace.sm),
                Wrap(
                  spacing: AppSpace.xs,
                  runSpacing: AppSpace.xs,
                  children: [
                    for (final type in ExamType.values)
                      AppChip(
                        label: examTypeLabel(l, type),
                        selected: type == _type,
                        onTap: () => setState(() => _type = type),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.sm),
                AppButton(
                  label: DateFormat.yMMMEd(locale).format(_at),
                  semanticLabel:
                      '${l.examDate}: ${DateFormat.yMMMEd(locale).format(_at)}',
                  icon: Icons.event_outlined,
                  tone: AppButtonTone.quiet,
                  onPressed: _pickDate,
                ),
                AppButton(
                  label: DateFormat.jm(locale).format(_at),
                  semanticLabel:
                      '${l.examTime}: ${DateFormat.jm(locale).format(_at)}',
                  icon: Icons.schedule_outlined,
                  tone: AppButtonTone.quiet,
                  onPressed: _pickTime,
                ),
                const SizedBox(height: AppSpace.sm),
                AppButton(
                  label: l.actionSave,
                  onPressed: _title.text.trim().isEmpty ? null : _save,
                ),
                if (editing)
                  AppButton(
                    label: l.examDelete,
                    tone: AppButtonTone.quiet,
                    onPressed: _delete,
                  ),
                const SizedBox(height: AppSpace.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = ref.read(appClockProvider).now();
    final first = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _at,
      // An exam already in the past can still be edited.
      firstDate: _at.isBefore(first) ? _at : first,
      lastDate: DateTime(now.year + 2, now.month, now.day),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _at = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _at.hour,
        _at.minute,
      ),
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_at),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _at = DateTime(
        _at.year,
        _at.month,
        _at.day,
        picked.hour,
        picked.minute,
      ),
    );
  }

  Future<void> _save() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final repository = ref.read(examRepositoryProvider);
    final title = _title.text.trim();
    final existing = widget.exam;
    if (existing == null) {
      await repository.add(uid, title: title, at: _at, type: _type);
    } else {
      await repository.update(
        uid,
        Exam(id: existing.id, title: title, at: _at, type: _type),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    await ref.read(examRepositoryProvider).delete(uid, widget.exam!.id);
    if (mounted) Navigator.of(context).pop();
  }
}
