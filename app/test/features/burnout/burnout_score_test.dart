import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mindbuddy/features/burnout/data/burnout_repository.dart';
import 'package:mindbuddy/features/burnout/domain/burnout_questionnaire.dart';
import 'package:mindbuddy/features/burnout/domain/burnout_score.dart';

/// Burnout scoring (spec §9).
///
/// One of the two tests the owner kept on 22 December 2026. It exists because
/// the reversed item and the band boundaries are the two things in this app
/// that are silently wrong if they are wrong: a mis-scored screening still
/// looks like a result.
void main() {
  late BurnoutQuestionnaire questionnaire;

  setUp(() {
    // The real asset, so a broken edit to cbi_s.json fails here too.
    final raw = File('assets/content/cbi_s.json').readAsStringSync();
    questionnaire = parseQuestionnaire(
      jsonDecode(raw) as Map<String, dynamic>,
      language: 'en',
    );
  });

  Map<int, BurnoutAnswer> every(BurnoutAnswer answer) => {
    for (var number = 1; number <= 25; number++) number: answer,
  };

  test('the asset holds all 25 items in the four scales', () {
    expect(questionnaire.isComplete, isTrue);
    expect(questionnaire.itemsFor(BurnoutScale.studies), hasLength(7));
  });

  test('item 10 is the only reversed item', () {
    final reversed = questionnaire.items
        .where((item) => item.reversed)
        .map((item) => item.number)
        .toList();
    expect(reversed, [10]);
  });

  // The figures in spec §9's "test values" paragraph, which come from the
  // instrument's own arithmetic, not from this implementation.
  test('all Always scores Personal 100, Studies 85.7, overall 96', () {
    final result = scoreBurnout(
      questionnaire: questionnaire,
      answers: every(BurnoutAnswer.always),
    );

    expect(result.scale(BurnoutScale.personal).score, 100);
    expect(result.scale(BurnoutScale.studies).score, closeTo(85.71, 0.01));
    expect(result.scale(BurnoutScale.classmates).score, 100);
    expect(result.scale(BurnoutScale.teachers).score, 100);
    expect(result.overall, 96);
  });

  test('all Never scores Studies 14.3 and the rest 0, overall 4', () {
    final result = scoreBurnout(
      questionnaire: questionnaire,
      answers: every(BurnoutAnswer.never),
    );

    expect(result.scale(BurnoutScale.personal).score, 0);
    expect(result.scale(BurnoutScale.studies).score, closeTo(14.29, 0.01));
    expect(result.scale(BurnoutScale.classmates).score, 0);
    expect(result.scale(BurnoutScale.teachers).score, 0);
    expect(result.overall, 4);
  });

  test('the bands follow the spec, including exactly 100', () {
    expect(BurnoutBand.of(49.9), BurnoutBand.low);
    expect(BurnoutBand.of(50), BurnoutBand.moderate);
    expect(BurnoutBand.of(74.9), BurnoutBand.moderate);
    expect(BurnoutBand.of(75), BurnoutBand.high);
    expect(BurnoutBand.of(99.9), BurnoutBand.high);
    expect(BurnoutBand.of(100), BurnoutBand.severe);
  });

  test('a scale at 75 puts Find a person first, whatever the overall', () {
    // Teachers answered Always, everything else Never: the overall lands well
    // under 50, so only the per-scale rule can catch this.
    final answers = every(BurnoutAnswer.never);
    for (final item in questionnaire.itemsFor(BurnoutScale.teachers)) {
      answers[item.number] = BurnoutAnswer.always;
    }

    final result = scoreBurnout(questionnaire: questionnaire, answers: answers);

    expect(result.scale(BurnoutScale.teachers).score, 100);
    expect(result.overall, lessThan(50));
    expect(result.headline, BurnoutOverall.holdingUp);
    expect(result.personFirst, isTrue);
    expect(result.highest.scale, BurnoutScale.teachers);
  });

  test('an incomplete set is refused, not averaged over what is there', () {
    final answers = every(BurnoutAnswer.often)..remove(13);

    expect(
      () => scoreBurnout(questionnaire: questionnaire, answers: answers),
      throwsA(
        isA<IncompleteBurnoutAnswers>().having((e) => e.missing, 'missing', [
          13,
        ]),
      ),
    );
  });

  test('the draft wording is still marked unverified', () {
    // When the owner replaces the items with the published wording and sets
    // this to true, this expectation flips. Until then the app must keep
    // saying the questions are drafts (spec §9).
    expect(questionnaire.wordingVerified, isFalse);
  });
}
