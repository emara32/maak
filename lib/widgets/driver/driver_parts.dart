import 'package:flutter/material.dart';

import '../../l10n/tr.dart';
import '../../routing/driver_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../app_icon.dart';
import '../app_icons.dart';
import '../buttons.dart';
import '../cards.dart';
import 'driver_nav.dart';
import 'driver_page.dart';
import '../tr_text.dart';

/// Button of the driver app. It opens [to] or shows the message [say].
class DriverButton extends StatelessWidget {
  const DriverButton(
    this.label, {
    super.key,
    this.to,
    this.say,
    this.onTap,
    this.kind = ButtonKind.primary,
    this.icon,
    this.height = 56,
    this.size,
  });

  final String label;
  final String? to;
  final String? say;
  final VoidCallback? onTap;
  final ButtonKind kind;
  final AppIconData? icon;
  final double height;
  final double? size;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label,
      kind: kind,
      icon: icon,
      height: height,
      fontSize: size,
      onTap: onTap ?? driverTap(context, to: to, say: say) ?? () {},
    );
  }
}

/// Text link of the driver app.
class DriverLink extends StatelessWidget {
  const DriverLink(
    this.label, {
    super.key,
    this.to,
    this.say,
    this.size = 14.5,
    this.color = AppColors.emeraldText,
  });

  final String label;
  final String? to;
  final String? say;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TextLink(
      label,
      size: size,
      color: color,
      onTap: driverTap(context, to: to, say: say) ?? () {},
    );
  }
}

/// Round icon button inside a page.
class DriverCircle extends StatelessWidget {
  const DriverCircle(
    this.icon,
    this.label, {
    super.key,
    this.to,
    this.say,
    this.onTap,
    this.background = AppColors.neutral,
    this.color = AppColors.text,
    this.size = 48,
  });

  final AppIconData icon;
  final String label;
  final String? to;
  final String? say;
  final VoidCallback? onTap;
  final Color background;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CircleButton(
      icon,
      label: label,
      size: size,
      background: background,
      color: color,
      onTap: onTap ?? driverTap(context, to: to, say: say) ?? () {},
    );
  }
}

/// Card that stacks its [children] with an even [gap].
class DriverCard extends StatelessWidget {
  const DriverCard({
    super.key,
    required this.children,
    this.to,
    this.color = AppColors.white,
    this.line = AppColors.border,
    this.padding = const EdgeInsets.all(16),
    this.gap = 0,
    this.radius = 22,
    this.center = false,
  });

  final List<Widget> children;
  final String? to;
  final Color color;
  final Color line;
  final EdgeInsetsGeometry padding;
  final double gap;
  final double radius;

  /// Centres the children.
  final bool center;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: driverTap(context, to: to),
      color: color,
      line: line,
      radius: radius,
      shadow: true,
      padding: padding,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
              center ? CrossAxisAlignment.center : CrossAxisAlignment.stretch,
          children: spaced(children, gap),
        ),
      ),
    );
  }
}

/// Icon, title and details. Opens a page when [to] or [say] is set.
class DriverRow extends StatelessWidget {
  const DriverRow(
    this.icon,
    this.title, {
    super.key,
    this.subtitle,
    this.to,
    this.say,
    this.tone = Tone.emerald,
    this.value,
    this.trailing,
    this.chevron = true,
  });

  final AppIconData icon;
  final String title;
  final String? subtitle;
  final String? to;
  final String? say;
  final Tone tone;
  final String? value;
  final Widget? trailing;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final onTap = driverTap(context, to: to, say: say);
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 9, 14, 9),
        child: Row(
          children: [
            IconTile(icon, tone: tone, size: 42, radius: 13),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  TrText(title, style: AppText.semi(15)),
                  if (subtitle != null)
                    TrText(subtitle!, style: AppText.regular(13)),
                ],
              ),
            ),
            if (value != null) ...[
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 150),
                child: TrText(
                  value!,
                  textAlign: TextAlign.end,
                  style: AppText.regular(14),
                ),
              ),
            ],
            if (trailing != null) ...[const SizedBox(width: 10), trailing!],
            if (onTap != null && chevron) ...[
              const SizedBox(width: 10),
              const Chevron(),
            ],
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      child: InkWell(onTap: onTap, child: row),
    );
  }
}

/// Small heading above a group of rows.
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key, this.first = false});

  final String text;

  /// Sits at the top of the page, so it needs less space.
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(4, first ? 4 : 22, 4, 8),
      child: Semantics(
        header: true,
        child: TrText(
          text,
          style: AppText.semi(13, color: AppColors.textSoft),
        ),
      ),
    );
  }
}

