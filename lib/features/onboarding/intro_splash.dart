import 'package:flutter/material.dart';

import '../../core/components/lekas_logo.dart';
import '../../core/design_tokens.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// The cold start opener: a brief brand reveal (logo scales in, the word
/// and tagline fade up, then the whole cover cross fades into the app).
/// Finite and self removing, driven once per process launch.
class IntroSplash extends StatefulWidget {
  const IntroSplash({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<IntroSplash> createState() => _IntroSplashState();
}

class _IntroSplashState extends State<IntroSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logo;
  late final Animation<double> _word;
  late final Animation<double> _tagline;
  late final Animation<double> _exit;

  bool _reducedHandled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reducedHandled) return;
    _reducedHandled = true;
    // Reduced motion: no reveal, hand over on the next frame.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onDone();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    )..forward().then((_) {
      if (mounted) widget.onDone();
    });
    // Logo pops first, word second, tagline third, cover out last.
    _logo = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.45, curve: AppMotion.ease),
    );
    _word = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.18, 0.6, curve: AppMotion.ease),
    );
    _tagline = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.36, 0.72, curve: AppMotion.ease),
    );
    _exit = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.78, 1.0, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Opacity(
        opacity: 1 - _exit.value,
        // The whole cover fades as one, revealing the app underneath.
        child: Container(
          decoration: const BoxDecoration(gradient: AppGradients.aurora),
          child: Stack(
            children: [
              // Two soft halos behind the mark: warm low, cool high, so the
              // flat gradient gains depth without an image.
              Positioned(
                top: -80,
                left: -60,
                child: _halo(300, 0.16),
              ),
              Positioned(
                bottom: -100,
                right: -70,
                child: _halo(320, 0.12),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.scale(
                      scale: 0.62 + 0.38 * _logo.value,
                      child: Opacity(
                        opacity: _logo.value,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withValues(alpha: 0.28),
                                blurRadius: 44,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const LekasLogo(size: 108),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Transform.translate(
                      offset: Offset(0, 14 * (1 - _word.value)),
                      child: Opacity(
                        opacity: _word.value,
                        child: Text(
                          'Lekas',
                          style: text.displaySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Opacity(
                      opacity: _tagline.value,
                      child: Text(
                        l10n?.splashTagline ?? '',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.95),
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // A hairline that fills with the reveal, so the short wait
              // has a visible shape instead of an unexplained pause.
              Positioned(
                left: 56,
                right: 56,
                bottom: 64,
                child: Opacity(
                  opacity: _exit.value > 0 ? 1 - _exit.value : 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _controller.value,
                      minHeight: 3,
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _halo(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Colors.white.withValues(alpha: opacity),
            Colors.white.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}
