import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failures.dart';
import '../../../core/local/local_prefs.dart';
import '../../../core/logging.dart';
import '../../../core/theme/mood.dart';
import '../../../core/time/app_clock.dart';
import '../../exam/domain/exam.dart';
import '../../exam/presentation/exam_controller.dart';
import '../../home/presentation/home_controller.dart';
import '../../profile/data/profile_repository.dart';
import '../../support/data/safety_repository.dart';
import '../../support/domain/safety.dart';
import '../data/chat_content_repository.dart';
import '../data/chat_repository.dart';
import '../data/worker_client.dart';
import '../domain/chat_message.dart';

/// What the chat screen renders.
class ChatState {
  const ChatState({
    this.messages = const [],
    this.sending = false,
    this.failure,
    this.safety = SafetyOutcome.clear,
    this.remaining,
  });

  final List<ChatMessage> messages;

  /// A reply is on its way. The input stays usable — the app never blocks the
  /// user from typing (spec §8).
  final bool sending;

  final Failure? failure;

  /// The careful state for **this conversation**.
  ///
  /// Spec §8: once a conversation has been in a careful state it stays there.
  /// A joke or a change of subject does not end it, so this only ever rises.
  final SafetyOutcome safety;

  /// Messages left in today's allowance, once the Worker has said.
  final int? remaining;

  bool get showSupport => safety.showSupport;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? sending,
    Failure? failure,
    bool clearFailure = false,
    SafetyOutcome? safety,
    int? remaining,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      sending: sending ?? this.sending,
      failure: clearFailure ? null : (failure ?? this.failure),
      safety: safety ?? this.safety,
      remaining: remaining ?? this.remaining,
    );
  }
}

/// Drives the conversation (spec §7.4, §8).
class ChatController extends Notifier<ChatState> {
  StreamSubscription<ChatEvent>? _stream;
  StreamSubscription<List<ChatMessage>>? _stored;
  final Random _random = Random();

  @override
  ChatState build() {
    ref.onDispose(() {
      unawaited(_stream?.cancel());
      unawaited(_stored?.cancel());
    });

    final uid = ref.watch(currentUidProvider);
    if (uid != null) _listenToStored(uid);

    return const ChatState();
  }

  void _listenToStored(String uid) {
    unawaited(_stored?.cancel());
    _stored = ref
        .read(chatRepositoryProvider)
        .watch(uid)
        .listen(
          (stored) {
            // A message still arriving lives only in memory, so it is kept on
            // top of whatever the store knows about.
            final live = state.messages
                .where((m) => m.streaming || m.failed)
                .toList();
            state = state.copyWith(messages: [...stored, ...live]);
          },
          onError: (Object error) {
            Log.failure('chat.watch', 'stream');
          },
        );
  }

