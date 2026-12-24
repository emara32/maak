import 'package:flutter/material.dart';

import '../l10n/tr.dart';
import '../settings/app_settings.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Switches the whole app between Arabic and English.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: tr('Language'),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.border, width: 1.5),
          boxShadow: AppShadows.card,
        ),
        // The order stays the same when the page turns around.
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          children: [
            _Option(code: 'ar', name: 'عربي'),
            _Option(code: 'en', name: 'English'),
          ],
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.code, required this.name});

  final String code;

  /// Written in its own language, so it is never translated.
  final String name;

  @override
  Widget build(BuildContext context) {
    final on = AppSettings.instance.language == code;
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: on ? AppColors.emerald : Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => AppSettings.instance.setLanguage(code),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  name,
                  style: AppText.semi(
                    14,
                    color: on ? AppColors.deepTeal : AppColors.text,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
