import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/late_night.dart';
import '../../../core/theme/tokens.dart';
import '../domain/stretch_pose.dart';

/// Moves gently between sitting still and [pose]. With reduced motion it simply
/// shows the pose.
class StretchFigure extends StatefulWidget {
  const StretchFigure({super.key, required this.pose, this.size = 220});

  final StretchPose pose;
  final double size;

  @override
  State<StretchFigure> createState() => _StretchFigureState();
}

class _StretchFigureState extends State<StretchFigure>
    with SingleTickerProviderStateMixin {
  late final AnimationController _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _move.duration = Duration(
      milliseconds: LateNightScope.of(context) ? 4000 : 2600,
    );
    if (context.reduceMotion) {
      _move
        ..stop()
        ..value = 1;
    } else {
      _move.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // The step is always described in words below the picture.
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _move,
        builder: (context, _) => CustomPaint(
          size: Size.square(widget.size),
          painter: _FigurePainter(
            pose: StretchPose.rest.lerpTo(
              widget.pose,
              Curves.easeInOut.transform(_move.value),
            ),
            colors: colors.mood(Mood.calm),
            chair: colors.track,
          ),
        ),
      ),
    );
  }
}

class _FigurePainter extends CustomPainter {
  const _FigurePainter({
    required this.pose,
    required this.colors,
    required this.chair,
  });

  final StretchPose pose;
  final MoodColors colors;
  final Color chair;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    Offset at(Offset p) => p * s;

    Paint limb(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = s * width;

    final seat = Paint()..color = chair;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(s * 0.30, s * 0.40, s * 0.40, s * 0.34),
          Radius.circular(s * 0.07),
        ),
        seat,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(s * 0.26, s * 0.68, s * 0.48, s * 0.08),
          Radius.circular(s * 0.04),
        ),
        seat,
      );

    // Legs do not move.
    final legs = limb(colors.deep, 0.075);
    for (final x in const [0.41, 0.59]) {
      final outward = x < 0.5 ? -0.03 : 0.03;
      canvas.drawPath(
        Path()
          ..moveTo(s * x, s * 0.68)
          ..lineTo(s * (x + outward), s * 0.76)
          ..lineTo(s * (x + outward), s * 0.93),
        legs,
      );
    }

    // The body.
    final left = at(pose.leftShoulder);
    final right = at(pose.rightShoulder);
    final body = Path()
      ..moveTo(left.dx, left.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(s * 0.60, s * 0.68)
      ..lineTo(s * 0.40, s * 0.68)
      ..close();
    canvas
      ..drawPath(body, Paint()..color = colors.body)
      ..drawPath(body, limb(colors.body, 0.075));

    final neck = Offset.lerp(left, right, 0.5)!;
    final head = at(pose.head);
    canvas.drawLine(neck, head, limb(colors.body, 0.07));

    // The head, with Buddy's leaf.
    canvas
      ..save()
      ..translate(head.dx, head.dy)
      ..rotate(pose.tilt);
    final leaf = Path()
      ..moveTo(0, -s * 0.10)
      ..quadraticBezierTo(s * 0.02, -s * 0.18, s * 0.10, -s * 0.18)
      ..quadraticBezierTo(s * 0.09, -s * 0.10, 0, -s * 0.10);
    canvas
      ..drawPath(leaf, Paint()..color = colors.deep)
      ..drawCircle(Offset.zero, s * 0.105, Paint()..color = colors.body);
    final face = limb(AppColors.light.ink, 0.012);
    canvas
      ..drawArc(
        Rect.fromCircle(
          center: Offset(-s * 0.04, -s * 0.005),
          radius: s * 0.018,
        ),
        0.2,
        2.7,
        false,
        face,
      )
      ..drawArc(
        Rect.fromCircle(
          center: Offset(s * 0.04, -s * 0.005),
          radius: s * 0.018,
        ),
        0.2,
        2.7,
        false,
        face,
      )
      ..drawArc(
        Rect.fromCircle(center: Offset(0, s * 0.025), radius: s * 0.028),
        0.4,
        2.3,
        false,
        face,
      )
      ..drawCircle(
        Offset(-s * 0.068, s * 0.03),
        s * 0.014,
        Paint()..color = colors.cheek,
      )
      ..drawCircle(
        Offset(s * 0.068, s * 0.03),
        s * 0.014,
        Paint()..color = colors.cheek,
      )
      ..restore();

    // Arms last, so a hand can pass in front.
    final arm = limb(colors.deep, 0.06);
    canvas
      ..drawPath(
        Path()
          ..moveTo(left.dx, left.dy)
          ..lineTo(at(pose.leftElbow).dx, at(pose.leftElbow).dy)
          ..lineTo(at(pose.leftHand).dx, at(pose.leftHand).dy),
        arm,
      )
      ..drawPath(
        Path()
          ..moveTo(right.dx, right.dy)
          ..lineTo(at(pose.rightElbow).dx, at(pose.rightElbow).dy)
          ..lineTo(at(pose.rightHand).dx, at(pose.rightHand).dy),
        arm,
      );
  }

  @override
  bool shouldRepaint(_FigurePainter old) => true;
}
