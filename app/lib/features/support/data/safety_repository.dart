import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logging.dart';
import '../domain/phrase_layer.dart';
import '../domain/safety.dart';

/// Loads the phrase list and the fixed messages (spec §8).
///
/// Both are bundled assets. The safety layer has to work offline — the moment
/// it matters most is not a moment to depend on a network.
abstract interface class SafetyRepository {
  Future<SafetyPhraseSet> loadPhrases();

  Future<SafetyMessages> loadMessages();
}

class AssetSafetyRepository implements SafetyRepository {
  const AssetSafetyRepository();

  @override
  Future<SafetyPhraseSet> loadPhrases() async {
    final raw = await rootBundle.loadString(
      'assets/content/safety_phrases.json',
    );
    return parseSafetyPhrases(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<SafetyMessages> loadMessages() async {
    final raw = await rootBundle.loadString(
      'assets/content/safety_messages.json',
    );
    return parseSafetyMessages(jsonDecode(raw) as Map<String, dynamic>);
  }
}

class FakeSafetyRepository implements SafetyRepository {
  const FakeSafetyRepository({required this.phrases, required this.messages});

  final SafetyPhraseSet phrases;
  final SafetyMessages messages;

  @override
  Future<SafetyPhraseSet> loadPhrases() async => phrases;

  @override
  Future<SafetyMessages> loadMessages() async => messages;
}

/// Turns the phrase file into a [SafetyPhraseSet].
///
/// A pattern that will not compile is dropped and counted rather than thrown,
/// because one bad regex must not take the whole safety layer down with it. The
/// count is logged so a broken pattern is noticeable.
SafetyPhraseSet parseSafetyPhrases(Map<String, dynamic> json) {
  var dropped = 0;

  List<SafetyPhrase> read(String key) {
    final out = <SafetyPhrase>[];
    for (final entry in (json[key] as List<dynamic>? ?? const [])) {
      if (entry is! Map<String, dynamic>) {
        dropped++;
        continue;
      }
      final id = entry['id'] as String?;
      final pattern = entry['pattern'] as String?;
      if (id == null || pattern == null) {
        dropped++;
        continue;
      }
      try {
        out.add(
          SafetyPhrase(
            id: id,
            language: (entry['lang'] as String?) ?? 'en',
            pattern: RegExp(pattern, unicode: true, caseSensitive: false),
            canSuppressUrgent: entry['canSuppressUrgent'] == true,
          ),
        );
      } on FormatException {
        dropped++;
      }
    }
    return out;
  }

  final set = SafetyPhraseSet(
    urgent: read('urgent'),
    concern: read('concern'),
    everyday: read('everyday'),
    reviewedByClinician: json['reviewedByClinician'] == true,
  );

  if (dropped > 0) Log.failure('safety.phrases', 'dropped_$dropped');
  return set;
}

/// Turns the message file into [SafetyMessages].
///
/// English must be present and complete: it is the fallback for every other
/// language, so without it there is nothing to show. A missing English block is
/// a build mistake, and the exception names it plainly.
SafetyMessages parseSafetyMessages(Map<String, dynamic> json) {
  final urgentJson = json['urgent'] as Map<String, dynamic>? ?? const {};
  final concernJson = json['concern'] as Map<String, dynamic>? ?? const {};
  final draftJson =
      json['trustedContactDraft'] as Map<String, dynamic>? ?? const {};

  UrgentMessage? urgent(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    final headline = value['headline'] as String?;
    final body = value['body'] as String?;
    if (headline == null || body == null) return null;
    return UrgentMessage(
      headline: headline,
      body: body,
      callHelpline: (value['callHelpline'] as String?) ?? 'Call the helpline',
      callEmergency:
          (value['callEmergency'] as String?) ?? 'Call emergency services',
      messageTrusted:
          (value['messageTrusted'] as String?) ?? 'Message someone you trust',
      stillHere: (value['stillHere'] as String?) ?? '',
    );
  }

  ConcernMessage? concern(Object? value) {
    if (value is! Map<String, dynamic>) return null;
    final headline = value['headline'] as String?;
    final body = value['body'] as String?;
    if (headline == null || body == null) return null;
    return ConcernMessage(headline: headline, body: body);
  }

  final urgentByLanguage = <String, UrgentMessage>{
    for (final entry in urgentJson.entries) entry.key: ?urgent(entry.value),
  };
  final concernByLanguage = <String, ConcernMessage>{
    for (final entry in concernJson.entries) entry.key: ?concern(entry.value),
  };

  if (!urgentByLanguage.containsKey('en') ||
      !concernByLanguage.containsKey('en')) {
    throw StateError(
      'safety_messages.json is missing its English block, which every other '
      'language falls back to',
    );
  }

  return SafetyMessages(
    reviewedByClinician: json['reviewedByClinician'] == true,
    urgent: urgentByLanguage,
    concern: concernByLanguage,
    trustedContactDrafts: {
      for (final entry in draftJson.entries)
        if (entry.value is String) entry.key: entry.value as String,
    },
  );
}

final safetyRepositoryProvider = Provider<SafetyRepository>(
  (ref) => const AssetSafetyRepository(),
);

final safetyMessagesProvider = FutureProvider<SafetyMessages>(
  (ref) => ref.watch(safetyRepositoryProvider).loadMessages(),
);

/// Layer 1, ready to use.
final phraseLayerProvider = FutureProvider<PhraseLayer>((ref) async {
  return PhraseLayer(await ref.watch(safetyRepositoryProvider).loadPhrases());
});

/// Runs layer 1 over a piece of text the user has written.
///
/// Returns [SafetyOutcome.notChecked] if the list could not be loaded, which
/// still shows Support — a failed check is never proof of safety (spec §8).
final checkTextProvider = FutureProvider.family<SafetyOutcome, String>((
  ref,
  text,
) async {
  try {
    final layer = await ref.watch(phraseLayerProvider.future);
    return layer.check(text);
  } on Object catch (_) {
    Log.failure('safety.check', 'layer1_unavailable');
    return SafetyOutcome.notChecked;
  }
});
