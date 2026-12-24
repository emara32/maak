import 'package:flutter/material.dart';

import '../settings/app_settings.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'app_icons.dart';
import 'setting_rows.dart';
import 'tr_text.dart';

/// The name of the current appearance.
String get appearanceName => appearanceNames[AppSettings.instance.mode]!;

const appearanceNames = {
  ThemeMode.light: 'Light',
  ThemeMode.dark: 'Dark',
  ThemeMode.system: 'Automatic',
};

/// Lets the person pick light, dark, or the setting of the phone.
Future<void> chooseAppearance(BuildContext context) async {
  final mode = await showModalBottomSheet<ThemeMode>(
    context: context,
    backgroundColor: AppColors.cream,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TrText('Appearance', style: AppText.bold(20)),
            const SizedBox(height: 16),
            RowGroup(
              children: [
                for (final option in appearanceNames.entries)
                  SettingRow(
                    switch (option.key) {
                      ThemeMode.light => AppIcons.sun,
                      ThemeMode.dark => AppIcons.moon,
                      ThemeMode.system => AppIcons.phoneDevice,
                    },
                    option.value,
                    value: option.key == AppSettings.instance.mode
                        ? 'Selected'
                        : null,
                    onTap: () => Navigator.of(context).pop(option.key),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  if (mode != null) AppSettings.instance.setMode(mode);
}