/// Tinted box with a small icon.
class DriverNote extends StatelessWidget {
  const DriverNote(
    this.text, {
    super.key,
    this.tone = Tone.turquoise,
    this.icon = AppIcons.info,
  });

  final String text;
  final Tone tone;
  final AppIconData icon;

  @override
  Widget build(BuildContext context) {
    final plain = tone == Tone.turquoise || tone == Tone.neutral;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: tone.tint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: AppIcon(icon, size: 18, color: tone.ink),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TrText(
              text,
              style: AppText.medium(
                13.5,
                color: plain ? AppColors.text : tone.ink,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Label and value on one line, with a thin line below.
class Fact extends StatelessWidget {
  const Fact(
    this.label,
    this.value, {
    super.key,
    this.color = AppColors.text,
    this.size = 14,
    this.bold = false,
    this.last = false,
    this.child,
  });

  final String label;
  final String value;
  final Color color;
  final double size;
  final bool bold;

  /// Leaves out the line below.
  final bool last;

  /// Shown in place of [value].
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: last
          ? null
          : const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: TrText(label, style: AppText.regular(14))),
          const SizedBox(width: 14),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: child ??
                  TrText(
                    value,
                    textAlign: TextAlign.end,
                    style: bold
                        ? AppText.bold(size, color: color)
                        : AppText.semi(size, color: color),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small box with a label and one figure.
class StatTile extends StatelessWidget {
  const StatTile(this.label, this.value, {super.key, this.tone, this.color});

  final String label;
  final String value;

  /// Fills the box with a tint. Without it, the box is white.
  final Tone? tone;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: tone?.tint ?? AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: tone == null ? Border.all(color: AppColors.border) : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrText(label, style: AppText.medium(12.5, color: AppColors.textSoft)),
          const SizedBox(height: 2),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: TrText(
                value,
                style: AppText.semi(18, color: color ?? AppColors.text),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Equal columns. Children in one row get the same height.
class Columns extends StatelessWidget {
  const Columns({
    super.key,
    required this.children,
    this.count = 2,
    this.gap = 10,
    this.even = true,
  });

  final List<Widget> children;
  final int count;
  final double gap;

  /// Gives the cells of a row the same height. Turn it off for text fields,
  /// which do not know their exact height in advance.
  final bool even;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += count) {
      if (i > 0) rows.add(SizedBox(height: gap));
      final row = Row(
        crossAxisAlignment:
            even ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
        children: [
          for (var j = 0; j < count; j++) ...[
            if (j > 0) SizedBox(width: gap),
            Expanded(
              child: i + j < children.length
                  ? children[i + j]
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      );
      rows.add(even ? IntrinsicHeight(child: row) : row);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

/// Icon tile, title and text, with an optional widget at the end.
class IconTitle extends StatelessWidget {
  const IconTitle(
    this.icon,
    this.title, {
    super.key,
    this.subtitle,
    this.tone = Tone.emerald,
    this.filled = false,
    this.tile = 46,
    this.titleSize = 16,
    this.color = AppColors.text,
    this.subtitleColor = AppColors.textSoft,
    this.trailing,
    this.top = false,
    this.tileColor,
    this.iconColor,
  });

  final AppIconData icon;
  final String title;
  final String? subtitle;
  final Tone tone;
  final bool filled;
  final double tile;
  final double titleSize;
  final Color color;
  final Color subtitleColor;
  final Widget? trailing;

  /// Lines the icon up with the first line of text.
  final bool top;
  final Color? tileColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment:
          top ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        IconTile(
          icon,
          tone: tone,
          filled: filled,
          size: tile,
          radius: tile * 0.32,
          background: tileColor,
          color: iconColor,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TrText(title, style: AppText.semi(titleSize, color: color)),
              if (subtitle != null)
                TrText(
                  subtitle!,
                  style: AppText.regular(13.5, color: subtitleColor),
                ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
      ],
    );
  }
}

/// Icon and one line of text, used in short lists.
class IconLine extends StatelessWidget {
  const IconLine(
    this.icon,
    this.text, {
    super.key,
    this.color = AppColors.emeraldText,
    this.size = 14.5,
  });

  final AppIconData icon;
  final String text;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIcon(icon, size: 20, color: color),
        const SizedBox(width: 10),
        Expanded(child: TrText(text, style: AppText.medium(size))),
      ],
    );
  }
}

/// A star and a rating, such as 4.8.
class StarRating extends StatelessWidget {
  const StarRating(this.value, {super.key});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppIcon(
          AppIcons.starSolid,
          size: 14,
          color: Color(0xFFE0A800),
        ),
        const SizedBox(width: 4),
        Text(value, style: AppText.semi(13, color: AppColors.goldText)),
      ],
    );
  }
}

/// A row of gold stars.
class StarRow extends StatelessWidget {
  const StarRow({super.key, this.size = 16, required this.label});

  final double size;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: tr(label),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 5; i++)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size * 0.06),
              child: AppIcon(
                AppIcons.starSolid,
                size: size,
                color: const Color(0xFFE0A800),
              ),
            ),
        ],
      ),
    );
  }
}

