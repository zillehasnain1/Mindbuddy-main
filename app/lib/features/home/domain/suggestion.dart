import '../../../core/theme/mood.dart';

/// What a suggestion is for (spec §10).
///
/// The rules in §10 are written in terms of these, so the engine picks a
/// *kind* and the content file decides which words. Adding a suggestion is
/// then a content change, not a code change.
enum SuggestionKind {
  /// A real person. Only ever offered by rule 1 and rule 5.
  support,

  /// Breathing — the first thing offered when stress is high.
  breathing,

  /// One concrete planning step, after breathing.
  planning,

  /// Talk to Buddy.
  talk,

  /// Reach a friend or family member. The app never contacts them itself.
  connect,

  /// Wind down for sleep.
  windDown,

  /// Rest, briefly, in the daytime.
  rest,

  /// A tiny reset for a flat day.
  reset,

  /// Keep doing what is already working.
  keepGoing,

  /// Hold on to a good feeling.
  savour;

  static SuggestionKind? tryFromKey(String? key) {
    for (final kind in SuggestionKind.values) {
      if (kind.name == key) return kind;
    }
    return null;
  }
}

/// When in the day a suggestion makes sense.
enum SuggestionTime {
  morning,
  afternoon,
  evening,
  night,

  /// Fits at any hour.
  any;

  static SuggestionTime fromKey(String? key) {
    for (final time in SuggestionTime.values) {
      if (time.name == key) return time;
    }
    return SuggestionTime.any;
  }

  /// Which band an hour of the clock falls in.
  static SuggestionTime ofHour(int hour) {
    if (hour < 5) return SuggestionTime.night;
    if (hour < 12) return SuggestionTime.morning;
    if (hour < 17) return SuggestionTime.afternoon;
    if (hour < 22) return SuggestionTime.evening;
    return SuggestionTime.night;
  }
}

/// One item from `assets/content/suggestions.json` (spec §10).
class Suggestion {
  const Suggestion({
    required this.id,
    required this.kind,
    required this.title,
    required this.text,
    this.minutes,
    this.moods = const {},
    this.tags = const {},
    this.timeOfDay = SuggestionTime.any,
    this.route,
  });

  final String id;
  final SuggestionKind kind;
  final String title;
  final String text;

  /// Roughly how long it takes. Null when it is not a timed thing.
  final int? minutes;

  /// The moods this fits. Empty means any mood.
  final Set<Mood> moods;

  /// Check-in tags this fits. Empty means any.
  final Set<String> tags;

  final SuggestionTime timeOfDay;

  /// A screen that does the thing. Null for a suggestion that is only words.
  ///
  /// The card hides its button when the route belongs to a feature that is not
  /// built yet, so a visible button always works (`CLAUDE.md`, build order).
  final String? route;

  bool fitsMood(Mood? mood) =>
      moods.isEmpty || mood == null || moods.contains(mood);

  bool fitsTime(SuggestionTime now) =>
      timeOfDay == SuggestionTime.any || timeOfDay == now;

  static Suggestion? tryFromJson(Map<String, Object?> json) {
    final id = json['id'];
    final title = json['title'];
    final text = json['text'];
    final kind = SuggestionKind.tryFromKey(json['kind'] as String?);

    if (id is! String || title is! String || text is! String || kind == null) {
      return null;
    }

    return Suggestion(
      id: id,
      kind: kind,
      title: title,
      text: text,
      minutes: (json['minutes'] as num?)?.toInt(),
      moods: {
        for (final key in (json['moods'] as List<Object?>? ?? const []))
          if (key is String) Mood.fromKey(key),
      },
      tags: {
        for (final tag in (json['tags'] as List<Object?>? ?? const []))
          if (tag is String) tag,
      },
      timeOfDay: SuggestionTime.fromKey(json['timeOfDay'] as String?),
      route: json['route'] as String?,
    );
  }

  @override
  String toString() => 'Suggestion($id)';
}
