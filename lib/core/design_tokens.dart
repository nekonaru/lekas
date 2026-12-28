/// Design tokens v7 ("Sprint Paper"): three layers, one source of truth.
///
/// Layer 1 [AppColors], [AppTypeScale], [AppRadius], [AppElevation],
/// [AppMotionSpec] and [AppShadows] are primitives: raw values with no
/// meaning attached. Layer 2 [AppSemantic] maps those primitives to roles
/// such as surface, onSurface or a status colour. Layer 3 [AppComponent]
/// holds the few component level values that must stay identical across
/// screens.
///
/// v7 replaces the old aurora look with warm paper surfaces, deep teal
/// ink and tangerine accents, the colours of a student notebook sprint.
/// Every v6 symbol stays as a compatibility alias, so old call sites keep
/// compiling while screens move to the new names.
///
/// Screens should read semantic or component tokens, never a raw hex colour
/// or a one off radius. `AppMotion`, `AppSpacing` and `AppTheme` in
/// `theme.dart` stay as the public entry points and delegate here.
library;

import 'package:flutter/material.dart';

/// Layer 1: raw colour ramps.
class AppColors {
  AppColors._();

  // Categorical accents: file types, section icons, tags and priority
  // dots. Defined once here so screens never repeat a raw hex for the
  // same hue, and [courseRamp] reuses them in order.
  static const Color accentIndigo = Color(0xFF6366F1);
  static const Color accentPink = Color(0xFFEC4899);
  static const Color accentRed = Color(0xFFEF4444);
  static const Color accentAmber = Color(0xFFF59E0B);
  static const Color accentEmerald = Color(0xFF10B981);
  static const Color accentBlue = Color(0xFF3B82F6);
  static const Color accentViolet = Color(0xFF8B5CF6);
  static const Color accentCyan = Color(0xFF06B6D4);
  static const Color accentLime = Color(0xFF84CC16);
  static const Color accentOrange = Color(0xFFF97316);
  static const Color accentRose = Color(0xFFE11D48);
  static const Color accentSlate = Color(0xFF6B7280);

  // Brand. The seed is the launcher colour: a deep sprint teal, with a
  // bright mint for dark surfaces and tangerine plus amber as the warm
  // counterpoints used by hero bands and highlights.
  static const Color brandSeed = Color(0xFF0B6B5B);
  static const Color brandTeal = brandSeed;
  static const Color brandTealBright = Color(0xFF129A7E);
  static const Color brandMint = Color(0xFF5ED3A3);
  static const Color brandTangerine = Color(0xFFFF7A38);
  static const Color brandAmber = Color(0xFFFFB020);

  // Compatibility aliases for the v6 names, kept so older call sites keep
  // compiling while they move to the Sprint Paper names above.
  static const Color brandIndigo = brandTeal;
  static const Color brandViolet = brandTealBright;
  static const Color brandLavender = brandMint;
  static const Color brandCoral = brandTangerine;
  static const Color brandPeach = brandAmber;

  // Light neutral ramp: warm notebook paper. The scaffold is cream, cards
  // sit on near white paper, and the pressed tint deepens to peach.
  static const Color lightSurface = Color(0xFFFFFBF4);
  static const Color lightSurfaceLow = Color(0xFFFFFFFF);
  static const Color lightSurfaceMid = Color(0xFFFFF3E2);
  static const Color lightSurfaceHigh = Color(0xFFFFE9D2);
  static const Color lightSurfaceHighest = Color(0xFFFFDCB8);
  static const Color lightOutline = Color(0xFFD9C6AC);
  static const Color lightOnSurface = Color(0xFF14201B);
  static const Color lightOnSurfaceVariant = Color(0xFF52635A);

  // Dark neutral ramp: deep green ink rather than grey.
  static const Color darkSurface = Color(0xFF0A1410);
  static const Color darkSurfaceLow = Color(0xFF12211A);
  static const Color darkSurfaceMid = Color(0xFF182B21);
  static const Color darkSurfaceHigh = Color(0xFF21392C);
  static const Color darkSurfaceHighest = Color(0xFF2D4B39);
  static const Color darkOutline = Color(0xFF416052);
  static const Color darkOnSurface = Color(0xFFEAF6EF);
  static const Color darkOnSurfaceVariant = Color(0xFFABC4B4);

  // Status hues. Each has a light and dark variant so the same meaning
  // keeps its contrast on both themes.
  static const Color success = Color(0xFF047857);
  static const Color successDark = Color(0xFF34D399);
  static const Color warning = Color(0xFFB45309);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color error = Color(0xFFB91C1C);
  static const Color errorDark = Color(0xFFF87171);
  static const Color info = Color(0xFF1D4ED8);
  static const Color infoDark = Color(0xFF93C5FD);

  /// The twelve course colours, kept in one ordered ramp so a new course
  /// gets a predictable next colour.
  static const List<Color> courseRamp = [
    accentIndigo,
    accentPink,
    accentRed,
    accentAmber,
    accentEmerald,
    accentBlue,
    accentViolet,
    accentCyan,
    accentLime,
    accentOrange,
    accentRose,
    accentSlate,
  ];
}

/// Layer 1: the gradient family. Deep teal to bright teal is the brand;
/// aurora adds the warm tangerine end for heroes, and glow is the faint
/// wash behind empty states.
class AppGradients {
  AppGradients._();

