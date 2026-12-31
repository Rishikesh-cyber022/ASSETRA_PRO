import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_spacing.dart';

/// Unified brand palette combining Forest Green, Mint, Sage, Ivory, and Gold.
abstract final class AssetraPalette {
  // Primary Forest Green hierarchy
  static const forestPrimary = Color(0xFF176B4D);
  static const forestDeep = Color(0xFF0E291F);
  static const forestRich = Color(0xFF1B4332);
  static const forestMid = Color(0xFF2D6A4F);
  static const leafLight = Color(0xFF478968);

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
  static const onSurfaceMutedLight = Color(0xFF476053);

  // Metallic Gold accents
  static const gold = Color(0xFFC9A227);
  static const goldBright = Color(0xFFE4C465);
  static const goldDeep = Color(0xFF9E7B16);
  static const goldSoft = Color(0xFFF7EECA);

  // Semantic statuses
  static const warningAmber = Color(0xFFD97706);
  static const dangerCrimson = Color(0xFFB42318);
  static const infoTeal = Color(0xFF0E7490);

  // Dark mode surfaces
  static const darkBackground = Color(0xFF0B1913);
  static const darkSurface = Color(0xFF12261D);
  static const darkCard = Color(0xFF183126);
  static const darkSurfaceHigh = Color(0xFF204133);
  static const darkBorder = Color(0xFF284839);
  static const darkPrimaryMint = Color(0xFF6DD3A4);
  static const darkGoldContainer = Color(0xFF3E3416);
  static const darkNavIndicator = Color(0xFF224938);
  static const onSurfaceMutedDark = Color(0xFFB4C9BC);
}

/// Shared gradient & elevation presets so visual surfaces remain consistent.
abstract final class AssetraGradients {
  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AssetraPalette.forestDeep,
      AssetraPalette.forestPrimary,
      AssetraPalette.forestRich,
    ],
  );
}

