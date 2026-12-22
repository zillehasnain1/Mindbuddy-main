import 'dart:math' as math;
import 'dart:ui' show Offset, Path, Rect;

import '../../core/theme/mood.dart';

/// Buddy's geometry, in the design's 200×200 viewBox (spec §4).
///
/// Everything here is expressed in those coordinates and scaled once by the
/// painter, so the character is resolution-independent and the numbers can be
/// read straight off the design.
///
/// **When `design/screens/Buddy.dc.html` arrives, this is the only file that
/// changes.** The painter, the animation and the widget all work from
/// [BuddyPose], so replacing these constructions with the approved SVG paths
/// does not touch anything else.
abstract final class BuddyViewBox {
  static const double size = 200;

  /// The point the sprout's leaves rotate about (spec §4).
  static const Offset leafPivot = Offset(100, 50);

  /// The body's bounding box, before the breathing squash is applied.
  static const Rect body = Rect.fromLTWH(32, 58, 136, 124);
}

/// The leaf angle for each mood, in degrees (spec §4).
///
/// This is the single most expressive thing about the character: upright and
/// open when things are good, drooping heavily when they are not, and flicked
/// sharply back when stressed.
const Map<Mood, double> leafAngleDegrees = {
  Mood.great: 0,
  Mood.calm: -8,
  Mood.meh: 22,
  Mood.low: 68,
  Mood.stressed: -32,
};

/// How each mood shapes the face.
///
/// Every value interpolates, so a mood change is one continuous movement rather
/// than a cut between two drawings.
class BuddyPose {
  const BuddyPose({
    required this.leafAngleDegrees,
    required this.mouthCurve,
    required this.mouthWidth,
    required this.mouthOpen,
    required this.eyeOpenness,
    required this.eyeSquint,
    required this.browAngle,
    required this.cheekOpacity,
  });

  /// Degrees, clockwise. 0 is upright.
  final double leafAngleDegrees;

  /// −1 is a full frown, 0 flat, 1 a full smile.
  final double mouthCurve;

  /// In viewBox units.
  final double mouthWidth;

  /// 0 is a line, 1 is a wide open mouth. Only `great` opens much.
  final double mouthOpen;

  /// 0 is shut, 1 is fully round. Driven down by the blink.
  final double eyeOpenness;

  /// 0 is round, 1 is flattened to a happy arc.
  final double eyeSquint;

  /// Degrees. Negative tilts the inner ends down, which reads as worried.
  final double browAngle;

  /// 0 hides the cheeks, 1 shows them fully.
  final double cheekOpacity;

  static const Map<Mood, BuddyPose> byMood = {
    Mood.great: BuddyPose(
      leafAngleDegrees: 0,
      mouthCurve: 1,
      mouthWidth: 46,
      mouthOpen: 0.55,
      eyeOpenness: 1,
      eyeSquint: 0.65,
      browAngle: 0,
      cheekOpacity: 1,
    ),
    Mood.calm: BuddyPose(
      leafAngleDegrees: -8,
      mouthCurve: 0.55,
      mouthWidth: 36,
      mouthOpen: 0,
      eyeOpenness: 0.55,
      eyeSquint: 0.85,
      browAngle: 0,
      cheekOpacity: 0.8,
    ),
    Mood.meh: BuddyPose(
      leafAngleDegrees: 22,
      mouthCurve: 0,
      mouthWidth: 30,
      mouthOpen: 0,
      eyeOpenness: 0.85,
      eyeSquint: 0,
      browAngle: 0,
      cheekOpacity: 0.45,
    ),
    Mood.low: BuddyPose(
      leafAngleDegrees: 68,
      mouthCurve: -0.6,
      mouthWidth: 30,
      mouthOpen: 0,
      eyeOpenness: 0.7,
      eyeSquint: 0,
      browAngle: -14,
      cheekOpacity: 0.35,
    ),
    Mood.stressed: BuddyPose(
      leafAngleDegrees: -32,
      mouthCurve: -0.35,
      mouthWidth: 38,
      mouthOpen: 0.3,
      eyeOpenness: 1,
      eyeSquint: 0,
      browAngle: -22,
      cheekOpacity: 0.6,
    ),
  };

  static BuddyPose of(Mood mood) => byMood[mood]!;

