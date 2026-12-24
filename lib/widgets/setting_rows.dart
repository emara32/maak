import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'app_icons.dart';
import 'cards.dart';
import 'selection.dart';
import 'tr_text.dart';

/// White card holding rows with a thin line between them.
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children, this.indent = 66});

  final List<Widget> children;
  final double indent;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(height: 1, indent: indent, color: AppColors.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Row that opens another screen.
class SettingRow extends StatelessWidget {
  const SettingRow(
    this.icon,
    this.title, {
    super.key,
    required this.onTap,
    this.tone = Tone.emerald,
    this.subtitle,
    this.value,
  });

  final AppIconData icon;
  final String title;
  final VoidCallback onTap;
  final Tone tone;
  final String? subtitle;

  /// Current choice, shown before the chevron.
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            children: [
              IconTile(icon, tone: tone),
              const SizedBox(width: 14),
              Expanded(child: _Titles(title, subtitle)),
              if (value != null) ...[
                const SizedBox(width: 8),
                TrText(value!, style: AppText.regular(14)),
              ],
              const SizedBox(width: 10),
              const Chevron(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Row with an on/off switch.
class SwitchRow extends StatelessWidget {
  const SwitchRow(
    this.icon,
    this.title, {
    super.key,
    required this.on,
    required this.onTap,
    this.tone = Tone.emerald,
    this.subtitle,
  });

  final AppIconData icon;
  final String title;
  final bool on;
  final VoidCallback onTap;
  final Tone tone;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      excludeFromSemantics: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 14, 14, 12),
        child: Row(
          children: [
            IconTile(icon, tone: tone),
            const SizedBox(width: 14),
            Expanded(child: _Titles(title, subtitle)),
            const SizedBox(width: 12),
            AppSwitch(on: on, onTap: onTap, label: title),
          ],
        ),
      ),
    );
  }
}

class _Titles extends StatelessWidget {
  const _Titles(this.title, this.subtitle);

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TrText(title, style: AppText.semi(15)),
        if (subtitle != null) TrText(subtitle!, style: AppText.regular(13)),
      ],
    );
  }
}
