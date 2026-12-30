// Round 5 design system (contract file).
//
// PUBLIC API IS FROZEN for round 5: other files code against the names below.
// Internals (exact colours, typography numbers) may be polished freely.
//
//   context.xb            -> XbPalette (colours / gradients for current brightness)
//   XbSpace.xs..xxl       -> spacing
//   XbRadius.sm..xl       -> corner radius
//   XbText.*(context)     -> text styles
//   XbMotion.fast/normal  -> durations
//   xbThemeData(brightness) -> ThemeData (used by xboardTheme in common.dart)

import 'package:flutter/material.dart';

import '../brand_config.dart';
import '../l10n/lang_core.dart' show kFontFallback;

class XbSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Max content width on desktop / tablets.
  static const double maxContent = 960;
}

class XbRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;
}

class XbMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 600);
  static const Curve curve = Curves.easeOutCubic;
}

@immutable
class XbPalette {
  const XbPalette({
    required this.brightness,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.accent,
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.shadow,
  });

  final Brightness brightness;
  final Color primary;
  final Color onPrimary;

  /// Low-emphasis tint of primary (chip / icon backgrounds).
  final Color primarySoft;
  final Color accent;
  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color success;
  final Color warning;
  final Color danger;
  final Color info;
  final Color shadow;

  bool get isDark => brightness == Brightness.dark;

  /// Brand gradient (hero, connect button, primary banners).
  LinearGradient get brandGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, accent],
  );

  /// Subtle page-top gradient behind headers.
  LinearGradient get headerGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      primary.withValues(alpha: isDark ? 0.22 : 0.12),
      bg,
    ],
  );

  List<BoxShadow> get cardShadow => isDark
      ? const []
      : [BoxShadow(color: shadow, blurRadius: 18, offset: const Offset(0, 6))];

  /// Latency colour: <150ms good, <400ms ok, else bad, null/timeout = muted.
  Color latency(int? ms) {
    if (ms == null || ms <= 0) return textMuted;
    if (ms < 150) return success;
    if (ms < 400) return warning;
    return danger;
  }

  static XbPalette of(Brightness b) {
    final p = BrandConfig.primaryColor;
    final hsl = HSLColor.fromColor(p);
    final accent = hsl
        .withHue((hsl.hue + 28) % 360)
        .withLightness((hsl.lightness + 0.06).clamp(0.0, 1.0))
        .toColor();
    if (b == Brightness.dark) {
      return XbPalette(
        brightness: b,
        primary: p,
        onPrimary: Colors.white,
        primarySoft: p.withValues(alpha: 0.18),
        accent: accent,
        bg: const Color(0xFF0B0F17),
        surface: const Color(0xFF131926),
        surfaceAlt: const Color(0xFF1A2232),
        border: const Color(0xFF263044),
        text: const Color(0xFFE8ECF4),
        textMuted: const Color(0xFF8C97AB),
        success: const Color(0xFF34D399),
        warning: const Color(0xFFFBBF24),
        danger: const Color(0xFFF87171),
        info: const Color(0xFF60A5FA),
        shadow: Colors.black54,
      );
    }
    return XbPalette(
      brightness: b,
      primary: p,
      onPrimary: Colors.white,
      primarySoft: p.withValues(alpha: 0.10),
      accent: accent,
      bg: const Color(0xFFF5F7FB),
      surface: Colors.white,
      surfaceAlt: const Color(0xFFF0F3F8),
      border: const Color(0xFFE3E8F0),
      text: const Color(0xFF111827),
      textMuted: const Color(0xFF6B7280),
      success: const Color(0xFF10B981),
      warning: const Color(0xFFF59E0B),
      danger: const Color(0xFFEF4444),
      info: const Color(0xFF3B82F6),
      shadow: const Color(0x14101828),
    );
  }
}

extension XbThemeX on BuildContext {
  XbPalette get xb => XbPalette.of(Theme.of(this).brightness);
}

