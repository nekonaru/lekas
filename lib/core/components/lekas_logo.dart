import 'package:flutter/material.dart';

/// The Lekas logo used in the app: a white check on a deep teal to mint
/// gradient, generated from one master drawing (see tool/generate_logo.py).
/// Falls back to a plain check icon if the bundled image is missing, so the
/// shell and onboarding never render a broken image.
class LekasLogo extends StatelessWidget {
  const LekasLogo({super.key, this.size = 44, this.radius});

  /// The displayed square size in logical pixels.
  final double size;

  /// Corner radius. Null defaults to 22 percent of the size, matching the
  /// launcher icon's rounded square.
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius ?? size * 0.22),
        child: Image.asset(
          'assets/branding/logo.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          // Decode only what [size] needs at this device's pixel ratio
          // instead of the full asset bitmap. A missing MediaQuery (a
          // splash outside MaterialApp) falls back to 1x, not a crash.
          cacheWidth:
              (size * (MediaQuery.maybeOf(context)?.devicePixelRatio ?? 1.0))
                  .round(),
          errorBuilder: (context, error, stack) => ColoredBox(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Icon(
              Icons.check_rounded,
              size: size * 0.5,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}
