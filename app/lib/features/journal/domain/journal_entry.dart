import '../../../core/theme/mood.dart';

/// One journal entry (spec §7.5, §11).
///
/// Everything the user wrote — title, text, mood, tags — lives inside the
/// encrypted payload. Firestore holds `localDate` and ciphertext, and nothing
/// else. That is what lets the screen say "Only you can see this" truthfully
/// (spec §4, change 6).
class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.localDate,
    required this.text,
    this.title,
    this.mood,
    this.tags = const [],
    this.promptId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;

  /// The user's own day, `yyyy-MM-dd`. The only readable field besides the
  /// timestamps.
  final String localDate;

  final String text;

  /// Optional (spec §7.5).
  final String? title;

  final Mood? mood;
  final List<String> tags;

  /// Which bundled prompt this was written against, if any. Kept so the entry
  /// can be shown with its question.
  final String? promptId;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isEmpty => text.trim().isEmpty && (title?.trim().isEmpty ?? true);

  /// The first line, for the list. Falls back to the start of the text.
  String get heading {
    final trimmedTitle = title?.trim();
    if (trimmedTitle != null && trimmedTitle.isNotEmpty) return trimmedTitle;

    final firstLine = text.trim().split('\n').first.trim();
    if (firstLine.isEmpty) return '';
    return firstLine.length <= 60
        ? firstLine
        : '${firstLine.substring(0, 57)}…';
  }

  /// A short preview for the list, with newlines flattened.
  String get preview {
    final flat = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (flat.length <= 140) return flat;
    return '${flat.substring(0, 137)}…';
  }

  /// Whether this entry matches a search term.
  ///
  /// Searching happens **in memory over decrypted text** (spec §7.5) — there is
  /// no server-side search, and there could not be: the server cannot read any
  /// of this.
  bool matches(String query) {
    if (query.trim().isEmpty) return true;
    final needle = query.toLowerCase();
    return text.toLowerCase().contains(needle) ||
        (title?.toLowerCase().contains(needle) ?? false) ||
        tags.any((tag) => tag.toLowerCase().contains(needle));
  }

  JournalEntry copyWith({
    String? localDate,
    String? text,
    String? title,
    Mood? mood,
    List<String>? tags,
    String? promptId,
    DateTime? updatedAt,
    bool clearMood = false,
    bool clearTitle = false,
  }) {
    return JournalEntry(
      id: id,
      localDate: localDate ?? this.localDate,
      text: text ?? this.text,
      title: clearTitle ? null : (title ?? this.title),
      mood: clearMood ? null : (mood ?? this.mood),
      tags: tags ?? this.tags,
      promptId: promptId ?? this.promptId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// The payload that gets encrypted (spec §11).
  ///
  /// `mediaIds` is in the spec's list and is deliberately **not** written here:
  /// media is not built, so an empty list would imply a feature that does not
  /// exist. It can be added without a migration, because the payload is JSON
  /// inside a blob.
  Map<String, Object?> toPayload() => {
    'text': text,
    if (title != null && title!.trim().isNotEmpty) 'title': title,
    if (mood != null) 'mood': mood!.key,
    if (tags.isNotEmpty) 'tags': tags,
    if (promptId != null) 'promptId': promptId,
  };

  static JournalEntry fromPayload({
    required String id,
    required String localDate,
    required Map<String, Object?> payload,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final moodKey = payload['mood'];
    return JournalEntry(
      id: id,
      localDate: localDate,
      text: (payload['text'] as String?) ?? '',
      title: payload['title'] as String?,
      mood: moodKey is String ? Mood.fromKey(moodKey) : null,
      tags: [
        for (final tag in (payload['tags'] as List<Object?>? ?? const []))
          if (tag is String) tag,
      ],
      promptId: payload['promptId'] as String?,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Never includes a word the user wrote (spec §11).
  @override
  String toString() => 'JournalEntry($localDate, ${text.length} chars)';
}

/// A journal prompt from the bundled list (spec §7.5).
class JournalPrompt {
  const JournalPrompt({
    required this.id,
    required this.text,
    this.moods = const {},
  });

  final String id;
  final String text;

  /// Empty means it suits any day.
  final Set<Mood> moods;

  bool fits(Mood? mood) =>
      moods.isEmpty || mood == null || moods.contains(mood);
}
