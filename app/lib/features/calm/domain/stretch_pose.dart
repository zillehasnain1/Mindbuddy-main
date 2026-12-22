import 'dart:ui' show Offset, lerpDouble;

/// Where a sitting figure's joints are, on a 1 by 1 square with y down.
///
/// The desk stretches (spec §7.7, "eight illustrated steps") are drawn from
/// these numbers rather than from pictures, so they follow the theme, need no
/// licence and cost nothing to bundle.
class StretchPose {
  const StretchPose({
    this.head = const Offset(0.50, 0.20),
    this.tilt = 0,
    this.leftShoulder = const Offset(0.40, 0.36),
    this.rightShoulder = const Offset(0.60, 0.36),
    this.leftElbow = const Offset(0.33, 0.50),
    this.rightElbow = const Offset(0.67, 0.50),
    this.leftHand = const Offset(0.38, 0.63),
    this.rightHand = const Offset(0.62, 0.63),
  });

  final Offset head;

  /// Radians, clockwise.
  final double tilt;
  final Offset leftShoulder;
  final Offset rightShoulder;
  final Offset leftElbow;
  final Offset rightElbow;
  final Offset leftHand;
  final Offset rightHand;

  /// Sitting upright, hands in the lap.
  static const rest = StretchPose();

  static const neckTilt = StretchPose(head: Offset(0.56, 0.215), tilt: 0.45);

  static const shoulderRoll = StretchPose(
    leftShoulder: Offset(0.39, 0.29),
    rightShoulder: Offset(0.61, 0.29),
    leftElbow: Offset(0.31, 0.45),
    rightElbow: Offset(0.69, 0.45),
  );

  static const overheadReach = StretchPose(
    head: Offset(0.50, 0.23),
    leftShoulder: Offset(0.40, 0.33),
    rightShoulder: Offset(0.60, 0.33),
    leftElbow: Offset(0.34, 0.16),
    rightElbow: Offset(0.66, 0.16),
    leftHand: Offset(0.48, 0.03),
    rightHand: Offset(0.52, 0.03),
  );

  static const sideBend = StretchPose(
    head: Offset(0.60, 0.23),
    tilt: 0.35,
    leftShoulder: Offset(0.45, 0.34),
    rightShoulder: Offset(0.64, 0.40),
    leftElbow: Offset(0.50, 0.13),
    rightElbow: Offset(0.74, 0.54),
    leftHand: Offset(0.72, 0.08),
    rightHand: Offset(0.70, 0.68),
  );

  static const twist = StretchPose(
    head: Offset(0.53, 0.20),
    tilt: 0.1,
    leftShoulder: Offset(0.44, 0.37),
    rightShoulder: Offset(0.59, 0.35),
    leftElbow: Offset(0.54, 0.51),
    rightElbow: Offset(0.73, 0.48),
    leftHand: Offset(0.68, 0.62),
    rightHand: Offset(0.76, 0.62),
  );

  static const chestOpen = StretchPose(
    head: Offset(0.50, 0.185),
    leftShoulder: Offset(0.37, 0.35),
    rightShoulder: Offset(0.63, 0.35),
    leftElbow: Offset(0.22, 0.24),
    rightElbow: Offset(0.78, 0.24),
    leftHand: Offset(0.41, 0.20),
    rightHand: Offset(0.59, 0.20),
  );

  static const wrist = StretchPose(
    leftElbow: Offset(0.24, 0.37),
    leftHand: Offset(0.10, 0.36),
    rightElbow: Offset(0.42, 0.50),
    rightHand: Offset(0.15, 0.41),
  );

  static const forwardFold = StretchPose(
    head: Offset(0.50, 0.60),
    leftShoulder: Offset(0.40, 0.55),
    rightShoulder: Offset(0.60, 0.55),
    leftElbow: Offset(0.34, 0.70),
    rightElbow: Offset(0.66, 0.70),
    leftHand: Offset(0.37, 0.88),
    rightHand: Offset(0.63, 0.88),
  );

  StretchPose lerpTo(StretchPose to, double t) => StretchPose(
    head: Offset.lerp(head, to.head, t)!,
    tilt: lerpDouble(tilt, to.tilt, t)!,
    leftShoulder: Offset.lerp(leftShoulder, to.leftShoulder, t)!,
    rightShoulder: Offset.lerp(rightShoulder, to.rightShoulder, t)!,
    leftElbow: Offset.lerp(leftElbow, to.leftElbow, t)!,
    rightElbow: Offset.lerp(rightElbow, to.rightElbow, t)!,
    leftHand: Offset.lerp(leftHand, to.leftHand, t)!,
    rightHand: Offset.lerp(rightHand, to.rightHand, t)!,
  );
}
