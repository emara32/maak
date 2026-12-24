import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 24 - Report an issue
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  static const _topics = [
    Choice('driver', 'Driver Behavior', AppIcons.user, tone: Tone.turquoise),
    Choice('access', 'Vehicle Accessibility', AppIcons.wheelchair),
    Choice('safety', 'Safety Concern', AppIcons.shieldAlert, tone: Tone.red),
    Choice('payment', 'Payment Problem', AppIcons.card, tone: Tone.gold),
    Choice(
      'booking',
      'Booking Problem',
      AppIcons.calendarX,
      tone: Tone.turquoise,
    ),
    Choice('comm', 'Communication Difficulty', AppIcons.chatDots),
    Choice('other', 'Other Issue', AppIcons.help, tone: Tone.neutral),
  ];

  static const _contacts = [
    Choice('phone', 'Phone Call', AppIcons.phone),
    Choice('email', 'Email', AppIcons.mail),
    Choice('app', 'In-App Message', AppIcons.chat),
  ];

  String _topic = 'access';
  String _contact = 'app';

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Report an Issue',
      children: [
        TrText(
          "We're here to help. Tell us what happened so we can make your "
          'experience better.',
          style: AppText.regular(15),
        ),
        const SectionTitle('What is the issue about?'),
        TwoColumns(
          lastIsWide: true,
          children: [
            for (final topic in _topics)
              OptionCard(
                choice: topic,
                on: _topic == topic.id,
                radio: true,
                onTap: () => setState(() => _topic = topic.id),
              ),
          ],
        ),
        const SectionTitle('Describe the Problem'),
        const AppTextArea(
          hint: 'Please provide details about your experience...',
          lines: 5,
          maxLength: 500,
        ),
        const SectionTitle('Add Photos or Documents'),
        DashedBox(
          color: AppColors.cream,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TrText(
                'Optional. JPG, PNG or PDF, up to 10 MB each.',
                textAlign: TextAlign.center,
                style: AppText.regular(13),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      'Take Photo',
                      kind: ButtonKind.neutral,
                      icon: AppIcons.camera,
                      stacked: true,
                      height: 72,
                      onTap: () => showMessage(context, 'Opening your camera…'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      'Attach File',
                      kind: ButtonKind.neutral,
                      icon: AppIcons.clip,
                      stacked: true,
                      height: 72,
                      onTap: () => showMessage(
                        context,
                        'Choose a JPG, PNG or PDF, up to 10 MB.',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SectionTitle('How should we contact you?'),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final contact in _contacts) ...[
                if (contact != _contacts.first) const SizedBox(width: 10),
                Expanded(child: _contactCard(contact)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 28),
        AppButton(
          'Submit Report',
          onTap: () {
            swap(context, Routes.help);
            showMessage(context, 'Thank you. Your report was submitted.');
          },
        ),
        const SizedBox(height: 10),
        AppButton(
          'Contact Support',
          kind: ButtonKind.outlined,
          icon: AppIcons.headset,
          height: 50,
          onTap: () => go(context, Routes.chat),
        ),
      ],
    );
  }

  Widget _contactCard(Choice contact) {
    final on = _contact == contact.id;
    return AppCard(
      selected: on,
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 11),
      onTap: () => setState(() => _contact = contact.id),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppIcon(
            contact.icon,
            color: on ? AppColors.emeraldText : AppColors.textSoft,
          ),
          const SizedBox(height: 5),
          TrText(
            contact.label,
            textAlign: TextAlign.center,
            style: AppText.semi(13.5, height: 1.2),
          ),
        ],
      ),
    );
  }
}
