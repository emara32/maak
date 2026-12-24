import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'app_icons.dart';
import 'tr_text.dart';

/// White rounded card. With [onTap] it becomes a button.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.color = AppColors.white,
    this.line = AppColors.border,
    this.lineWidth = 1,
    this.radius = 20,
    this.shadow = false,
    this.selected,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color line;
  final double lineWidth;
  final double radius;
  final bool shadow;

  /// Set this on cards that can be chosen: true draws the emerald outline.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(radius);
    final chosen = selected ?? false;
    final card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        boxShadow: chosen || shadow ? AppShadows.card : null,
      ),
      child: Material(
        color: chosen ? AppColors.mintSelected : color,
        shape: RoundedRectangleBorder(
          borderRadius: corners,
          side: BorderSide(
            color: chosen ? AppColors.emerald : line,
            width: selected == null ? lineWidth : 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                onTap: onTap,
                child: Padding(padding: padding, child: child),
              ),
      ),
    );
    if (onTap == null) return card;
    return Semantics(button: true, selected: selected, child: card);
  }
}

/// Icon tile, title, optional subtitle and a chevron.
class NavCard extends StatelessWidget {
  const NavCard({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.tone = Tone.emerald,
    this.tile,
    this.trailing,
    this.line = AppColors.border,
    this.titleSize = 15,
  });

  final AppIconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Tone tone;
  final Widget? tile;
  final Widget? trailing;
  final Color line;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      radius: 18,
      line: line,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      child: Row(
        children: [
          tile ?? IconTile(icon, tone: tone),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TrText(title, style: AppText.semi(titleSize)),
                if (subtitle != null)
                  TrText(subtitle!, style: AppText.regular(12.5)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing ?? const Chevron(),
        ],
      ),
    );
  }
}

class Chevron extends StatelessWidget {
  const Chevron({super.key, this.color = AppColors.outline});

  final Color color;

  @override
  Widget build(BuildContext context) =>
      AppIcon(AppIcons.chevronRight, size: 18, color: color);
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: TrText(text, style: AppText.semi(16)),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Small rounded label, such as "Completed" or "Wheelchair Ramp".
class Pill extends StatelessWidget {
  const Pill(
    this.label, {
    super.key,
    this.tone = Tone.emerald,
    this.icon,
    this.dot = false,
    this.filled = false,
    this.size = 12,
    this.background,
  });

  final String label;
  final Tone tone;
  final AppIconData? icon;
  final bool dot;
  final bool filled;
  final double size;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final ink = filled ? tone.onFill : tone.ink;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background ?? (filled ? tone.fill : tone.tint),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 7,
              height: 7,
              decoration:
                  BoxDecoration(color: tone.fill, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...[
            AppIcon(icon!, size: size + 2, color: ink),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: TrText(label, style: AppText.semi(size, color: ink)),
          ),
        ],
      ),
    );
  }
}

/// Tinted box with an information icon.
class InfoNote extends StatelessWidget {
  const InfoNote(this.text, {super.key, this.title, this.icon = AppIcons.info});

  final String text;
  final String? title;
  final AppIconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.turquoiseTint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(
            icon,
            size: 36,
            radius: 11,
            background: AppColors.white,
            color: AppColors.turquoiseText,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) TrText(title!, style: AppText.semi(15)),
                TrText(text, style: AppText.medium(14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A single centred line with a small icon, used under forms.
class FootNote extends StatelessWidget {
  const FootNote(
    this.text, {
    super.key,
    this.icon = AppIcons.shield,
    this.color = AppColors.textSoft,
  });

  final String text;
  final AppIconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AppIcon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Flexible(child: TrText(text, style: AppText.medium(13, color: color))),
      ],
    );
  }
}

/// Label above, value below.
class LabelValue extends StatelessWidget {
  const LabelValue(
    this.label,
    this.value, {
    super.key,
    this.valueColor = AppColors.text,
    this.valueSize = 14.5,
  });

