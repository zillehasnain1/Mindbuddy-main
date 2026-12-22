import 'package:flutter/services.dart' show Clipboard, ClipboardData;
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
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../../support/domain/safety.dart';
import '../../support/presentation/safety_sheet.dart';
import '../data/chat_content_repository.dart';
import '../domain/chat_message.dart';
import 'chat_controller.dart';
import 'voice_button.dart';

/// MindBuddy chat (spec §7.4).
///
/// Two things are always on screen, whatever else happens: "AI friend, not a
/// therapist", and a way to reach a person. Neither is ever hidden by a quota
/// error, an offline state or a safety state.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _input.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(chatControllerProvider);
    final allowed = ref.watch(aiChatAllowedProvider);

    ref.listen(chatControllerProvider, (previous, next) {
      if (previous?.messages.length != next.messages.length) _scrollToEnd();
    });

    return AppScaffold(
      scrollable: false,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          const _ChatHeader(),

          if (!allowed)
            const Expanded(child: _ConsentNeededView())
          else
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.screen,
                  AppSpace.xs,
                  AppSpace.screen,
                  AppSpace.md,
                ),
                children: [
                  if (state.messages.isEmpty) const _ChatEmptyState(),
                  for (final message in state.messages)
                    _Bubble(
                      message: message,
                      onDelete: () => ref
                          .read(chatControllerProvider.notifier)
                          .deleteMessage(message.id),
                      onReport: () => ref
                          .read(chatControllerProvider.notifier)
                          .reportMessage(message.id),
                    ),

                  // A careful state keeps a person on screen for the rest of
                  // the conversation (spec §8).
                  if (state.showSupport) ...[
                    const SizedBox(height: AppSpace.sm),
                    const SafetyNoticeCard(),
                  ],

                  if (state.failure != null) ...[
                    const SizedBox(height: AppSpace.sm),
                    AppMessage(
                      text: failureMessage(l, state.failure),
                      tone: AppMessageTone.problem,
                      action: state.failure!.retryable
                          ? TextButton(
                              onPressed: () => ref
                                  .read(chatControllerProvider.notifier)
                                  .retry(),
                              child: Text(l.actionRetry),
                            )
                          : null,
                    ),
                  ],
                ],
              ),
            ),

          if (allowed) ...[
            const _QuickReplies(),
            _Composer(
              controller: _input,
              sending: state.sending,
              onSend: _send,
              onStop: () => ref.read(chatControllerProvider.notifier).stop(),
            ),
          ] else
            Padding(
              padding: const EdgeInsets.all(AppSpace.screen),
              child: Column(
                children: [
                  AppButton(
                    label: l.chatConsentOpenJournal,
                    tone: AppButtonTone.secondary,
                    onPressed: () => context.go(Routes.journal),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  AppButton(
                    label: l.chatConsentOpenCalm,
                    tone: AppButtonTone.secondary,
                    onPressed: () => context.go(Routes.calm),
                  ),
                ],
              ),
            ),
          SizedBox(height: MediaQuery.viewInsetsOf(context).bottom),
        ],
      ),
    );
  }

  void _send() {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    unawaitedSend(text);
  }

  void unawaitedSend(String text) {
    ref.read(chatControllerProvider.notifier).send(text);
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: context.reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }
}

/// The header. "AI friend, not a therapist" and "Get help" are always here
/// (spec §7.4) — they are not conditional on anything.
class _ChatHeader extends ConsumerWidget {
  const _ChatHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final state = ref.watch(chatControllerProvider);
    final tone = state.messages.isEmpty
        ? ChatTone.warm
        : state.messages.last.tone;

