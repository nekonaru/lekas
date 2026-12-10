import 'package:flutter/material.dart';

import 'design_tokens.dart';

/// Shared motion values so every transition in the app feels the same.
/// All animations that use these are finite, so tests can pumpAndSettle.
/// The values live in [AppMotionSpec]; this class keeps the public entry
/// point used by existing call sites.
class AppMotion {
  AppMotion._();

  static const Duration fast = AppMotionSpec.fast;
  static const Duration normal = AppMotionSpec.normal;
  static const Duration stagger = AppMotionSpec.stagger;
  static const Duration slow = AppMotionSpec.slow;
  static const Curve ease = AppMotionSpec.ease;
}

/// The spacing scale every screen follows, in multiples of four.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// One page transition for every route: a short fade and slide on the shared
/// curve. Reduced motion is honoured by returning the child untouched, so a
/// screen with animations disabled never queues a transition timer.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final curved = CurvedAnimation(parent: animation, curve: AppMotion.ease);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.03),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

class AppTheme {
  static List<Color> get containerColors => AppColors.courseRamp;

  static Color get accentColor => AppColors.brandSeed;

  /// The brand gradient behind the logo bands: the same indigo to violet
  /// the launcher icon uses, so the drawer and setup headers carry the
  /// mark wherever the app opens.
  static LinearGradient get brandGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.brandIndigo, AppColors.brandViolet],
      );

  static ThemeData lightTheme({Color? seed}) => _base(Brightness.light, seed);

  /// The same theme with stronger ink and edges: secondary text goes to the
  /// full on-surface colour and the outline becomes solid, for readers who
  /// need more separation. Colours keep their hue.
  static ThemeData highContrast(ThemeData base) {
    final scheme = base.colorScheme;
    return base.copyWith(
      colorScheme: scheme.copyWith(
        onSurfaceVariant: scheme.onSurface,
        outline: scheme.onSurface,
        outlineVariant: scheme.onSurface.withValues(alpha: 0.6),
      ),
      dividerTheme: base.dividerTheme.copyWith(
        color: scheme.onSurface.withValues(alpha: 0.4),
        thickness: 1.2,
      ),
    );
  }

  static ThemeData darkTheme({Color? seed, bool amoled = false}) {
    final base = _base(Brightness.dark, seed);
    if (!amoled) return base;
    // Pure black surfaces save power on OLED panels; only the neutral
    // surfaces move, so brand and status colours keep their contrast.
    final scheme = base.colorScheme.copyWith(
      surface: Colors.black,
      surfaceContainerLowest: Colors.black,
      surfaceContainerLow: const Color(0xFF0A0A0F),
      surfaceContainer: const Color(0xFF101017),
      surfaceContainerHigh: const Color(0xFF17171F),
      surfaceContainerHighest: const Color(0xFF1F1F29),
    );
    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.black,
      appBarTheme: base.appBarTheme.copyWith(backgroundColor: Colors.black),
      navigationBarTheme:
          base.navigationBarTheme.copyWith(backgroundColor: Colors.black),
      cardTheme: base.cardTheme.copyWith(color: scheme.surfaceContainerLow),
    );
  }

  static ColorScheme _scheme(Brightness brightness, Color? seed) {
    final light = brightness == Brightness.light;
    final base = ColorScheme.fromSeed(
      seedColor: seed ?? AppColors.brandSeed,
      brightness: brightness,
    );
    if (light) {
      return base.copyWith(
        primary: AppColors.brandIndigo,
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFE0E7FF),
        onPrimaryContainer: const Color(0xFF1E1B4B),
        secondary: const Color(0xFF7C3AED),
        secondaryContainer: const Color(0xFFF3E8FF),
        onSecondaryContainer: const Color(0xFF2E1065),
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightOnSurface,
        surfaceContainerLowest: AppColors.lightSurface,
        surfaceContainerLow: AppColors.lightSurfaceLow,
        surfaceContainer: AppColors.lightSurfaceMid,
        surfaceContainerHigh: AppColors.lightSurfaceHigh,
        surfaceContainerHighest: AppColors.lightSurfaceHighest,
        outlineVariant: AppColors.lightOutline,
      );
    }
    return base.copyWith(
      primary: AppColors.brandLavender,
      onPrimary: const Color(0xFF1E1B4B),
      primaryContainer: const Color(0xFF3730A3),
      onPrimaryContainer: const Color(0xFFE0E7FF),
      secondary: const Color(0xFFA78BFA),
      secondaryContainer: const Color(0xFF4C1D95),
      onSecondaryContainer: const Color(0xFFF3E8FF),
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkOnSurface,
      surfaceContainerLowest: AppColors.darkSurface,
      surfaceContainerLow: AppColors.darkSurfaceLow,
      surfaceContainer: AppColors.darkSurfaceMid,
      surfaceContainerHigh: AppColors.darkSurfaceHigh,
      surfaceContainerHighest: AppColors.darkSurfaceHighest,
      outlineVariant: AppColors.darkOutline,
    );
  }

  static ThemeData _base(Brightness brightness, Color? seed) {
    final scheme = _scheme(brightness, seed);
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: AppElevation.none.toDouble(),
        scrolledUnderElevation: AppElevation.bar.toDouble(),
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: AppTypeScale.title,
          fontWeight: AppTypeScale.bold,
          color: scheme.onSurface,
        ),
      ),
      // One page transition everywhere, honouring reduced motion. Android
      // additionally gets the system predictive back animation; other
      // platforms use the brand fade-slide.
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: platform == TargetPlatform.android
                ? const PredictiveBackPageTransitionsBuilder()
                : const AppPageTransitionsBuilder(),
        },
      ),
      cardTheme: CardThemeData(
        elevation: AppElevation.none.toDouble(),
        color: scheme.surfaceContainerLow,
        margin: const EdgeInsets.symmetric(
          horizontal: AppComponent.cardMarginHorizontal,
          vertical: AppComponent.cardMarginVertical,
        ),
        shape: AppRadius.cardBorder,
      ),
      // Every icon button keeps a 48dp tap target even when a screen uses
      // VisualDensity.compact, so small icons never shrink the hit area.
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            AppComponent.iconTapTarget,
            AppComponent.iconTapTarget,
          ),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: AppTypeScale.caption,
            fontWeight: selected ? AppTypeScale.bold : AppTypeScale.medium,
            color: selected
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: AppElevation.fab.toDouble(),
        highlightElevation: AppElevation.fabPressed.toDouble(),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.largeGeometry,
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: AppRadius.smallBorder,
        minVerticalPadding: AppComponent.listRowPadding,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppComponent.cardMarginHorizontal,
          vertical: 2,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: AppRadius.mediumBorder,
          textStyle: const TextStyle(
            fontWeight: AppTypeScale.semibold,
            fontSize: AppTypeScale.body + 1,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: AppRadius.mediumBorder,
          side: BorderSide(color: scheme.outlineVariant),
          textStyle: const TextStyle(
            fontWeight: AppTypeScale.semibold,
            fontSize: AppTypeScale.body + 1,
            letterSpacing: 0.1,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.primaryContainer,
        shape: AppRadius.smallBorder,
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        labelStyle: const TextStyle(
          fontSize: AppTypeScale.caption + 1,
          fontWeight: AppTypeScale.semibold,
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
        shape: AppRadius.smallBorder,
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontSize: AppTypeScale.display,
          fontWeight: AppTypeScale.heavy,
          letterSpacing: -0.5,
        ),
        headlineSmall: TextStyle(
          fontSize: AppTypeScale.headline,
          fontWeight: AppTypeScale.bold,
          letterSpacing: -0.2,
        ),
        titleLarge: TextStyle(
          fontSize: AppTypeScale.title,
          fontWeight: AppTypeScale.bold,
          letterSpacing: -0.1,
        ),
        titleMedium: TextStyle(
          fontSize: AppTypeScale.subtitle,
          fontWeight: AppTypeScale.semibold,
          letterSpacing: -0.05,
        ),
        titleSmall: TextStyle(
          fontSize: AppTypeScale.body,
          fontWeight: AppTypeScale.semibold,
        ),
        bodyMedium: TextStyle(fontSize: AppTypeScale.body, height: 1.4),
        bodySmall: TextStyle(fontSize: AppTypeScale.caption, height: 1.35),
        labelLarge: TextStyle(
          fontSize: AppTypeScale.caption + 3,
          fontWeight: AppTypeScale.semibold,
          letterSpacing: 0.1,
        ),
        labelSmall: TextStyle(
          fontSize: AppTypeScale.label,
          fontWeight: AppTypeScale.medium,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppComponent.sheetTopRadius),
          ),
        ),
        showDragHandle: true,
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.largeGeometry,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh.withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: AppRadius.smallGeometry,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.smallGeometry,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
    );
  }
}