  /// Sends [text] and streams the reply.
  ///
  /// The order matters and mirrors the Worker's: the on-phone phrase layer runs
  /// **first**, so a student who is in trouble sees Support even if the request
  /// never leaves the phone (spec §8, layer 1).
  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.sending) return;

    final uid = ref.read(currentUidProvider);
    if (uid == null) {
      state = state.copyWith(
        failure: const Failure(FailureKind.notSignedIn, retryable: false),
      );
      return;
    }

    final clock = ref.read(appClockProvider);
    final message = ChatMessage(
      id: 'm-${clock.now().microsecondsSinceEpoch}',
      role: ChatRole.user,
      text: trimmed,
      at: clock.now(),
      source: ChatSource.user,
    );

    state = state.copyWith(
      messages: [...state.messages, message],
      sending: true,
      clearFailure: true,
    );
    await ref.read(chatRepositoryProvider).add(uid, message);

    // Layer 1, on this phone, before anything is sent.
    final local = await _checkLocally(trimmed);
    final raised = state.safety.raisedTo(local);
    state = state.copyWith(safety: raised);

    if (local.level == SafetyLevel.urgent) {
      // No generated reply at all. The fixed, reviewed message is shown by the
      // screen from the bundled file, in the user's language — and the request
      // is never sent, because there is nothing a model should add here.
      await _appendFixedSafetyReply(uid);
      state = state.copyWith(sending: false);
      return;
    }

    await _streamReply(uid);
  }

  /// Retries the last user message after a failure.
  Future<void> retry() async {
    final lastUser = state.messages.lastWhere(
      (m) => m.isUser,
      orElse: () => throw StateError('nothing to retry'),
    );

    // Drop the failed placeholder, keep the user's words.
    state = state.copyWith(
      messages: state.messages.where((m) => !m.failed).toList(),
      clearFailure: true,
    );

    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    state = state.copyWith(sending: true);
    await _streamReply(uid);
    // `lastUser` is already in the history the Worker is sent.
    assert(lastUser.isUser);
  }

  /// Stops a reply that is still arriving (spec §7.4).
  ///
  /// What has already arrived is kept — it is a real part of the conversation,
  /// and deleting it would be stranger than keeping it.
  Future<void> stop() async {
    await _stream?.cancel();
    _stream = null;

    final uid = ref.read(currentUidProvider);
    final streaming = state.messages.where((m) => m.streaming).toList();

    state = state.copyWith(
      sending: false,
      messages: [
        for (final m in state.messages)
          m.streaming ? m.copyWith(streaming: false) : m,
      ],
    );

    if (uid != null) {
      for (final message in streaming) {
        if (message.text.trim().isEmpty) continue;
        await ref
            .read(chatRepositoryProvider)
            .add(uid, message.copyWith(streaming: false));
      }
    }
  }

  Future<void> deleteMessage(String id) async {
    final uid = ref.read(currentUidProvider);
    state = state.copyWith(
      messages: state.messages.where((m) => m.id != id).toList(),
    );
    if (uid != null) await ref.read(chatRepositoryProvider).delete(uid, id);
  }

  /// Clears the conversation (spec §7.4).
  ///
  /// The careful state goes with it, because it belonged to that conversation.
  Future<void> clearAll() async {
    final uid = ref.read(currentUidProvider);
    await _stream?.cancel();
    _stream = null;

    state = const ChatState();
    if (uid != null) await ref.read(chatRepositoryProvider).deleteAll(uid);
  }

  /// Flags a reply. The flag stays on this phone; the text is sent only if the
  /// user agrees separately, each time (spec §7.4).
  void reportMessage(String id) {
    state = state.copyWith(
      messages: [
        for (final m in state.messages)
          m.id == id ? m.copyWith(reported: true) : m,
      ],
    );
    Log.event('chat_reply_reported');
  }

  void clearFailure() => state = state.copyWith(clearFailure: true);

  Future<SafetyOutcome> _checkLocally(String text) async {
    try {
      final layer = await ref.read(phraseLayerProvider.future);
      return layer.check(text);
    } on Object catch (_) {
      Log.failure('chat.layer1', 'unavailable');
      return SafetyOutcome.notChecked;
    }
  }

  /// Appends the fixed safety reply, from the bundled, reviewed file.
  Future<void> _appendFixedSafetyReply(String uid) async {
    final clock = ref.read(appClockProvider);
    final language = await _chatLanguage();
    final messages = await ref.read(safetyMessagesProvider.future);
    final fixed = messages.urgentFor(language);

    final reply = ChatMessage(
      id: 's-${clock.now().microsecondsSinceEpoch}',
      role: ChatRole.buddy,
      text: '${fixed.headline}\n\n${fixed.body}',
      at: clock.now(),
      source: ChatSource.fixedSafety,
      tone: ChatTone.calm,
      safety: SafetyLevel.urgent,
    );

    state = state.copyWith(messages: [...state.messages, reply]);
    await ref.read(chatRepositoryProvider).add(uid, reply);
  }

  /// Opens the Worker stream and appends tokens as they arrive.
  Future<void> _streamReply(String uid) async {
    final clock = ref.read(appClockProvider);
    final placeholderId = 'b-${clock.now().microsecondsSinceEpoch}';

    var placeholder = ChatMessage(
      id: placeholderId,
      role: ChatRole.buddy,
      text: '',
      at: clock.now(),
      source: ChatSource.model,
      streaming: true,
    );
    state = state.copyWith(messages: [...state.messages, placeholder]);

    void update(ChatMessage next) {
      placeholder = next;
      state = state.copyWith(
        messages: [
          for (final m in state.messages) m.id == placeholderId ? next : m,
        ],
      );
    }

    final completer = Completer<void>();

    try {
      final stream = ref
          .read(workerClientProvider)
          .chat(
            history: state.messages
                .where((m) => m.id != placeholderId)
                .toList(),
            context: await _buildContext(),
          );

      await _stream?.cancel();
      _stream = stream.listen(
        (event) {
          switch (event) {
            case ChatMetaEvent(:final meta):
              // The Worker's classifier can only raise the level, never lower
              // what layer 1 already found (spec §8).
              state = state.copyWith(
                safety: state.safety.raisedTo(meta.outcome),
                remaining: meta.remaining,
              );
              update(
                placeholder.copyWith(tone: meta.tone, safety: meta.safety),
              );

            case ChatDeltaEvent(:final text):
              update(placeholder.copyWith(text: placeholder.text + text));

            case ChatDoneEvent():
              if (!completer.isCompleted) completer.complete();
          }
        },
        onError: (Object error) {
          if (!completer.isCompleted) completer.completeError(error);
        },
        onDone: () {
          if (!completer.isCompleted) completer.complete();
        },
      );

      await completer.future;

      final finished = placeholder.copyWith(streaming: false);
      if (finished.text.trim().isEmpty) {
        // The Worker answered with `meta` and nothing else, which is what an
        // urgent classification looks like from here.
        state = state.copyWith(
          messages: state.messages.where((m) => m.id != placeholderId).toList(),
        );
        if (state.safety.level == SafetyLevel.urgent) {
          await _appendFixedSafetyReply(uid);
        }
      } else {
        update(finished);
        await ref.read(chatRepositoryProvider).add(uid, finished);
      }
    } on Object catch (error) {
      await _fallBack(uid, placeholderId, error);
    } finally {
      await _stream?.cancel();
      _stream = null;
      state = state.copyWith(sending: false);
    }
  }

  /// Replaces the placeholder with a bundled reply (spec §7.4).
  ///
  /// It is marked [ChatSource.bundled], which makes the screen label it as not
  /// coming from the AI. The daily limit and a dead network both land here, and
  /// neither of them hides Support.
  Future<void> _fallBack(String uid, String placeholderId, Object error) async {
    final failure = error is Failure
        ? error
        : const Failure(FailureKind.serverUnavailable);

    final reason = switch (failure.kind) {
      FailureKind.offline => FallbackReason.offline,
      FailureKind.dailyMessageLimit ||
      FailureKind.serviceLimit => FallbackReason.limit,
      _ => FallbackReason.unavailable,
    };

    String text = '';
    try {
      final content = await ref.read(chatLocalContentProvider.future);
      text = content.fallbackReply(await _chatLanguage(), reason, _random);
    } on Object catch (_) {
      Log.failure('chat.fallback', 'content_unavailable');
    }

    final clock = ref.read(appClockProvider);
    final messages = state.messages
        .where((m) => m.id != placeholderId)
        .toList();

    if (text.isNotEmpty) {
      messages.add(
        ChatMessage(
          id: 'f-${clock.now().microsecondsSinceEpoch}',
          role: ChatRole.buddy,
          text: text,
          at: clock.now(),
          source: ChatSource.bundled,
          tone: ChatTone.calm,
        ),
      );
    }

    state = state.copyWith(messages: messages, failure: failure);
  }

  /// The context sent with a message — and nothing else (spec §8).
  Future<ChatContext> _buildContext() async {
    final today = ref.read(todayCheckInProvider);
    final clock = ref.read(appClockProvider);
    // Buddy hears that an exam is near, never which one (spec §7.9).
    final examMode = ref.read(examModeProvider);
    final next = examMode.active ? examMode.next : null;
    final examInDays = next == null ? null : daysUntil(next.at, clock.now());

    return ChatContext(
      mood: today?.mood.key,
      stress: today?.stress,
      // The Worker refuses more than a year.
      examInDays: examInDays == null || examInDays > 365 ? null : examInDays,
      localHour: clock.now().hour,
      preferredLanguage: await _chatLanguage(),
    );
  }

  /// Which language Buddy should answer in.
  ///
  /// The profile's `chatLanguage`, or `auto` — in which case the model replies
  /// in whatever the user wrote, which is what the system prompt asks for.
  Future<String> _chatLanguage() async {
    final profile = ref.read(currentProfileProvider).value;
    final chosen = profile?.chatLanguage;
    if (chosen == null || chosen.isEmpty || chosen == 'auto') return 'en';
    return chosen == 'roman-ur' ? 'ur-roman' : chosen;
  }
}

