import 'package:flutter/material.dart';

import '../l10n/tr.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'app_icons.dart';
import 'tr_text.dart';

/// Text field with its label above and an icon inside.
class AppField extends StatefulWidget {
  const AppField({
    super.key,
    required this.hint,
    this.label,
    this.icon,
    this.password = false,
    this.keyboard,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.minHeight = 56,
    this.background = AppColors.white,
    this.trailing,
    this.radius = 18,
    this.semanticLabel,
  });

  final String hint;
  final String? label;
  final AppIconData? icon;

  /// Hides the text and adds a button to show it.
  final bool password;
  final TextInputType? keyboard;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final double minHeight;
  final Color background;
  final Widget? trailing;
  final double radius;
  final String? semanticLabel;

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(widget.radius);
    final field = TextField(
      controller: widget.controller,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      obscureText: widget.password && _hidden,
      keyboardType: widget.keyboard,
      style: AppText.medium(16),
      decoration: InputDecoration(
        filled: true,
        fillColor: widget.background,
        hintText: tr(widget.hint),
        hintStyle: AppText.regular(16),
        constraints: BoxConstraints(minHeight: widget.minHeight),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        prefixIcon: widget.icon == null
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.only(start: 18, end: 12),
                child: AppIcon(
                  widget.icon!,
                  size: 20,
                  stroke: 1.9,
                  color: AppColors.textSoft,
                ),
              ),
        prefixIconConstraints: const BoxConstraints(),
        suffixIcon: widget.password
            ? IconButton(
                tooltip: tr(_hidden ? 'Show password' : 'Hide password'),
                onPressed: () => setState(() => _hidden = !_hidden),
                icon: AppIcon(
                  _hidden ? AppIcons.eye : AppIcons.eyeOff,
                  size: 20,
                  stroke: 1.9,
                  color: AppColors.textSoft,
                ),
              )
            : widget.trailing,
        enabledBorder: OutlineInputBorder(
          borderRadius: corners,
          borderSide: const BorderSide(color: AppColors.fieldLine, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: corners,
          borderSide: const BorderSide(color: AppColors.emerald, width: 2),
        ),
      ),
    );
    final named = Semantics(
      label: tr(widget.label ?? widget.semanticLabel ?? ''),
      child: field,
    );
    if (widget.label == null) return named;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: TrText(widget.label!, style: AppText.medium(14)),
        ),
        const SizedBox(height: 6),
        named,
      ],
    );
  }
}

/// Larger text area for notes and comments.
class AppTextArea extends StatelessWidget {
  const AppTextArea({
    super.key,
    required this.hint,
    this.label,
    this.lines = 4,
    this.maxLength,
    this.background = AppColors.white,
    this.controller,
    this.onChanged,
  });

  final String hint;
  final String? label;
  final int lines;

  /// Shows a counter such as "0 / 500".
  final int? maxLength;
  final Color background;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(18);
    final field = Semantics(
      label: tr(label ?? ''),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        minLines: lines,
        maxLines: lines + 3,
        maxLength: maxLength,
        style: AppText.medium(15.5),
        buildCounter: (
          context, {
          required int currentLength,
          required bool isFocused,
          required int? maxLength,
        }) {
          if (maxLength == null) return null;
          return Text(
            '$currentLength / $maxLength',
            style: AppText.medium(12.5, color: AppColors.textSoft),
          );
        },
        decoration: InputDecoration(
          filled: true,
          fillColor: background,
          hintText: tr(hint),
          hintMaxLines: 3,
          hintStyle: AppText.regular(15.5),
          contentPadding: const EdgeInsets.all(16),
          enabledBorder: OutlineInputBorder(
            borderRadius: corners,
            borderSide: const BorderSide(color: AppColors.fieldLine, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: corners,
            borderSide: const BorderSide(color: AppColors.emerald, width: 2),
          ),
        ),
      ),
    );
    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: TrText(label!, style: AppText.medium(14))),
        const SizedBox(height: 6),
        field,
      ],
    );
  }
}

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.hint,
    this.onChanged,
    this.onSubmitted,
  });

  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return AppField(
      hint: hint,
      icon: AppIcons.search,
      semanticLabel: hint,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      minHeight: 52,
    );
  }
}
