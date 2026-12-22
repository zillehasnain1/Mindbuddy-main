import '../../support/domain/safety.dart';

/// Who said it.
enum ChatRole {
  user,
  buddy;

  String get key => name;

  static ChatRole fromKey(String? key) =>
      key == 'user' ? ChatRole.user : ChatRole.buddy;
}

/// The face Buddy wears while a reply arrives (spec §7.4).
///
/// The Worker chooses it and sends it in the `meta` event, so the face is set
/// before the first word rather than after the last.
enum ChatTone {
  bright,
  warm,
  calm,
  gentle;

  static ChatTone fromKey(String? key) {
    for (final tone in ChatTone.values) {
      if (tone.name == key) return tone;
    }
    return ChatTone.warm;
  }
}

/// Where a message came from, which decides what the app may claim about it.
enum ChatSource {
  /// Written by the user.
  user,

  /// Streamed from the model through the Worker.
  model,

  /// A bundled reply, used when the network or the daily limit got in the way.
  ///
  /// It is **labelled as such on screen**. Spec §7.4: never pretend it came
  /// from the AI.
  bundled,

  /// The fixed, reviewed safety message. Never generated, never varied.
  fixedSafety,
}

/// One message in the conversation.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.at,
    required this.source,
    this.tone = ChatTone.warm,
    this.safety = SafetyLevel.none,
    this.streaming = false,
    this.failed = false,
    this.reported = false,
  });

  final String id;
  final ChatRole role;

  /// Encrypted before it is stored (spec §11). Plain only in memory.
  final String text;

  final DateTime at;
  final ChatSource source;
  final ChatTone tone;

  /// What the safety layers said about the turn this message belongs to.
  final SafetyLevel safety;

  /// Still arriving. The bubble shows what has come so far plus a caret.
  final bool streaming;

  /// The send failed and the user can retry. Their words are never lost.
  final bool failed;

  /// The user flagged this reply. The flag is kept **locally**; the text is
  /// only ever sent if they agree to it separately (spec §7.4).
  final bool reported;

  bool get isUser => role == ChatRole.user;

  /// Whether the app must say out loud that this did not come from the AI.
  bool get needsProvenanceLabel =>
      source == ChatSource.bundled || source == ChatSource.fixedSafety;

  ChatMessage copyWith({
    String? text,
    ChatTone? tone,
    SafetyLevel? safety,
    ChatSource? source,
    bool? streaming,
    bool? failed,
    bool? reported,
  }) {
    return ChatMessage(
      id: id,
      role: role,
      text: text ?? this.text,
      at: at,
      source: source ?? this.source,
      tone: tone ?? this.tone,
      safety: safety ?? this.safety,
      streaming: streaming ?? this.streaming,
      failed: failed ?? this.failed,
      reported: reported ?? this.reported,
    );
  }

  /// The payload that gets encrypted (spec §11: role, text, tone, safety).
  Map<String, Object?> toPayload() => {
    'role': role.key,
    'text': text,
    'tone': tone.name,
    'safety': safety.name,
    'source': source.name,
  };

  static ChatMessage fromPayload({
    required String id,
    required DateTime at,
    required Map<String, Object?> payload,
  }) {
    return ChatMessage(
      id: id,
      role: ChatRole.fromKey(payload['role'] as String?),
      text: (payload['text'] as String?) ?? '',
      at: at,
      source: switch (payload['source']) {
        'user' => ChatSource.user,
        'bundled' => ChatSource.bundled,
        'fixedSafety' => ChatSource.fixedSafety,
        _ => ChatSource.model,
      },
      tone: ChatTone.fromKey(payload['tone'] as String?),
      safety: SafetyLevel.fromKey(payload['safety'] as String?),
    );
  }

  /// Never includes the text (spec §11).
  @override
  String toString() => 'ChatMessage(${role.key}, ${source.name})';
}

/// What the Worker sends in its `meta` event (spec §8).
class ChatMeta {
  const ChatMeta({
    required this.tone,
    required this.safety,
    required this.remaining,
    required this.safetyChecked,
  });

  final ChatTone tone;
  final SafetyLevel safety;

  /// Messages left in today's allowance.
  final int remaining;

  /// Whether the Worker's classifier actually answered. False means "we could
  /// not check", which is **not** the same as safe (spec §8).
  final bool safetyChecked;

  /// The outcome to combine with the phone's own layer-1 result.
  SafetyOutcome get outcome =>
      SafetyOutcome(level: safety, checked: safetyChecked);

  static ChatMeta fromJson(Map<String, Object?> json) => ChatMeta(
    tone: ChatTone.fromKey(json['tone'] as String?),
    safety: SafetyLevel.fromKey(json['safety'] as String?),
    remaining: (json['remaining'] as num?)?.toInt() ?? 0,
    // Absent means the Worker did not say, which is treated as not checked —
    // the cautious reading.
    safetyChecked: json['safetyChecked'] == true,
  );
}
