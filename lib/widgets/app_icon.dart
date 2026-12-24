import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../l10n/tr.dart';
import '../settings/app_settings.dart';
import '../theme/app_colors.dart';
import 'app_icons.dart';

/// Draws one icon of the MA'AK set in any size and colour.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = 20,
    this.color = AppColors.text,
    this.contrast = AppColors.white,
    this.stroke = 2,
  });

  final AppIconData icon;
  final double size;
  final Color color;

  /// Colour of the inner mark of two-colour icons, such as a tick in a circle.
  final Color contrast;
  final double stroke;

  /// Icons that point along the reading direction turn around in Arabic.
  static const _directional = {
    AppIcons.arrowBack,
    AppIcons.arrowRight,
    AppIcons.chevronRight,
    AppIcons.send,
    AppIcons.logout,
    AppIcons.enter,
  };

  static String _hex(Color color) {
    // ignore: deprecated_member_use
    final value = color.value & 0xFFFFFF;
    return '#${value.toRadixString(16).padLeft(6, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final main = _hex(color);
    final body = icon.body
        .replaceAll('"C"', '"$main"')
        .replaceAll('"W"', '"${_hex(contrast)}"');
    final paint = icon.filled
        ? 'fill="$main"'
        : 'fill="none" stroke="$main" stroke-width="$stroke" '
            'stroke-linecap="round" stroke-linejoin="round"';
    final box = icon.box;
    final drawing = SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $box $box" '
      '$paint>$body</svg>',
      width: size,
      height: size,
      excludeFromSemantics: true,
    );
    final turned = AppSettings.instance.isArabic && _directional.contains(icon);
    return turned ? Transform.flip(flipX: true, child: drawing) : drawing;
  }
}

/// A drawing from `assets/illustrations`.
class Art extends StatelessWidget {
  const Art(
    this.name, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.label,
  });

  final String name;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;

  /// Read by screen readers. Leave it out for decoration.
  final String? label;

  /// Maps have their own Arabic and dark versions.
  String get _file {
    if (!name.startsWith('map_')) return name;
    final language = AppSettings.instance.isArabic ? '_ar' : '';
    return '$name$language${AppColor.dark ? '_dark' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    final drawing = SvgPicture.asset(
      'assets/illustrations/$_file.svg',
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      semanticsLabel: label == null ? null : tr(label!),
      excludeFromSemantics: label == null,
    );
    if (!AppColor.dark || !_scenes.contains(name)) return drawing;
    // People and vans have dark outlines, so they stand on a light shape.
    return DecoratedBox(
      decoration: const ShapeDecoration(
        color: AppColors.plate,
        shape: OvalBorder(),
      ),
      child: drawing,
    );
  }

  static const _scenes = {
    'caregiver',
    'comms',
    'completed',
    'contacts',
    'driver_team',
    'driver_van',
    'empty_notifications',
    'empty_places',
    'finding',
    'friends',
    'pay_success',
    'support',
    'voice',
    'welcome',
  };
}

/// A soft background shape from `assets/decor`. Use it inside a [Stack].
class Decor extends StatelessWidget {
  const Decor(
    this.name, {
    super.key,
    required this.width,
    required this.height,
    this.top,
    this.left,
    this.right,
    this.bottom,
  });

  final String name;
  final double width;
  final double height;
  final double? top;
  final double? left;
  final double? right;
  final double? bottom;

  @override
  Widget build(BuildContext context) {
    // In Arabic the page is mirrored, and so are its background shapes.
    return PositionedDirectional(
      top: top,
      start: left,
      end: right,
      bottom: bottom,
      child: IgnorePointer(
        child: Transform.flip(
          flipX: AppSettings.instance.isArabic,
          child: SvgPicture.asset(
            'assets/decor/$name.svg',
            width: width,
            height: height,
            fit: BoxFit.fill,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}

/// A round character portrait.
class Avatar extends StatelessWidget {
  const Avatar(
    this.name, {
    super.key,
    this.size = 48,
    this.background = AppColors.turquoiseTint,
    this.border,
    this.label,
  });

  final String name;
  final double size;
  final Color background;
  final BoxBorder? border;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: border,
      ),
      clipBehavior: Clip.antiAlias,
      child: Art(name, fit: BoxFit.cover, label: label),
    );
  }
}

/// A tinted square or circle that holds an icon.
class IconTile extends StatelessWidget {
  const IconTile(
    this.icon, {
    super.key,
    this.tone = Tone.emerald,
    this.filled = false,
    this.size = 40,
    this.radius = 12,
    this.circle = false,
    this.background,
    this.color,
  });

  final AppIconData icon;
  final Tone tone;
  final bool filled;
  final double size;
  final double radius;
  final bool circle;
  final Color? background;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background ?? (filled ? tone.fill : tone.tint),
        borderRadius: BorderRadius.circular(circle ? size / 2 : radius),
      ),
      child: AppIcon(
        icon,
        size: size * 0.48,
        color: color ?? (filled ? tone.onFill : tone.ink),
      ),
    );
  }
}
