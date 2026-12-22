/// The CBI-S instrument as it is stored in `assets/content/cbi_s.json`
/// (spec §9).
///
/// Nothing in this file invents item wording. The asset carries the text and a
/// `wordingVerified` flag; until the owner has checked every item against
/// Campos, Carlotto & Maroco (2013) that flag is false, the app shows the
/// clearly-marked draft wording, and `tools/release_check.sh` fails.
library;

/// One of the four CBI-S scales (spec §9).
enum BurnoutScale {
  personal('personal'),
  studies('studies'),
  classmates('classmates'),
  teachers('teachers');

  const BurnoutScale(this.key);

  final String key;

  static BurnoutScale? tryFromKey(String key) {
    for (final scale in BurnoutScale.values) {
      if (scale.key == key) return scale;
    }
    return null;
  }
}

/// The five answers. The values are the published ones (spec §9).
enum BurnoutAnswer {
  always('always', 100),
  often('often', 75),
  sometimes('sometimes', 50),
  rarely('rarely', 25),
  never('never', 0);

  const BurnoutAnswer(this.key, this.value);

  final String key;

  /// 0, 25, 50, 75 or 100.
  final int value;

  static BurnoutAnswer? tryFromKey(String key) {
    for (final answer in BurnoutAnswer.values) {
      if (answer.key == key) return answer;
    }
    return null;
  }
}

/// One item, numbered 1 to 25 exactly as the paper numbers them.
class BurnoutItem {
  const BurnoutItem({
    required this.number,
    required this.scale,
    required this.text,
    required this.reversed,
  });

  final int number;
  final BurnoutScale scale;

  /// The wording, in the language the questionnaire was loaded for.
  final String text;

  /// Item 10 is reversed: having energy for family and friends is the healthy
  /// answer, so 'Always' scores 0 there and 'Never' scores 100.
  final bool reversed;

  /// What this answer contributes to the scale, after reversal.
  int score(BurnoutAnswer answer) =>
      reversed ? 100 - answer.value : answer.value;
}

/// One of the three small steps offered after a result (spec §7.8).
class BurnoutStep {
  const BurnoutStep({required this.id, required this.text});

  final String id;
  final String text;
}

/// The whole instrument, as loaded from the asset.
class BurnoutQuestionnaire {
  const BurnoutQuestionnaire({
    required this.instrumentVersion,
    required this.source,
    required this.wordingVerified,
    required this.wordingNote,
    required this.items,
    required this.steps,
    required this.language,
  });

  final int instrumentVersion;

  /// The citation, shown in the info sheet and the report (spec §9).
  final String source;

  /// False while the app is showing draft wording. The intro screen says so
  /// to the user, in as many words — "never claim more than the code
  /// delivers" cuts both ways.
  final bool wordingVerified;

  final String wordingNote;

  /// All 25, in order.
  final List<BurnoutItem> items;

  /// Small steps, by scale.
  final Map<BurnoutScale, List<BurnoutStep>> steps;

  /// `en` or `ur` — whichever the asset had for the app's locale.
  final String language;

  List<BurnoutItem> itemsFor(BurnoutScale scale) =>
      items.where((item) => item.scale == scale).toList();

  BurnoutItem? item(int number) {
    for (final item in items) {
      if (item.number == number) return item;
    }
    return null;
  }

  /// True when the asset holds every item the scoring expects. A questionnaire
  /// that fails this is not shown: a partial instrument is not a screening.
  bool get isComplete =>
      items.length == 25 &&
      items.map((i) => i.number).toSet().length == 25 &&
      itemsFor(BurnoutScale.personal).length == 6 &&
      itemsFor(BurnoutScale.studies).length == 7 &&
      itemsFor(BurnoutScale.classmates).length == 6 &&
      itemsFor(BurnoutScale.teachers).length == 6;

  /// Deliberately says nothing about the items themselves.
  @override
  String toString() =>
      'BurnoutQuestionnaire(v$instrumentVersion, $language, '
      '${items.length} items, verified: $wordingVerified)';
}
