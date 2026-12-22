import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/late_night.dart';
import '../../core/theme/tokens.dart';
import 'buddy_geometry.dart';
import 'buddy_painter.dart';

export 'buddy_geometry.dart' show BuddyPose, leafAngleDegrees;

/// Buddy, the sprout (spec §4).
///
/// `Buddy(mood: …, size: …, animate: …)`. Colours, mouth, eyes, brows and the
/// leaf angle all interpolate between moods, so a change is one continuous
/// movement.
///
/// Decorative by default: screen readers skip it, because the mood it shows is
/// always stated in words nearby. Pass [semanticLabel] on the rare screen where
/// Buddy is the only thing carrying the information.
///
/// When the platform asks for reduced motion, the bob, the breath and the
/// squish all stop and the mood change becomes a cross-fade (spec §4).
class Buddy extends StatefulWidget {
  const Buddy({
    super.key,
    required this.mood,
    this.size = 160,
    this.animate = true,
    this.onHaloBackground = false,
    this.semanticLabel,
    this.onTap,
  });

  final Mood mood;
  final double size;

  /// Turns the idle bob, the breath and the blink on. A tap still squishes.
  final bool animate;

  /// Put a white disc at 60% opacity behind Buddy, for a background of his own
  /// body colour — as Home does (spec §4).
  final bool onHaloBackground;

  /// Only when Buddy carries meaning no nearby text already carries.
  final String? semanticLabel;

  /// Called after the squish. Buddy is not a button unless this is set.
  final VoidCallback? onTap;

  @override
  State<Buddy> createState() => _BuddyState();
}

