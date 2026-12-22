import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/mood.dart';
import 'buddy_geometry.dart';

/// Draws Buddy.
///
/// Soft Pop has no outlines and no drop shadows (spec §4), so every shape here
/// is a flat fill. Depth comes from the darker [MoodColors.deep] used for the
/// features and the leaf undersides.
class BuddyPainter extends CustomPainter {
  const BuddyPainter({
    required this.pose,
    required this.colors,
    required this.ink,
    this.breath = 0,
    this.squish = 0,
    this.haloColor,
  });

  /// The pose to draw, already interpolated between moods and already carrying
  /// any blink.
  final BuddyPose pose;

  /// The mood palette, already interpolated.
  final MoodColors colors;

  /// The colour of the eyes and mouth.
  final Color ink;

  /// −1 to 1, the slow breathing cycle. Widens and flattens the body slightly.
  final double breath;

  /// 0 to 1, the squash from a tap.
  final double squish;

  /// When set, a disc is drawn behind Buddy in this colour.
  ///
  /// Home puts Buddy on a background of his own body colour, where he would
  /// otherwise vanish; the design solves that with a white disc at 60% opacity
  /// behind him (spec §4).
  final Color? haloColor;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / BuddyViewBox.size;
    canvas.save();
    canvas.translate(
      (size.width - BuddyViewBox.size * scale) / 2,
      (size.height - BuddyViewBox.size * scale) / 2,
    );
    canvas.scale(scale);

    if (haloColor != null) {
      canvas.drawCircle(
        const Offset(100, 112),
        86,
        Paint()..color = haloColor!,
      );
    }

    _paintSprout(canvas);
    _paintBody(canvas);
    _paintFace(canvas);

