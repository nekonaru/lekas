import 'package:flutter/material.dart';

import '../constants.dart';
import '../design_tokens.dart';
import '../../l10n/app_localizations.dart';
import 'lekas_logo.dart';

/// The aurora brand band shared by the drawer and the Settings tab: the
/// mark on a white ring, the name, the tagline and the running version.
/// One widget, so both surfaces stay identical as the brand evolves.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, this.roundedBottom = true});

  /// Rounds the bottom corners so the band reads as a card laid on the
  /// surface below it.
  final bool roundedBottom;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: roundedBottom
          ? const BorderRadius.vertical(
              bottom: Radius.circular(AppRadius.hero),
            )
          : BorderRadius.zero,
      child: Container(
        decoration: const BoxDecoration(gradient: AppGradients.aurora),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -40,
              child: _glowCircle(120, 0.14),
            ),
            Positioned(
              left: -24,
              bottom: -52,
              child: _glowCircle(104, 0.10),
            ),
            SafeArea(
              top: true,
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const LekasLogo(size: 46),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Lekas',
                            style: text.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppLocalizations.of(context)!.splashTagline,
                            style: text.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        'v$appVersion',
                        style: text.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A translucent disc that gives the band its depth without an image.
  Widget _glowCircle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}
