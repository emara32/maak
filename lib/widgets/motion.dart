import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Runs a repeating animation, and holds still when the phone asks for less
/// motion.
class Looping extends StatefulWidget {
  const Looping({
    super.key,
    required this.duration,
    required this.builder,
    this.still = 0,
  });

  final Duration duration;

  /// Receives the progress of the loop, from 0 to 1.
  final Widget Function(BuildContext context, double progress) builder;

  /// Progress shown when motion is off.
  final double still;

  @override
  State<Looping> createState() => _LoopingState();
}

class _LoopingState extends State<Looping>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.duration);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = widget.still;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => widget.builder(context, _controller.value),
    );
  }
}

/// Small circle that grows and fades behind a solid dot.
class LiveDot extends StatelessWidget {
  const LiveDot({super.key, this.color = AppColors.emerald, this.size = 14});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Looping(
        duration: const Duration(milliseconds: 1600),
        builder: (context, progress) {
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: size * (0.6 + 0.4 * progress),
                height: size * (0.6 + 0.4 * progress),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withAlpha((110 * (1 - progress)).round()),
                ),
              ),
              Container(
                width: size * 0.6,
                height: size * 0.6,
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Sound bars used by the voice assistant.
class Waveform extends StatelessWidget {
  const Waveform({
    super.key,
    required this.color,
    this.moving = true,
    this.flat = false,
  });

  final Color color;
  final bool moving;
  final bool flat;

  static const _heights = <double>[
    10, 18, 28, 20, 34, 24, 36, 26, 32, 20, 28, 16, 10, //
  ];

  @override
  Widget build(BuildContext context) {
    Widget bars(double progress) {
      return SizedBox(
        height: 38,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _heights.length; i++)
              Container(
                width: 5,
                height: flat
                    ? 6
                    : _heights[i] *
                        (moving
                            ? 0.65 +
                                0.35 *
                                    math.sin(
                                      2 * math.pi * (progress + i * 0.08),
                                    )
                            : 1),
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      );
    }

    if (!moving || flat) return bars(0);
    return Looping(
      duration: const Duration(milliseconds: 1100),
      builder: (context, progress) => bars(progress),
    );
  }
}

/// Scales its child in once, for success marks.
class PopIn extends StatelessWidget {
  const PopIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: still ? 1.0 : 0.6, end: 1.0),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: child,
    );
  }
}
