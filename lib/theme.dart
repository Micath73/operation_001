import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Marian Blue & Liturgical Gold Palette Tokens
  static const Color marianBlueLight = Color(0xFF2E5C8A);
  static const Color marianBlueDark = Color(0xFF6FA3D6);
  static const Color softGoldLight = Color(0xFFC9A959);
  static const Color softGoldDark = Color(0xFFD4B76A);

  static const Color sacramentalCream = Color(0xFFF9F7F2);
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkCard = Color(0xFF252525);

  static const Color textDark = Color(0xFF1A1A1A);
  static const Color textLight = Color(0xFFE8E6E1);
  static const Color textMutedLight = Color(0xFF757575);
  static const Color textMutedDark = Color(0xFFA0A0A0);

  // Unified Text Theme with English & Amharic Font Fallbacks
  static TextTheme _buildTextTheme(Color bodyColor, Color headlineColor) {
    final List<String> fontFallbacks = [
      GoogleFonts.notoSerifEthiopic().fontFamily!,
      GoogleFonts.abyssinicaSil().fontFamily!,
    ];

    TextStyle serif(double size, FontWeight w, double h, Color c) =>
        GoogleFonts.notoSerif(
          textStyle: TextStyle(
            fontSize: size,
            fontWeight: w,
            height: h,
            letterSpacing: 0,
            color: c,
            fontFamilyFallback: fontFallbacks,
          ),
        );

    TextStyle sans(double size, FontWeight w, double h, Color c) =>
        GoogleFonts.notoSans(
          textStyle: TextStyle(
            fontSize: size,
            fontWeight: w,
            height: h,
            letterSpacing: 0,
            color: c,
            fontFamilyFallback: fontFallbacks,
          ),
        );

    return TextTheme(
      displayLarge: GoogleFonts.notoSerif(
        textStyle: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          height: 1.2,
          color: headlineColor,
          fontFamilyFallback: fontFallbacks,
        ),
      ),
      headlineLarge: GoogleFonts.notoSerif(
        textStyle: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          height: 1.3,
          color: headlineColor,
          fontFamilyFallback: fontFallbacks,
        ),
      ),
      titleLarge: GoogleFonts.notoSerif(
        textStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          height: 1.4,
          color: headlineColor,
          fontFamilyFallback: fontFallbacks,
        ),
      ),
      bodyLarge: GoogleFonts.notoSerif(
        textStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w400,
          height: 1.6,
          color: bodyColor,
          fontFamilyFallback: fontFallbacks,
        ),
      ),
      bodyMedium: GoogleFonts.notoSerif(
        textStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 1.6,
          color: bodyColor,
          fontFamilyFallback: fontFallbacks,
        ),
      ),
      labelSmall: GoogleFonts.notoSans(
        textStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          height: 1.5,
          color: bodyColor.withAlpha(178),
          fontFamilyFallback: fontFallbacks,
        ),
      ),
      headlineMedium: serif(22, FontWeight.w600, 1.3, headlineColor),
      titleMedium: serif(17, FontWeight.w600, 1.4, bodyColor),
      titleSmall: serif(15, FontWeight.w600, 1.4, bodyColor),
      bodySmall: serif(14, FontWeight.w400, 1.5, bodyColor.withAlpha(204)),
      labelLarge: sans(14, FontWeight.w600, 1.5, bodyColor),
      labelMedium: sans(13, FontWeight.w500, 1.5, bodyColor),
    );
  }

  static ColorScheme _enrich(ColorScheme b) {
    final dark = b.brightness == Brightness.dark;
    Color tint(Color c, double a) =>
        Color.alphaBlend(c.withValues(alpha: a), b.surface);
    Color step(double t) =>
        Color.lerp(b.surface, b.surfaceContainerHighest, t)!;
    return b.copyWith(
      primaryContainer: tint(b.primary, dark ? 0.28 : 0.14),
      onPrimaryContainer: b.onSurface,
      secondaryContainer: tint(b.secondary, dark ? 0.22 : 0.16),
      onSecondaryContainer: b.onSurface,
      surfaceContainerLow: step(0.30),
      surfaceContainer: step(0.55),
      surfaceContainerHigh: step(0.78),
      outlineVariant: Color.alphaBlend(
        b.onSurface.withValues(alpha: 0.12),
        b.surface,
      ),
    );
  }

  static final ColorScheme _lightScheme = _enrich(
    const ColorScheme.light(
      primary: marianBlueLight,
      onPrimary: Colors.white,
      secondary: softGoldLight,
      onSecondary: textDark,
      surface: sacramentalCream,
      surfaceContainerHighest: Colors.white,
      onSurface: textDark,
      onSurfaceVariant: textMutedLight,
      outline: Color(0xFFB0B5BD),
    ),
  );

  static final ColorScheme _darkScheme = _enrich(
    const ColorScheme.dark(
      primary: marianBlueDark,
      onPrimary: Color(0xFF0D1B2A),
      secondary: softGoldDark,
      onSecondary: Color(0xFF0D1B2A),
      surface: darkSurface,
      surfaceContainerHighest: darkCard,
      onSurface: textLight,
      onSurfaceVariant: textMutedDark,
      outline: Color(0xFF4A4F57),
    ),
  );

  static BottomSheetThemeData _sheetTheme(ColorScheme cs) =>
      BottomSheetThemeData(
        backgroundColor: cs.surfaceContainerHighest,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      );

  static ChipThemeData _chipTheme(ColorScheme cs) => ChipThemeData(
    backgroundColor: cs.surfaceContainerLow,
    selectedColor: cs.secondaryContainer,
    side: BorderSide(color: cs.outlineVariant),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );

  // --- LIGHT THEME ---
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: Colors.white,
    colorScheme: _lightScheme,
    bottomSheetTheme: _sheetTheme(_lightScheme),
    chipTheme: _chipTheme(_lightScheme),
    dividerTheme: DividerThemeData(
      color: _lightScheme.outlineVariant,
      space: 1,
      thickness: 1,
    ),
    textTheme: _buildTextTheme(textDark, marianBlueLight),
    appBarTheme: const AppBarTheme(
      backgroundColor: marianBlueLight,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.white),
    ),
    cardTheme: CardThemeData(
      color: sacramentalCream,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE0DCD3), width: 1),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: marianBlueLight,
        foregroundColor: Colors.white,
        textStyle: GoogleFonts.notoSerif(
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: 2,
      ),
    ),
    splashColor: marianBlueLight.withAlpha(26),
    highlightColor: marianBlueLight.withAlpha(13),
  );

  // --- DARK THEME ---
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: darkBackground,
    colorScheme: _darkScheme,
    bottomSheetTheme: _sheetTheme(_darkScheme),
    chipTheme: _chipTheme(_darkScheme),
    dividerTheme: DividerThemeData(
      color: _darkScheme.outlineVariant,
      space: 1,
      thickness: 1,
    ),
    textTheme: _buildTextTheme(textLight, textLight),
    appBarTheme: const AppBarTheme(
      backgroundColor: darkBackground,
      foregroundColor: textLight,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: marianBlueDark),
    ),
    cardTheme: CardThemeData(
      color: darkCard,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: marianBlueDark.withAlpha(38), width: 1),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: marianBlueDark,
        foregroundColor: const Color(0xFF0D1B2A),
        textStyle: GoogleFonts.notoSerif(
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: 4,
      ),
    ),
    splashColor: marianBlueDark.withAlpha(51),
    highlightColor: marianBlueDark.withAlpha(26),
  );

  /// Amharic-friendly body text style using the active theme's text color
  /// and Ethiopic font fallbacks.
  static TextStyle amharicBody(BuildContext context, {double fontSize = 16}) {
    final color = Theme.of(context).colorScheme.onSurface;
    final fallbacks = [
      GoogleFonts.notoSerifEthiopic().fontFamily!,
      GoogleFonts.abyssinicaSil().fontFamily!,
    ];
    return GoogleFonts.notoSerifEthiopic(
      textStyle: TextStyle(
        fontSize: fontSize,
        height: 1.8,
        color: color,
        fontFamilyFallback: fallbacks,
      ),
    );
  }
}

