import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 26 - My profile
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _edit(BuildContext context) =>
      showMessage(context, 'You can now edit your details.');

  @override
  Widget build(BuildContext context) {
    final account = <(String, AppIconData, Tone, VoidCallback)>[
      (
        'Personal Information',
        AppIcons.user,
        Tone.turquoise,
        () => _edit(context)
      ),
      (
        'Accessibility Profile',
        AppIcons.wheelchair,
        Tone.emerald,
        () => go(context, Routes.accessProfile)
      ),
      (
        'Saved Places',
        AppIcons.pinHeart,
        Tone.gold,
        () => go(context, Routes.savedPlaces)
      ),
      (
        'Ride History',
        AppIcons.clock,
        Tone.turquoise,
        () => goToTab(context, Routes.trips)
      ),
      (
        'Payment Methods',
        AppIcons.card,
        Tone.emerald,
        () => go(context, Routes.payment)
      ),
      (
        'Notifications',
        AppIcons.bell,
        Tone.gold,
        () => goToTab(context, Routes.notifications)
      ),
      (
        'Privacy & Security',
        AppIcons.shieldLock,
        Tone.neutral,
        () => go(context, Routes.settings)
      ),
    ];
    return AppScreen(
      title: 'My Profile',
      showBack: false,
      tab: 3,
      actions: [
        CircleButton.onBand(
          AppIcons.gear,
          label: 'Settings',
          onTap: () => go(context, Routes.settings),
        ),
      ],
      children: [
        Center(
          child: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: AppShadows.floating,
            ),
            child: Avatar(
              'portrait_ahmed',
              size: 116,
              background: AppColors.softMint,
              border: Border.all(color: AppColors.white, width: 4),
              label: 'Portrait of Ahmed',
            ),
          ),
        ),
        const SizedBox(height: 10),
        TrText(
          'Ahmed Mohamed',
          textAlign: TextAlign.center,
          style: AppText.semi(21),
        ),
        const SizedBox(height: 6),
        const Center(
          child: Pill('Verified Account', icon: AppIcons.verified, size: 13),
        ),
        const SizedBox(height: 12),
        Center(
          child: AppButton(
            'Edit Profile',
            kind: ButtonKind.outlined,
            icon: AppIcons.edit,
            height: 46,
            expand: false,
            onTap: () => _edit(context),
          ),
        ),
        const SizedBox(height: 20),
        const AppCard(
          child: Column(
            children: [
              _Detail(AppIcons.user, 'Full Name', 'Ahmed Mohamed'),
              _line,
              _Detail(AppIcons.mail, 'Email', 'ahmed@example.com'),
              _line,
              _Detail(AppIcons.phoneDevice, 'Phone', '+20 100 123 4567'),
            ],
          ),
        ),
        const SectionTitle('Account'),
        for (final (title, icon, tone, open) in account) ...[
          NavCard(icon: icon, title: title, tone: tone, onTap: open),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  static const _line = Padding(
    padding: EdgeInsets.symmetric(vertical: 11),
    child: Divider(height: 1, color: AppColors.border),
  );
}

class _Detail extends StatelessWidget {
  const _Detail(this.icon, this.label, this.value);

  final AppIconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconTile(icon, size: 38),
        const SizedBox(width: 12),
        Expanded(child: LabelValue(label, value, valueSize: 15)),
      ],
    );
  }
}