  static const LinearGradient brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.brandTeal, AppColors.brandTealBright],
  );

  static const LinearGradient aurora = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.brandTeal,
      AppColors.brandTealBright,
      AppColors.brandTangerine,
    ],
  );

  static const LinearGradient sunrise = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.brandTangerine, AppColors.brandAmber],
  );

  static LinearGradient glow(Brightness brightness) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: brightness == Brightness.light
        ? [
            AppColors.brandTeal.withValues(alpha: 0.16),
            AppColors.brandTangerine.withValues(alpha: 0.10),
          ]
        : [
            AppColors.brandMint.withValues(alpha: 0.20),
            AppColors.brandTangerine.withValues(alpha: 0.12),
          ],
  );
}

/// Layer 1: type scale. Four roles and three compact sizes.
class AppTypeScale {
  AppTypeScale._();

  static const double display = 36;
  static const double headline = 26;
  static const double title = 20;
  static const double subtitle = 16;
  static const double body = 14;
  static const double caption = 12;
  static const double label = 11;
  static const double micro = 10;

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semibold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  static const FontWeight heavy = FontWeight.w800;
  static const FontWeight black = FontWeight.w900;
}

/// Layer 1: radius scale, in logical pixels. v7 leans expressive: small
/// controls stay crisp, cards read as cut paper, heroes round generously.
class AppRadius {
  AppRadius._();

  static const double small = 12;
  static const double medium = 18;
  static const double large = 24;
  static const double hero = 32;
  static const double card = 20;
  static const double pill = 999;

  /// Geometry forms, for `borderRadius:` arguments.
  static BorderRadius get smallGeometry => BorderRadius.circular(small);
  static BorderRadius get mediumGeometry => BorderRadius.circular(medium);
  static BorderRadius get largeGeometry => BorderRadius.circular(large);
  static BorderRadius get heroGeometry => BorderRadius.circular(hero);
  static BorderRadius get cardGeometry => BorderRadius.circular(card);
  static BorderRadius get pillGeometry => BorderRadius.circular(pill);

  static RoundedRectangleBorder get smallBorder =>
      RoundedRectangleBorder(borderRadius: smallGeometry);
  static RoundedRectangleBorder get mediumBorder =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(medium));
  static RoundedRectangleBorder get largeBorder =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(large));
  static RoundedRectangleBorder get heroBorder =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(hero));
  static RoundedRectangleBorder get cardBorder =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(card));
}

/// Layer 1: elevation. Cards stay flat; elevation is reserved for the FAB,
/// dialogs and drag feedback so long lists remain cheap to draw.
class AppElevation {
  AppElevation._();

  static const int none = 0;
  static const int bar = 1;
  static const int fab = 2;
  static const int fabPressed = 4;
  static const int overlay = 8;
}

/// Layer 1: motion values, all finite and below 400 ms in total.
class AppMotionSpec {
  AppMotionSpec._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 300);
  static const Duration stagger = Duration(milliseconds: 30);
  static const int maxStaggerSteps = 6;

  /// A list of six staggered rows settles in 220 + 6 x 30 = 400 ms.
  static Duration staggered(int index) =>
      normal + stagger * index.clamp(0, maxStaggerSteps);

  static const Curve ease = Curves.easeOutCubic;

  /// A gentle overshoot for presses and badges: enough to feel alive,
  /// never enough to look bouncy.
  static const Curve spring = Cubic(0.22, 1.18, 0.36, 1);

  /// For elements that travel a longer distance (sheets, hero bands).
  static const Curve emphasized = Curves.easeOutQuart;

  /// Duration used by the page transition. Kept short so navigation tests
  /// settle with their fixed pumps.
  static const Duration page = Duration(milliseconds: 220);
}

/// Layer 1: the soft shadow pair. Light surfaces get a wide ambient tint,
/// dark surfaces almost none, since tone does the lifting there.
class AppShadows {
  AppShadows._();

  static List<BoxShadow> soft(Brightness brightness) =>
      brightness == Brightness.light
      ? [
          BoxShadow(
            color: AppColors.brandTeal.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ]
      : const [];

  static List<BoxShadow> floating(Brightness brightness) =>
      brightness == Brightness.light
      ? [
          BoxShadow(
            color: AppColors.brandTeal.withValues(alpha: 0.20),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ]
      : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ];
}

/// Layer 2: semantic roles. These are the values screens should read.
class AppSemantic {
  AppSemantic._();

  static Color success(bool dark) =>
      dark ? AppColors.successDark : AppColors.success;
  static Color warning(bool dark) =>
      dark ? AppColors.warningDark : AppColors.warning;
  static Color error(bool dark) => dark ? AppColors.errorDark : AppColors.error;
  static Color info(bool dark) => dark ? AppColors.infoDark : AppColors.info;

  /// Status colour with an accessible on-colour for badges and chips.
  static Color onStatus(bool dark) =>
      dark ? AppColors.darkSurface : AppColors.lightSurface;
}

/// Layer 3: component level constants.
class AppComponent {
  AppComponent._();

  static const double iconTapTarget = 48;
  static const double listRowPadding = 10;
  static const double cardMarginHorizontal = 16;
  static const double cardMarginVertical = 4;
  static const double sheetTopRadius = 28;
  static const double dragFeedbackElevation = 4;
  static const int maxImageBytes = 5 * 1024 * 1024;

  /// Height of the floating bottom navigation container.
  static const double navBarHeight = 72;

  /// Inner padding of a task card.
  static const EdgeInsets taskCardPadding = EdgeInsets.fromLTRB(13, 10, 10, 10);
}
