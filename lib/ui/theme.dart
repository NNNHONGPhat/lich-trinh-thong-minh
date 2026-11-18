import 'package:material_ui/material_ui.dart';

/// Phong cách C "ấm áp – du lịch": nền kem, cam san hô, chữ nâu ấm, điểm xanh ngọc.
abstract final class AppColors {
  static const coral = Color(0xFFF2643A);
  static const coralDeep = Color(0xFFB83E17);
  static const ink = Color(0xFF2A1A12);
  static const sand = Color(0xFFFFF8F1);
  static const jade = Color(0xFF0F766E);
  static const amber = Color(0xFFF4A259);
  static const muted = Color(0xFF7A6558);
  static const line = Color(0xFFF1E2D6);
}

const _font = 'BeVietnamPro';

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = ColorScheme.fromSeed(seedColor: AppColors.coral, brightness: brightness);
  final scheme = dark
      ? base.copyWith(
          primary: const Color(0xFFFF8A5C),
          onPrimary: const Color(0xFF3A0E00),
          primaryContainer: const Color(0xFF6B2A15),
          onPrimaryContainer: const Color(0xFFFFDCCF),
          secondary: const Color(0xFF5FC7B8),
          onSecondary: const Color(0xFF00201C),
          secondaryContainer: const Color(0xFF14453F),
          onSecondaryContainer: const Color(0xFFCDEFE9),
          tertiary: const Color(0xFF6FD3C3),
          tertiaryContainer: const Color(0xFF14453F),
          onTertiaryContainer: const Color(0xFFCDEFE9),
          surface: const Color(0xFF17110E),
          onSurface: const Color(0xFFF5EDE6),
          onSurfaceVariant: const Color(0xFFC2B0A4),
          surfaceContainerLowest: const Color(0xFF120D0A),
          surfaceContainerLow: const Color(0xFF211814),
          surfaceContainer: const Color(0xFF281E19),
          surfaceContainerHigh: const Color(0xFF30241E),
          surfaceContainerHighest: const Color(0xFF3A2C25),
          outline: const Color(0xFF6B574B),
          outlineVariant: const Color(0xFF3F3029),
        )
      : base.copyWith(
          primary: const Color(0xFFD14A22), // cam san hô đậm: chữ trắng đủ tương phản
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFFFFDCCF),
          onPrimaryContainer: const Color(0xFF5A1A08),
          secondary: AppColors.jade,
          onSecondary: Colors.white,
          secondaryContainer: const Color(0xFFE3F2EF),
          onSecondaryContainer: const Color(0xFF0D3B35),
          tertiary: AppColors.jade,
          tertiaryContainer: const Color(0xFFCDEFE9),
          onTertiaryContainer: const Color(0xFF0D3B35),
          surface: AppColors.sand,
          onSurface: AppColors.ink,
          onSurfaceVariant: AppColors.muted,
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: const Color(0xFFFCF1E7),
          surfaceContainer: const Color(0xFFF9EBDF),
          surfaceContainerHigh: const Color(0xFFF5E4D6),
          surfaceContainerHighest: const Color(0xFFEFDACA),
          outline: const Color(0xFFD9C3B3),
          outlineVariant: AppColors.line,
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
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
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
        selectedBackgroundColor: scheme.primary,
        selectedForegroundColor: scheme.onPrimary,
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
