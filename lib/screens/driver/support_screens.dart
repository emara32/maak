import 'package:flutter/material.dart';

import '../../widgets/driver/driver.dart';

// Help, reports and legal pages.

/// Help center.
class DriverHelpScreen extends StatelessWidget {
  const DriverHelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Help and Support',
      parent: DriverRoutes.profile,
      children: [
        Container(
          padding: const EdgeInsetsDirectional.fromSTEB(10, 12, 16, 0),
          decoration: BoxDecoration(
            color: AppColors.softMint,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              const Art('support', width: 132, height: 96),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText('How can we help?', style: AppText.bold(18)),
                      TrText(
                        'We answer day and night.',
                        style: AppText.regular(14),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const SearchField(hint: 'Search help'),
        const SectionTitle('Topics'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.help,
              'Common questions',
              subtitle: 'Trips, payments and your account',
              to: DriverRoutes.faq,
            ),
            DriverRow(
              AppIcons.shieldCheck,
              'Safety guidelines',
              subtitle: 'Ramps, straps and helping safely',
              tone: Tone.turquoise,
              to: DriverRoutes.safetyGuide,
            ),
            DriverRow(
              AppIcons.headset,
              'Contact support',
              subtitle: 'Chat, call or email',
              tone: Tone.gold,
              to: DriverRoutes.support,
            ),
          ],
        ),
        const SectionTitle('Report'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.tool,
              'A problem with a trip or the app',
              tone: Tone.neutral,
              to: DriverRoutes.reportProblem,
            ),
            DriverRow(
              AppIcons.user,
              'A passenger',
              tone: Tone.neutral,
              to: DriverRoutes.reportPassenger,
            ),
            DriverRow(
              AppIcons.shieldAlert,
              'An emergency',
              subtitle: 'Open SOS now',
              tone: Tone.red,
              to: DriverRoutes.sos,
            ),
          ],
        ),
      ],
    );
  }
}

/// Frequently asked questions.
class DriverFaqScreen extends StatelessWidget {
  const DriverFaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Common Questions',
      parent: DriverRoutes.help,
      values: {'open': 'requests'},
      children: [
        RowGroup(
          indent: 16,
          children: [
            _Question(
              'requests',
              'How do I get more requests?',
              'Stay online in busy areas, keep all your accessibility '
                  'features up to date, and accept the needs you are trained '
                  'for.',
            ),
            _Question(
              'ramp',
              'What if my ramp stops working?',
              'Turn off “Wheelchair ramp” in Accessibility Features. We pause '
                  'ramp requests until you turn it on again.',
            ),
            _Question(
              'paid',
              'When do I get paid?',
              'Every Sunday to your main account. You can also withdraw at '
                  'any time.',
            ),
            _Question(
              'companion',
              'Can a companion travel for free?',
              'Yes. One caregiver or companion travels at no extra cost.',
            ),
            _Question(
              'animals',
              'What about service animals?',
              'Service animals are always welcome in every vehicle.',
            ),
          ],
        ),
        SizedBox(height: 12),
        DriverCard(
          to: DriverRoutes.support,
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          children: [
            IconTitle(
              AppIcons.headset,
              'Still need help?',
              subtitle: 'Talk to our driver team',
              tile: 42,
              titleSize: 15.5,
              trailing: Chevron(),
            ),
          ],
        ),
      ],
    );
  }
}

/// A question that opens to show its answer. One is open at a time.
class _Question extends StatelessWidget {
  const _Question(this.id, this.question, this.answer);

