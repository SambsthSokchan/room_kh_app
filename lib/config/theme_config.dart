import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// RoomKH Material 3 light theme matching the Google Stitch design tokens.
class ThemeConfig {
  ThemeConfig._();

  static const Color primaryEmerald = Color(0xFF176A58);
  static const Color background = Color(0xFFF8FAFC);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceContainer = Color(0xFFEFF1F3);
  static const Color warningAmber = Color(0xFFA76A00);
  static const Color warningContainer = Color(0xFFFFEEDE);
  static const Color textDark = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  static const Color errorRed = Color(0xFFDC2626);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color emeraldSoft = Color(0xFFE6F4F1);

  static const double cardRadius = 14.0;

  static ThemeData buildLightTheme({bool isKhmer = false}) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryEmerald,
      primary: primaryEmerald,
      onPrimary: Colors.white,
      surface: surfaceCard,
      onSurface: textDark,
      error: errorRed,
      onError: Colors.white,
      brightness: Brightness.light,
    );

    final baseTheme = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
    );

    final String? khmerFontFamily =
        isKhmer ? GoogleFonts.notoSansKhmer().fontFamily : null;

    final TextTheme textTheme = isKhmer
        ? _applyKhmerStyle(baseTheme.textTheme, khmerFontFamily)
        : baseTheme.textTheme;

    return baseTheme.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceCard,
        foregroundColor: textDark,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: (textTheme.titleMedium ?? const TextStyle()).copyWith(
          color: textDark,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: isKhmer ? 1.5 : null,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceCard,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        labelStyle: TextStyle(
          color: textMuted,
          fontSize: 14,
          height: isKhmer ? 1.5 : null,
        ),
        hintStyle: TextStyle(
          color: textMuted,
          fontSize: 14,
          height: isKhmer ? 1.5 : null,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryEmerald, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: errorRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: errorRed, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryEmerald,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: isKhmer ? 1.5 : null,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryEmerald,
          side: const BorderSide(color: border),
          minimumSize: const Size.fromHeight(46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: isKhmer ? 1.5 : null,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceCard,
        indicatorColor: emeraldSoft,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? primaryEmerald : textMuted,
            height: isKhmer ? 1.4 : null,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? primaryEmerald : textMuted,
          );
        }),
      ),
    );
  }

  static TextTheme _applyKhmerStyle(TextTheme theme, String? fontFamily) {
    TextStyle? withKhmer(TextStyle? style) => style?.copyWith(
          fontFamily: fontFamily,
          height: 1.5,
        );

    return theme.copyWith(
      displayLarge: withKhmer(theme.displayLarge),
      displayMedium: withKhmer(theme.displayMedium),
      displaySmall: withKhmer(theme.displaySmall),
      headlineLarge: withKhmer(theme.headlineLarge),
      headlineMedium: withKhmer(theme.headlineMedium),
      headlineSmall: withKhmer(theme.headlineSmall),
      titleLarge: withKhmer(theme.titleLarge),
      titleMedium: withKhmer(theme.titleMedium),
      titleSmall: withKhmer(theme.titleSmall),
      bodyLarge: withKhmer(theme.bodyLarge),
      bodyMedium: withKhmer(theme.bodyMedium),
      bodySmall: withKhmer(theme.bodySmall),
      labelLarge: withKhmer(theme.labelLarge),
      labelMedium: withKhmer(theme.labelMedium),
      labelSmall: withKhmer(theme.labelSmall),
    );
  }
}