final chatControllerProvider = NotifierProvider<ChatController, ChatState>(
  ChatController.new,
);

/// The quick replies to offer, chosen by today's mood and the chat language
/// (spec §7.4).
final quickRepliesProvider = FutureProvider<List<QuickReply>>((ref) async {
  final content = await ref.watch(chatLocalContentProvider.future);
  final mood = ref.watch(todayCheckInProvider)?.mood;
  final profile = ref.watch(currentProfileProvider).value;

  final language = switch (profile?.chatLanguage) {
    'ur' => 'ur',
    'ur-roman' || 'roman-ur' => 'ur-roman',
    _ => 'en',
  };

  return content.quickRepliesFor(language, mood);
});

/// Whether the user has agreed to AI chat (spec §7.1).
///
/// Off by default. Chat is not available until it is on, and declining offers
/// the journal and the Calm Corner instead.
final aiChatAllowedProvider = Provider<bool>((ref) {
  return ref.watch(currentProfileProvider).value?.consent?.aiChat ?? false;
});

/// Kept beside the consent flag so nothing reaches for `LocalPrefs` directly
/// to work out whether the notification prompt has been shown.
final notificationsAskedProvider = FutureProvider<bool>((ref) {
  return ref.watch(localPrefsProvider).getFlag(PrefKeys.notificationsAsked);
});

/// A Mood for Buddy's face, from the tone the Worker sent (spec §7.4).
Mood moodForTone(ChatTone tone) => switch (tone) {
  ChatTone.bright => Mood.great,
  ChatTone.warm => Mood.calm,
  ChatTone.calm => Mood.calm,
  ChatTone.gentle => Mood.meh,
};
