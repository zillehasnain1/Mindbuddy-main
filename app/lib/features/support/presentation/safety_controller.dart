import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logging.dart';
import '../data/safety_repository.dart';
import '../domain/safety.dart';

/// The result of running layer 1 over something the user wrote **on this
/// phone** — a mood note or a journal entry (spec §8).
///
/// Nothing is sent anywhere for these: layer 2 lives in the Worker and only
/// chat messages go there. A match shows a gentle Support card and changes
/// nothing else. The note still saves, and the user is never stopped from
/// writing.
class NoteSafetyController extends Notifier<SafetyOutcome?> {
  @override
  SafetyOutcome? build() => null;

  /// Checks [text] and keeps the result so a card can be shown beside whatever
  /// the user was doing.
  Future<SafetyOutcome> check(String? text) async {
    if (text == null || text.trim().isEmpty) {
      state = null;
      return SafetyOutcome.clear;
    }

    try {
      final layer = await ref.read(phraseLayerProvider.future);
      final outcome = layer.check(text);
      // A clear result clears the card; a match keeps it until dismissed.
      state = outcome.showSupport ? outcome : null;
      return outcome;
    } on Object catch (_) {
      // The list could not be loaded. That is not proof of safety (spec §8),
      // so the card is shown anyway.
      Log.failure('safety.note', 'layer1_unavailable');
      state = SafetyOutcome.notChecked;
      return SafetyOutcome.notChecked;
    }
  }

  /// The user has read the card and put it away. Their choice, not the app's.
  void dismiss() => state = null;
}

final noteSafetyControllerProvider =
    NotifierProvider<NoteSafetyController, SafetyOutcome?>(
      NoteSafetyController.new,
    );