  final String id;
  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final values = DriverValues.of(context);
    final open = values['open'] == id;
    return Semantics(
      button: true,
      expanded: open,
      child: InkWell(
        onTap: () => values.pick('open', open ? '' : id),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: TrText(question, style: AppText.semi(15))),
                  const SizedBox(width: 12),
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.neutral,
                      shape: BoxShape.circle,
                    ),
                    child: AnimatedRotation(
                      turns: open ? 0.5 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: const AppIcon(AppIcons.chevronDown, size: 16),
                    ),
                  ),
                ],
              ),
              if (open) ...[
                const SizedBox(height: 8),
                TrText(answer, style: AppText.regular(14.5, height: 1.55)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Contact customer support.
class DriverSupportScreen extends StatelessWidget {
  const DriverSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Contact Support',
      parent: DriverRoutes.help,
      children: [
        DriverCard(
          to: Routes.chat,
          color: AppColors.emerald,
          line: AppColors.emerald,
          children: [
            IconTitle(
              AppIcons.chat,
              'Live chat',
              subtitle: 'Usually answers in 2 minutes',
              tile: 48,
              titleSize: 17,
              color: AppColors.deepTeal,
              subtitleColor: AppColors.deepTeal,
              trailing: Chevron(color: AppColors.deepTeal),
              tileColor: Color(0x4DFFFFFF),
              iconColor: AppColors.deepTeal,
            ),
          ],
        ),
        SizedBox(height: 12),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.phone,
              'Call the driver team',
              subtitle: 'Day and night, free from the app',
              tone: Tone.turquoise,
              say: 'Calling the driver team…',
            ),
            DriverRow(
              AppIcons.mail,
              'Send an email',
              subtitle: 'We answer within 1 working day',
              tone: Tone.gold,
              say: 'Opening your email app…',
            ),
            DriverRow(
              AppIcons.hand,
              'Sign language video call',
              subtitle: 'Every day, 9 AM to 9 PM',
              say: 'Starting a sign language video call…',
            ),
          ],
        ),
        SectionTitle('Your requests'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.receipt,
              'Payout question',
              subtitle: 'Answered yesterday',
              trailing: Pill('Answered', icon: AppIcons.check),
              chevron: false,
              to: Routes.chat,
            ),
            DriverRow(
              AppIcons.ramp,
              'Ramp certificate',
              subtitle: 'Sent on 16 December',
              tone: Tone.neutral,
              trailing: Pill('Open', tone: Tone.gold, icon: AppIcons.clock),
              chevron: false,
              to: Routes.chat,
            ),
          ],
        ),
      ],
    );
  }
}

/// Report a problem.
class DriverReportProblemScreen extends StatelessWidget {
  const DriverReportProblemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Report a Problem',
      parent: DriverRoutes.help,
      footer: const [DriverButton('Send Report', to: DriverRoutes.reportSent)],
      values: const {'pb': 'trip'},
      children: [
        TrText('What is it about?', style: AppText.semi(16.5)),
        const SizedBox(height: 10),
        const ChoiceList(
          'pb',
          [
            Choice(
              'trip',
              'A trip',
              AppIcons.route,
              tone: Tone.turquoise,
              subtitle: 'Route, time or cancellation',
            ),
            Choice('pay', 'Payment or fee', AppIcons.cash, tone: Tone.gold),
            Choice('veh', 'My vehicle or ramp', AppIcons.ramp),
            Choice('app', 'The app', AppIcons.phoneDevice, tone: Tone.neutral),
          ],
        ),
        const SectionTitle('Which trip?'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.car,
              'Today, 8:50 AM',
              subtitle: 'Nasr City to Heliopolis Club',
              value: 'Change',
              to: DriverRoutes.tripsCompleted,
            ),
          ],
        ),
        const SizedBox(height: 16),
        const AppTextArea(
          label: 'What happened?',
          hint: 'Tell us in a few words',
          lines: 3,
        ),
        const SizedBox(height: 12),
        const DriverButton(
          'Add a Photo',
          kind: ButtonKind.mint,
          icon: AppIcons.camera,
          height: 50,
          size: 15.5,
          say: 'Choose a photo to add.',
        ),
      ],
    );
  }
}

/// Report a passenger.
class DriverReportPassengerScreen extends StatelessWidget {
  const DriverReportPassengerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Report a Passenger',
      parent: DriverRoutes.tripDetails,
      footer: [DriverButton('Send Report', to: DriverRoutes.reportSent)],
      values: {'rp': 'rude'},
      children: [
        DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          children: [
            PersonRow(
              'avatar_sara',
              'Mariam Adel',
              subtitle: 'Today, 8:50 AM · Heliopolis Club',
            ),
          ],
        ),
        SectionTitle('What happened?'),
        ChoiceList(
          'rp',
          [
            Choice(
              'rude',
              'Disrespectful behavior',
              AppIcons.chatDots,
              tone: Tone.gold,
            ),
            Choice(
              'dmg',
              'Damage to my vehicle',
              AppIcons.car,
              tone: Tone.turquoise,
            ),
            Choice('pay', 'Refused to pay', AppIcons.cash, tone: Tone.gold),
            Choice(
              'unsafe',
              'I felt unsafe',
              AppIcons.shieldAlert,
              tone: Tone.red,
            ),
          ],
        ),
        SizedBox(height: 16),
        AppTextArea(
          label: 'Tell us more',
          hint: 'What happened, and when?',
          lines: 3,
        ),
        SizedBox(height: 12),
        DriverNote(
          'Needing more time or help is not a reason to report. If a need '
          'was not listed, tell us and we will update the profile.',
        ),
        SizedBox(height: 12),
        DriverNote(
          'Your report is private. The passenger will not see it.',
          tone: Tone.neutral,
          icon: AppIcons.lock,
        ),
      ],
    );
  }
}

