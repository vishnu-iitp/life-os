import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography configuration inspired by Notion
class AppTypography {
  AppTypography._();

  /// Base font family (Inter for clean, readable text)
  static String get _fontFamily => GoogleFonts.inter().fontFamily ?? 'Inter';

  /// Heading font family
  static String get _headingFontFamily =>
      GoogleFonts.inter().fontFamily ?? 'Inter';

  /// Light theme text theme
  static TextTheme get lightTextTheme => _buildTextTheme(
    textColor: const Color(0xFF37352F),
    secondaryColor: const Color(0xFF6B6B6B),
  );

  /// Dark theme text theme
  static TextTheme get darkTextTheme => _buildTextTheme(
    textColor: const Color(0xFFFFFFFF),
    secondaryColor: const Color(0xFFABABAB),
  );

  /// Builds the text theme
  static TextTheme _buildTextTheme({
    required Color textColor,
    required Color secondaryColor,
  }) {
    return TextTheme(
      // Display styles (large titles)
      displayLarge: TextStyle(
        fontFamily: _headingFontFamily,
        fontSize: 40,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.5,
        color: textColor,
        height: 1.2,
      ),
      displayMedium: TextStyle(
        fontFamily: _headingFontFamily,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.0,
        color: textColor,
        height: 1.25,
      ),
      displaySmall: TextStyle(
        fontFamily: _headingFontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
        color: textColor,
        height: 1.3,
      ),

      // Headline styles (section headers)
      headlineLarge: TextStyle(
        fontFamily: _headingFontFamily,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
        color: textColor,
        height: 1.33,
      ),
      headlineMedium: TextStyle(
        fontFamily: _headingFontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: textColor,
        height: 1.4,
      ),
      headlineSmall: TextStyle(
        fontFamily: _headingFontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: textColor,
        height: 1.44,
      ),

      // Title styles (card titles, list headers)
      titleLarge: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: textColor,
        height: 1.44,
      ),
      titleMedium: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        color: textColor,
        height: 1.5,
      ),
      titleSmall: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        color: textColor,
        height: 1.43,
      ),

      // Body styles (main content)
      bodyLarge: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
        color: textColor,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        color: textColor,
        height: 1.43,
      ),
      bodySmall: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
        color: secondaryColor,
        height: 1.33,
      ),

      // Label styles (buttons, chips, captions)
      labelLarge: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        color: textColor,
        height: 1.43,
      ),
      labelMedium: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: textColor,
        height: 1.33,
      ),
      labelSmall: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: secondaryColor,
        height: 1.45,
      ),
    );
  }
}
