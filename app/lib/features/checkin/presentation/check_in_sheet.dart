import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buddy/buddy.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/forms/app_text_field.dart';
import '../domain/check_in.dart';
import '../domain/check_in_tags.dart';

/// The translated label for a preset tag (spec §7.3).
String tagLabel(AppLocalizations l, String id) => switch (id) {
  CheckInTags.exams => l.tagExams,
  CheckInTags.assignments => l.tagAssignments,
  CheckInTags.gpa => l.tagGpa,
  CheckInTags.groupProject => l.tagGroupProject,
  CheckInTags.classes => l.tagClasses,
  CheckInTags.hostel => l.tagHostel,
  CheckInTags.homesick => l.tagHomesick,
  CheckInTags.family => l.tagFamily,
  CheckInTags.friends => l.tagFriends,
  CheckInTags.relationship => l.tagRelationship,
  CheckInTags.money => l.tagMoney,
  CheckInTags.career => l.tagCareer,
  CheckInTags.health => l.tagHealth,
  CheckInTags.sleep => l.tagSleep,
  CheckInTags.faith => l.tagFaith,
  CheckInTags.outdoors => l.tagOutdoors,
  // A custom tag is the user's own words, shown as typed.
  _ => id,
};

/// Opens the optional details sheet and returns the draft, or null if the user
/// closed it without saving.
///
/// Closing it is a complete, successful check-in: the mood is already stored.
Future<CheckInDraft?> showCheckInSheet(
  BuildContext context, {
  required CheckInDraft initial,
  VoidCallback? onDelete,
}) {
  return showModalBottomSheet<CheckInDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _CheckInSheet(initial: initial, onDelete: onDelete),
  );
}

class _CheckInSheet extends StatefulWidget {
  const _CheckInSheet({required this.initial, this.onDelete});

  final CheckInDraft initial;
  final VoidCallback? onDelete;

  @override
  State<_CheckInSheet> createState() => _CheckInSheetState();
}

class _CheckInSheetState extends State<_CheckInSheet> {
  /// Up to 500 characters (spec §7.3).
  static const int noteLimit = 500;

  late final TextEditingController _note = TextEditingController(
    text: widget.initial.note ?? '',
  );
  final TextEditingController _customTag = TextEditingController();

  late int? _stress = widget.initial.stress;
  late double? _sleep = widget.initial.sleepHours;
  late final Set<String> _tags = {...widget.initial.tags};
  late final List<String> _customTags = [...widget.initial.customTags];

  @override
  void initState() {
    super.initState();
    // The counter under the note field has to follow what is typed.
    _note.addListener(_onNoteChanged);
  }

  void _onNoteChanged() => setState(() {});

  @override
  void dispose() {
    _note
      ..removeListener(_onNoteChanged)
      ..dispose();
    _customTag.dispose();
    super.dispose();
  }

  int get _tagCount => _tags.length + _customTags.length;

  bool get _tagsFull => _tagCount >= CheckInTags.maxTags;

  void _toggleTag(String id) {
    setState(() {
      if (_tags.contains(id)) {
        _tags.remove(id);
      } else if (!_tagsFull) {
        _tags.add(id);
      }
    });
  }

  void _addCustomTag() {
    final value = _customTag.text.trim();
    if (value.isEmpty || _tagsFull) return;

    // A typed tag that happens to match a preset becomes the preset, so the
    // same idea is not stored twice under two names.
    final preset = CheckInTags.all.firstWhere(
      (id) => id.replaceAll('_', ' ') == value.toLowerCase(),
      orElse: () => '',
    );

    setState(() {
      if (preset.isNotEmpty) {
        _tags.add(preset);
      } else if (!_customTags.contains(value)) {
        _customTags.add(
          value.length > CheckInTags.maxCustomTagLength
              ? value.substring(0, CheckInTags.maxCustomTagLength)
              : value,
        );
      }
      _customTag.clear();
    });
  }