/// Portrait, name and details of a person.
class PersonRow extends StatelessWidget {
  const PersonRow(
    this.avatar,
    this.name, {
    super.key,
    this.subtitle,
    this.rating,
    this.trailing,
    this.size = 48,
  });

  final String avatar;
  final String name;
  final String? subtitle;
  final String? rating;
  final Widget? trailing;
  final double size;

  /// Soft colour behind each portrait.
  static Color backgroundOf(String avatar) => switch (avatar) {
        'avatar_sara' => AppColors.goldTint,
        'avatar_mohamed' => AppColors.redTint,
        'avatar_hanan' => AppColors.softMint,
        _ => AppColors.turquoiseTint,
      };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Avatar(avatar, size: size, background: backgroundOf(avatar)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TrText(name, style: AppText.semi(16)),
                  if (rating != null) StarRating(rating!),
                ],
              ),
              if (subtitle != null)
                TrText(subtitle!, style: AppText.regular(13)),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
      ],
    );
  }
}

/// The passenger, with call and message buttons.
class PassengerContact extends StatelessWidget {
  const PassengerContact(this.subtitle, {super.key});

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return PersonRow(
      'avatar_sara',
      'Mariam Adel',
      subtitle: subtitle,
      trailing: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DriverCircle(
            AppIcons.phone,
            'Call Mariam',
            say: "Calling through MA'AK…",
            background: AppColors.softMint,
            color: AppColors.emeraldText,
          ),
          SizedBox(width: 8),
          DriverCircle(
            AppIcons.chat,
            'Message Mariam',
            to: DriverRoutes.chat,
            background: AppColors.turquoiseTint,
            color: AppColors.turquoiseText,
          ),
        ],
      ),
    );
  }
}

/// Pickup and destination, each with an optional second line.
class TripRoute extends StatelessWidget {
  const TripRoute(
    this.pickup,
    this.destination, {
    super.key,
    this.pickupDetail,
    this.destinationDetail,
  });

  final String pickup;
  final String destination;
  final String? pickupDetail;
  final String? destinationDetail;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _stop(
          Container(
            width: 18,
            height: 18,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.mintRing,
              shape: BoxShape.circle,
            ),
            child: Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: AppColors.emerald,
                shape: BoxShape.circle,
              ),
            ),
          ),
          'Pickup',
          pickup,
          pickupDetail,
          joined: true,
        ),
        _stop(
          const AppIcon(
            AppIcons.pinFilled,
            size: 20,
            color: AppColors.turquoiseText,
          ),
          'Destination',
          destination,
          destinationDetail,
        ),
      ],
    );
  }

  Widget _stop(
    Widget mark,
    String label,
    String place,
    String? detail, {
    bool joined = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                const SizedBox(height: 4),
                mark,
                if (joined)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.only(top: 4),
                      color: AppColors.dash,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: joined ? 14 : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TrText(
                    label,
                    style: AppText.medium(12, color: AppColors.textSoft),
                  ),
                  TrText(place, style: AppText.semi(15)),
                  if (detail != null)
                    TrText(detail, style: AppText.regular(13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Picture, title and text in the middle of the page.
class PageIntro extends StatelessWidget {
  const PageIntro(
    this.picture,
    this.title,
    this.text, {
    super.key,
    this.size = 26,
  });

  final Widget picture;
  final String title;
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        picture,
        const SizedBox(height: 22),
        Semantics(
          header: true,
          child: TrText(
            title,
            textAlign: TextAlign.center,
            style: AppText.bold(size),
          ),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: TrText(
            text,
            textAlign: TextAlign.center,
            style: AppText.regular(15, height: 1.5),
          ),
        ),
      ],
    );
  }
}

/// Large round sign, such as a tick after something worked.
class RoundBadge extends StatelessWidget {
  const RoundBadge(
    this.icon, {
    super.key,
    this.background = AppColors.emerald,
    this.color = AppColors.deepTeal,
    this.ring = AppColors.softMint,
    this.size = 112,
  });

  final AppIconData icon;
  final Color background;
  final Color color;
  final Color ring;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size + 24,
      height: size + 24,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: ring, shape: BoxShape.circle),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: AppIcon(icon, size: size * 0.46, stroke: 2.4, color: color),
      ),
    );
  }
}

/// Thin progress line.
class ThinBar extends StatelessWidget {
  const ThinBar(this.value, {super.key, this.color = AppColors.emerald, this.label});

