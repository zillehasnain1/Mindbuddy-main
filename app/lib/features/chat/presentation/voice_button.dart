import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/local/local_prefs.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../profile/data/profile_repository.dart';
import '../data/voice_input.dart';

/// Speak instead of typing (spec §7.4).
///
/// The words land in the text field, where they can be read and changed.
/// Nothing is ever sent by voice alone.
class VoiceButton extends ConsumerStatefulWidget {
  const VoiceButton({super.key, required this.controller});

  final TextEditingController controller;

  @override
  ConsumerState<VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends ConsumerState<VoiceButton> {
  bool _listening = false;
  bool _busy = false;

  /// Set once the phone says it cannot do this language (spec §7.4: "hide the
  /// button when the language is unsupported").
  bool _hidden = false;

  @override
  void initState() {
    super.initState();
    unawaited(_checkQuietly());
  }

  @override
  void dispose() {
    if (_listening) unawaited(_voice?.stop());
    super.dispose();
  }

  // Read once: `ref` is not usable in dispose.
  late final VoiceInput? _voice = ref.read(voiceInputProvider);

  String get _language =>
      ref.read(currentProfileProvider).value?.chatLanguage ?? 'auto';

  /// With permission already given, the language can be checked without a
  /// prompt, so an unsupported button never appears at all.
  Future<void> _checkQuietly() async {
    final voice = _voice;
    if (voice == null || !await voice.hasPermission()) return;
    final result = await voice.prepare(_language);
    if (mounted && result == VoiceAvailability.unsupported) {
      setState(() => _hidden = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_voice == null || _hidden) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);

    return IconButton(
      onPressed: _busy ? null : _tap,
      isSelected: _listening,
      tooltip: _listening ? l.voiceStop : l.voiceStart,
      style: _listening
          ? IconButton.styleFrom(
              backgroundColor: context.colors.mood(Mood.stressed).tint,
            )
          : null,
      icon: Icon(_listening ? Icons.mic_rounded : Icons.mic_none_rounded),
    );
  }

  Future<void> _tap() async {
    final voice = _voice!;
    if (_listening) {
      await voice.stop();
      return;
    }

    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      if (!await _explained() || !mounted) return;

      switch (await voice.prepare(_language)) {
        case VoiceAvailability.notAllowed:
          messenger.showSnackBar(SnackBar(content: Text(l.voiceNotAllowed)));
          return;
        case VoiceAvailability.unsupported:
          messenger.showSnackBar(SnackBar(content: Text(l.voiceUnsupported)));
          if (mounted) setState(() => _hidden = true);
          return;
        case VoiceAvailability.available:
      }
      if (!mounted) return;

      final typed = widget.controller.text.trimRight();
      setState(() => _listening = true);
      await voice.start(
        onText: (heard) {
          if (!mounted) return;
          final text = typed.isEmpty ? heard : '$typed $heard';
          widget.controller.value = TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          );
        },
        onDone: () {
          if (mounted) setState(() => _listening = false);
        },
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Says who hears it before the microphone is first used.
  Future<bool> _explained() async {
    final prefs = ref.read(localPrefsProvider);
    if (await prefs.getFlag(PrefKeys.voiceExplained)) return true;
    if (!mounted) return false;

    final agreed = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        final l = AppLocalizations.of(context);
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.screen,
              0,
              AppSpace.screen,
              AppSpace.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.voiceTitle, style: context.text.headlineMedium),
                const SizedBox(height: AppSpace.sm),
                Text(l.voiceBody, style: context.text.bodyLarge),
                const SizedBox(height: AppSpace.md),
                AppButton(
                  label: l.voiceAgree,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
                AppButton(
                  label: l.voiceKeepTyping,
                  tone: AppButtonTone.quiet,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (agreed != true) return false;
    await prefs.setFlag(PrefKeys.voiceExplained, value: true);
    return true;
  }
}