/// Report sent.
class DriverReportSentScreen extends StatelessWidget {
  const DriverReportSentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      footer: [
        DriverButton('Back to Home', to: DriverRoutes.home),
        DriverButton(
          'See My Reports',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.support,
        ),
      ],
      top: 68,
      children: [
        PageIntro(
          RoundBadge(AppIcons.check),
          'Thank you for telling us',
          'Our team will read your report and reply within 24 hours.',
        ),
        SizedBox(height: 26),
        DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            Fact('Report number', 'RPT-2026-00761'),
            Fact('Sent', '18 December 2026, 9:41 AM'),
            Fact(
              'Status',
              '',
              last: true,
              child: Pill('Received', icon: AppIcons.check),
            ),
          ],
        ),
        SizedBox(height: 12),
        DriverNote(
          'In danger now? Do not wait for a reply. Use SOS.',
          tone: Tone.red,
          icon: AppIcons.shieldAlert,
        ),
      ],
    );
  }
}

/// Safety guidelines.
class DriverSafetyGuideScreen extends StatelessWidget {
  const DriverSafetyGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Safety Guidelines',
      parent: DriverRoutes.help,
      values: {'gd': 'bo'},
      children: [
        ValueTabs(
          'gd',
          [('bf', 'Before'), ('bo', 'Boarding'), ('dr', 'Driving')],
        ),
        SizedBox(height: 12),
        When(
          'gd',
          ['bf'],
          child: DriverCard(
            padding: EdgeInsets.all(18),
            children: [
              StepList(
                [
                  ('Check the ramp', 'Lower and raise it once', StepPhase.done),
                  (
                    'Check all four straps',
                    'No cuts, and the locks click',
                    StepPhase.done,
                  ),
                  (
                    'Read the passenger needs',
                    'Prepare before you arrive',
                    StepPhase.done,
                  ),
                ],
              ),
            ],
          ),
        ),
        When(
          'gd',
          ['bo'],
          child: DriverCard(
            padding: EdgeInsets.all(18),
            children: [
              StepList(
                [
                  (
                    'Park on flat ground',
                    'Handbrake on, hazard lights on',
                    StepPhase.done,
                  ),
                  (
                    'Ask how to help',
                    'Never move a wheelchair without permission',
                    StepPhase.done,
                  ),
                  (
                    'Guide the wheelchair up the ramp',
                    'Slowly, and stay behind it',
                    StepPhase.done,
                  ),
                  (
                    'Fix the four straps',
                    'Two at the front, two at the back',
                    StepPhase.done,
                  ),
                  (
                    'Fasten the seat belt',
                    'Across the hips and shoulder',
                    StepPhase.done,
                  ),
                ],
              ),
            ],
          ),
        ),
        When(
          'gd',
          ['dr'],
          child: DriverCard(
            padding: EdgeInsets.all(18),
            children: [
              StepList(
                [
                  (
                    'Start and stop gently',
                    'Sudden braking can cause injury',
                    StepPhase.done,
                  ),
                  (
                    'Talk before you turn',
                    'It helps passengers who are blind',
                    StepPhase.done,
                  ),
                  (
                    'Never use your phone',
                    'Stop safely to read messages',
                    StepPhase.done,
                  ),
                ],
              ),
            ],
          ),
        ),
        SectionTitle('If someone feels unwell'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.pulse,
              'Stop safely and call 123',
              subtitle: 'Ambulance, free from any phone',
              tone: Tone.red,
              to: DriverRoutes.sos,
            ),
          ],
        ),
        SizedBox(height: 12),
        DriverNote(
          'This is a short guide. Always follow your training and your '
          'ramp manual.',
          tone: Tone.neutral,
        ),
      ],
    );
  }
}

