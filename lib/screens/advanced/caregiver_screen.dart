import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 40 - Caregiver mode
class CaregiverScreen extends StatelessWidget {
  const CaregiverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Caregiver Mode',
      subtitle: 'Signed in as caregiver',
      showBack: false,
      leading: const LogoTile(),
      actions: [
        CircleButton.onBand(
          AppIcons.bell,
          label: 'Notifications, 1 new',
          badge: true,
          onTap: () => goToTab(context, Routes.notifications),
        ),
        Semantics(
          button: true,
          label: tr('Your caregiver profile, Sara'),
          child: GestureDetector(
            onTap: () => goToTab(context, Routes.profile),
            child: Avatar(
              'avatar_hanan',
              background: AppColors.softMint,
              border: Border.all(color: AppColors.white, width: 2),
            ),
          ),
        ),
      ],
      children: [
        _welcome(),
        const SizedBox(height: 16),
        _passenger(context),
        const SectionTitle('What would you like to do?'),
        _bookRide(context),
        const SizedBox(height: 10),
        TwoColumns(
          children: [
            _task(
              AppIcons.pinLive,
              Tone.turquoise,
              'Monitor a Trip',
              'View an active journey and arrival information.',
              () => go(context, Routes.tracking),
            ),
            _task(
              AppIcons.wheelchair,
              Tone.emerald,
              'Accessibility Preferences',
              'Manage transportation and assistance preferences.',
              () => go(context, Routes.accessProfile),
            ),
          ],
        ),
        const SectionTitle('Active Journey'),
        _journey(context),
        const SectionTitle('Emergency Contacts'),
        _emergencyContacts(context),
      ],
    );
  }

  Widget _welcome() {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(18, 10, 10, 0),
      decoration: BoxDecoration(
        color: AppColors.softMint,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText('Hello, Sara', style: AppText.bold(23)),
                const SizedBox(height: 4),
                TrText(
                  "Manage and support your loved one's journeys.",
                  style: AppText.regular(14),
                ),
              ],
            ),
          ),
          const Art('caregiver', width: 140, height: 104),
        ],
      ),
    );
  }

  Widget _passenger(BuildContext context) {
    return AppCard(
      radius: 22,
      line: AppColors.turquoiseLine,
      lineWidth: 1.5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Avatar(
                'avatar_ahmed',
                size: 56,
                background: AppColors.softMint,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Pill(
                      'PASSENGER',
                      tone: Tone.turquoise,
                      filled: true,
                      size: 11,
                    ),
                    const SizedBox(height: 4),
                    TrText('Ahmed Mohamed', style: AppText.semi(17)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AppButton(
                'View Profile',
                kind: ButtonKind.outlined,
                height: 46,
                fontSize: 14,
                expand: false,
                onTap: () => goToTab(context, Routes.profile),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: AppColors.border),
          ),
          DetailRow(
            'Accessibility Status',
            '',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppIcon(
                  AppIcons.wheelchair,
                  size: 15,
                  color: AppColors.turquoiseText,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: TrText('Wheelchair Assistance', style: AppText.semi(14)),
                ),
              ],
            ),
          ),
          const DetailRow(
            'Connected Account',
            '',
            child: Pill('Active', dot: true),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            decoration: BoxDecoration(
              color: AppColors.neutralSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AppIcon(AppIcons.lock, size: 13),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TrText(
                        'ACCESS AHMED HAS SHARED WITH YOU',
                        style: AppText.semi(11.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Pill('Trips', icon: AppIcons.eye, tone: Tone.turquoise),
                    Pill(
                      'Live location during trips',
                      icon: AppIcons.eye,
                      tone: Tone.turquoise,
                    ),
                    Pill('Book rides', icon: AppIcons.edit),
                    Pill('Preferences', icon: AppIcons.edit),
                  ],
                ),
                TextLink(
                  'Request more access',
                  size: 13,
                  onTap: () => showMessage(
                    context,
                    'We asked Ahmed to share more with you.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bookRide(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => go(context, Routes.search),
      child: Row(
        children: [
          Container(
            width: 88,
            height: 62,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.turquoiseTint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Art('ride_van', width: 76, height: 54),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText('Book a Ride', style: AppText.semi(17)),
                TrText(
                  'Arrange a journey for your loved one.',
                  style: AppText.regular(13.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const IconTile(
            AppIcons.chevronRight,
            filled: true,
            circle: true,
          ),
        ],
      ),
    );
  }

  Widget _task(
    AppIconData icon,
    Tone tone,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon, tone: tone, size: 46, radius: 14),
          const SizedBox(height: 10),
          TrText(title, style: AppText.semi(16)),
          const SizedBox(height: 6),
          TrText(subtitle, style: AppText.regular(13)),
        ],
      ),
    );
  }

  Widget _journey(BuildContext context) {
    return AppCard(
      radius: 22,
      line: AppColors.mintBorder,
      lineWidth: 1.5,
      child: Column(
        children: [
          Row(
            children: [
              const AppIcon(
                AppIcons.share,
                size: 15,
                color: AppColors.turquoiseText,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: TrText(
                  "Ahmed's trip · Shared with you",
                  style: AppText.semi(13, color: AppColors.turquoiseText),
                ),
              ),
              const SizedBox(width: 6),
              const Pill('On the Way', dot: true),
            ],
          ),
          const SizedBox(height: 6),
          const DetailRow('Driver', 'Ahmed Ali'),
          const DetailRow('Destination', 'Cairo University'),
          const DetailRow('Estimated Arrival', '10:35 AM'),
          const SizedBox(height: 8),
          AppButton(
            'Track Journey',
            icon: AppIcons.navigation,
            height: 52,
            fontSize: 16,
            onTap: () => go(context, Routes.tracking),
          ),
        ],
      ),
    );
  }

  Widget _emergencyContacts(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const IconTile(
            AppIcons.shieldAlert,
            tone: Tone.red,
            size: 44,
            radius: 13,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText("Ahmed's trusted contacts", style: AppText.semi(15)),
                TrText(
                  'You and 2 others are alerted in an emergency.',
                  style: AppText.regular(13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CircleButton(
            AppIcons.phone,
            label: 'View emergency contacts',
            background: AppColors.emergency,
            color: AppColors.onDark,
            onTap: () => go(context, Routes.trustedContacts),
          ),
        ],
      ),
    );
  }
}
