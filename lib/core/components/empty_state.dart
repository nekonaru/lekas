import 'package:flutter/material.dart';

import '../theme.dart';

/// The empty list placeholder: a soft gradient orb holding the icon, a
/// floating accent dot and the message, fading and scaling into view once
/// with a gentle spring. The animation is finite, so tests can
/// pumpAndSettle on it.
class EmptyState extends StatefulWidget {
  const EmptyState({super.key, required this.message, this.icon});

  final String message;

  /// Optional glyph above the message. Null keeps the old plain text.
  final IconData? icon;

  @override
  State<EmptyState> createState() => _EmptyStateState();
}

class _EmptyStateState extends State<EmptyState>
    with SingleTickerProviderStateMixin {
  // Created only when motion is allowed, so a reduced-motion user never
  // pays for a ticker, not even one started and disposed immediately.
  AnimationController? _entrance;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) return;
    _entrance ??= AnimationController(vsync: this, duration: AppMotion.slow)
      ..forward();
  }

  @override
  void dispose() {
    _entrance?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final content = Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.icon != null) ...[
              SizedBox(
                width: 124,
                height: 124,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // The halo: a radial wash that makes the tile float.
                    Container(
                      width: 124,
                      height: 124,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            colors.primary.withValues(alpha: 0.16),
                            colors.primary.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            colors.primaryContainer,
                            colors.secondaryContainer,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: colors.primary.withValues(alpha: 0.24),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Icon(
                        widget.icon,
                        size: 34,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                    Positioned(
                      right: 12,
                      top: 16,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: colors.tertiary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            Text(
              widget.message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                    height: 1.45,
                  ),
            ),
          ],
        ),
      ),
    );
    // The OS's reduced motion setting shows the final frame directly.
    if (MediaQuery.disableAnimationsOf(context)) return content;
    return FadeTransition(
      opacity: CurvedAnimation(parent: _entrance!, curve: AppMotion.ease),
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.9, end: 1).animate(
          CurvedAnimation(parent: _entrance!, curve: AppMotion.spring),
        ),
        child: content,
      ),
    );
  }
}