  /// From 0 to 1.
  final double value;
  final Color color;

  /// Read by screen readers. Leave it out when the value is also in words.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: LinearProgressIndicator(
        value: value,
        minHeight: 9,
        color: color,
        backgroundColor: AppColors.border,
      ),
    );
    if (label == null) return ExcludeSemantics(child: bar);
    return Semantics(
      label: tr(label!),
      value: '${(value * 100).round()}%',
      child: ExcludeSemantics(child: bar),
    );
  }
}

/// Bars for days or weeks, with one of them highlighted.
class BarChart extends StatelessWidget {
  const BarChart(
    this.title,
    this.unit, {
    super.key,
    required this.values,
    required this.labels,
    required this.highlight,
    this.height = 120,
  });

  final String title;
  final String unit;
  final List<int> values;
  final List<String> labels;
  final int highlight;
  final double height;

  static String _number(int value) => value >= 1000
      ? '${value ~/ 1000},${(value % 1000).toString().padLeft(3, '0')}'
      : '$value';

  @override
  Widget build(BuildContext context) {
    final most = values.reduce((a, b) => a > b ? a : b);
    return DriverCard(
      gap: 12,
      children: [
        Row(
          children: [
            Expanded(child: TrText(title, style: AppText.semi(16))),
            TrText(
              unit,
              style: AppText.medium(12.5, color: AppColors.textSoft),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < values.length; i++)
              Expanded(child: _bar(i, most)),
          ],
        ),
      ],
    );
  }

  Widget _bar(int i, int most) {
    final on = i == highlight;
    return Semantics(
      label: '${tr(labels[i])}, ${_number(values[i])}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              child: Text(
                _number(values[i]),
                style: AppText.semi(
                  12,
                  color: on ? AppColors.text : AppColors.textSoft,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              height: height * values[i] / most,
              constraints: const BoxConstraints(maxWidth: 34),
              decoration: BoxDecoration(
                color: on ? AppColors.emerald : AppColors.mintBorder,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 6),
            TrText(
              labels[i],
              textAlign: TextAlign.center,
              style: AppText.medium(
                12.5,
                color: on ? AppColors.text : AppColors.textSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum StepPhase { done, now, next }

/// Steps joined by a line.
class StepList extends StatelessWidget {
  const StepList(this.steps, {super.key});

  final List<(String, String, StepPhase)> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < steps.length; i++)
          _step(steps[i], last: i == steps.length - 1),
      ],
    );
  }

  Widget _step((String, String, StepPhase) step, {required bool last}) {
    final (title, text, state) = step;
    final (Color back, Color ink, AppIconData icon) = switch (state) {
      StepPhase.done => (AppColors.emerald, AppColors.deepTeal, AppIcons.check),
      StepPhase.now => (AppColors.gold, AppColors.deepTeal, AppIcons.clock),
      StepPhase.next => (AppColors.border, AppColors.textSoft, AppIcons.minus),
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: back, shape: BoxShape.circle),
                child: AppIcon(icon, size: 16, stroke: 2.6, color: ink),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    color: state == StepPhase.done
                        ? AppColors.emerald
                        : AppColors.fieldLine,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 3, bottom: last ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TrText(title, style: AppText.semi(15)),
                  TrText(text, style: AppText.regular(13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Six boxes for a code sent by text message.
class CodeBoxes extends StatelessWidget {
  const CodeBoxes({super.key, this.entered = ''});

  final String entered;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: trf('6-digit code, {0} digits entered', [entered.length]),
      excludeSemantics: true,
      // Digits read from left to right in both languages.
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            for (var i = 0; i < 6; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _box(i)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _box(int i) {
    final next = i == entered.length;
    return Container(
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: next ? AppColors.emerald : AppColors.fieldLine,
          width: next ? 2 : 1.5,
        ),
      ),
      child: Text(
        i < entered.length ? entered[i] : '',
        style: AppText.semi(24),
      ),
    );
  }
}

/// Rounded frame for a map or a drawing inside a page.
class PictureFrame extends StatelessWidget {
  const PictureFrame({
    super.key,
    required this.child,
    this.height = 128,
    this.color,
  });

  final Widget child;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      alignment: color == null ? null : Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// A group of small labels that wrap to new lines.
class PillWrap extends StatelessWidget {
  const PillWrap({super.key, required this.children, this.center = false});

  final List<Widget> children;
  final bool center;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: center ? WrapAlignment.center : WrapAlignment.start,
      children: children,
    );
  }
}

/// Makes [child] open a page.
class TapArea extends StatelessWidget {
  const TapArea({super.key, required this.to, required this.child});

  final String to;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => openDriver(context, to),
        child: child,
      ),
    );
  }
}
