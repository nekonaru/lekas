import 'package:flutter/material.dart';

/// A compact circular progress with an optional value label in the middle.
/// Used by report cards, GPA projection and weekly goals so every ratio in
/// the app reads the same way.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 64,
    this.strokeWidth = 8,
    this.center,
    this.color,
  });

  /// 0..1, saturated internally.
  final double value;

  final double size;
  final double strokeWidth;

  /// Optional short text, for example "87" or "80%".
  final String? center;

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final progress = value.clamp(0.0, 1.0);
    final ring = color ?? colors.primary;
    return Semantics(
      value: '${(progress * 100).round()}%',
      label: 'Progress',
      readOnly: true,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // A faint halo behind the ring lifts it off the surface.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      ring.withValues(alpha: 0.14),
                      ring.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: strokeWidth,
                color: ring,
                backgroundColor: colors.surfaceContainerHigh,
                strokeCap: StrokeCap.round,
              ),
            ),
            if (center != null)
              FittedBox(
                child: Text(
                  center!,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onSurface,
                        letterSpacing: -0.2,
                      ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
