import 'package:flutter/material.dart';

import '../design_tokens.dart';
import 'progress_ring.dart';

/// A [ProgressRing] whose value tweens from zero to the target on first
/// paint. The sweep is finite, so `pumpAndSettle` still finishes, and it is
/// skipped entirely under reduced motion.
class AnimatedProgressRing extends StatelessWidget {
  const AnimatedProgressRing({
    super.key,
    required this.value,
    this.size = 64,
    this.strokeWidth = 8,
    this.center,
    this.color,
  });

  final double value;
  final double size;
  final double strokeWidth;
  final String? center;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0);
    if (MediaQuery.disableAnimationsOf(context)) {
      return ProgressRing(
        value: target,
        size: size,
        strokeWidth: strokeWidth,
        center: center,
        color: color,
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: AppMotionSpec.normal,
      curve: AppMotionSpec.ease,
      builder: (context, animated, child) => ProgressRing(
        value: animated,
        size: size,
        strokeWidth: strokeWidth,
        center: center,
        color: color,
      ),
    );
  }
}

/// The linear twin for report cards and goal rows.
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0);
    if (MediaQuery.disableAnimationsOf(context)) {
      return LinearProgressIndicator(value: target);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: AppMotionSpec.normal,
      curve: AppMotionSpec.ease,
      builder: (context, animated, _) => LinearProgressIndicator(value: animated),
    );
  }
}
