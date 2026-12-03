import 'package:flutter/material.dart';

/// App name shown in the UI. Chosen 2026-11-25 ("دولة القراء").
/// Don't use "إذاعة القرآن الكريم": it's the official Maspero station name
/// (store-rejection / impersonation risk), even though the Figma uses it.
const kAppName = 'دولة القراء';

/// Tokens from the Figma file "Holy Quran Radio" (variables + frames).
abstract final class AppColors {
  static const ink = Color(0xFF121212); // typography/haeding, input/black
  static const paper = Color(0xFFFFFFFF);
  static const liveRed = Color(0xFFDA3C1F); // iocn/main
  static const stroke = Color(0xFFB3B3B3); // strok/gray
  static const wood = Color(0xFF6B3F22);
  static const brass = Color(0xFFC88A3D);
  static const muted = Color(0xFF8A8A8A);
  static const textMuted = Color(0xFF6E6A64); // landing-page secondary text
  static const liveRedDark = Color(0xFFB23B27); // pressed/hover of liveRed
  static const cardBg = Color(0x268D5932); // rgba(141,89,50,.15) reciter card
  // Dark theme (branding palette, 2026-11-25).
  static const cream = Color(0xFFEFE3C8);
  static const walnut = Color(0xFF4A2C1A);
  static const walnutDeep = Color(0xFF1C1714); // "bakelite"
}

/// Bundled font (decision 2026-12-03): IBM Plex Sans Arabic, SIL OFL 1.1.
/// Covers Arabic and Latin, so one family serves both locales.
const kFontFamily = 'IBMPlexSansArabic';

/// Light = the Figma landing page (white paper, ink text).
ThemeData buildAppTheme() => _theme(Brightness.light);

/// Dark = the radio's world: #121212 ink background, walnut surfaces,
/// cream text, brass accents (decision 2026-12-03, plan §5 tab 4).
ThemeData buildDarkTheme() => _theme(Brightness.dark);

ThemeData _theme(Brightness b) {
  final dark = b == Brightness.dark;
  final bg = dark ? AppColors.ink : AppColors.paper;
  final fg = dark ? AppColors.cream : AppColors.ink;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.wood,
    brightness: b,
  ).copyWith(
    primary: fg,
    onPrimary: bg,
    surface: bg,
    onSurface: fg,
    secondary: AppColors.brass,
    error: AppColors.liveRed,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    fontFamily: kFontFamily,
    scaffoldBackgroundColor: bg,
    colorScheme: scheme,
    dividerColor: dark ? AppColors.walnut : AppColors.stroke,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? AppColors.walnutDeep : AppColors.paper,
      indicatorColor: AppColors.brass.withValues(alpha: dark ? 0.35 : 0.25),
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStatePropertyAll(IconThemeData(color: fg)),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: kFontFamily,
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: fg,
        ),
      ),
    ),
  );
}

/// Radio-screen palette. Label/arrow/dot/glow values are from Figma; the
/// wood tones are sampled from the radio photo (it's a raster in Figma).
abstract final class RadioColors {
  static const backdrop = Color(0xFFF3E9DA);
  static const woodLight = Color(0xFF9A6233);
  static const woodDark = Color(0xFF4E2A14);
  static const panel = Color(0xFF3A2010);
  static const brass = Color(0xFFD9A35B);
  static const brassDark = Color(0xFF8C5A22);
  static const glass = Color(0xFF2A1A0E);
  static const needle = Color(0xFFFF8A1F);
  static const label = Color(0xFFF1D8BD); // key labels
  static const labelWarm = Color(0xFFEEB97E); // "اختيار القارئ", "الصوت"
  static const arrow = Color(0xFFFFC36F); // dial ‹ › and list accents
  static const glow = Color(0xFFFF9D3A); // selected card glow
  static const dotIdle = Color(0xFF8D5932); // idle selection dot / borders
  static const cardIdleBg = Color(0x4023130A); // rgba(35,19,10,.25)
  static const cardActiveBorder = Color(0xCCFFE4BB); // rgba(255,228,187,.8)
  static const sheetBg = Color(0xFF24150B);
}
