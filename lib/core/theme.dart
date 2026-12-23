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
  static const Curve spring = AppMotionSpec.spring;
  static const Curve emphasized = AppMotionSpec.emphasized;
}

/// The spacing scale every screen follows, in multiples of four.
class AppSpacing {
  AppSpacing._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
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
  static LinearGradient get brandGradient => AppGradients.brand;

  /// The warmer three stop gradient of v6 hero surfaces.
  static LinearGradient get auroraGradient => AppGradients.aurora;

  static ThemeData lightTheme({Color? seed, bool contrast = false}) =>
      _base(Brightness.light, seed, contrast: contrast);

  static ThemeData darkTheme({
    Color? seed,
    bool amoled = false,
    bool contrast = false,
  }) {
    final base = _base(Brightness.dark, seed, contrast: contrast);
    if (!amoled) return base;
    // Pure black surfaces save power on OLED panels; only the neutral
    // surfaces move, so brand and status colours keep their contrast.
    final scheme = base.colorScheme.copyWith(
      surface: Colors.black,
      surfaceContainerLowest: Colors.black,
      surfaceContainerLow: const Color(0xFF0A0A12),
      surfaceContainer: const Color(0xFF10101A),
      surfaceContainerHigh: const Color(0xFF171724),
      surfaceContainerHighest: const Color(0xFF1F1F2E),
    );
    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.black,
      appBarTheme: base.appBarTheme.copyWith(backgroundColor: Colors.black),
      navigationBarTheme: base.navigationBarTheme.copyWith(
        backgroundColor: Colors.transparent,
      ),
      cardTheme: base.cardTheme.copyWith(
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardGeometry,
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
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
        primaryContainer: const Color(0xFFE4E1FF),
        onPrimaryContainer: const Color(0xFF221C6B),
        secondary: const Color(0xFF7C3AED),
        onSecondary: Colors.white,
        secondaryContainer: const Color(0xFFF1E8FF),
        onSecondaryContainer: const Color(0xFF31146B),
        tertiary: AppColors.brandCoral,
        onTertiary: const Color(0xFF3B0A05),
        tertiaryContainer: const Color(0xFFFFE2DC),
        onTertiaryContainer: const Color(0xFF5C190E),
        error: AppColors.error,
        onError: Colors.white,
        errorContainer: const Color(0xFFFEE2E2),
        onErrorContainer: const Color(0xFF7F1D1D),
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightOnSurface,
        onSurfaceVariant: AppColors.lightOnSurfaceVariant,
        surfaceContainerLowest: AppColors.lightSurface,
        surfaceContainerLow: AppColors.lightSurfaceLow,
        surfaceContainer: AppColors.lightSurfaceMid,
        surfaceContainerHigh: AppColors.lightSurfaceHigh,
        surfaceContainerHighest: AppColors.lightSurfaceHighest,
        outline: const Color(0xFF78748F),
        outlineVariant: AppColors.lightOutline,
        inverseSurface: const Color(0xFF2E2F49),
        onInverseSurface: const Color(0xFFF3F2FF),
        inversePrimary: AppColors.brandLavender,
      );
    }
    return base.copyWith(
      primary: AppColors.brandLavender,
      onPrimary: const Color(0xFF1E1B4B),
      primaryContainer: const Color(0xFF3730A3),
      onPrimaryContainer: const Color(0xFFE4E1FF),
      secondary: const Color(0xFFC4B5FD),
      onSecondary: const Color(0xFF2E1065),
      secondaryContainer: const Color(0xFF4C1D95),
      onSecondaryContainer: const Color(0xFFF1E8FF),
      tertiary: const Color(0xFFFFB4A8),
      onTertiary: const Color(0xFF561E16),
      tertiaryContainer: const Color(0xFF73342A),
      onTertiaryContainer: const Color(0xFFFFDAD4),
      error: AppColors.errorDark,
      onError: const Color(0xFF450A0A),
      errorContainer: const Color(0xFF7F1D1D),
      onErrorContainer: const Color(0xFFFEE2E2),
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkOnSurface,
      onSurfaceVariant: AppColors.darkOnSurfaceVariant,
      surfaceContainerLowest: AppColors.darkSurface,
      surfaceContainerLow: AppColors.darkSurfaceLow,
      surfaceContainer: AppColors.darkSurfaceMid,
      surfaceContainerHigh: AppColors.darkSurfaceHigh,
      surfaceContainerHighest: AppColors.darkSurfaceHighest,
      outline: const Color(0xFF8E8BA8),
      outlineVariant: AppColors.darkOutline,
      inverseSurface: AppColors.darkOnSurface,
      onInverseSurface: AppColors.darkSurfaceMid,
      inversePrimary: AppColors.brandIndigo,
    );
  }

  static ThemeData _base(
    Brightness brightness,
    Color? seed, {
    bool contrast = false,
  }) {
    var scheme = _scheme(brightness, seed);
    if (contrast) {
      // Applied to the scheme BEFORE the component styles are built, so
      // buttons, inputs and dividers all inherit the stronger edges.
      scheme = scheme.copyWith(
        onSurfaceVariant: scheme.onSurface,
        outline: scheme.onSurface,
        outlineVariant: scheme.onSurface.withValues(alpha: 0.6),
      );
    }
    final dark = brightness == Brightness.dark;
    final hairline = scheme.outlineVariant.withValues(alpha: dark ? 0.45 : 0.7);
    final textTheme = _textTheme(scheme);

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: InkSparkle.splashFactory,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: AppElevation.none.toDouble(),
        scrolledUnderElevation: AppElevation.none.toDouble(),
        centerTitle: false,
        titleSpacing: 8,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: AppTypeScale.title,
          fontWeight: AppTypeScale.heavy,
          letterSpacing: -0.4,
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
        surfaceTintColor: Colors.transparent,
        margin: const EdgeInsets.symmetric(
          horizontal: AppComponent.cardMarginHorizontal,
          vertical: AppComponent.cardMarginVertical,
        ),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardGeometry,
          side: BorderSide(color: hairline),
        ),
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
        height: AppComponent.navBarHeight,
        elevation: AppElevation.none.toDouble(),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Inter',
            fontSize: AppTypeScale.label,
            letterSpacing: 0.1,
            fontWeight: selected ? AppTypeScale.bold : AppTypeScale.medium,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          fontWeight: AppTypeScale.bold,
          color: scheme.onSurface,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      navigationDrawerTheme: NavigationDrawerThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        tileHeight: 48,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.bodyMedium?.copyWith(
            fontWeight: selected ? AppTypeScale.bold : AppTypeScale.medium,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: AppElevation.fab.toDouble(),
        highlightElevation: AppElevation.fabPressed.toDouble(),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mediumGeometry,
        ),
        extendedTextStyle: const TextStyle(
          fontWeight: AppTypeScale.bold,
          letterSpacing: 0.1,
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: AppRadius.smallBorder,
        minVerticalPadding: AppComponent.listRowPadding,
        iconColor: scheme.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppComponent.cardMarginHorizontal,
          vertical: 2,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: AppRadius.mediumBorder,
          textStyle: const TextStyle(
            fontWeight: AppTypeScale.bold,
            fontSize: AppTypeScale.body + 1,
            letterSpacing: 0.1,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: AppElevation.none.toDouble(),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: AppRadius.mediumBorder,
          textStyle: const TextStyle(
            fontWeight: AppTypeScale.bold,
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
            fontWeight: AppTypeScale.bold,
            fontSize: AppTypeScale.body + 1,
            letterSpacing: 0.1,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: AppRadius.smallBorder,
          textStyle: const TextStyle(
            fontWeight: AppTypeScale.bold,
            fontSize: AppTypeScale.body,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.primaryContainer,
        shape: const StadiumBorder(),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        labelStyle: TextStyle(
          fontSize: AppTypeScale.caption + 1,
          fontWeight: AppTypeScale.semibold,
          color: scheme.onSurfaceVariant,
        ),
        secondaryLabelStyle: TextStyle(
          fontSize: AppTypeScale.caption + 1,
          fontWeight: AppTypeScale.bold,
          color: scheme.onPrimaryContainer,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.5),
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(
          color: scheme.onInverseSurface,
          fontWeight: AppTypeScale.medium,
        ),
        actionTextColor: scheme.inversePrimary,
        elevation: AppElevation.overlay.toDouble(),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppComponent.sheetTopRadius),
          ),
        ),
        showDragHandle: true,
        dragHandleColor: scheme.outlineVariant,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.heroGeometry,
        ),
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          fontSize: AppTypeScale.title,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh.withValues(alpha: 0.55),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: AppRadius.smallGeometry,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.smallGeometry,
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.smallGeometry,
          borderSide: BorderSide.none,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.smallGeometry,
          borderSide: BorderSide(color: scheme.error, width: 1.2),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHigh,
        linearMinHeight: 6,
        circularTrackColor: scheme.surfaceContainerHigh,
        strokeCap: StrokeCap.round,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 10),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: AppRadius.smallGeometry),
          ),
          textStyle: WidgetStatePropertyAll(
            TextStyle(
              fontSize: AppTypeScale.caption + 1,
              fontWeight: AppTypeScale.bold,
            ),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.outline),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.surfaceContainerHighest),
        trackOutlineColor: WidgetStatePropertyAll(scheme.outlineVariant),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: BorderSide(color: scheme.outline, width: 1.5),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.outline),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 6,
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHigh,
        thumbColor: scheme.primary,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: AppRadius.smallGeometry,
        ),
        textStyle: TextStyle(
          color: scheme.onInverseSurface,
          fontSize: AppTypeScale.caption,
          fontWeight: AppTypeScale.semibold,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mediumGeometry,
        ),
        textStyle: textTheme.bodyMedium,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerLow),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: AppRadius.mediumGeometry),
          ),
        ),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: scheme.tertiary,
        textColor: scheme.onTertiary,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(3),
        radius: const Radius.circular(AppRadius.pill),
        thumbColor: WidgetStatePropertyAll(
          scheme.onSurfaceVariant.withValues(alpha: 0.35),
        ),
      ),
    );
  }

  /// The v6 type ramp: tight tracking on the big sizes, open tracking on the
  /// small caps labels, and tabular figures for the counters that sit in
  /// pills and rings.
  static TextTheme _textTheme(ColorScheme scheme) => TextTheme(
        displaySmall: const TextStyle(
          fontSize: AppTypeScale.display,
          fontWeight: AppTypeScale.black,
          letterSpacing: -1.1,
          height: 1.05,
        ),
        headlineMedium: const TextStyle(
          fontSize: AppTypeScale.headline,
          fontWeight: AppTypeScale.heavy,
          letterSpacing: -0.6,
          height: 1.15,
        ),
        headlineSmall: const TextStyle(
          fontSize: AppTypeScale.headline - 2,
          fontWeight: AppTypeScale.heavy,
          letterSpacing: -0.5,
          height: 1.15,
        ),
        titleLarge: const TextStyle(
          fontSize: AppTypeScale.title,
          fontWeight: AppTypeScale.bold,
          letterSpacing: -0.3,
        ),
        titleMedium: const TextStyle(
          fontSize: AppTypeScale.subtitle,
          fontWeight: AppTypeScale.semibold,
          letterSpacing: -0.1,
        ),
        titleSmall: const TextStyle(
          fontSize: AppTypeScale.body,
          fontWeight: AppTypeScale.semibold,
        ),
        bodyLarge: const TextStyle(
          fontSize: AppTypeScale.subtitle,
          height: 1.45,
        ),
        bodyMedium: const TextStyle(
          fontSize: AppTypeScale.body,
          height: 1.45,
        ),
        bodySmall: const TextStyle(
          fontSize: AppTypeScale.caption,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          fontSize: AppTypeScale.caption + 3,
          fontWeight: AppTypeScale.semibold,
          letterSpacing: 0.1,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        labelMedium: TextStyle(
          fontSize: AppTypeScale.caption,
          fontWeight: AppTypeScale.semibold,
          color: scheme.onSurfaceVariant,
        ),
        labelSmall: TextStyle(
          fontSize: AppTypeScale.label,
          fontWeight: AppTypeScale.semibold,
          letterSpacing: 0.3,
          color: scheme.onSurfaceVariant,
        ),
      );
}