/// Compatibility color tokens derived from the active [ThemeData].
///
/// These map the app's semantic color names onto the restored
/// [ColorScheme] so screens can share one vocabulary without hardcoding
/// values or depending on removed theme slots.
class AppColors {
  final Color background;
  final Color containerHigh;
  final Color goldDecorative;
  final Color goldReadable;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color info;
  final Color success;
  final Color onImage;
  final Color onImageMuted;
  final Color scrimColor;
  final Color textTertiary;
  final LinearGradient heroFadeGradient;

  const AppColors({
    required this.background,
    required this.containerHigh,
    required this.goldDecorative,
    required this.goldReadable,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.info,
    required this.success,
    required this.onImage,
    required this.onImageMuted,
    required this.scrimColor,
    required this.textTertiary,
    required this.heroFadeGradient,
  });

  static const Color _goldReadableLight = Color(0xFF8A6D2F);
  static const Color _successLight = Color(0xFF2E7D32);
  static const Color _successDark = Color(0xFF81C784);

  factory AppColors.of(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final scrimColor = cs.scrim;
    final secondaryContainer = cs.secondaryContainer;

    return AppColors(
      background: theme.scaffoldBackgroundColor,
      containerHigh: cs.surfaceContainerHighest,
      goldDecorative: cs.secondary,
      goldReadable: isDark ? cs.secondary : _goldReadableLight,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: cs.onSecondaryContainer,
      info: cs.primary,
      success: isDark ? _successDark : _successLight,
      onImage: Colors.white,
      onImageMuted: Colors.white.withValues(alpha: 0.75),
      scrimColor: scrimColor,
      textTertiary: cs.onSurfaceVariant,
      heroFadeGradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          scrimColor.withValues(alpha: 0.0),
          scrimColor.withValues(alpha: 0.55),
          scrimColor.withValues(alpha: 0.90),
        ],
        stops: const [0.0, 0.55, 1.0],
      ),
    );
  }

  /// A scrim color at the given [alpha] (0.0–1.0).
  Color scrim(double alpha) => scrimColor.withValues(alpha: alpha);
}

/// Wraps artwork in a subtle dark scrim so overlaid content stays legible.
class ArtworkDim extends StatelessWidget {
  final Widget child;
  final double opacity;

  const ArtworkDim({super.key, required this.child, this.opacity = 0.18});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: ColoredBox(color: Colors.black.withValues(alpha: opacity)),
          ),
        ),
      ],
    );
  }
}

/// A thin gold gradient divider used between spiritual lesson sections.
class GildedDivider extends StatelessWidget {
  final double height;

  const GildedDivider({super.key, this.height = 1});

  @override
  Widget build(BuildContext context) {
    final gold = Theme.of(context).colorScheme.secondary;
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            gold.withValues(alpha: 0.0),
            gold.withValues(alpha: 0.65),
            gold.withValues(alpha: 0.0),
          ],
        ),
      ),
    );
  }
}
