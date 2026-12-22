import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failures.dart';
import '../../../core/theme/mood.dart';

/// Why a bundled reply is being shown instead of a real one.
enum FallbackReason { offline, limit, unavailable }

/// A quick reply offered above the input (spec §7.4).
class QuickReply {
  const QuickReply({required this.id, required this.text, this.route});

  final String id;
  final String text;

  /// One quick reply may open an exercise instead of sending a message.
  final String? route;
}

/// Everything chat needs when it cannot reach the Worker.
class ChatLocalContent {
  const ChatLocalContent({
    required this.fallbackReplies,
    required this.quickReplies,
  });

  /// language → reason → the replies to choose from.
  final Map<String, Map<FallbackReason, List<String>>> fallbackReplies;

  /// language → mood key (or `any`) → quick replies.
  final Map<String, Map<String, List<QuickReply>>> quickReplies;

  /// A bundled reply for [reason], in [language], falling back to English.
  ///
  /// The caller labels it as not coming from the AI. Spec §7.4 is explicit:
  /// never pretend it did.
  String fallbackReply(String language, FallbackReason reason, Random random) {
    final byReason =
        fallbackReplies[language] ?? fallbackReplies['en'] ?? const {};
    final options = byReason[reason] ?? const <String>[];
    if (options.isEmpty) return '';
    return options[random.nextInt(options.length)];
  }

  /// Up to three quick replies for the mood, in the user's language (spec §7.4).
  ///
  /// The mood's own suggestions come first, then the general ones, so a student
  /// having a hard day is not offered "today went well".
  List<QuickReply> quickRepliesFor(String language, Mood? mood) {
    final byMood = quickReplies[language] ?? quickReplies['en'] ?? const {};
    return [
      if (mood != null) ...(byMood[mood.key] ?? const <QuickReply>[]),
      ...(byMood['any'] ?? const <QuickReply>[]),
    ].take(3).toList();
  }
}

abstract interface class ChatContentRepository {
  Future<ChatLocalContent> load();
}

class AssetChatContentRepository implements ChatContentRepository {
  const AssetChatContentRepository();

  @override
  Future<ChatLocalContent> load() async {
    final raw = await rootBundle.loadString('assets/content/chat_local.json');
    return parseChatLocalContent(jsonDecode(raw) as Map<String, dynamic>);
  }
}

class FakeChatContentRepository implements ChatContentRepository {
  const FakeChatContentRepository(this._content);

  final ChatLocalContent _content;

  @override
  Future<ChatLocalContent> load() async => _content;
}

ChatLocalContent parseChatLocalContent(Map<String, dynamic> json) {
  final fallback = <String, Map<FallbackReason, List<String>>>{};
  final fallbackJson =
      json['fallbackReplies'] as Map<String, dynamic>? ?? const {};

  for (final language in fallbackJson.entries) {
    final byReason = language.value as Map<String, dynamic>? ?? const {};
    fallback[language.key] = {
      for (final reason in FallbackReason.values)
        reason: [
          for (final line
              in (byReason[reason.name] as List<dynamic>? ?? const []))
            if (line is String) line,
        ],
    };
  }

  final quick = <String, Map<String, List<QuickReply>>>{};
  final quickJson = json['quickReplies'] as Map<String, dynamic>? ?? const {};

  for (final language in quickJson.entries) {
    final byMood = language.value as Map<String, dynamic>? ?? const {};
    quick[language.key] = {
      for (final entry in byMood.entries)
        entry.key: [
          for (final item in (entry.value as List<dynamic>? ?? const []))
            if (item is Map<String, dynamic> &&
                item['id'] is String &&
                item['text'] is String)
              QuickReply(
                id: item['id'] as String,
                text: item['text'] as String,
                route: item['route'] as String?,
              ),
        ],
    };
  }

  if (!fallback.containsKey('en') || !quick.containsKey('en')) {
    throw const Failure(
      FailureKind.unexpected,
      retryable: false,
      debugHint: 'chat_local.json is missing its English block',
    );
  }

  return ChatLocalContent(fallbackReplies: fallback, quickReplies: quick);
}

final chatContentRepositoryProvider = Provider<ChatContentRepository>(
  (ref) => const AssetChatContentRepository(),
);

final chatLocalContentProvider = FutureProvider<ChatLocalContent>(
  (ref) => ref.watch(chatContentRepositoryProvider).load(),
);
