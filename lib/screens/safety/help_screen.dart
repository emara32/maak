import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 38 - Help and support
class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  static const _questions = [
    (
      'How do I book an accessible ride?',
      'On the Home screen, tap “Where are you going?”, choose your '
          'destination, then select Accessible Van on the ride options screen.'
    ),
    (
      'How can I update my accessibility preferences?',
      'Go to Profile, open Accessibility Profile, update your needs and '
          'preferences, then tap Save Changes.'
    ),
    (
      'How can I contact my driver?',
      'Once a driver is assigned, use the Call or Message buttons on your '
          'trip screen.'
    ),
  ];

  /// Open question, or -1 when all are closed.
  int _open = 0;

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Help & Support',
      children: [
        Container(
          padding: const EdgeInsetsDirectional.fromSTEB(8, 12, 14, 0),
          decoration: BoxDecoration(
            color: AppColors.softMint,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              const Art(
                'support',
                width: 132,
                height: 96,
                alignment: Alignment.bottomCenter,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText("We're here for you", style: AppText.semi(17)),
                    TrText(
                      'Our support team is ready to help with every journey.',
                      style: AppText.regular(13.5),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const SearchField(hint: 'How can we help you?'),
        const SectionTitle('Browse Topics'),
        TwoColumns(
          children: [
            _topic(
              AppIcons.car,
              Tone.emerald,
              'Ride & Booking Help',
              'Booking, changes and cancellations',
              Routes.report,
            ),
            _topic(
              AppIcons.wheelchair,
              Tone.turquoise,
              'Accessibility Assistance',
              'Ramps, assistance and preferences',
              Routes.accessSettings,
            ),
            _topic(
              AppIcons.card,
              Tone.gold,
              'Payments & Refunds',
              'Fares, receipts and refunds',
              Routes.payment,
            ),
            _topic(
              AppIcons.lock,
              Tone.neutral,
              'Account & Security',
              'Login, privacy and safety',
              Routes.settings,
            ),
          ],
        ),
        const SectionTitle('Frequently Asked Questions'),
        RowGroup(
          indent: 0,
          children: [
            for (var i = 0; i < _questions.length; i++) _question(i),
          ],
        ),
        const SectionTitle('Still need help?'),
        TwoColumns(
          children: [
            _contact(
              AppIcons.chatDots,
              'Live Chat',
              'Chat with us in the app',
              strong: true,
              onTap: () => go(context, Routes.chat),
            ),
            _contact(
              AppIcons.headset,
              'Contact Support Team',
              'Call or email us',
              onTap: () => showMessage(context, 'Calling support…'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _topic(
    AppIconData icon,
    Tone tone,
    String title,
    String subtitle,
    String route,
  ) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => go(context, route),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon, tone: tone, size: 44, radius: 13),
          const SizedBox(height: 10),
          TrText(title, style: AppText.semi(15)),
          const SizedBox(height: 4),
          TrText(subtitle, style: AppText.regular(13)),
        ],
      ),
    );
  }

  Widget _question(int i) {
    final (question, answer) = _questions[i];
    final open = _open == i;
    return Semantics(
      button: true,
      expanded: open,
      child: InkWell(
        onTap: () => setState(() => _open = open ? -1 : i),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 13, 14, 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: TrText(question, style: AppText.semi(15))),
                  const SizedBox(width: 10),
                  AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: open ? AppColors.emerald : AppColors.neutral,
                        shape: BoxShape.circle,
                      ),
                      child: AppIcon(
                        AppIcons.chevronDown,
                        size: 16,
                        color: open ? AppColors.deepTeal : AppColors.text,
                      ),
                    ),
                  ),
                ],
              ),
              if (open) ...[
                const SizedBox(height: 10),
                TrText(answer, style: AppText.regular(14.5)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _contact(
    AppIconData icon,
    String title,
    String subtitle, {
    required VoidCallback onTap,
    bool strong = false,
  }) {
    final ink = strong ? AppColors.deepTeal : AppColors.text;
    return AppCard(
      color: strong ? AppColors.emerald : AppColors.white,
      line: strong ? AppColors.emerald : AppColors.borderStrong,
      lineWidth: 1.5,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIcon(icon, size: 26, color: ink),
          const SizedBox(height: 6),
          TrText(title, style: AppText.semi(16.5, color: ink)),
          const SizedBox(height: 4),
          TrText(subtitle, style: AppText.medium(13, color: ink)),
        ],
      ),
    );
  }
}
