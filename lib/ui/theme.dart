import 'package:material_ui/material_ui.dart';

/// Hệ màu "sổ tay du lịch": cam hoàng hôn, xanh mực, nền cát, điểm xanh ngọc.
abstract final class AppColors {
  static const coral = Color(0xFFE8603C);
  static const ink = Color(0xFF1F2A44);
  static const sand = Color(0xFFFBF6EE);
  static const jade = Color(0xFF2A8C7F);
  static const amber = Color(0xFFF4A259);
}

const _font = 'BeVietnamPro';

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = ColorScheme.fromSeed(seedColor: AppColors.coral, brightness: brightness);
  final scheme = dark
      ? base.copyWith(
          primary: const Color(0xFFFF8A65),
          onPrimary: const Color(0xFF3A0E00),
          primaryContainer: const Color(0xFF6B2A15),
          onPrimaryContainer: const Color(0xFFFFDCCF),
          secondary: const Color(0xFFB8C4E0),
          onSecondary: const Color(0xFF1F2A44),
          secondaryContainer: const Color(0xFF2E3A58),
          onSecondaryContainer: const Color(0xFFDCE3F2),
          tertiary: const Color(0xFF6FD3C3),
          tertiaryContainer: const Color(0xFF14453F),
          onTertiaryContainer: const Color(0xFFCDEFE9),
          surface: const Color(0xFF151A24),
          onSurface: const Color(0xFFEEF0F5),
          onSurfaceVariant: const Color(0xFFA9AFBD),
          surfaceContainerLowest: const Color(0xFF10141C),
          surfaceContainerLow: const Color(0xFF1B2130),
          surfaceContainer: const Color(0xFF202737),
          surfaceContainerHigh: const Color(0xFF262E40),
          surfaceContainerHighest: const Color(0xFF2E3749),
          outline: const Color(0xFF4A5163),
          outlineVariant: const Color(0xFF333A4A),
        )
      : base.copyWith(
          primary: AppColors.coral,
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFFFFDCCF),
          onPrimaryContainer: const Color(0xFF5A1A08),
          secondary: AppColors.ink,
          onSecondary: Colors.white,
          secondaryContainer: const Color(0xFFDCE3F2),
          onSecondaryContainer: AppColors.ink,
          tertiary: AppColors.jade,
          tertiaryContainer: const Color(0xFFCDEFE9),
          onTertiaryContainer: const Color(0xFF0D3B35),
          surface: AppColors.sand,
          onSurface: AppColors.ink,
          onSurfaceVariant: const Color(0xFF5E6474),
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: const Color(0xFFF7F0E6),
          surfaceContainer: const Color(0xFFF3EADD),
          surfaceContainerHigh: const Color(0xFFEFE4D5),
          surfaceContainerHighest: const Color(0xFFE9DCCB),
          outline: const Color(0xFFCBBBA8),
          outlineVariant: const Color(0xFFE6DACA),
        );

  final textTheme = ThemeData(brightness: brightness).textTheme.apply(
        fontFamily: _font,
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      );

  final radius = BorderRadius.circular(16);
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: _font,
    scaffoldBackgroundColor: scheme.surface,
    textTheme: textTheme.copyWith(
      headlineLarge: textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
      headlineMedium: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
      headlineSmall: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3),
      titleLarge: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: _font,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? scheme.surfaceContainerHigh : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: scheme.outlineVariant)),
      enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: scheme.outlineVariant)),
      focusedBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: scheme.primary, width: 1.6)),
      disabledBorder: OutlineInputBorder(
          borderRadius: radius, borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5))),
      errorBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: scheme.error)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: scheme.error, width: 1.6)),
      prefixIconColor: scheme.onSurfaceVariant,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: const TextStyle(fontFamily: _font, fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: radius),
        side: BorderSide(color: scheme.outline),
        textStyle: const TextStyle(fontFamily: _font, fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        textStyle: const TextStyle(fontFamily: _font, fontWeight: FontWeight.w700),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.secondary,
      foregroundColor: scheme.onSecondary,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      extendedTextStyle: const TextStyle(fontFamily: _font, fontWeight: FontWeight.w700),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(color: scheme.outlineVariant),
      labelStyle: TextStyle(fontFamily: _font, fontWeight: FontWeight.w600, color: scheme.onSurface),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? scheme.surfaceContainerLow : Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.primaryContainer,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: _font,
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: scheme.secondary,
        selectedForegroundColor: scheme.onSecondary,
        textStyle: const TextStyle(fontFamily: _font, fontWeight: FontWeight.w600),
      ),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    listTileTheme: const ListTileThemeData(contentPadding: EdgeInsets.symmetric(horizontal: 16)),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
    ),
  );
}