  CheckInDraft get _draft {
    final note = _note.text.trim();
    return CheckInDraft(
      mood: widget.initial.mood,
      stress: _stress,
      sleepHours: _sleep,
      tags: _tags.toList(),
      note: note.isEmpty ? null : note,
      customTags: _customTags,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final remaining = noteLimit - _note.text.characters.length;

    return DraggableScrollableSheet(
      initialChildSize: 0.86,
      minChildSize: 0.5,
      maxChildSize: 0.96,
      expand: false,
      builder: (context, scrollController) => DecoratedBox(
        decoration: BoxDecoration(
          color: colors.ground,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.largeCard),
          ),
        ),
        child: ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(
            AppSpace.screen,
            AppSpace.sm,
            AppSpace.screen,
            AppSpace.md,
          ),
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: colors.track,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: AppSpace.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Buddy(mood: widget.initial.mood, size: 56, animate: false),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.checkInDetailsTitle,
                        style: context.text.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l.checkInDetailsBody,
                        style: context.text.bodyMedium?.copyWith(
                          color: colors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),

            _StressField(
              value: _stress,
              onChanged: (value) => setState(() => _stress = value),
            ),
            const SizedBox(height: AppSpace.md),

            _SleepField(
              value: _sleep,
              onChanged: (value) => setState(() => _sleep = value),
            ),
            const SizedBox(height: AppSpace.md),

            Text(l.checkInTags, style: context.text.titleLarge),
            const SizedBox(height: 4),
            Text(
              _tagsFull
                  ? l.checkInTagsFull(CheckInTags.maxTags)
                  : l.checkInTagsHelp(CheckInTags.maxTags),
              style: context.text.bodySmall?.copyWith(color: colors.inkMuted),
            ),
            const SizedBox(height: AppSpace.xs),
            Wrap(
              spacing: AppSpace.xs,
              runSpacing: AppSpace.xs,
              children: [
                for (final id in CheckInTags.all)
                  AppChip(
                    label: tagLabel(l, id),
                    selected: _tags.contains(id),
                    onTap: () => _toggleTag(id),
                  ),
                for (final tag in _customTags)
                  AppChip(
                    label: tag,
                    selected: true,
                    onTap: () => setState(() => _customTags.remove(tag)),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    label: l.checkInCustomTag,
                    controller: _customTag,
                    enabled: !_tagsFull,
                    maxLength: CheckInTags.maxCustomTagLength,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addCustomTag(),
                  ),
                ),
                const SizedBox(width: AppSpace.xs),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: AppButton(
                    label: l.checkInCustomTagAdd,
                    tone: AppButtonTone.secondary,
                    expand: false,
                    onPressed: _tagsFull ? null : _addCustomTag,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),

            Row(
              children: [
                Expanded(
                  child: Text(l.checkInNote, style: context.text.titleLarge),
                ),
                // Allowed here, and only here, because this field really is
                // encrypted on the phone before it is stored (spec §11).
                Icon(Icons.lock_outline_rounded, size: 16, color: colors.safe),
                const SizedBox(width: 4),
                Text(
                  l.checkInNoteOnlyYou,
                  style: context.text.bodySmall?.copyWith(color: colors.safe),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xs),
            AppTextField(
              label: l.checkInNote,
              controller: _note,
              maxLength: noteLimit,
              helpText: l.checkInNoteRemaining(remaining),
            ),
            const SizedBox(height: AppSpace.md),

            AppButton(
              label: l.actionSave,
              onPressed: () => Navigator.of(context).pop(_draft),
            ),
            const SizedBox(height: AppSpace.xs),
            AppButton(
              label: l.actionClose,
              tone: AppButtonTone.quiet,
              onPressed: () => Navigator.of(context).pop(),
            ),
            if (widget.onDelete != null) ...[
              const SizedBox(height: AppSpace.xs),
              AppButton(
                label: l.checkInDelete,
                tone: AppButtonTone.quiet,
                icon: Icons.delete_outline_rounded,
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onDelete!();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Stress 0–10, with "not said" as a real state (spec §7.3).
///
/// Null is not zero. Zero means no stress at all; null means the user did not
/// answer, and Insights must not average the two together.
class _StressField extends StatelessWidget {
  const _StressField({required this.value, required this.onChanged});

  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l.checkInStress, style: context.text.titleLarge),
            ),
            if (value != null)
              TextButton(
                onPressed: () => onChanged(null),
                child: Text(l.checkInStressNotSaid),
              ),
          ],
        ),
        if (value == null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              label: l.checkInStressAdd,
              tone: AppButtonTone.secondary,
              expand: false,
              onPressed: () => onChanged(5),
            ),
          )
        else ...[
          Text(
            l.checkInStressValue(value!),
            style: context.text.bodyMedium?.copyWith(color: colors.inkMuted),
          ),
          Slider(
            value: value!.toDouble(),
            max: 10,
            divisions: 10,
            label: '${value!}',
            onChanged: (next) => onChanged(next.round()),
          ),
        ],
      ],
    );
  }
}

/// Sleep in half-hour steps, 0–24 (spec §7.3).
class _SleepField extends StatelessWidget {
  const _SleepField({required this.value, required this.onChanged});

  final double? value;
  final ValueChanged<double?> onChanged;

  static String format(double hours) => hours == hours.roundToDouble()
      ? '${hours.round()}'
      : hours.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l.checkInSleep, style: context.text.titleLarge),
            ),
            if (value != null)
              TextButton(
                onPressed: () => onChanged(null),
                child: Text(l.checkInStressNotSaid),
              ),
          ],
        ),
        if (value == null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              label: l.checkInSleepAdd,
              tone: AppButtonTone.secondary,
              expand: false,
              onPressed: () => onChanged(7),
            ),
          )
        else ...[
          Text(
            l.checkInSleepValue(format(value!)),
            style: context.text.bodyMedium?.copyWith(color: colors.inkMuted),
          ),
          Slider(
            value: value!,
            max: 24,
            divisions: 48,
            label: l.checkInSleepValue(format(value!)),
            onChanged: onChanged,
          ),
        ],
      ],
    );
  }
}
