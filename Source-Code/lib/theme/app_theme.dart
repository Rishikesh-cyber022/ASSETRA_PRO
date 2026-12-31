import 'package:flutter/material.dart';

/// Brand palette tokens for Assetra: Forest Green, Sage, Ivory, and Gold.
abstract final class AssetraPalette {
  static const forestDeep = Color(0xFF0E261C);
  static const forestPrimary = Color(0xFF1B4332);
  static const forestMid = Color(0xFF2D6A4F);

  static const sage = Color(0xFF6B8E6E);
  static const sageMuted = Color(0xFF93AF95);
  static const sageMist = Color(0xFFE6EFE4);
  static const sageBorder = Color(0xFFD2DFD0);

  static const ivory = Color(0xFFFAF7F0);
  static const ivoryCard = Color(0xFFFFFDF8);
  static const ivoryWarm = Color(0xFFF2ECE0);

  static const gold = Color(0xFFC9A227);
  static const goldBright = Color(0xFFE4C465);
  static const goldSoft = Color(0xFFF7EECA);

  static const darkSurface = Color(0xFF13261E);
  static const darkCard = Color(0xFF193127);
  static const darkBorder = Color(0xFF2A4A3C);
}

/// Light and dark Material 3 themes tailored to Assetra's visual identity.
abstract final class AppTheme {
  static ThemeData get light {
    final base = ColorScheme.fromSeed(
      seedColor: AssetraPalette.forestPrimary,
      brightness: Brightness.light,
    );

    final colorScheme = base.copyWith(
      primary: AssetraPalette.forestPrimary,
      onPrimary: AssetraPalette.ivoryCard,
      primaryContainer: AssetraPalette.sageMist,
      onPrimaryContainer: AssetraPalette.forestDeep,
      secondary: AssetraPalette.sage,
      onSecondary: AssetraPalette.ivoryCard,
      secondaryContainer: AssetraPalette.ivoryWarm,
      onSecondaryContainer: AssetraPalette.forestPrimary,
      tertiary: AssetraPalette.gold,
      onTertiary: AssetraPalette.forestDeep,
      tertiaryContainer: AssetraPalette.goldSoft,
      onTertiaryContainer: AssetraPalette.forestDeep,
      surface: AssetraPalette.ivoryCard,
      onSurface: AssetraPalette.forestDeep,
      surfaceContainerLowest: AssetraPalette.ivoryCard,
      surfaceContainerLow: AssetraPalette.ivory,
      surfaceContainer: AssetraPalette.ivoryWarm,
      surfaceContainerHigh: AssetraPalette.sageMist,
      onSurfaceVariant: const Color(0xFF4B6254),
      outline: AssetraPalette.sageMuted,
      outlineVariant: AssetraPalette.sageBorder,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: AssetraPalette.ivory,
      cardBackground: AssetraPalette.ivoryCard,
      cardBorder: AssetraPalette.sageBorder,
      navBackground: AssetraPalette.ivoryCard,
      navIndicator: AssetraPalette.sageMist,
      isDark: false,
    );
  }

  static ThemeData get dark {
    final base = ColorScheme.fromSeed(
      seedColor: AssetraPalette.forestPrimary,
      brightness: Brightness.dark,
    );

    final colorScheme = base.copyWith(
      primary: AssetraPalette.sageMuted,
      onPrimary: AssetraPalette.forestDeep,
      primaryContainer: AssetraPalette.forestMid,
      onPrimaryContainer: AssetraPalette.ivory,
      secondary: AssetraPalette.sage,
      onSecondary: AssetraPalette.forestDeep,
      secondaryContainer: AssetraPalette.darkCard,
      onSecondaryContainer: AssetraPalette.ivoryWarm,
      tertiary: AssetraPalette.goldBright,
      onTertiary: AssetraPalette.forestDeep,
      tertiaryContainer: const Color(0xFF3E3416),
      onTertiaryContainer: AssetraPalette.goldSoft,
      surface: AssetraPalette.darkCard,
      onSurface: AssetraPalette.ivory,
      surfaceContainerLowest: AssetraPalette.forestDeep,
      surfaceContainerLow: AssetraPalette.darkSurface,
      surfaceContainer: AssetraPalette.darkCard,
      surfaceContainerHigh: const Color(0xFF213F32),
      onSurfaceVariant: const Color(0xFFB5C7B6),
      outline: AssetraPalette.sage,
      outlineVariant: AssetraPalette.darkBorder,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: AssetraPalette.forestDeep,
      cardBackground: AssetraPalette.darkCard,
      cardBorder: AssetraPalette.darkBorder,
      navBackground: AssetraPalette.darkSurface,
      navIndicator: const Color(0xFF234737),
      isDark: true,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color cardBackground,
    required Color cardBorder,
    required Color navBackground,
    required Color navIndicator,
    required bool isDark,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: cardBackground,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: cardBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AssetraPalette.darkSurface : AssetraPalette.ivory,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: isDark ? AssetraPalette.goldBright : AssetraPalette.forestPrimary,
            width: 1.8,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.error, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? AssetraPalette.goldBright : AssetraPalette.forestPrimary,
          foregroundColor: isDark ? AssetraPalette.forestDeep : AssetraPalette.ivoryCard,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: 0.2),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: cardBorder, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? AssetraPalette.darkSurface : AssetraPalette.ivoryWarm,
        selectedColor: isDark ? AssetraPalette.forestMid : AssetraPalette.forestPrimary,
        labelStyle: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        secondaryLabelStyle: TextStyle(
          color: isDark ? AssetraPalette.ivory : AssetraPalette.ivoryCard,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: cardBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBackground,
        indicatorColor: navIndicator,
        elevation: 0,
        height: 74,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? (isDark ? AssetraPalette.goldBright : AssetraPalette.forestPrimary)
                : colorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected
                ? (isDark ? AssetraPalette.goldBright : AssetraPalette.forestPrimary)
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AssetraPalette.forestPrimary,
        contentTextStyle: const TextStyle(color: AssetraPalette.ivoryCard, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
