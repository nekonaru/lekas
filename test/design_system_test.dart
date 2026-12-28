import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/core/design_tokens.dart';
import 'package:lekas/core/theme.dart';
import 'package:lekas/domain/contrast.dart';

/// Design system v5 checks: the three token layers stay consistent, the
/// page transition honours reduced motion, and every foreground/background
/// pair in both themes clears the WCAG AA body threshold.
Color colorOf(int value) => Color(value);

int r(Color c) => (c.r * 255).round();
int g(Color c) => (c.g * 255).round();
int b(Color c) => (c.b * 255).round();

void main() {
  group('token layers', () {
    test('primitive scales follow one rhythm', () {
      expect(AppTypeScale.body, 14);
      expect(AppTypeScale.display, greaterThan(AppTypeScale.headline));
      expect(AppRadius.small, lessThan(AppRadius.medium));
      expect(AppRadius.medium, lessThan(AppRadius.large));
      expect(
        AppMotionSpec.maxStaggerSteps * AppMotionSpec.stagger.inMilliseconds +
            AppMotionSpec.normal.inMilliseconds,
        lessThanOrEqualTo(400),
      );
    });

    test('semantic status colours differ between themes', () {
      expect(AppSemantic.success(false), isNot(AppSemantic.success(true)));
      expect(AppSemantic.warning(false), isNot(AppSemantic.warning(true)));
      expect(AppSemantic.error(false), isNot(AppSemantic.error(true)));
      expect(AppSemantic.info(false), isNot(AppSemantic.info(true)));
    });

    test('component tokens keep the 48dp tap target', () {
      expect(AppComponent.iconTapTarget, 48);
      expect(AppComponent.maxImageBytes, 5 * 1024 * 1024);
    });

    test('the course ramp is the named accent palette in order', () {
      expect(AppColors.courseRamp, [
        AppColors.accentIndigo,
        AppColors.accentPink,
        AppColors.accentRed,
        AppColors.accentAmber,
        AppColors.accentEmerald,
        AppColors.accentBlue,
        AppColors.accentViolet,
        AppColors.accentCyan,
        AppColors.accentLime,
        AppColors.accentOrange,
        AppColors.accentRose,
        AppColors.accentSlate,
      ]);
      expect(AppColors.courseRamp.toSet().length, 12);
      expect(AppColors.brandSeed, AppColors.brandTeal);
      expect(AppColors.brandViolet, AppColors.brandTealBright);
    });
  });

  group('WCAG AA contrast', () {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      final dark = brightness == Brightness.dark;
      final scheme =
          (dark ? AppTheme.darkTheme() : AppTheme.lightTheme()).colorScheme;

      test('${brightness.name} foreground pairs clear 4.5:1', () {
        final pairs = <(Color, Color, String)>[
          (scheme.onSurface, scheme.surface, 'onSurface/surface'),
          (
            scheme.onPrimaryContainer,
            scheme.primaryContainer,
            'onPrimaryContainer/primaryContainer',
          ),
          (
            scheme.onSecondaryContainer,
            scheme.secondaryContainer,
            'onSecondaryContainer/secondaryContainer',
          ),
          (
            scheme.onSurfaceVariant,
            scheme.surfaceContainerLow,
            'onSurfaceVariant/surfaceContainerLow',
          ),
          (AppSemantic.success(dark), scheme.surface, 'success/surface'),
          (AppSemantic.error(dark), scheme.surface, 'error/surface'),
        ];
        for (final (fg, bg, label) in pairs) {
          expect(
            contrastRatio(r(fg), g(fg), b(fg), r(bg), g(bg), b(bg)),
            greaterThanOrEqualTo(kContrastBody),
            reason: '$label must clear the body text threshold',
          );
        }
      });
    }

    test('high contrast strengthens secondary text and edges', () {
      final base = AppTheme.lightTheme();
      final high = AppTheme.lightTheme(contrast: true);
      expect(high.colorScheme.onSurfaceVariant, high.colorScheme.onSurface);
      expect(high.colorScheme.outline, high.colorScheme.onSurface);
      // Component styles are built from the contrast scheme too.
      expect(
        high.outlinedButtonTheme.style?.side?.resolve({})?.color,
        high.colorScheme.outlineVariant,
      );
      // The normal theme keeps the softer secondary ink.
      expect(
        base.colorScheme.onSurfaceVariant,
        isNot(base.colorScheme.onSurface),
      );
    });

    test('an AMOLED theme uses pure black surfaces', () {
      final scheme = AppTheme.darkTheme(amoled: true).colorScheme;
      expect(scheme.surface, Colors.black);
      expect(scheme.surfaceContainerLowest, Colors.black);
      // Status colours still come from the scheme, not from black.
      expect(scheme.primary, isNot(Colors.black));
      expect(AppTheme.darkTheme().colorScheme.surface, isNot(Colors.black));
    });

    test('the ladder ranks black and white at the extremes', () {
      expect(contrastRatio(0, 0, 0, 255, 255, 255), closeTo(21, 0.1));
      expect(contrastRatio(255, 255, 255, 255, 255, 255), closeTo(1, 0.1));
      expect(meetsBodyContrast(17, 24, 39, 255, 255, 255), isTrue);
    });
  });

  testWidgets('page transition returns the child under reduced motion', (
    tester,
  ) async {
    final builder = AppPageTransitionsBuilder();
    final child = SizedBox(key: ValueKey('child'));
    late Widget result;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Builder(
          builder: (context) {
            result = builder.buildTransitions(
              MaterialPageRoute<void>(builder: (_) => const SizedBox()),
              context,
              const AlwaysStoppedAnimation(0),
              const AlwaysStoppedAnimation(0),
              child,
            );
            return const SizedBox();
          },
        ),
      ),
    );
    expect(identical(result, child), isTrue);
  });

  testWidgets('page transition fades and slides normally', (tester) async {
    final builder = AppPageTransitionsBuilder();
    late Widget result;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          result = builder.buildTransitions(
            MaterialPageRoute<void>(builder: (_) => const SizedBox()),
            context,
            const AlwaysStoppedAnimation(0.5),
            const AlwaysStoppedAnimation(0),
            const SizedBox(),
          );
          return const SizedBox();
        },
      ),
    );
    expect(result, isA<FadeTransition>());
    expect((result as FadeTransition).child, isA<SlideTransition>());
  });
}
