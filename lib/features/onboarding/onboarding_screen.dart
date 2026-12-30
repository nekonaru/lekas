import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/design_tokens.dart';
import '../../core/theme.dart';
import '../../core/components/lekas_logo.dart';
import '../../core/components/motion.dart';
import '../../data/providers.dart';
import '../../domain/whats_new.dart';
import '../../l10n/app_localizations.dart';

/// The first run screen: one welcome step that picks the language and the
/// level, then hands over to the shell. Creating the first course and habit
/// is left to the empty states of the app itself, where the user can also
/// skip them without a wizard.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  String _level = 'college';
  String _language = 'id';
  bool _finishing = false;

  /// Seeds the choice from the language actually on screen, once. Later
  /// locale changes (the user tapping a language) must not overwrite the
  /// selection, but the first frame always agrees with the visible text.
  bool _languageSeeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_languageSeeded) return;
    _languageSeeded = true;
    _language = Localizations.localeOf(context).languageCode == 'en'
        ? 'en'
        : 'id';
  }

  Future<void> _finish() async {
    if (_finishing) return;
    setState(() => _finishing = true);
    final settings = ref.read(settingsRepositoryProvider);
    try {
      await settings.set('language', _language);
      await settings.set('level', _level);
      await settings.set('onboarded', 'true');
      // A fresh install must not get the upgrade screen right after
      // setup; an upgrade has no such key and does.
      await settings.set(kWhatsNewSeenKey, appVersion);
    } catch (_) {
      if (!mounted) return;
      setState(() => _finishing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.saveFailed)),
      );
      return;
    }
    if (!mounted) return;
    // Onboarding is the root route, so popping it would empty the navigator
    // and leave a black screen (the v1.4.1 bug on real devices). Flip the
    // flag instead and let _Home swap this screen for the shell in place.
    ref.invalidate(onboardedProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: Stack(
        children: [
          // A soft aurora wash bleeding from the top, so the first screen
          // feels like the brand without a heavy full bleed band.
          Positioned(
            top: -160,
            left: -60,
            right: -60,
            child: IgnorePointer(
              child: Container(
                height: 420,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      colors.primary.withValues(alpha: 0.16),
                      colors.tertiary.withValues(alpha: 0.08),
                      colors.surface.withValues(alpha: 0),
                    ],
                    radius: 0.9,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The brand card: the aurora gradient carries the mark and
                  // the name, so the first frame already looks like the app.
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      gradient: AppGradients.aurora,
                      borderRadius: AppRadius.heroGeometry,
                      boxShadow: AppShadows.floating(
                        Theme.of(context).brightness,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -18,
                          top: -28,
                          child: Icon(
                            Icons.check_rounded,
                            size: 116,
                            color: Colors.white.withValues(alpha: 0.12),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 26),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: const LekasLogo(size: 64),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Lekas',
                                style: text.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.welcome,
                    style: text.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.welcomeSubtitle,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // The choices scroll when the text is scaled up, so a
                  // large font never pushes the start button off screen.
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _languageSelector(l10n),
                          const SizedBox(height: 18),
                          _levelSelector(l10n),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppTheme.brandGradient,
                      borderRadius: AppRadius.mediumGeometry,
                      boxShadow: AppShadows.floating(
                        Theme.of(context).brightness,
                      ),
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        disabledBackgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white.withValues(
                          alpha: 0.7,
                        ),
                        minimumSize: const Size.fromHeight(54),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.mediumGeometry,
                        ),
                      ),
                      onPressed: _finishing ? null : _finish,
                      child: _finishing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(l10n.start),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 18,
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The caption that opens a choice group.
  Widget _choiceLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.4,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _languageSelector(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _choiceLabel(l10n.chooseLanguage),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _choiceButton(
                selected: _language == 'id',
                label: l10n.indonesian,
                onPressed: () => _selectLanguage('id'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _choiceButton(
                selected: _language == 'en',
                label: l10n.english,
                onPressed: () => _selectLanguage('en'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _levelSelector(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _choiceLabel(l10n.chooseLevel),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _choiceButton(
                selected: _level == 'college',
                label: l10n.college,
                icon: Icons.school_outlined,
                onPressed: () => setState(() => _level = 'college'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _choiceButton(
                selected: _level == 'school',
                label: l10n.school,
                icon: Icons.menu_book_outlined,
                onPressed: () => setState(() => _level = 'school'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// One option of the language and level rows. The chosen option is filled
  /// with the accent color and shows a check, the other one stays outlined,
  /// and the two crossfade on every tap so a press always answers back.
  Widget _choiceButton({
    required bool selected,
    required String label,
    required VoidCallback onPressed,
    IconData? icon,
  }) {
    final shape = RoundedRectangleBorder(borderRadius: AppRadius.smallGeometry);
    const sizing = Size.fromHeight(50);
    return AnimatedSwitcher(
      duration: motionDuration(context, AppMotion.fast),
      switchInCurve: AppMotion.spring,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: selected
          ? ElevatedButton(
              key: const ValueKey('onboarding-choice-selected'),
              style: ElevatedButton.styleFrom(
                minimumSize: sizing,
                shape: shape,
                elevation: 0,
              ),
              onPressed: onPressed,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_rounded, size: 18),
                  const SizedBox(width: 6),
                  Flexible(child: Text(label, textAlign: TextAlign.center)),
                ],
              ),
            )
          : OutlinedButton(
              key: const ValueKey('onboarding-choice-idle'),
              style: OutlinedButton.styleFrom(
                minimumSize: sizing,
                shape: shape,
              ),
              onPressed: onPressed,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18),
                    const SizedBox(width: 6),
                  ],
                  Flexible(child: Text(label, textAlign: TextAlign.center)),
                ],
              ),
            ),
    );
  }

  /// Applies the picked language right away: the choice flips on screen and
  /// the whole setup switches language before the next tap, so the control
  /// never feels dead (the stored value is what every later launch reads).
  Future<void> _selectLanguage(String language) async {
    setState(() => _language = language);
    await ref.read(settingsRepositoryProvider).setLanguage(language);
    if (!mounted) return;
    ref.invalidate(localeProvider);
  }
}
