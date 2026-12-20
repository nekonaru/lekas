import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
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
    _language =
        Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'id';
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
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              // The brand band: the launcher gradient carries the logo, so
              // the first frame already looks like the app.
              Container(
                decoration: BoxDecoration(
                  gradient: AppTheme.brandGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: const FadeSlideIn(
                  child: Center(child: LekasLogo(size: 72)),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.welcome,
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.welcomeSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              _languageSelector(l10n),
              const SizedBox(height: 16),
              _levelSelector(l10n),
              const Spacer(),
              ElevatedButton(
                onPressed: _finishing ? null : _finish,
                child: _finishing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.start),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _languageSelector(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.chooseLanguage,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _choiceButton(
                selected: _language == 'id',
                label: l10n.indonesian,
                onPressed: () => _selectLanguage('id'),
              ),
            ),
            const SizedBox(width: 8),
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
        Text(
          l10n.chooseLevel,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _choiceButton(
                selected: _level == 'college',
                label: l10n.college,
                onPressed: () => setState(() => _level = 'college'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _choiceButton(
                selected: _level == 'school',
                label: l10n.school,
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
  }) {
    return AnimatedSwitcher(
      duration: motionDuration(context, AppMotion.fast),
      transitionBuilder: (child, animation) =>
          FadeTransition(opacity: animation, child: child),
      child: selected
          ? ElevatedButton(
              key: const ValueKey('onboarding-choice-selected'),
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
              onPressed: onPressed,
              child: Text(label, textAlign: TextAlign.center),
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