  BuddyPose lerpTo(BuddyPose other, double t) => BuddyPose(
    leafAngleDegrees: _lerp(leafAngleDegrees, other.leafAngleDegrees, t),
    mouthCurve: _lerp(mouthCurve, other.mouthCurve, t),
    mouthWidth: _lerp(mouthWidth, other.mouthWidth, t),
    mouthOpen: _lerp(mouthOpen, other.mouthOpen, t),
    eyeOpenness: _lerp(eyeOpenness, other.eyeOpenness, t),
    eyeSquint: _lerp(eyeSquint, other.eyeSquint, t),
    browAngle: _lerp(browAngle, other.browAngle, t),
    cheekOpacity: _lerp(cheekOpacity, other.cheekOpacity, t),
  );

  /// Applies a blink by closing the eyes, leaving everything else alone.
  BuddyPose withEyeOpenness(double value) => BuddyPose(
    leafAngleDegrees: leafAngleDegrees,
    mouthCurve: mouthCurve,
    mouthWidth: mouthWidth,
    mouthOpen: mouthOpen,
    eyeOpenness: value,
    eyeSquint: eyeSquint,
    browAngle: browAngle,
    cheekOpacity: cheekOpacity,
  );

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}

/// Builds the leaf-and-stem path for a given angle.
///
/// Two leaves and a stem, rotated together about [BuddyViewBox.leafPivot]. The
/// rotation is baked into the path rather than applied as a canvas transform so
/// the painter can draw the body, the leaves and the face in one pass without
/// saving and restoring state five times a frame.
Path buildSproutPath(double angleDegrees) {
  final radians = angleDegrees * math.pi / 180;
  const pivot = BuddyViewBox.leafPivot;

  Offset rotate(Offset p) {
    final dx = p.dx - pivot.dx;
    final dy = p.dy - pivot.dy;
    final cos = math.cos(radians);
    final sin = math.sin(radians);
    return Offset(
      pivot.dx + dx * cos - dy * sin,
      pivot.dy + dx * sin + dy * cos,
    );
  }

  final path = Path();

  // The stem, rising from the top of the head to the pivot and a little beyond.
  final stemBase = rotate(const Offset(100, 66));
  final stemTip = rotate(const Offset(100, 30));
  final stemControl = rotate(const Offset(103, 46));
  path
    ..moveTo(stemBase.dx, stemBase.dy)
    ..quadraticBezierTo(stemControl.dx, stemControl.dy, stemTip.dx, stemTip.dy);

  // Left leaf: a teardrop off the stem.
  final leftStart = rotate(const Offset(99, 44));
  final leftOuter = rotate(const Offset(62, 24));
  final leftTipA = rotate(const Offset(70, 8));
  final leftTipB = rotate(const Offset(96, 30));
  path
    ..moveTo(leftStart.dx, leftStart.dy)
    ..cubicTo(
      leftOuter.dx,
      leftOuter.dy,
      leftTipA.dx,
      leftTipA.dy,
      leftTipB.dx,
      leftTipB.dy,
    )
    ..close();

  // Right leaf: the mirror, slightly smaller so the character is not symmetric.
  final rightStart = rotate(const Offset(101, 40));
  final rightOuter = rotate(const Offset(134, 22));
  final rightTipA = rotate(const Offset(128, 6));
  final rightTipB = rotate(const Offset(104, 28));
  path
    ..moveTo(rightStart.dx, rightStart.dy)
    ..cubicTo(
      rightOuter.dx,
      rightOuter.dy,
      rightTipA.dx,
      rightTipA.dy,
      rightTipB.dx,
      rightTipB.dy,
    )
    ..close();

  return path;
}

/// The stem on its own, for stroking after the leaves are filled.
Path buildStemPath(double angleDegrees) {
  final radians = angleDegrees * math.pi / 180;
  const pivot = BuddyViewBox.leafPivot;

  Offset rotate(Offset p) {
    final dx = p.dx - pivot.dx;
    final dy = p.dy - pivot.dy;
    final cos = math.cos(radians);
    final sin = math.sin(radians);
    return Offset(
      pivot.dx + dx * cos - dy * sin,
      pivot.dy + dx * sin + dy * cos,
    );
  }

  final base = rotate(const Offset(100, 68));
  final control = rotate(const Offset(103, 48));
  final tip = rotate(const Offset(100, 32));

  return Path()
    ..moveTo(base.dx, base.dy)
    ..quadraticBezierTo(control.dx, control.dy, tip.dx, tip.dy);
}
