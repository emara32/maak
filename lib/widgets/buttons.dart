import 'package:flutter/material.dart';

import '../l10n/tr.dart';
import '../settings/access.dart';
import '../settings/app_settings.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'app_icons.dart';
import 'tr_text.dart';

/// Added to buttons while larger touch targets are on.
double get _extra =>
    AppSettings.instance.access.has(Access.largeTargets) ? 8 : 0;

enum ButtonKind {
  primary,
  outlined,
  danger,
  dangerOutlined,
  mint,
  turquoise,
  neutral,
  text,
}

/// The one button of the app. [kind] picks its look.
class AppButton extends StatelessWidget {
  const AppButton(
    this.label, {
    super.key,
    required this.onTap,
    this.kind = ButtonKind.primary,
    this.icon,
    this.trailing,
    this.height = 58,
    this.fontSize,
    this.stacked = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback onTap;
  final ButtonKind kind;
  final AppIconData? icon;
  final AppIconData? trailing;
  final double height;
  final double? fontSize;

  /// Puts the icon above the label.
  final bool stacked;

  /// Fills the available width. Turn off for buttons as wide as their label.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final (Color background, Color ink, Color? line) = switch (kind) {
      ButtonKind.primary => (AppColors.emerald, AppColors.deepTeal, null),
      ButtonKind.outlined => (
          AppColors.white,
          AppColors.text,
          AppColors.borderStrong
        ),
      ButtonKind.danger => (AppColors.emergency, AppColors.onDark, null),
      ButtonKind.dangerOutlined => (
          AppColors.white,
          AppColors.redText,
          AppColors.redLine
        ),
      ButtonKind.mint => (
          AppColors.softMint,
          AppColors.emeraldText,
          AppColors.mintBorder
        ),
      ButtonKind.turquoise => (
          AppColors.turquoiseTint,
          AppColors.turquoiseText,
          AppColors.turquoiseLine
        ),
      ButtonKind.neutral => (AppColors.neutral, AppColors.text, AppColors.border),
      ButtonKind.text => (Colors.transparent, AppColors.text, null),
    };
    final size = fontSize ??
        (stacked
            ? 14.0
            : height >= 56
                ? 17.0
                : 15.0);
    final style = AppText.semi(size, color: ink);
    final radius = BorderRadius.circular(18);

    final Widget content;
    if (stacked) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) AppIcon(icon!, size: 20, color: ink),
          const SizedBox(height: 3),
          TrText(label, style: style, textAlign: TextAlign.center),
        ],
      );
    } else {
      content = Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            AppIcon(icon!, size: 20, color: ink),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: TrText(label, style: style, textAlign: TextAlign.center),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 10),
            AppIcon(trailing!, size: 20, color: ink),
          ],
        ],
      );
    }

    return Semantics(
      button: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: kind == ButtonKind.primary ? AppShadows.primary : null,
        ),
        child: Material(
          color: background,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: line == null
                ? BorderSide.none
                : BorderSide(color: line, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height + _extra),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: expand ? 12 : (height < 46 ? 12 : 18),
                  vertical: 6,
                ),
                child: Center(
                  widthFactor: expand ? null : 1,
                  heightFactor: 1,
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A round button with an icon. [label] is read by screen readers.
class CircleButton extends StatelessWidget {
  const CircleButton(
    this.icon, {
    super.key,
    required this.label,
    required this.onTap,
    this.size = 48,
    this.background = AppColors.white,
    this.color = AppColors.text,
    this.line,
    this.shadow = false,
    this.badge = false,
    this.radius,
  });

  /// The translucent look used on dark teal headers.
  const CircleButton.onBand(
    this.icon, {
    super.key,
    required this.label,
    required this.onTap,
    this.badge = false,
  })  : size = 48,
        background = const Color(0x24FFFFFF),
        color = AppColors.onDark,
        line = const Color(0x47FFFFFF),
        shadow = false,
        radius = null;

  final AppIconData icon;
  final String label;
  final VoidCallback onTap;
  final double size;
  final Color background;
  final Color color;
  final Color? line;
  final bool shadow;
  final bool badge;

  /// Rounded square instead of a circle.
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final size = this.size < 56 ? this.size + _extra : this.size;
    final corners = BorderRadius.circular(radius ?? size / 2);
    return Semantics(
      button: true,
      label: tr(label),
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: corners,
                  boxShadow: shadow ? AppShadows.floating : null,
                ),
                child: Material(
                  color: background,
                  shape: RoundedRectangleBorder(
                    borderRadius: corners,
                    side: line == null
                        ? BorderSide.none
                        : BorderSide(color: line!, width: 1.5),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onTap,
                    child: Center(
                      child: AppIcon(icon, size: size * 0.45, color: color),
                    ),
                  ),
                ),
              ),
            ),
            if (badge)
              Positioned(
                top: size * 0.2,
                right: size * 0.22,
                child: const NotificationDot(),
              ),
          ],
        ),
      ),
    );
  }
}

class NotificationDot extends StatelessWidget {
  const NotificationDot({super.key, this.size = 10});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.errorRed,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white, width: 1.5),
      ),
    );
  }
}

/// A short text link with a comfortable touch area.
class TextLink extends StatelessWidget {
  const TextLink(
    this.label, {
    super.key,
    required this.onTap,
    this.size = 14,
    this.color = AppColors.emeraldText,
  });

  final String label;
  final VoidCallback onTap;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 44 + _extra),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: TrText(label, style: AppText.semi(size, color: color)),
            ),
          ),
        ),
      ),
    );
  }
}
