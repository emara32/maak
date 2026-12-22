import 'package:flutter/material.dart';

/// Colour tokens of the MA'AK design system.
abstract final class AppColors {
  // Brand
  static const deepTeal = Color(0xFF073F40);
  static const darkTeal = Color(0xFF07585A);
  static const emerald = Color(0xFF16B89A);
  static const mint = Color(0xFF42E6C1);
  static const softMint = Color(0xFFD9F8EF);
  static const gold = Color(0xFFFFC83D);

  // Surfaces and text
  static const cream = Color(0xFFFFFDF5);
  static const white = Color(0xFFFFFFFF);
  static const text = Color(0xFF183A3A);
  static const outline = Color(0xFF718582);
  static const border = Color(0xFFE2EEEA);
  static const borderStrong = Color(0xFFA9C2BC);
  static const errorRed = Color(0xFFE5484D);

  // Shades that keep small text readable (at least 4.5:1)
  static const textSoft = Color(0xFF5A6E6B);
  static const emeraldText = Color(0xFF087566);
  static const emergency = Color(0xFFCE3237);
  static const redText = Color(0xFFC92C31);
  static const goldText = Color(0xFF7A5600);
  static const turquoise = Color(0xFF2BB5C3);
  static const turquoiseText = Color(0xFF0B6E78);

  // Tints
  static const mintSurface = Color(0xFFE9FAF4);
  static const mintSelected = Color(0xFFF1FCF8);
  static const mintBorder = Color(0xFFA6E9D5);
  static const turquoiseTint = Color(0xFFDFF3F5);
  static const turquoiseSurface = Color(0xFFEAF7F8);
  static const goldTint = Color(0xFFFFF3CF);
  static const goldSurface = Color(0xFFFFF9E6);
  static const neutral = Color(0xFFEDF5F2);
  static const neutralSoft = Color(0xFFF3F9F7);
  static const redTint = Color(0xFFFDEBEC);
  static const mapLand = Color(0xFFEAF4F0);
  static const onBand = Color(0xFFBFE8DF);
}

/// The colour families used by icon tiles, chips, panels and options.
enum Tone {
  emerald(AppColors.softMint, AppColors.emeraldText, AppColors.emerald,
      AppColors.mintSurface, AppColors.mintBorder),
  turquoise(AppColors.turquoiseTint, AppColors.turquoiseText,
      AppColors.turquoise, AppColors.turquoiseSurface, Color(0xFFB9E3E7)),
  gold(AppColors.goldTint, AppColors.goldText, AppColors.gold,
      AppColors.goldSurface, Color(0xFFFFE9A8)),
  neutral(AppColors.neutral, AppColors.text, AppColors.darkTeal,
      AppColors.neutralSoft, AppColors.border),
  red(AppColors.redTint, AppColors.redText, AppColors.emergency,
      AppColors.redTint, Color(0xFFEFA9AD));

  const Tone(this.tint, this.ink, this.fill, this.surface, this.line);

  /// Background of tiles and chips.
  final Color tint;

  /// Text and icons on [tint].
  final Color ink;

  /// Solid background for selected items.
  final Color fill;

  /// Background of large panels.
  final Color surface;

  /// Outline of large panels.
  final Color line;

  /// Text and icons on [fill].
  Color get onFill =>
      this == Tone.red || this == Tone.neutral
          ? AppColors.white
          : AppColors.deepTeal;
}