/// Legal information.
class DriverLegalScreen extends StatelessWidget {
  const DriverLegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Legal Information',
      parent: DriverRoutes.settings,
      children: [
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.doc,
              'Terms and conditions',
              subtitle: 'Updated 1 December 2026',
              to: DriverRoutes.terms,
            ),
            DriverRow(
              AppIcons.shieldLock,
              'Privacy policy',
              subtitle: 'Updated 1 December 2026',
              tone: Tone.turquoise,
              to: DriverRoutes.privacyPolicy,
            ),
            DriverRow(
              AppIcons.hand,
              'Driver agreement',
              subtitle: 'Signed 4 December 2024',
              tone: Tone.gold,
              to: DriverRoutes.agreement,
            ),
            DriverRow(
              AppIcons.info,
              "About MA'AK",
              subtitle: 'Version 1.0',
              tone: Tone.neutral,
              to: DriverRoutes.about,
            ),
          ],
        ),
      ],
    );
  }
}

/// Terms and conditions.
class DriverTermsScreen extends StatelessWidget {
  const DriverTermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalPage(
      title: 'Terms and Conditions',
      intro: "These terms explain how drivers use MA'AK.",
      sections: [
        (
          'Your account',
          'Keep your details correct. Only you may drive with your account.',
        ),
        (
          'Taking rides',
          'You choose which requests to accept. Once you accept, please '
          'arrive on time.',
        ),
        (
          'Equal service',
          'You may not refuse a passenger because of a disability, a '
          'mobility aid or a service animal your vehicle can carry.',
        ),
        (
          'Fees and payment',
          "MA'AK takes 15% of each trip fare. Tips are yours in full.",
        ),
        (
          'Ending your account',
          'You can leave at any time. We may suspend an account for safety '
          'reasons.',
        ),
      ],
    );
  }
}

/// Privacy policy.
class DriverPrivacyPolicyScreen extends StatelessWidget {
  const DriverPrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalPage(
      title: 'Privacy Policy',
      intro: 'Here is what we collect, why we need it and who can see it.',
      sections: [
        (
          'What we collect',
          'Your profile, documents, vehicle details, trips and location '
          'while you are online.',
        ),
        (
          'Why we need it',
          'To check your account, match you with passengers and pay you.',
        ),
        (
          'Who can see it',
          'Passengers see your name, photo, rating and vehicle. They never '
          'see your documents.',
        ),
        (
          'Passenger needs',
          'Accessibility details are private. Use them only for the trip.',
        ),
        (
          'Your choices',
          'You can download or delete your data in Privacy and Security.',
        ),
      ],
    );
  }
}

/// Driver agreement.
class DriverAgreementScreen extends StatelessWidget {
  const DriverAgreementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalPage(
      title: 'Driver Agreement',
      intro: "By driving with MA'AK, you agree to these promises.",
      sections: [
        ('Respect', 'Treat every passenger with patience and dignity.'),
        (
          'Safe equipment',
          'Keep your ramp, straps and vehicle checked and working.',
        ),
        ('Training', 'Complete accessibility training and renew it each year.'),
        ('Private information', 'Do not share anything about a passenger.'),
      ],
      footer: [
        IconLine(AppIcons.checkCircle, 'You signed this on 4 December 2024.'),
        DriverButton(
          'Download a Copy',
          kind: ButtonKind.mint,
          icon: AppIcons.download,
          height: 50,
          size: 15.5,
          say: 'Agreement saved to your files.',
        ),
      ],
    );
  }
}

/// About MA'AK.
class DriverAboutScreen extends StatelessWidget {
  const DriverAboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: "About MA'AK",
      parent: DriverRoutes.settings,
      children: [
        const SizedBox(height: 14),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LogoTile(size: 112),
            const SizedBox(height: 8),
            TrText("MA'AK Driver", style: AppText.bold(23)),
            const SizedBox(height: 8),
            TrText('Version 1.0', style: AppText.regular(14)),
          ],
        ),
        const SizedBox(height: 18),
        TrText(
          "MA'AK means “with you” in Arabic. We help people with "
          "disabilities and older adults travel with drivers who are ready "
          "for them.",
          textAlign: TextAlign.center,
          style: AppText.regular(15.5, color: AppColors.text),
        ),
        const SectionTitle('More'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.star,
              'Rate the app',
              tone: Tone.gold,
              say: 'Opening the app store…',
            ),
            DriverRow(
              AppIcons.share,
              'Invite another driver',
              say: 'Choose how to share your invitation.',
            ),
            DriverRow(
              AppIcons.doc,
              'Open-source licenses',
              tone: Tone.neutral,
              say: 'Showing open-source licenses.',
            ),
          ],
        ),
      ],
    );
  }
}