class XbText {
  static TextStyle display(BuildContext c) => TextStyle(
    fontSize: 28,
    height: 1.2,
    fontWeight: FontWeight.w700,
    color: c.xb.text,
  );
  static TextStyle title(BuildContext c) => TextStyle(
    fontSize: 20,
    height: 1.3,
    fontWeight: FontWeight.w700,
    color: c.xb.text,
  );
  static TextStyle subtitle(BuildContext c) => TextStyle(
    fontSize: 16,
    height: 1.35,
    fontWeight: FontWeight.w600,
    color: c.xb.text,
  );
  static TextStyle body(BuildContext c) =>
      TextStyle(fontSize: 14, height: 1.45, color: c.xb.text);
  static TextStyle caption(BuildContext c) =>
      TextStyle(fontSize: 12, height: 1.35, color: c.xb.textMuted);
  static TextStyle number(BuildContext c, {double size = 22}) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w700,
    color: c.xb.text,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// Tests only (test/xboard_qa): font family bundled by the screenshot tests,
/// so text renders as real glyphs instead of test boxes. null in the app.
String? debugXbFontFamily;

/// Tests only: replaces the fallback list with the families the tests
/// actually loaded. (In `flutter test` an unknown family such as 'Noto Sans'
/// resolves to the box-glyph test font, which then hides the CJK font.)
/// null in the app.
List<String>? debugXbFontFallback;

/// [s] on top of the surrounding text style, so the theme's font family and
/// script fallbacks survive (AnimatedDefaultTextStyle / an explicit family
/// replace them otherwise). For 'monospace' etc. the fallbacks still cover
/// CJK / Arabic glyphs.
TextStyle xbInheritFont(BuildContext context, TextStyle s) {
  final base = DefaultTextStyle.of(context).style;
  return base
      .merge(s)
      .copyWith(
        fontFamilyFallback: [
          ...?s.fontFamilyFallback,
          if (s.fontFamily != null && base.fontFamily != null) base.fontFamily!,
          ...(base.fontFamilyFallback ?? debugXbFontFallback ?? kFontFallback),
        ],
      );
}

ThemeData xbThemeData(Brightness brightness) {
  final x = XbPalette.of(brightness);
  final scheme = ColorScheme.fromSeed(
    seedColor: BrandConfig.primaryColor,
    brightness: brightness,
  ).copyWith(primary: x.primary, surface: x.surface, error: x.danger);
  final radius = BorderRadius.circular(XbRadius.md);
  return ThemeData(
    useMaterial3: true,
    // Round 7: system fonts first; these only help desktops missing a
    // script (Persian / Arabic / Thai). Nothing is bundled.
    fontFamily: debugXbFontFamily,
    fontFamilyFallback: debugXbFontFallback ?? kFontFallback,
    colorScheme: scheme,
    brightness: brightness,
    scaffoldBackgroundColor: x.bg,
    dividerColor: x.border,
    appBarTheme: AppBarTheme(
      backgroundColor: x.bg,
      surfaceTintColor: Colors.transparent,
      foregroundColor: x.text,
      elevation: 0,
      centerTitle: false,
      // An explicit TextStyle doesn't inherit the theme's font family /
      // fallbacks (QA: title rendered as boxes); pass them on.
      titleTextStyle: TextStyle(
        fontFamily: debugXbFontFamily,
        fontFamilyFallback: debugXbFontFallback ?? kFontFallback,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: x.text,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: x.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(XbRadius.lg),
        side: BorderSide(color: x.border),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: x.surfaceAlt,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: x.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: x.primary, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: TextStyle(
          fontFamily: debugXbFontFamily,
          fontFamilyFallback: debugXbFontFallback ?? kFontFallback,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: radius),
        side: BorderSide(color: x.border),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(XbRadius.pill),
      ),
      side: BorderSide(color: x.border),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: x.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: x.primarySoft,
      height: 64,
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: x.surface,
      indicatorColor: x.primarySoft,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: x.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(XbRadius.xl)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.windows: ZoomPageTransitionsBuilder(),
        TargetPlatform.linux: ZoomPageTransitionsBuilder(),
      },
    ),
  );
}