    canvas.restore();
  }

  void _paintSprout(Canvas canvas) {
    final sprout = buildSproutPath(pose.leafAngleDegrees);
    canvas.drawPath(sprout, Paint()..color = colors.deep);

    canvas.drawPath(
      buildStemPath(pose.leafAngleDegrees),
      Paint()
        ..color = colors.deep
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );
  }

  /// The body: a rounded blob that widens as it squashes, so it reads as soft
  /// rather than as a scaling image.
  void _paintBody(Canvas canvas) {
    const base = BuddyViewBox.body;

    // Breathing is a few units in and out. A tap squashes harder and wider,
    // conserving rough area so the shape stays believable.
    final breathY = breath * 2.5;
    final squishY = squish * 10;
    final grow = breathY * 0.4 + squishY * 0.6;

    final rect = Rect.fromLTRB(
      base.left - grow,
      base.top + breathY + squishY,
      base.right + grow,
      base.bottom + breathY * 0.2,
    );

    canvas.drawRRect(
      RRect.fromRectAndCorners(
        rect,
        topLeft: Radius.elliptical(rect.width * 0.5, rect.height * 0.52),
        topRight: Radius.elliptical(rect.width * 0.5, rect.height * 0.52),
        bottomLeft: Radius.elliptical(rect.width * 0.42, rect.height * 0.40),
        bottomRight: Radius.elliptical(rect.width * 0.42, rect.height * 0.40),
      ),
      Paint()..color = colors.body,
    );
  }

  void _paintFace(Canvas canvas) {
    final drop = breath * 2.5 + squish * 10 * 0.7;

    _paintCheeks(canvas, drop);
    _paintEyes(canvas, drop);
    _paintBrows(canvas, drop);
    _paintMouth(canvas, drop);
  }

  void _paintCheeks(Canvas canvas, double drop) {
    if (pose.cheekOpacity <= 0.01) return;

    // The cheeks are a deliberately different hue from the body, so the five
    // faces stay distinguishable to someone who cannot separate the body
    // colours (spec §4).
    final paint = Paint()
      ..color = colors.cheek.withValues(alpha: pose.cheekOpacity * 0.85);

    for (final dx in [-34.0, 34.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(100 + dx, 128 + drop),
          width: 26,
          height: 17,
        ),
        paint,
      );
    }
  }

  void _paintEyes(Canvas canvas, double drop) {
    final paint = Paint()..color = ink;
    const eyeDx = 26.0;
    const eyeY = 108.0;
    const fullRadius = 11.0;

    for (final dx in [-eyeDx, eyeDx]) {
      final center = Offset(100 + dx, eyeY + drop);

      if (pose.eyeOpenness < 0.08) {
        // Shut: a short line, not a flat ellipse, which reads better at small
        // sizes.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: center,
              width: fullRadius * 1.9,
              height: 3.4,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
        continue;
      }

      if (pose.eyeSquint > 0.05) {
        // A happy arc: the eye becomes a curve rather than a shrinking dot.
        const width = fullRadius * 2.1;
        final lift = fullRadius * 0.9 * pose.eyeSquint;
        final path = Path()
          ..moveTo(center.dx - width / 2, center.dy + lift * 0.35)
          ..quadraticBezierTo(
            center.dx,
            center.dy - lift,
            center.dx + width / 2,
            center.dy + lift * 0.35,
          );
        canvas.drawPath(
          path,
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5.5 * pose.eyeOpenness.clamp(0.4, 1.0)
            ..strokeCap = StrokeCap.round,
        );
        continue;
      }

      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: fullRadius * 2,
          height: fullRadius * 2 * pose.eyeOpenness,
        ),
        paint,
      );
    }
  }

  void _paintBrows(Canvas canvas, double drop) {
    if (pose.browAngle.abs() < 0.5) return;

    // A small tilt above the eyes. This is what makes `low` read as sad rather
    // than merely sleepy, and `stressed` as tense rather than surprised.
    final radians = pose.browAngle * math.pi / 180;
    final paint = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    for (final side in [-1.0, 1.0]) {
      final center = Offset(100 + side * 26, 90 + drop);
      const half = 10.0;
      final dy = math.tan(radians) * half * side;
      canvas.drawLine(
        Offset(center.dx - half * side, center.dy - dy),
        Offset(center.dx + half * side, center.dy + dy),
        paint,
      );
    }
  }

  void _paintMouth(Canvas canvas, double drop) {
    final center = Offset(100, 140 + drop);
    final half = pose.mouthWidth / 2;
    final depth = pose.mouthCurve * 13;

    if (pose.mouthOpen > 0.05) {
      // An open mouth: a filled shape with a flat top and a curved bottom.
      final openHeight = 8 + pose.mouthOpen * 16;
      final path = Path()
        ..moveTo(center.dx - half, center.dy)
        ..quadraticBezierTo(
          center.dx,
          center.dy - depth * 0.3,
          center.dx + half,
          center.dy,
        )
        ..quadraticBezierTo(
          center.dx,
          center.dy + openHeight,
          center.dx - half,
          center.dy,
        )
        ..close();
      canvas.drawPath(path, Paint()..color = ink);
      return;
    }

    canvas.drawPath(
      Path()
        ..moveTo(center.dx - half, center.dy)
        ..quadraticBezierTo(
          center.dx,
          center.dy + depth,
          center.dx + half,
          center.dy,
        ),
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant BuddyPainter old) =>
      old.pose.leafAngleDegrees != pose.leafAngleDegrees ||
      old.pose.mouthCurve != pose.mouthCurve ||
      old.pose.mouthWidth != pose.mouthWidth ||
      old.pose.mouthOpen != pose.mouthOpen ||
      old.pose.eyeOpenness != pose.eyeOpenness ||
      old.pose.eyeSquint != pose.eyeSquint ||
      old.pose.browAngle != pose.browAngle ||
      old.pose.cheekOpacity != pose.cheekOpacity ||
      old.breath != breath ||
      old.squish != squish ||
      old.colors.body != colors.body ||
      old.colors.deep != colors.deep ||
      old.colors.cheek != colors.cheek ||
      old.ink != ink ||
      old.haloColor != haloColor;
}