  final String label;
  final String value;
  final Color valueColor;
  final double valueSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TrText(label, style: AppText.medium(12, color: AppColors.textSoft)),
        TrText(value, style: AppText.semi(valueSize, color: valueColor)),
      ],
    );
  }
}

/// Label at the start of a line, value at the end.
class DetailRow extends StatelessWidget {
  const DetailRow(this.label, this.value, {super.key, this.child, this.gap = 6});

  final String label;
  final String value;

  /// Shown in place of [value].
  final Widget? child;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: gap),
      child: Row(
        children: [
          TrText(label, style: AppText.regular(14)),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: child ??
                  TrText(
                    value,
                    style: AppText.semi(14),
                    textAlign: TextAlign.end,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pickup and destination joined by a dashed line.
class RouteSteps extends StatelessWidget {
  const RouteSteps({super.key, required this.pickup, required this.destination});

  final String pickup;
  final String destination;

  @override
  Widget build(BuildContext context) {
    Widget step(Widget mark, String label, String value) {
      return Row(
        children: [
          SizedBox(width: 34, height: 34, child: Center(child: mark)),
          const SizedBox(width: 10),
          Expanded(child: LabelValue(label, value, valueSize: 15)),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        step(
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.mintRing,
              shape: BoxShape.circle,
            ),
            child: Container(
              width: 11,
              height: 11,
              decoration: const BoxDecoration(
                color: AppColors.emerald,
                shape: BoxShape.circle,
              ),
            ),
          ),
          'Pickup',
          pickup,
        ),
        Container(
          width: 2,
          height: 10,
          margin: const EdgeInsetsDirectional.only(start: 16),
          color: AppColors.dash,
        ),
        step(
          const AppIcon(
            AppIcons.pinFilled,
            size: 20,
            color: AppColors.turquoiseText,
          ),
          'Destination',
          destination,
        ),
      ],
    );
  }
}

/// Three figures with thin dividers between them.
class StatsRow extends StatelessWidget {
  const StatsRow(this.stats, {super.key});

  /// The last value is highlighted.
  final List<(String, String)> stats;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < stats.length; i++) ...[
            if (i > 0)
              Container(
                width: 1,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                color: AppColors.border,
              ),
            Expanded(
              child: LabelValue(
                stats[i].$1,
                stats[i].$2,
                valueSize: i == stats.length - 1 ? 18 : 16,
                valueColor: i == stats.length - 1
                    ? AppColors.emeraldText
                    : AppColors.text,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Lays children out two to a row, with equal heights in each row.
class TwoColumns extends StatelessWidget {
  const TwoColumns({
    super.key,
    required this.children,
    this.gap = 10,
    this.lastIsWide = false,
  });

  final List<Widget> children;
  final double gap;

  /// Lets a lone last child take the full width.
  final bool lastIsWide;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 2) {
      final hasSecond = i + 1 < children.length;
      if (rows.isNotEmpty) rows.add(SizedBox(height: gap));
      if (!hasSecond && lastIsWide) {
        rows.add(children[i]);
        continue;
      }
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: children[i]),
              SizedBox(width: gap),
              Expanded(
                child: hasSecond ? children[i + 1] : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

class PlateBadge extends StatelessWidget {
  const PlateBadge(this.plate, {super.key});

  final String plate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: AppColors.tealInk, width: 1.5),
      ),
      child: TrText(plate, style: AppText.semi(14)),
    );
  }
}

class RatingBadge extends StatelessWidget {
  const RatingBadge(this.rating, {super.key});

  final String rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.goldTint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TrText(rating, style: AppText.semi(13, color: AppColors.goldText)),
          const SizedBox(width: 4),
          const AppIcon(AppIcons.starSolid, size: 12, color: AppColors.gold),
        ],
      ),
    );
  }
}

/// A tick and a line of text.
class CheckLine extends StatelessWidget {
  const CheckLine(this.text, {super.key, this.size = 14});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          const AppIcon(
            AppIcons.checkCircle,
            size: 18,
            color: AppColors.emeraldText,
          ),
          const SizedBox(width: 10),
          Expanded(child: TrText(text, style: AppText.medium(size))),
        ],
      ),
    );
  }
}
