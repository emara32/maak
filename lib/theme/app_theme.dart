import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Text styles. Poppins for Latin text, IBM Plex Sans Arabic for Arabic.
abstract final class AppText {
  static const fallback = ['IBMPlexSansArabic'];

  static TextStyle _style(
    double size,
    FontWeight weight,
    Color color,
    double height,
  ) {
    return TextStyle(
      fontFamily: 'Poppins',
      fontFamilyFallback: fallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  static TextStyle regular(double size,
          {Color color = AppColors.textSoft, double height = 1.45}) =>
      _style(size, FontWeight.w400, color, height);

  static TextStyle medium(double size,
          {Color color = AppColors.text, double height = 1.4}) =>
      _style(size, FontWeight.w500, color, height);

  static TextStyle semi(double size,
          {Color color = AppColors.text, double height = 1.35}) =>
      _style(size, FontWeight.w600, color, height);

  static TextStyle bold(double size,
          {Color color = AppColors.text, double height = 1.25}) =>
      _style(size, FontWeight.w700, color, height);
}

abstract final class AppShadows {
  static const card = [
    BoxShadow(color: Color(0x0F073F40), blurRadius: 14, offset: Offset(0, 4)),
  ];
  static const floating = [
    BoxShadow(color: Color(0x29073F40), blurRadius: 18, offset: Offset(0, 6)),
  ];
  static const sheet = [
    BoxShadow(color: Color(0x24073F40), blurRadius: 28, offset: Offset(0, -8)),
  ];
  static const primary = [
    BoxShadow(color: Color(0x4016B89A), blurRadius: 20, offset: Offset(0, 8)),
  ];
}

abstract final class AppTheme {
  /// Horizontal margin of every screen.
  static const margin = 24.0;

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      fontFamilyFallback: AppText.fallback,
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.emerald,
        primary: AppColors.emerald,
        onPrimary: AppColors.deepTeal,
        secondary: AppColors.darkTeal,
        onSecondary: AppColors.white,
        error: AppColors.emergency,
        onError: AppColors.white,
        surface: AppColors.white,
        onSurface: AppColors.text,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.emeraldText,
        selectionColor: AppColors.mintBorder,
        selectionHandleColor: AppColors.emerald,
      ),
    );
  }
}
