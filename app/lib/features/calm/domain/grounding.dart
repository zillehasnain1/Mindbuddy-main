/// The five senses grounding exercise (spec §7.7).
///
/// One step per screen, five steps, counting down 5-4-3-2-1. Nothing is typed
/// in and nothing is stored: the point is to look around the room, not to fill
/// in a form. Only that the exercise was completed is recorded, in the shape
/// spec §11 allows.
class GroundingStep {
  const GroundingStep({
    required this.id,
    required this.sense,
    required this.count,
  });

  final String id;

  /// `see`, `feel`, `hear`, `smell`, `taste` — the key the wording is looked
  /// up by.
  final String sense;

  /// 5, 4, 3, 2, 1.
  final int count;

  static const steps = [
    GroundingStep(id: 'see', sense: 'see', count: 5),
    GroundingStep(id: 'feel', sense: 'feel', count: 4),
    GroundingStep(id: 'hear', sense: 'hear', count: 3),
    GroundingStep(id: 'smell', sense: 'smell', count: 2),
    GroundingStep(id: 'taste', sense: 'taste', count: 1),
  ];
}