class _BuddyState extends State<Buddy> with TickerProviderStateMixin {
  /// Drives the bob and the breath together: one slow cycle, 3.2 s (spec §4).
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: AppMotion.buddyBob,
  );

  /// Closes and reopens the eyes.
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
  );

  /// The squash from a tap.
  late final AnimationController _squish = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  /// Carries the mood change, so colours and the face move together.
  late final AnimationController _moodChange = AnimationController(
    vsync: this,
    duration: AppMotion.moodChange,
    value: 1,
  );

  late Mood _from = widget.mood;
  late Mood _to = widget.mood;

  Timer? _blinkTimer;
  final math.Random _random = math.Random();

  /// Whether reduced motion was on at the last build. It comes from
  /// MediaQuery, so it can only be read once dependencies are available.
  bool _reduceMotion = false;

  /// Between midnight and five he moves half as far and half as fast
  /// (spec §7.14: "softer animation").
  bool _lateNight = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final lateNight = LateNightScope.of(context);
    if (lateNight != _lateNight) {
      _lateNight = lateNight;
      _idle
        ..stop()
        ..duration = lateNight ? AppMotion.buddyBob * 2 : AppMotion.buddyBob;
    }
    _syncIdleAnimations();
  }

  @override
  void didUpdateWidget(Buddy oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.mood != oldWidget.mood) {
      // Start the new transition from wherever the last one had reached, so
      // two quick changes do not snap.
      _from = _currentPoseMood();
      _to = widget.mood;
      if (_reduceMotion) {
        // Reduced motion gets a cross-fade instead of a movement (spec §4), so
        // the destination pose is adopted at once.
        _moodChange.value = 1;
      } else {
        _moodChange
          ..value = 0
          ..animateTo(1, curve: AppMotion.moodChangeCurve);
      }
    }

    if (widget.animate != oldWidget.animate) {
      _syncIdleAnimations();
    }
  }

  /// Starts or stops the bob, the breath and the blink.
  ///
  /// With reduced motion the tickers are **stopped**, not merely ignored by the
  /// painter. A repeating controller keeps asking for a frame for ever, which
  /// costs battery for an animation nobody sees — and makes `pumpAndSettle`
  /// never return, which is how this was caught.
  void _syncIdleAnimations() {
    final shouldAnimate = widget.animate && !_reduceMotion;

    if (shouldAnimate) {
      if (!_idle.isAnimating) _idle.repeat(reverse: true);
      _blinkTimer ??= _makeBlinkTimer();
      return;
    }

    _idle.stop();
    _idle.value = 0;
    _blinkTimer?.cancel();
    _blinkTimer = null;
    _blink.value = 0;
  }

  /// The mood the current drawing is closest to, used as the start of the next
  /// transition.
  Mood _currentPoseMood() => _moodChange.value >= 0.5 ? _to : _from;

  /// A blink every 4 to 7 seconds (spec §4).
  Timer _makeBlinkTimer() {
    final span =
        AppMotion.blinkMax.inMilliseconds - AppMotion.blinkMin.inMilliseconds;
    final delay = Duration(
      milliseconds:
          AppMotion.blinkMin.inMilliseconds + _random.nextInt(span + 1),
    );

    return Timer(delay, () {
      if (!mounted) return;
      _blinkTimer = null;
      unawaited(
        _blink.forward(from: 0).then((_) {
          if (!mounted) return;
          _blink.reverse();
          if (widget.animate && !_reduceMotion) {
            _blinkTimer = _makeBlinkTimer();
          }
        }),
      );
    });
  }

  Future<void> _handleTap() async {
    // The haptic is fired, not awaited: waiting on a platform channel before
    // starting the squish would delay the visible response to a tap by however
    // long the platform takes to answer.
    unawaited(HapticFeedback.lightImpact());

    if (_reduceMotion) {
      widget.onTap?.call();
      return;
    }

    await _squish.forward(from: 0);
    if (!mounted) return;
    _squish.reverse();
    widget.onTap?.call();
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _idle.dispose();
    _blink.dispose();
    _squish.dispose();
    _moodChange.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = _reduceMotion;
    final appColors = context.colors;

    final child = AnimatedBuilder(
      animation: Listenable.merge([_idle, _blink, _squish, _moodChange]),
      builder: (context, _) {
        final t = reduceMotion ? 1.0 : _moodChange.value;

        final pose = BuddyPose.of(_from).lerpTo(BuddyPose.of(_to), t);
        final colors = appColors.mood(_from).lerpTo(appColors.mood(_to), t);

        // The blink multiplies whatever openness the pose asked for, so a
        // squinting calm Buddy still blinks believably.
        final blinked = reduceMotion
            ? pose
            : pose.withEyeOpenness(pose.eyeOpenness * (1 - _blink.value));

        // One cycle drives both the bob and the breath: the body rises and
        // widens together, which looks like breathing rather than bouncing.
        final cycle = reduceMotion
            ? 0.0
            : math.sin(_idle.value * math.pi * 2) * (_lateNight ? 0.5 : 1);
        final bob = reduceMotion ? 0.0 : cycle * AppMotion.buddyBobDistance / 2;

        final squishCurve = Curves.easeOutBack.transform(
          _squish.value.clamp(0.0, 1.0),
        );

        return Transform.translate(
          offset: Offset(0, bob),
          child: CustomPaint(
            size: Size.square(widget.size),
            painter: BuddyPainter(
              pose: blinked,
              colors: colors,
              ink: AppColors.light.ink,
              breath: cycle,
              squish: reduceMotion ? 0 : squishCurve,
              haloColor: widget.onHaloBackground
                  ? const Color(0xFFFFFFFF).withValues(alpha: 0.6)
                  : null,
            ),
          ),
        );
      },
    );

    final sized = SizedBox.square(dimension: widget.size, child: child);

    final interactive = widget.onTap == null
        ? sized
        : GestureDetector(
            onTap: _handleTap,
            behavior: HitTestBehavior.opaque,
            child: sized,
          );

    if (widget.semanticLabel == null) {
      // Decorative: the mood is always written out beside him.
      return ExcludeSemantics(child: interactive);
    }

    return Semantics(
      label: widget.semanticLabel,
      image: true,
      button: widget.onTap != null,
      onTap: widget.onTap == null ? null : _handleTap,
      excludeSemantics: true,
      child: interactive,
    );
  }
}
