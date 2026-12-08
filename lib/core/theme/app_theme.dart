import 'package:flutter/material.dart';

/// Material 3 light and dark themes for Clothify's editorial fashion palette.
abstract final class AppTheme {
  static const Color _terracotta = Color(0xFFC26D4A);
  static const Color _charcoal = Color(0xFF18181B);
  static const Color _alabaster = Color(0xFFFAF8F5);
  static const Color _surfaceLight = Color(0xFFFFFFFF);
  static const Color _surfaceVariantLight = Color(0xFFF1ECE4);
  static const Color _darkBg = Color(0xFF121214);
  static const Color _darkSurface = Color(0xFF1C1C20);
  static const Color _darkSurfaceVariant = Color(0xFF27272C);
  static const Color _sage = Color(0xFF2E7D5B);
  static const Color _crimson = Color(0xFFB91C1C);

  static ThemeData light() {
    const colorScheme = ColorScheme.light(
      primary: _charcoal,
      onPrimary: Colors.white,
      primaryContainer: _surfaceVariantLight,
      onPrimaryContainer: _charcoal,
      secondary: _terracotta,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFF6E3DA),
      onSecondaryContainer: Color(0xFF5A2A16),
      tertiary: _sage,
      onTertiary: Colors.white,
      surface: _surfaceLight,
      onSurface: _charcoal,
      surfaceContainerHighest: _surfaceVariantLight,
      onSurfaceVariant: Color(0xFF52525B),
      outline: Color(0xFFD4D0C8),
      error: _crimson,
      onError: Colors.white,
    );

    return _buildTheme(colorScheme, _alabaster);
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme.dark(
      primary: Color(0xFFF4F4F5),
      onPrimary: _charcoal,
      primaryContainer: _darkSurfaceVariant,
      onPrimaryContainer: Color(0xFFF4F4F5),
      secondary: Color(0xFFE08B67),
      onSecondary: _charcoal,
      secondaryContainer: Color(0xFF4A2516),
      onSecondaryContainer: Color(0xFFFDE8DE),
      tertiary: Color(0xFF5BB98C),
      onTertiary: _charcoal,
      surface: _darkSurface,
      onSurface: Color(0xFFF4F4F5),
      surfaceContainerHighest: _darkSurfaceVariant,
      onSurfaceVariant: Color(0xFFA1A1AA),
      outline: Color(0xFF3F3F46),
      error: Color(0xFFF87171),
      onError: _charcoal,
    );

    return _buildTheme(colorScheme, _darkBg);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme, Color scaffoldBg) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.45)),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outline.withValues(alpha: 0.7)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.secondaryContainer,
      ),
    );
  }
}
