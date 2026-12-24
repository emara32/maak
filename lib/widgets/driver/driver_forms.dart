import 'package:flutter/material.dart';

import '../../l10n/tr.dart';
import '../../routing/routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../app_icon.dart';
import '../app_icons.dart';
import '../inputs.dart';
import '../selection.dart';
import '../tr_text.dart';
import 'driver_page.dart';
import 'driver_values.dart';

/// Text field with an optional starting value, help text or error.
class DriverField extends StatefulWidget {
  const DriverField(
    this.label, {
    super.key,
    this.value = '',
    this.hint = '',
    this.icon,
    this.keyboard,
    this.password = false,
    this.help,
    this.error,
    this.trailing,
    this.onChanged,
  });

  final String label;
  final String value;
  final String hint;
  final AppIconData? icon;
  final TextInputType? keyboard;
  final bool password;
  final String? help;
  final String? error;
  final Widget? trailing;
  final ValueChanged<String>? onChanged;

  @override
  State<DriverField> createState() => _DriverFieldState();
}

class _DriverFieldState extends State<DriverField> {
  late final _text = TextEditingController(
    text: widget.value.isEmpty ? '' : tr(widget.value),
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.error ?? widget.help;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppField(
          label: widget.label,
          hint: widget.hint,
          icon: widget.icon,
          keyboard: widget.keyboard,
          password: widget.password,
          controller: _text,
          trailing: widget.trailing,
          onChanged: widget.onChanged,
        ),
        if (message != null) ...[
          const SizedBox(height: 6),
          TrText(
            message,
            style: widget.error != null
                ? AppText.medium(13, color: AppColors.redText)
                : AppText.regular(13),
          ),
        ],
      ],
    );
  }
}

/// Row with a switch. The state is kept in the page's [DriverValues].
class DriverSwitchRow extends StatelessWidget {
  const DriverSwitchRow(
    this.id,
    this.icon,
    this.title, {
    super.key,
    this.subtitle,
    this.tone = Tone.emerald,
  });

  final String id;
  final AppIconData icon;
  final String title;
  final String? subtitle;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final values = DriverValues.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 14, 10),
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
          const SizedBox(width: 12),
          AppSwitch(
            on: values.isOn(id),
            label: title,
            onTap: () => values.flip(id),
          ),
        ],
      ),
    );
  }
}

/// A switch on its own. The state is kept in the page's [DriverValues].
class ValueSwitch extends StatelessWidget {
  const ValueSwitch(this.id, this.label, {super.key});

  final String id;
  final String label;

  @override
  Widget build(BuildContext context) {
    final values = DriverValues.of(context);
    return AppSwitch(
      on: values.isOn(id),
      label: label,
      onTap: () => values.flip(id),
    );
  }
}

/// A list where one option is chosen.
class ChoiceList extends StatelessWidget {
  const ChoiceList(this.id, this.choices, {super.key});

  final String id;
  final List<Choice> choices;

  @override
  Widget build(BuildContext context) {
    final values = DriverValues.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: spaced(
        [
          for (final choice in choices)
            _ChoiceCard(
              choice: choice,
              on: values[id] == choice.id,
              radio: true,
              onTap: () => values.pick(id, choice.id),
            ),
        ],
        8,
      ),
    );
  }
}

/// A list where any number of options can be ticked.
class CheckList extends StatelessWidget {
  const CheckList(this.choices, {super.key});

  final List<Choice> choices;

  @override
  Widget build(BuildContext context) {
    final values = DriverValues.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: spaced(
        [
          for (final choice in choices)
            _ChoiceCard(
              choice: choice,
              on: values.isOn(choice.id),
              onTap: () => values.flip(choice.id),
            ),
        ],
        8,
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.choice,
    required this.on,
    required this.onTap,
    this.radio = false,
  });

  final Choice choice;
  final bool on;
  final VoidCallback onTap;
  final bool radio;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: on,
      inMutuallyExclusiveGroup: radio,
      child: Material(
        color: on ? AppColors.mintSelected : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: on ? AppColors.emerald : AppColors.border,
            width: 1.5,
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
                  tone: choice.tone ?? Tone.emerald,
                  size: 42,
                  radius: 13,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TrText(choice.label, style: AppText.semi(15)),
                      if (choice.subtitle != null)
                        TrText(choice.subtitle!, style: AppText.regular(13)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                SelectMark(on: on, tick: radio),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small labels that can be switched on and off.
class ChipList extends StatelessWidget {
  const ChipList(this.chips, {super.key});

  /// Id and label of each chip.
  final List<(String, String)> chips;

  @override
  Widget build(BuildContext context) {
    final values = DriverValues.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (id, label) in chips)
          ChoiceTag(
            label,
            on: values.isOn(id),
            solid: false,
            onTap: () => values.flip(id),
          ),
      ],
    );
  }
}

/// Segments that change a value on the page.
class ValueTabs extends StatelessWidget {
  const ValueTabs(this.id, this.options, {super.key});

  final String id;

  /// Value and label of each segment.
  final List<(String, String)> options;

  @override
  Widget build(BuildContext context) {
    final values = DriverValues.of(context);
    return SegmentBar(
      labels: [for (final (_, label) in options) label],
      index: options.indexWhere((option) => option.$1 == values[id]),
      onChanged: (i) => values.pick(id, options[i].$1),
    );
  }
}

/// Segments that swap the page for another one.
class RouteTabs extends StatelessWidget {
  const RouteTabs(this.pages, {super.key, required this.index});

  /// Label and route of each segment.
  final List<(String, String)> pages;
  final int index;

  @override
  Widget build(BuildContext context) {
    return SegmentBar(
      labels: [for (final (label, _) in pages) label],
      index: index,
      onChanged: (i) {
        if (i != index) swap(context, pages[i].$2);
      },
    );
  }
}

/// Shows [ready] once every choice in [ids] is on, and [waiting] before that.
class Gate extends StatelessWidget {
  const Gate(this.ids, {super.key, required this.ready, required this.waiting});

  final List<String> ids;
  final Widget ready;
  final String waiting;

  @override
  Widget build(BuildContext context) {
    final values = DriverValues.of(context);
    if (ids.every(values.isOn)) return ready;
    return LockedButton(waiting);
  }
}

/// Stands in for a button that cannot be used yet.
class LockedButton extends StatelessWidget {
  const LockedButton(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.neutral,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AppIcon(AppIcons.lock, size: 18, color: AppColors.textSoft),
            const SizedBox(width: 9),
            Flexible(
              child: TrText(
                label,
                textAlign: TextAlign.center,
                style: AppText.semi(16, color: AppColors.textSoft),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