    return Material(
      color: colors.surface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.screen,
            AppSpace.xs,
            AppSpace.xs,
            AppSpace.xs,
          ),
          child: Row(
            children: [
              Buddy(mood: moodForTone(tone), size: 44),
              const SizedBox(width: AppSpace.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.chatTitle, style: context.text.titleMedium),
                    Text(
                      l.chatNotATherapist,
                      style: context.text.bodySmall?.copyWith(
                        color: colors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => context.push(Routes.support),
                child: Text(l.actionGetHelp),
              ),
              PopupMenuButton<String>(
                tooltip: l.chatMenu,
                onSelected: (value) {
                  if (value == 'clear') _confirmClear(context, ref);
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'clear', child: Text(l.chatClearAll)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.chatClearAllTitle),
        content: Text(l.chatClearAllBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.chatClearAll),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await ref.read(chatControllerProvider.notifier).clearAll();
    }
  }
}

/// Shown on the first visit when AI chat has not been agreed to (spec §7.4).
class _ConsentNeededView extends StatelessWidget {
  const _ConsentNeededView();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpace.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: Buddy(mood: Mood.calm, size: 120)),
          const SizedBox(height: AppSpace.md),
          Text(l.chatConsentTitle, style: context.text.headlineMedium),
          const SizedBox(height: AppSpace.xs),
          Text(l.chatConsentBody, style: context.text.bodyLarge),
          const SizedBox(height: AppSpace.sm),
          AppCard(
            color: context.colors.mood(Mood.calm).tint,
            child: Text(
              l.chatConsentWhatIsSent,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.ink,
              ),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            l.chatConsentTurnOn,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatEmptyState extends StatelessWidget {
  const _ChatEmptyState();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const Buddy(mood: Mood.calm, size: 120),
          const SizedBox(height: AppSpace.sm),
          Text(
            l.chatEmptyHeadline,
            textAlign: TextAlign.center,
            style: context.text.headlineMedium,
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            l.chatEmptyBody,
            textAlign: TextAlign.center,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.onDelete,
    required this.onReport,
  });

  final ChatMessage message;
  final VoidCallback onDelete;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final isUser = message.isUser;

    final background = isUser
        ? colors.ink
        : (message.safety == SafetyLevel.urgent
              ? colors.mood(Mood.calm).tint
              : colors.surface);
    final foreground = isUser ? colors.onInk : colors.ink;

    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.xs),
          child: Column(
            crossAxisAlignment: isUser
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Material(
                color: background,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.smallCardAll,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.sm),
                  child: SelectableText(
                    message.text.isEmpty && message.streaming
                        ? '…'
                        : message.text,
                    style: context.text.bodyLarge?.copyWith(color: foreground),
                  ),
                ),
              ),

              // Never pretend a bundled or fixed reply came from the AI
              // (spec §7.4).
              if (message.needsProvenanceLabel)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    message.source == ChatSource.fixedSafety
                        ? l.chatFixedSafetyLabel
                        : l.chatBundledLabel,
                    style: context.text.bodySmall?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
                ),

              if (!isUser && !message.streaming)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      onPressed: () => _copy(context, message.text),
                      child: Text(l.actionCopy),
                    ),
                    if (message.source == ChatSource.model)
                      TextButton(
                        onPressed: message.reported ? null : onReport,
                        child: Text(
                          message.reported ? l.chatReported : l.chatReportReply,
                        ),
                      ),
                    TextButton(onPressed: onDelete, child: Text(l.chatDelete)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).actionCopied)),
    );
  }
}

class _QuickReplies extends ConsumerWidget {
  const _QuickReplies();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final replies = ref.watch(quickRepliesProvider).value ?? const [];
    if (replies.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
        itemCount: replies.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.xs),
        itemBuilder: (context, index) {
          final reply = replies[index];
          return Center(
            child: AppChip(
              label: reply.text,
              selected: false,
              onTap: () => _tap(context, ref, reply),
            ),
          );
        },
      ),
    );
  }

  void _tap(BuildContext context, WidgetRef ref, QuickReply reply) {
    final route = reply.route;
    // One quick reply may open an exercise instead of sending (spec §7.4).
    if (route != null) {
      context.push(route);
      return;
    }
    ref.read(chatControllerProvider.notifier).send(reply.text);
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.sending,
    required this.onSend,
    required this.onStop,
  });

  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;

    return Material(
      color: colors.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.screen,
          AppSpace.xs,
          AppSpace.screen,
          AppSpace.xs,
        ),
        child: SafeArea(
          top: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  // The app never stops the user typing, not even in a safety
                  // state (spec §8).
                  enabled: true,
                  minLines: 1,
                  maxLines: 5,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    hintText: l.chatInputHint,
                    filled: true,
                    fillColor: colors.ground,
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(
                        Radius.circular(AppRadius.field),
                      ),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              VoiceButton(controller: controller),
              const SizedBox(width: 4),
              if (sending)
                IconButton.filled(
                  onPressed: onStop,
                  tooltip: l.chatStop,
                  icon: const Icon(Icons.stop_rounded),
                )
              else
                IconButton.filled(
                  onPressed: controller.text.trim().isEmpty ? null : onSend,
                  tooltip: l.chatSend,
                  icon: const Icon(Icons.arrow_upward_rounded),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
