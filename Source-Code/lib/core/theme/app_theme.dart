import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Unified brand palette combining Forest Green, Mint, Sage, Ivory, and Gold.
abstract final class AssetraPalette {
  // Primary Forest Green hierarchy (Prompts 05 + Brand spec)
  static const forestPrimary = Color(0xFF176B4D);
  static const forestDeep = Color(0xFF0E291F);
  static const forestRich = Color(0xFF1B4332);
  static const forestMid = Color(0xFF2D6A4F);

  // Mint & Sage accents
  static const mint = Color(0xFFDDF5E8);
  static const sage = Color(0xFF6B8E6E);
  static const sageMuted = Color(0xFF94B09A);
  static const sageBorder = Color(0xFFD0E2D6);

  // Clean surfaces & Ivory warmth
  static const background = Color(0xFFF7FAF8);
  static const ivory = Color(0xFFFAF7F0);
  static const surfaceWhite = Color(0xFFFFFFFF);
  static const surfaceWarm = Color(0xFFF2F6F3);

  // Metallic Gold accents (Logo, badges, highlights)
  static const gold = Color(0xFFC9A227);
  static const goldBright = Color(0xFFE4C465);
  static const goldSoft = Color(0xFFF7EECA);

  // Semantic statuses
  static const warningAmber = Color(0xFFD97706);
  static const dangerCrimson = Color(0xFFB42318);
  static const infoTeal = Color(0xFF0E7490);

  // Dark mode surfaces
  static const darkBackground = Color(0xFF0B1913);
  static const darkSurface = Color(0xFF12261D);
  static const darkCard = Color(0xFF183126);
  static const darkBorder = Color(0xFF284839);
}

/// Material 3 Light & Dark design system for Assetra.
abstract final class AppTheme {
  static TextTheme _buildTextTheme(TextTheme base, Color textColor, Color subColor) {
    TextTheme themed;
    try {
      themed = GoogleFonts.plusJakartaSansTextTheme(base);
    } catch (_) {
      themed = base;
    }
    return themed.apply(bodyColor: textColor, displayColor: textColor).copyWith(
          headlineMedium: themed.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: textColor,
          ),
          headlineSmall: themed.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: textColor,
          ),
          titleLarge: themed.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: textColor,
          ),
          titleMedium: themed.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
          bodyMedium: themed.bodyMedium?.copyWith(
            color: textColor,
            height: 1.4,
          ),
          bodySmall: themed.bodySmall?.copyWith(
            color: subColor,
            height: 1.35,
          ),
        );
  }

  static ThemeData get light {
    final base = ColorScheme.fromSeed(
      seedColor: AssetraPalette.forestPrimary,
      brightness: Brightness.light,
    );

    final scheme = base.copyWith(
      primary: AssetraPalette.forestPrimary,
      onPrimary: AssetraPalette.surfaceWhite,
      primaryContainer: AssetraPalette.mint,
      onPrimaryContainer: AssetraPalette.forestDeep,
      secondary: AssetraPalette.sage,
      onSecondary: AssetraPalette.surfaceWhite,
      secondaryContainer: AssetraPalette.surfaceWarm,
      onSecondaryContainer: AssetraPalette.forestRich,
      tertiary: AssetraPalette.gold,
      onTertiary: AssetraPalette.forestDeep,
      tertiaryContainer: AssetraPalette.goldSoft,
      onTertiaryContainer: AssetraPalette.forestDeep,
      surface: AssetraPalette.surfaceWhite,
      onSurface: AssetraPalette.forestDeep,
      surfaceContainerLowest: AssetraPalette.surfaceWhite,
      surfaceContainerLow: AssetraPalette.background,
      surfaceContainer: AssetraPalette.surfaceWarm,
      surfaceContainerHigh: AssetraPalette.mint,
      onSurfaceVariant: const Color(0xFF476053),
      outline: AssetraPalette.sageMuted,
      outlineVariant: AssetraPalette.sageBorder,
    );

    return _assemble(
      scheme: scheme,
      scaffoldBg: AssetraPalette.background,
      cardBg: AssetraPalette.surfaceWhite,
      cardBorder: AssetraPalette.sageBorder,
      navBg: AssetraPalette.surfaceWhite,
      navIndicator: AssetraPalette.mint,
      isDark: false,
    );
  }

  static ThemeData get dark {
    final base = ColorScheme.fromSeed(
      seedColor: AssetraPalette.forestPrimary,
      brightness: Brightness.dark,
    );

    final scheme = base.copyWith(
      primary: const Color(0xFF6DD3A4),
      onPrimary: AssetraPalette.forestDeep,
      primaryContainer: AssetraPalette.forestRich,
      onPrimaryContainer: AssetraPalette.mint,
      secondary: AssetraPalette.sageMuted,
      onSecondary: AssetraPalette.forestDeep,
      secondaryContainer: AssetraPalette.darkCard,
      onSecondaryContainer: AssetraPalette.ivory,
      tertiary: AssetraPalette.goldBright,
      onTertiary: AssetraPalette.forestDeep,
      tertiaryContainer: const Color(0xFF3E3416),
      onTertiaryContainer: AssetraPalette.goldSoft,
      surface: AssetraPalette.darkCard,
      onSurface: AssetraPalette.ivory,
      surfaceContainerLowest: AssetraPalette.darkBackground,
      surfaceContainerLow: AssetraPalette.darkSurface,
      surfaceContainer: AssetraPalette.darkCard,
      surfaceContainerHigh: const Color(0xFF204133),
      onSurfaceVariant: const Color(0xFFB4C9BC),
      outline: AssetraPalette.sage,
      outlineVariant: AssetraPalette.darkBorder,
    );

    return _assemble(
      scheme: scheme,
      scaffoldBg: AssetraPalette.darkBackground,
      cardBg: AssetraPalette.darkCard,
      cardBorder: AssetraPalette.darkBorder,
      navBg: AssetraPalette.darkSurface,
      navIndicator: const Color(0xFF224938),
      isDark: true,
    );
  }

  static ThemeData _assemble({
    required ColorScheme scheme,
    required Color scaffoldBg,
    required Color cardBg,
    required Color cardBorder,
    required Color navBg,
    required Color navIndicator,
    required bool isDark,
  }) {
    final baseText = isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme;
    final textTheme = _buildTextTheme(baseText, scheme.onSurface, scheme.onSurfaceVariant);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: cardBg,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: cardBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AssetraPalette.darkSurface : AssetraPalette.ivory,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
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
          borderSide: BorderSide(color: scheme.error, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? AssetraPalette.goldBright : AssetraPalette.forestPrimary,
          foregroundColor: isDark ? AssetraPalette.forestDeep : AssetraPalette.surfaceWhite,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: BorderSide(color: cardBorder, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? AssetraPalette.darkSurface : AssetraPalette.surfaceWarm,
        selectedColor: isDark ? AssetraPalette.forestMid : AssetraPalette.forestPrimary,
        labelStyle: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        secondaryLabelStyle: const TextStyle(
          color: AssetraPalette.surfaceWhite,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: cardBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBg,
        indicatorColor: navIndicator,
        elevation: 0,
        height: 74,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            color: selected
                ? (isDark ? AssetraPalette.goldBright : AssetraPalette.forestPrimary)
                : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected
                ? (isDark ? AssetraPalette.goldBright : AssetraPalette.forestPrimary)
                : scheme.onSurfaceVariant,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AssetraPalette.forestRich,
        contentTextStyle: const TextStyle(
          color: AssetraPalette.surfaceWhite,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