abstract final class AssetraShadows {
  static List<BoxShadow> softCard({required bool isDark}) => [
        BoxShadow(
          color: AssetraPalette.forestDeep.withValues(alpha: isDark ? 0.24 : 0.05),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> heroCard() => [
        BoxShadow(
          color: AssetraPalette.forestDeep.withValues(alpha: 0.22),
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
      ];
}

/// Theme-aware brand extension providing constant semantic tokens for widgets.
@immutable
class AssetraColors extends ThemeExtension<AssetraColors> {
  const AssetraColors({
    required this.cardSurface,
    required this.subtleSurface,
    required this.cardBorder,
    required this.goldContainer,
    required this.onGoldContainer,
    required this.accentGreen,
    required this.mutedText,
    required this.isDark,
  });

  final Color cardSurface;
  final Color subtleSurface;
  final Color cardBorder;
  final Color goldContainer;
  final Color onGoldContainer;
  final Color accentGreen;
  final Color mutedText;
  final bool isDark;

  Color get mintContainer =>
      isDark ? AssetraPalette.darkSurfaceHigh : AssetraPalette.mint;

  Color get surfaceHighlight =>
      isDark ? AssetraPalette.darkSurfaceHigh : AssetraPalette.ivory;

  static const light = AssetraColors(
    cardSurface: AssetraPalette.surfaceWhite,
    subtleSurface: AssetraPalette.surfaceWarm,
    cardBorder: AssetraPalette.sageBorder,
    goldContainer: AssetraPalette.goldSoft,
    onGoldContainer: AssetraPalette.forestDeep,
    accentGreen: AssetraPalette.forestPrimary,
    mutedText: AssetraPalette.onSurfaceMutedLight,
    isDark: false,
  );

  static const dark = AssetraColors(
    cardSurface: AssetraPalette.darkCard,
    subtleSurface: AssetraPalette.darkSurface,
    cardBorder: AssetraPalette.darkBorder,
    goldContainer: AssetraPalette.darkGoldContainer,
    onGoldContainer: AssetraPalette.goldBright,
    accentGreen: AssetraPalette.darkPrimaryMint,
    mutedText: AssetraPalette.onSurfaceMutedDark,
    isDark: true,
  );

  @override
  AssetraColors copyWith({
    Color? cardSurface,
    Color? subtleSurface,
    Color? cardBorder,
    Color? goldContainer,
    Color? onGoldContainer,
    Color? accentGreen,
    Color? mutedText,
    bool? isDark,
  }) {
    return AssetraColors(
      cardSurface: cardSurface ?? this.cardSurface,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      cardBorder: cardBorder ?? this.cardBorder,
      goldContainer: goldContainer ?? this.goldContainer,
      onGoldContainer: onGoldContainer ?? this.onGoldContainer,
      accentGreen: accentGreen ?? this.accentGreen,
      mutedText: mutedText ?? this.mutedText,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  AssetraColors lerp(ThemeExtension<AssetraColors>? other, double t) {
    if (other is! AssetraColors) return this;
    return AssetraColors(
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      goldContainer: Color.lerp(goldContainer, other.goldContainer, t)!,
      onGoldContainer: Color.lerp(onGoldContainer, other.onGoldContainer, t)!,
      accentGreen: Color.lerp(accentGreen, other.accentGreen, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension AssetraThemeX on BuildContext {
  AssetraColors get assetraColors =>
      Theme.of(this).extension<AssetraColors>() ?? AssetraColors.light;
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
            letterSpacing: -0.2,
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
      onSurfaceVariant: AssetraPalette.onSurfaceMutedLight,
      outline: AssetraPalette.sageMuted,
      outlineVariant: AssetraPalette.sageBorder,
    );

    return _assemble(
      scheme: scheme,
      brandExt: AssetraColors.light,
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
      primary: AssetraPalette.darkPrimaryMint,
      onPrimary: AssetraPalette.forestDeep,
      primaryContainer: AssetraPalette.forestRich,
      onPrimaryContainer: AssetraPalette.mint,
      secondary: AssetraPalette.sageMuted,
      onSecondary: AssetraPalette.forestDeep,
      secondaryContainer: AssetraPalette.darkCard,
      onSecondaryContainer: AssetraPalette.ivory,
      tertiary: AssetraPalette.goldBright,
      onTertiary: AssetraPalette.forestDeep,
      tertiaryContainer: AssetraPalette.darkGoldContainer,
      onTertiaryContainer: AssetraPalette.goldSoft,
      surface: AssetraPalette.darkCard,
      onSurface: AssetraPalette.ivory,
      surfaceContainerLowest: AssetraPalette.darkBackground,
      surfaceContainerLow: AssetraPalette.darkSurface,
      surfaceContainer: AssetraPalette.darkCard,
      surfaceContainerHigh: AssetraPalette.darkSurfaceHigh,
      onSurfaceVariant: AssetraPalette.onSurfaceMutedDark,
      outline: AssetraPalette.sage,
      outlineVariant: AssetraPalette.darkBorder,
    );

    return _assemble(
      scheme: scheme,
      brandExt: AssetraColors.dark,
      scaffoldBg: AssetraPalette.darkBackground,
      cardBg: AssetraPalette.darkCard,
      cardBorder: AssetraPalette.darkBorder,
      navBg: AssetraPalette.darkSurface,
      navIndicator: AssetraPalette.darkNavIndicator,
      isDark: true,
    );
  }

  static ThemeData _assemble({
    required ColorScheme scheme,
    required AssetraColors brandExt,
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
      extensions: [brandExt],
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: cardBg,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgBorder,
          side: BorderSide(color: cardBorder, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: cardBorder,
        thickness: 1,
        space: AppSpacing.xl,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlBorder),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardBg,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AssetraPalette.darkSurface : AssetraPalette.ivory,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.mdBorder,
          borderSide: BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdBorder,
          borderSide: BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdBorder,
          borderSide: BorderSide(
            color: isDark ? AssetraPalette.goldBright : AssetraPalette.forestPrimary,
            width: 1.8,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdBorder,
          borderSide: BorderSide(color: scheme.error, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? AssetraPalette.goldBright : AssetraPalette.forestPrimary,
          foregroundColor: isDark ? AssetraPalette.forestDeep : AssetraPalette.surfaceWhite,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBorder),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: AppSpacing.md),
          side: BorderSide(color: cardBorder, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBorder),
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
        indicatorShape: RoundedRectangleBorder(borderRadius: AppRadius.mdBorder),
        elevation: 0,
        height: 72,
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
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBorder),
      ),
    );
  }
}
