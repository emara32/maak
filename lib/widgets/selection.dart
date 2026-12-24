import 'package:flutter/material.dart';

import '../l10n/tr.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'app_icons.dart';
import 'tr_text.dart';

/// The tick box and radio mark used on every selectable item.
class SelectMark extends StatelessWidget {
  const SelectMark({
    super.key,
    required this.on,
    this.radio = false,
    this.size = 26,
    this.fill = AppColors.emerald,
    this.tick = false,
  });

  final bool on;
  final bool radio;
  final double size;
  final Color fill;

  /// Shows a tick inside a round mark.
  final bool tick;

  @override
  Widget build(BuildContext context) {
    final round = radio || tick;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: on ? fill : AppColors.white,
        borderRadius: BorderRadius.circular(round ? size / 2 : 8),
        border: on ? null : Border.all(color: AppColors.outline, width: 2),
      ),
      child: !on
          ? null
          : radio
              ? Container(
                  width: size * 0.38,
                  height: size * 0.38,
                  decoration: const BoxDecoration(
                    color: AppColors.deepTeal,
                    shape: BoxShape.circle,
                  ),
                )
              : AppIcon(
                  AppIcons.check,
                  size: size * 0.64,
                  stroke: 3.4,
                  color: AppColors.deepTeal,
                ),
    );
  }
}

/// One choice: id, label and icon.
class Choice {
  const Choice(this.id, this.label, this.icon, {this.tone, this.subtitle});

  final String id;
  final String label;
  final AppIconData icon;
  final Tone? tone;
  final String? subtitle;
}

/// Full-width selectable row inside a coloured [OptionPanel].
class OptionRow extends StatelessWidget {
  const OptionRow({
    super.key,
    required this.choice,
    required this.on,
    required this.onTap,
    required this.tone,
    this.radio = false,
  });

  final Choice choice;
  final bool on;
  final VoidCallback onTap;
  final Tone tone;
  final bool radio;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: on,
      inMutuallyExclusiveGroup: radio,
      child: Material(
        color: on ? AppColors.white : AppColors.glass,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: on ? tone.fill : AppColors.white,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(10, 9, 14, 9),
            child: Row(
              children: [
                IconTile(
                  choice.icon,
                  tone: tone,
                  filled: on,
                  background: on ? null : tone.line.withAlpha(150),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TrText(choice.label, style: AppText.semi(15)),
                ),
                const SizedBox(width: 10),
                SelectMark(on: on, radio: radio),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Half-width selectable card with an icon, a label and a mark.
class OptionCard extends StatelessWidget {
  const OptionCard({
    super.key,
    required this.choice,
    required this.on,
    required this.onTap,
    this.tone = Tone.emerald,
    this.radio = false,
    this.tick = false,
    this.onPanel = false,
  });

  final Choice choice;
  final bool on;
  final VoidCallback onTap;
  final Tone tone;
  final bool radio;
  final bool tick;

  /// Set on coloured panels, where unselected cards are translucent.
  final bool onPanel;

  @override
  Widget build(BuildContext context) {
    final own = choice.tone ?? tone;
    final Color background;
    final Color line;
    if (onPanel) {
      background = on ? AppColors.white : AppColors.glass;
      line = on ? own.fill : AppColors.white;
    } else {
      background = on ? AppColors.mintSelected : AppColors.white;
      line = on ? AppColors.emerald : AppColors.border;
    }
    return Semantics(
      checked: on,
      inMutuallyExclusiveGroup: radio || tick,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: line, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconTile(
                      choice.icon,
                      tone: own,
                      circle: onPanel,
                      filled: onPanel && on,
                      background:
                          onPanel && !on ? own.line.withAlpha(150) : null,
                    ),
                    const Spacer(),
                    SelectMark(on: on, radio: radio, tick: tick, size: 24),
                  ],
                ),
                const SizedBox(height: 10),
                TrText(choice.label, style: AppText.semi(14.5)),
                if (choice.subtitle != null) ...[
                  const SizedBox(height: 6),
                  TrText(choice.subtitle!, style: AppText.regular(12.5)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Coloured panel with an icon, a title and a short explanation.
class OptionPanel extends StatelessWidget {
  const OptionPanel({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
    this.subtitle,
    this.tone = Tone.emerald,
    this.plain = false,
  });

  final AppIconData icon;
  final String title;
  final String? subtitle;
  final Widget child;
  final Tone tone;

  /// White panel with a dark icon, used for notes.
  final bool plain;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: plain ? AppColors.white : tone.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: plain ? AppColors.border : tone.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconTile(
                icon,
                size: 34,
                radius: 11,
                tone: tone,
                filled: true,
                background: plain ? AppColors.darkTeal : null,
                color: plain ? AppColors.onDark : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  header: true,
                  child: TrText(title, style: AppText.semi(17)),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            TrText(subtitle!, style: AppText.regular(13)),
          ],
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

/// A vertical list of [OptionRow]s.
class OptionList extends StatelessWidget {
  const OptionList({
    super.key,
    required this.choices,
    required this.selected,
    required this.onToggle,
    required this.tone,
    this.radio = false,
  });

  final List<Choice> choices;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final Tone tone;
  final bool radio;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < choices.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
            child: OptionRow(
              choice: choices[i],
              on: selected.contains(choices[i].id),
              onTap: () => onToggle(choices[i].id),
              tone: tone,
              radio: radio,
            ),
          ),
      ],
    );
  }
}

/// On/off switch that also says its state in words.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.on,
    required this.onTap,
    required this.label,
  });

  final bool on;
  final VoidCallback onTap;

  /// Read by screen readers.
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: on,
      label: tr(label),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 60,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 56,
                height: 32,
                padding: const EdgeInsets.all(3),
                alignment: on
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                decoration: BoxDecoration(
                  color: on ? AppColors.emerald : AppColors.track,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: const BoxDecoration(
                    color: AppColors.onDark,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x4D073F40),
                        blurRadius: 5,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              TrText(
                on ? 'ON' : 'OFF',
                style: AppText.semi(
                  12,
                  color: on ? AppColors.emeraldText : AppColors.textSoft,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Equal segments with one selected.
class SegmentBar extends StatelessWidget {
  const SegmentBar({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.neutral,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == index,
                child: Material(
                  color: i == index ? AppColors.emerald : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onChanged(i),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Center(
                        heightFactor: 1,
                        child: TrText(
                          labels[i],
                          textAlign: TextAlign.center,
                          style: AppText.semi(
                            14,
                            color: i == index
                                ? AppColors.deepTeal
                                : AppColors.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Rounded chip for filters, tags and quick replies.
class ChoiceTag extends StatelessWidget {
  const ChoiceTag(
    this.label, {
    super.key,
    required this.onTap,
    this.on = false,
    this.icon,
    this.solid = true,
    this.ink = AppColors.text,
  });

  final String label;
  final VoidCallback onTap;
  final bool on;
  final AppIconData? icon;

  /// Selected look: solid emerald, or a mint tint with an outline.
  final bool solid;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final Color background;
    final Color color;
    if (!on) {
      background = AppColors.white;
      color = ink;
    } else if (solid) {
      background = AppColors.emerald;
      color = AppColors.deepTeal;
    } else {
      background = AppColors.softMint;
      color = AppColors.emeraldText;
    }
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: on ? AppColors.emerald : AppColors.border,
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      AppIcon(icon!, size: 16, color: color),
                      const SizedBox(width: 7),
                    ],
                    Flexible(
                      child: TrText(
                        label,
                        style: AppText.semi(13.5, color: color),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
