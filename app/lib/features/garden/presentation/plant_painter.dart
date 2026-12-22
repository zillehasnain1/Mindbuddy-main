import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/mood.dart';

const Color _stem = Color(0xFF3E9A73);
const Color _leaf = Color(0xFF57B78C);

/// One plant in the mood garden (spec §7.10).
///
/// Each mood has its own flower and all five are drawn with the same care: a
/// stressed day grows something as lovely as a great one. None of them wilts.
class PlantPainter extends CustomPainter {
  const PlantPainter({
    required this.mood,
    required this.colors,
    required this.seed,
  });

  final Mood mood;
  final MoodColors colors;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    final w = size.width;
    final h = size.height;
    final unit = math.min(w, h * 0.72);

    final height = h * (0.52 + random.nextDouble() * 0.16);
    final lean = (random.nextDouble() - 0.5) * w * 0.16;
    final foot = Offset(w / 2, h);
    final head = Offset(w / 2 + lean, h - height);

    final stem = Path()
      ..moveTo(foot.dx, foot.dy)
      ..quadraticBezierTo(foot.dx, h - height * 0.55, head.dx, head.dy);
    canvas.drawPath(
      stem,
      Paint()
        ..color = _stem
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = unit * 0.07,
    );
    _leafAt(canvas, Offset(foot.dx, h - height * 0.32), unit * 0.26, -0.55);
    _leafAt(
      canvas,
      Offset(foot.dx, h - height * 0.46),
      unit * 0.24,
      math.pi + 0.55,
    );

    switch (mood) {
      case Mood.great:
        _daisy(canvas, head, unit, petals: 10, length: 0.30, width: 0.15);
      case Mood.calm:
        _daisy(canvas, head, unit, petals: 6, length: 0.27, width: 0.25);
      case Mood.meh:
        _spike(canvas, head, unit);
      case Mood.low:
        _cluster(canvas, head, unit);
      case Mood.stressed:
        _tulip(canvas, head, unit);
    }
  }

  void _leafAt(Canvas canvas, Offset at, double length, double angle) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(angle);
    final path = Path()
      ..quadraticBezierTo(length * 0.5, -length * 0.38, length, 0)
      ..quadraticBezierTo(length * 0.5, length * 0.38, 0, 0);
    canvas
      ..drawPath(path, Paint()..color = _leaf)
      ..restore();
  }

  void _daisy(
    Canvas canvas,
    Offset at,
    double unit, {
    required int petals,
    required double length,
    required double width,
  }) {
    final petal = Paint()..color = colors.body;
    canvas
      ..save()
      ..translate(at.dx, at.dy);
    for (var i = 0; i < petals; i++) {
      canvas
        ..drawOval(
          Rect.fromCenter(
            center: Offset(0, -unit * (length * 0.62)),
            width: unit * width,
            height: unit * length,
          ),
          petal,
        )
        ..rotate(2 * math.pi / petals);
    }
    canvas
      ..drawCircle(Offset.zero, unit * 0.12, Paint()..color = colors.deep)
      ..drawCircle(Offset.zero, unit * 0.06, Paint()..color = colors.cheek)
      ..restore();
  }

  /// A lavender spike.
  void _spike(Canvas canvas, Offset at, double unit) {
    for (var row = 0; row < 5; row++) {
      final y = at.dy + unit * (0.26 - row * 0.12);
      final spread = unit * (0.15 - row * 0.02);
      final radius = unit * (0.095 - row * 0.009);
      final paint = Paint()..color = row.isEven ? colors.body : colors.deep;
      canvas
        ..drawCircle(Offset(at.dx - spread, y), radius, paint)
        ..drawCircle(Offset(at.dx + spread, y), radius, paint)
        ..drawCircle(
          Offset(at.dx, y - unit * 0.04),
          radius,
          Paint()..color = colors.body,
        );
    }
  }

  /// A round hydrangea head.
  void _cluster(Canvas canvas, Offset at, double unit) {
    canvas.drawCircle(at, unit * 0.27, Paint()..color = colors.deep);
    final floret = Paint()..color = colors.body;
    final eye = Paint()..color = colors.tint;
    for (var i = 0; i < 9; i++) {
      final ring = i < 6;
      final angle = ring ? i * math.pi / 3 : i * 2 * math.pi / 3 + 0.5;
      final distance = unit * (ring ? 0.22 : 0.09);
      final centre =
          at + Offset(math.cos(angle) * distance, math.sin(angle) * distance);
      canvas
        ..drawCircle(centre, unit * 0.105, floret)
        ..drawCircle(centre, unit * 0.03, eye);
    }
  }

  void _tulip(Canvas canvas, Offset at, double unit) {
    final w = unit * 0.23;
    final h = unit * 0.42;
    final cup = Path()
      ..moveTo(at.dx - w, at.dy - h * 0.62)
      ..lineTo(at.dx - w * 0.42, at.dy - h * 0.28)
      ..lineTo(at.dx, at.dy - h * 0.78)
      ..lineTo(at.dx + w * 0.42, at.dy - h * 0.28)
      ..lineTo(at.dx + w, at.dy - h * 0.62)
      ..quadraticBezierTo(
        at.dx + w * 1.15,
        at.dy + h * 0.38,
        at.dx,
        at.dy + h * 0.4,
      )
      ..quadraticBezierTo(
        at.dx - w * 1.15,
        at.dy + h * 0.38,
        at.dx - w,
        at.dy - h * 0.62,
      );
    final middle = Path()
      ..moveTo(at.dx, at.dy - h * 0.78)
      ..quadraticBezierTo(at.dx + w * 0.8, at.dy, at.dx, at.dy + h * 0.4)
      ..quadraticBezierTo(at.dx - w * 0.8, at.dy, at.dx, at.dy - h * 0.78);
    canvas
      ..drawPath(cup, Paint()..color = colors.body)
      ..drawPath(middle, Paint()..color = colors.deep);
  }

  @override
  bool shouldRepaint(PlantPainter old) =>
      old.mood != mood || old.seed != seed || old.colors != colors;
}

/// A plant at a given size. Decorative: whoever uses it says the mood in words.
class Plant extends StatelessWidget {
  const Plant({
    super.key,
    required this.mood,
    required this.colors,
    required this.seed,
    required this.size,
  });

  final Mood mood;
  final MoodColors colors;
  final int seed;
  final Size size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: size,
      painter: PlantPainter(mood: mood, colors: colors, seed: seed),
    ),
  );
}
