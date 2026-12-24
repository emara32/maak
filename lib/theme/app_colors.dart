import 'package:flutter/material.dart';

/// A colour with a light and a dark version.
///
/// It can be used anywhere a [Color] is expected, also in `const` widgets.
/// When [dark] changes, the app is built again, so every screen picks up the
/// right version.
class AppColor extends Color {
  const AppColor(this.day, this.night, [this.strongDay, this.strongNight])
      : super(day);

  /// The value shown in light mode.
  final int day;

  /// The value shown in dark mode.
  final int night;

  /// The values shown in high contrast, when they differ.
  final int? strongDay;
  final int? strongNight;

  /// True while the app is in dark mode.
  static bool dark = false;

  /// True while high contrast is on.
  static bool strong = false;

  int get _shown {
    if (dark) return strong ? strongNight ?? night : night;
    return strong ? strongDay ?? day : day;
  }

  @override
  double get a => ((_shown >> 24) & 0xFF) / 255;

  @override
  double get r => ((_shown >> 16) & 0xFF) / 255;

  @override
  double get g => ((_shown >> 8) & 0xFF) / 255;

  @override
  double get b => (_shown & 0xFF) / 255;
}

/// Colour tokens of the MA'AK design system.
abstract final class AppColors {
  // Brand. These keep their value in dark mode.
  static const deepTeal = Color(0xFF073F40);
  static const emerald = Color(0xFF16B89A);
  static const mint = Color(0xFF42E6C1);
  static const gold = Color(0xFFFFC83D);
  static const turquoise = Color(0xFF2BB5C3);
  static const errorRed = Color(0xFFE5484D);
  static const emergency = Color(0xFFCE3237);

  /// Text and icons on teal and red, in both modes.
  static const onDark = Color(0xFFFFFFFF);
  static const onBand = Color(0xFFBFE8DF);

  // Surfaces and text
  static const darkTeal = AppColor(0xFF07585A, 0xFF0B4749);
  static const tealInk =
      AppColor(0xFF07585A, 0xFF74E6CB, 0xFF003A3C, 0xFFA4FFE9);
  static const cream =
      AppColor(0xFFFFFDF5, 0xFF08292B, 0xFFFFFFFF, 0xFF001314);
  static const white =
      AppColor(0xFFFFFFFF, 0xFF0F3A3C, 0xFFFFFFFF, 0xFF04282A);
  static const text =
      AppColor(0xFF183A3A, 0xFFEAF6F2, 0xFF001F20, 0xFFFFFFFF);
  static const outline =
      AppColor(0xFF718582, 0xFF9DB9B2, 0xFF183A3A, 0xFFD5EEE8);
  static const track = Color(0xFF718582);
  static const border =
      AppColor(0xFFE2EEEA, 0xFF1E5052, 0xFF5A7572, 0xFF7FB0AB);
  static const borderStrong =
      AppColor(0xFFA9C2BC, 0xFF4B7B79, 0xFF183A3A, 0xFFD5EEE8);
  static const fieldLine =
      AppColor(0xFFC3D6D0, 0xFF3A6A69, 0xFF3A5452, 0xFFB9DAD3);
  static const dash = AppColor(0xFF9CC2BB, 0xFF4B8580);

  // Shades that keep small text readable (at least 4.5:1)
  static const textSoft =
      AppColor(0xFF5A6E6B, 0xFFA9C6BF, 0xFF1F3B3A, 0xFFE6F4F0);
  static const emeraldText =
      AppColor(0xFF087566, 0xFF74E6CB, 0xFF004F44, 0xFFA4FFE9);
  static const redText =
      AppColor(0xFFC92C31, 0xFFFFA3A7, 0xFF8E0F14, 0xFFFFC9CB);
  static const goldText =
      AppColor(0xFF7A5600, 0xFFFFD873, 0xFF4A3400, 0xFFFFE9A8);
  static const turquoiseText =
      AppColor(0xFF0B6E78, 0xFF86DCE6, 0xFF00444C, 0xFFB8F2FA);

  // Tints
  static const softMint = AppColor(0xFFD9F8EF, 0xFF12524C);
  static const mintSurface = AppColor(0xFFE9FAF4, 0xFF11504A);
  static const mintSelected = AppColor(0xFFF1FCF8, 0xFF11504A);
  static const mintBorder =
      AppColor(0xFFA6E9D5, 0xFF2F7F72, 0xFF087566, 0xFF74E6CB);
  static const mintRing = AppColor(0xFFC4F2E4, 0xFF1C6459);
  static const turquoiseTint = AppColor(0xFFDFF3F5, 0xFF134A53);
  static const turquoiseSurface = AppColor(0xFFEAF7F8, 0xFF11454C);
  static const turquoiseLine =
      AppColor(0xFFB9E3E7, 0xFF256771, 0xFF0B6E78, 0xFF86DCE6);
  static const goldTint = AppColor(0xFFFFF3CF, 0xFF4A3F17);
  static const goldSurface = AppColor(0xFFFFF9E6, 0xFF3F3817);
  static const goldLine =
      AppColor(0xFFFFE9A8, 0xFF5A4D1E, 0xFF7A5600, 0xFFFFD873);
  static const neutral = AppColor(0xFFEDF5F2, 0xFF17474A);
  static const neutralSoft = AppColor(0xFFF3F9F7, 0xFF133F42);
  static const redTint = AppColor(0xFFFDEBEC, 0xFF522629);
  static const redRing = AppColor(0xFFF7C9CC, 0xFF6B3337);
  static const redLine =
      AppColor(0xFFEFA9AD, 0xFF8A4448, 0xFFC92C31, 0xFFFFA3A7);

  /// Unselected cards on a coloured panel.
  static const glass = AppColor(0xA6FFFFFF, 0xFF0F3A3C);

  // Maps
  static const mapLand = AppColor(0xFFEAF4F0, 0xFF0E3437);
  static const mapBlock = AppColor(0xFFD6E7E0, 0xFF154649);
  static const mapPark = AppColor(0xFFBDEBD3, 0xFF1B6353);
  static const mapRoad = AppColor(0xFFFFFFFF, 0xFF2A6466);
  static const mapText =
      AppColor(0xFF48605D, 0xFFC6DDD7, 0xFF001F20, 0xFFFFFFFF);

  /// Drawings with thin dark lines sit on this plate in dark mode.
  static const plate = Color(0xFFEAF6F2);
}

/// The colour families used by icon tiles, chips, panels and options.
enum Tone {
  emerald(AppColors.softMint, AppColors.emeraldText, AppColors.emerald,
      AppColors.mintSurface, AppColors.mintBorder),
  turquoise(AppColors.turquoiseTint, AppColors.turquoiseText,
      AppColors.turquoise, AppColors.turquoiseSurface, AppColors.turquoiseLine),
  gold(AppColors.goldTint, AppColors.goldText, AppColors.gold,
      AppColors.goldSurface, AppColors.goldLine),
  neutral(AppColors.neutral, AppColors.text, AppColors.darkTeal,
      AppColors.neutralSoft, AppColors.border),
  red(AppColors.redTint, AppColors.redText, AppColors.emergency,
      AppColors.redTint, AppColors.redLine);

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
          ? AppColors.onDark
          : AppColors.deepTeal;
}
