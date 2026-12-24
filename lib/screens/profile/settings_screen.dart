import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 32 - Settings
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open(String route) => go(context, route);
    void profile() => goToTab(context, Routes.profile);
    return AppScreen(
      title: 'Settings',
      children: [
        AppCard(
          shadow: true,
          padding: const EdgeInsets.all(12),
          onTap: profile,
          child: Row(
            children: [
              const Avatar(
                'avatar_ahmed',
                size: 56,
                background: AppColors.softMint,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText('Ahmed Mohamed', style: AppText.semi(17)),
                    TrText(
                      'Manage your account',
                      style: AppText.medium(13, color: AppColors.emeraldText),
                    ),
                  ],
                ),
              ),
              const Chevron(),
            ],
          ),
        ),
        const _Heading('Account'),
        RowGroup(
          children: [
            SettingRow(
              AppIcons.user,
              'Personal Information',
              tone: Tone.turquoise,
              onTap: profile,
            ),
            SettingRow(
              AppIcons.lock,
              'Password & Security',
              tone: Tone.neutral,
              onTap: () => showMessage(
                context,
                'You can change your password from the link we email you.',
              ),
            ),
            SettingRow(
              AppIcons.card,
              'Payment Methods',
              onTap: () => open(Routes.payment),
            ),
          ],
        ),
        const _Heading('Preferences'),
        RowGroup(
          children: [
            SettingRow(
              AppIcons.globe,
              'Language',
              tone: Tone.turquoise,
              value: AppSettings.instance.isArabic ? 'العربية' : 'English',
              onTap: () => open(Routes.language),
            ),
            SettingRow(
              AppIcons.bell,
              'Notifications',
              tone: Tone.gold,
              onTap: () => goToTab(context, Routes.notifications),
            ),
            SettingRow(
              AppIcons.sun,
              'Appearance',
              tone: Tone.gold,
              value: appearanceName,
              onTap: () => chooseAppearance(context),
            ),
          ],
        ),
        const _Heading('Accessibility'),
        RowGroup(
          children: [
            SettingRow(
              AppIcons.wheelchair,
              'Accessibility Settings',
              onTap: () => open(Routes.accessSettings),
            ),
            SettingRow(
              AppIcons.volume,
              'Voice Assistance',
              value: 'On',
              onTap: () => open(Routes.voice),
            ),
            SettingRow(
              AppIcons.chatDots,
              'Communication Preferences',
              onTap: () => open(Routes.comms),
            ),
          ],
        ),
        const _Heading('Privacy & Safety'),
        RowGroup(
          children: [
            SettingRow(
              AppIcons.shieldCheck,
              'Privacy Settings',
              tone: Tone.turquoise,
              onTap: () => showMessage(
                context,
                'Your location is shared only during a trip.',
              ),
            ),
            SettingRow(
              AppIcons.people,
              'Trusted Contacts',
              tone: Tone.turquoise,
              onTap: () => open(Routes.trustedContacts),
            ),
            SettingRow(
              AppIcons.shieldAlert,
              'Emergency Settings',
              tone: Tone.red,
              onTap: () => open(Routes.emergency),
            ),
          ],
        ),
        const _Heading('Support'),
        RowGroup(
          children: [
            SettingRow(
              AppIcons.help,
              'Help Center',
              tone: Tone.neutral,
              onTap: () => open(Routes.help),
            ),
            SettingRow(
              AppIcons.headset,
              'Contact Us',
              tone: Tone.neutral,
              onTap: () => open(Routes.chat),
            ),
            SettingRow(
              AppIcons.info,
              "About MA'AK",
              tone: Tone.neutral,
              onTap: () => showMessage(context, "MA'AK, version 1.0"),
            ),
          ],
        ),
        const SizedBox(height: 28),
        const Divider(height: 1, color: AppColors.border),
        const SizedBox(height: 20),
        AppButton(
          'Log Out',
          kind: ButtonKind.dangerOutlined,
          icon: AppIcons.logout,
          onTap: () => restartAt(context, Routes.welcome),
        ),
        const SizedBox(height: 14),
        TrText(
          "MA'AK · Version 1.0",
          textAlign: TextAlign.center,
          style: AppText.medium(12.5, color: AppColors.textSoft),
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
      child: Semantics(
        header: true,
        label: tr(text),
        excludeSemantics: true,
        child: TrText(
          tr(text).toUpperCase(),
          style: AppText.semi(12.5, color: AppColors.textSoft)
              .copyWith(letterSpacing: AppText.spaced),
        ),
      ),
    );
  }
}
