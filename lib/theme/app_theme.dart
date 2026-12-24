import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../settings/access.dart';
import '../settings/app_settings.dart';
import 'app_colors.dart';

/// Text styles. Poppins for Latin text, IBM Plex Sans Arabic for Arabic.
abstract final class AppText {
  static const _latin = 'Poppins';
  static const _arabic = 'IBMPlexSansArabic';

  /// The main font follows the language. The other one fills the gaps.
  static String get family =>
      AppSettings.instance.isArabic ? _arabic : _latin;
  static List<String> get fallback =>
      AppSettings.instance.isArabic ? const [_latin] : const [_arabic];

  /// Wide letters for small headings. Arabic letters stay joined.
  static double get spaced => AppSettings.instance.isArabic ? 0 : 0.7;

  static TextStyle _style(
    double size,
    FontWeight weight,
    Color color,
    double height,
  ) {
    return TextStyle(
      fontFamily: family,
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

  /// Status bar icons for pages without a teal header.
  static SystemUiOverlayStyle get pageOverlay =>
      AppColor.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;

  static ThemeData get current {
    final brightness = AppColor.dark ? Brightness.dark : Brightness.light;
    return ThemeData(
      useMaterial3: true,
      pageTransitionsTheme: AppSettings.instance.access.has(Access.reduceMotion)
          ? PageTransitionsTheme(
              builders: {
                for (final platform in TargetPlatform.values)
                  platform: const _NoTransition(),
              },
            )
          : null,
      fontFamily: AppText.family,
      fontFamilyFallback: AppText.fallback,
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.emerald,
        brightness: brightness,
        primary: AppColors.emerald,
        onPrimary: AppColors.deepTeal,
        secondary: AppColors.darkTeal,
        onSecondary: AppColors.onDark,
        error: AppColors.emergency,
        onError: AppColors.onDark,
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

/// Screens change at once when animations are off.
class _NoTransition extends PageTransitionsBuilder {
  const _NoTransition();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      child;
}
