import 'package:flutter/material.dart';

import '../design_tokens.dart';
import '../theme.dart';

/// A loading placeholder with one finite sheen sweep. Unlike an infinitely
/// looping shimmer this always settles, so a widget test can still call
/// `pumpAndSettle` on a screen showing its loading state. Reduced motion
/// turns it into a static tinted block.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width = double.infinity,
    this.height = 14,
    this.radius = AppRadius.small,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final base = colors.surfaceContainerHigh;
    if (MediaQuery.disableAnimationsOf(context)) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: -1, end: 1),
      duration: AppMotionSpec.slow,
      curve: AppMotionSpec.ease,
      builder: (context, value, child) {
        final sheen = Color.lerp(
          base,
          colors.surfaceContainerLowest,
          (value + 1) / 2 * 0.6,
        );
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: sheen,
            borderRadius: BorderRadius.circular(radius),
          ),
        );
      },
    );
  }
}

/// A short list of skeleton rows with a leading circle, matching the shape
/// of the list tiles it stands in for.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.rows = 4});

  final int rows;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: rows,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) => Row(
        children: [
          SkeletonBox(
            width: 40,
            height: 40,
            radius: AppRadius.pill,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: index.isEven ? 180 : 140, height: 14),
                const SizedBox(height: AppSpacing.xs),
                SkeletonBox(width: index.isEven ? 100 : 160, height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
