import 'package:flutter/material.dart';

import '../../widgets/driver/driver.dart';

// Introduction, documents and password pages.

/// Onboarding 1 – Drive with purpose.
class DriverOnboarding1Screen extends StatelessWidget {
  const DriverOnboarding1Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _OnboardingPage(
      step: 0,
      picture: Art(
        'driver_team',
        height: 150,
        label: 'A driver with two passengers and an accessible van',
      ),
      title: 'Drive with purpose',
      text: 'Help people with disabilities and older adults travel '
          'comfortably and safely.',
      next: DriverRoutes.onboarding2,
    );
  }
}

/// Onboarding 2 – Know every need.
class DriverOnboarding2Screen extends StatelessWidget {
  const DriverOnboarding2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _OnboardingPage(
      step: 1,
      picture: DriverCard(
        gap: 12,
        children: [
          PersonRow(
            'avatar_sara',
            'Mariam Adel',
            subtitle: '1.2 km away',
            rating: '4.8',
          ),
          NeedsPanel(count: 3),
        ],
      ),
      title: 'Know every need first',
      text: 'See what each passenger needs before you accept, so you always '
          'arrive prepared.',
      next: DriverRoutes.onboarding3,
    );
  }
}

/// Onboarding 3 – Clear earnings.
class DriverOnboarding3Screen extends StatelessWidget {
  const DriverOnboarding3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _OnboardingPage(
      step: 2,
      picture: DriverCard(
        children: [
          IconTitle(
            AppIcons.cash,
            'Trip earnings',
            titleSize: 15.5,
            trailing: Pill('Paid', dot: true),
          ),
          Fact('Trip fare', 'EGP 120.00'),
          Fact("MA'AK service fee (15%)", '− EGP 18.00'),
          Fact(
            'You earn',
            'EGP 102.00',
            color: AppColors.emeraldText,
            size: 18,
            bold: true,
            last: true,
          ),
        ],
      ),
      title: 'Earnings you can check',
      text: 'Every fare and every fee is shown in full. No surprises.',
      next: DriverRoutes.locationPerm,
    );
  }
}

/// Shared by the three introduction pages.
class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.step,
    required this.picture,
    required this.title,
    required this.text,
    required this.next,
  });

  final int step;
  final Widget picture;
  final String title;
  final String text;
  final String next;

  @override
  Widget build(BuildContext context) {
    final last = step == 2;
    return DriverPage(
      top: 4,
      footer: [DriverButton(last ? 'Get Started' : 'Next', to: next)],
      children: [
        SizedBox(
          height: 48,
          child: last
              ? null
              : const Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: DriverLink(
                    'Skip',
                    size: 15,
                    to: DriverRoutes.locationPerm,
                  ),
                ),
        ),
        const SizedBox(height: 80),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: picture,
          ),
        ),
        const SizedBox(height: 40),
        TrText(
          title,
          textAlign: TextAlign.center,
          style: AppText.bold(28),
        ),
        const SizedBox(height: 12),
        TrText(
          text,
          textAlign: TextAlign.center,
          style: AppText.regular(16, height: 1.55),
        ),
        const SizedBox(height: 32),
        Semantics(
          label: trf('Step {0} of 3', [step + 1]),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                Container(
                  width: i == step ? 26 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: i == step ? AppColors.emerald : AppColors.fieldLine,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Location permission.
class DriverLocationPermScreen extends StatelessWidget {
  const DriverLocationPermScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      footer: [
        DriverButton('Allow While Using the App', to: DriverRoutes.documents),
        DriverButton(
          'Not Now',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.gpsOff,
        ),
      ],
      top: 22,
      children: [
        PageIntro(
          PictureFrame(
            height: 260,
            child: DriverMap(
              scene: MapScene.near,
              label: 'Map of Nasr City',
              height: 260,
              area: Size(440, 400),
              marks: [MapMark.van(196, 196)],
              names: false,
            ),
          ),
          'Allow location access',
          "MA'AK uses your location to send you nearby requests and guide "
          "you to each passenger.",
        ),
        SizedBox(height: 22),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.navigation,
              'While you are online',
              subtitle: 'To find requests close to you.',
            ),
            DriverRow(
              AppIcons.eyeOff,
              'Never while you are offline',
              subtitle: 'Your location is not tracked.',
              tone: Tone.turquoise,
            ),
            DriverRow(
              AppIcons.people,
              'Only with your passenger',
              subtitle: 'They see you from pickup to drop-off.',
              tone: Tone.gold,
            ),
          ],
        ),
      ],
    );
  }
}

/// Document verification.
class DriverDocumentsScreen extends StatelessWidget {
  const DriverDocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Verify Your Account',
      subtitle: '4 of 6 documents added',
      parent: Routes.driverLogin,
      footer: const [
        DriverButton('Submit for Review', to: DriverRoutes.pending),
      ],
      children: [
        DriverCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          gap: 10,
          children: [
            Row(
              children: [
                Expanded(
                  child: TrText('Your progress', style: AppText.semi(15)),
                ),
                const SizedBox(width: 12),
                TrText(
                  '4 of 6',
                  style: AppText.semi(15, color: AppColors.emeraldText),
                ),
              ],
            ),
            const ThinBar(0.66, label: 'Documents added'),
          ],
        ),
        const GroupLabel('Required documents'),
        const DocumentRows(
          [
            DocumentState.approved,
            DocumentState.approved,
            DocumentState.inReview,
            DocumentState.inReview,
            DocumentState.missing,
            DocumentState.missing,
          ],
        ),
        const SizedBox(height: 14),
        const DriverNote(
          'Use clear photos or scans. Only the safety team can see your '
          'documents.',
          icon: AppIcons.lock,
        ),
      ],
    );
  }
}

/// Upload a document.
class DriverDocUploadScreen extends StatelessWidget {
  const DriverDocUploadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Ramp Safety Inspection',
      subtitle: 'Required document',
      parent: DriverRoutes.documents,
      footer: const [
        DriverButton('Save Document', to: DriverRoutes.documents),
      ],
      children: [
        TrText(
          'Upload the certificate or the stamped inspection report for your '
          'ramp.',
          style: AppText.regular(15, height: 1.5),
        ),
        const SizedBox(height: 16),
        DashedBox(
          height: 246,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Art('doc_page', width: 88, height: 112),
              const SizedBox(height: 12),
              TrText('Your preview appears here', style: AppText.semi(15)),
              const SizedBox(height: 12),
              TrText('JPG, PNG or PDF, up to 10 MB', style: AppText.regular(13)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Columns(
          children: [
            DriverButton(
              'Take Photo',
              kind: ButtonKind.mint,
              icon: AppIcons.camera,
              size: 15,
              say: 'Opening your camera…',
            ),
            DriverButton(
              'Choose File',
              kind: ButtonKind.turquoise,
              icon: AppIcons.upload,
              size: 15,
              say: 'Choose a JPG, PNG or PDF.',
            ),
          ],
        ),
        const SectionTitle('Before you upload'),
        const DriverCard(
          gap: 12,
          children: [
            IconLine(AppIcons.checkCircle, 'The whole page is visible'),
            IconLine(
              AppIcons.checkCircle,
              'The text is sharp and easy to read',
            ),
            IconLine(
              AppIcons.checkCircle,
              'The inspection date is in the last 12 months',
            ),
          ],
        ),
      ],
    );
  }
}

/// Application in review.
class DriverPendingScreen extends StatelessWidget {
  const DriverPendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      footer: [
        DriverButton('Read Safety Guidelines', to: DriverRoutes.safetyGuide),
        DriverButton(
          'Check My Documents',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.documents,
        ),
      ],
      top: 30,
      children: [
        PageIntro(
          Art(
            'driver_van',
            height: 154,
            label: 'Driver beside an accessible van',
          ),
          'Your application is in review',
          'Most reviews finish within 2 working days. We will notify you '
          'as soon as it is done.',
        ),
        SizedBox(height: 24),
        DriverCard(
          padding: EdgeInsets.all(18),
          children: [
            StepList(
              [
                (
                  'Documents received',
                  '18 December 2026, 9:12 AM',
                  StepPhase.done,
                ),
                (
                  'Safety team review',
                  'Checking your ID, license and record',
                  StepPhase.now,
                ),
                (
                  'Ramp and vehicle check',
                  'Confirms your accessibility equipment',
                  StepPhase.next,
                ),
                (
                  'Ready to drive',
                  'You can go online and accept rides',
                  StepPhase.next,
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 14),
        DriverNote(
          'You can learn how to help passengers board while you wait.',
          tone: Tone.emerald,
          icon: AppIcons.graduation,
        ),
      ],
    );
  }
}

/// Verification rejected – resubmit.
class DriverRejectedScreen extends StatelessWidget {
  const DriverRejectedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Verification Update',
      parent: DriverRoutes.documents,
      footer: const [
        DriverButton('Resubmit for Review', to: DriverRoutes.pending),
        DriverButton(
          'Contact Support',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.support,
        ),
      ],
      children: [
        const DriverCard(
          line: AppColors.redLine,
          children: [
            IconTitle(
              AppIcons.shieldAlert,
              'Two documents need changes',
              subtitle: 'Fix them and send again. The other four are approved.',
              tone: Tone.red,
              tile: 48,
              titleSize: 17,
              top: true,
            ),
          ],
        ),
        const SectionTitle('What to fix'),
        DriverCard(
          gap: 12,
          children: [
            const IconTitle(
              AppIcons.carFront,
              'Driving license',
              tone: Tone.red,
              tile: 42,
              titleSize: 15.5,
              trailing: Pill('Rejected', tone: Tone.red, icon: AppIcons.close),
            ),
            TrText(
              'The back side is blurry, so the expiry date cannot be read.',
              style: AppText.medium(14),
            ),
            const DriverButton(
              'Upload Again',
              kind: ButtonKind.mint,
              icon: AppIcons.upload,
              height: 48,
              size: 15,
              to: DriverRoutes.docUpload,
            ),
          ],
        ),
        const SizedBox(height: 12),
        DriverCard(
          gap: 12,
          children: [
            const IconTitle(
              AppIcons.ramp,
              'Ramp safety inspection',
              tone: Tone.red,
              tile: 42,
              titleSize: 15.5,
              trailing: Pill('Rejected', tone: Tone.red, icon: AppIcons.close),
            ),
            TrText(
              'The certificate expired on 2 November 2026. Upload a '
              'current one.',
              style: AppText.medium(14),
            ),
            const DriverButton(
              'Upload Again',
              kind: ButtonKind.mint,
              icon: AppIcons.upload,
              height: 48,
              size: 15,
              to: DriverRoutes.docUpload,
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

/// Account approved.
class DriverApprovedScreen extends StatelessWidget {
  const DriverApprovedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      footer: [
        DriverButton('Go to My Dashboard', to: DriverRoutes.homeOffline),
      ],
      top: 50,
      children: [
        PageIntro(
          RoundBadge(AppIcons.check),
          "You're approved, Ahmed!",
          'Your account and vehicle are verified. You can start helping '
          'passengers now.',
        ),
        SizedBox(height: 24),
        DriverCard(
          gap: 16,
          children: [
            IconTitle(
              AppIcons.verified,
              'Verified driver',
              subtitle: 'Identity, license and record checked',
              tile: 42,
              titleSize: 15,
            ),
            IconTitle(
              AppIcons.ramp,
              'Wheelchair ramp approved',
              subtitle: 'Valid until 2 November 2027',
              tone: Tone.turquoise,
              tile: 42,
              titleSize: 15,
            ),
            IconTitle(
              AppIcons.graduation,
              'Accessibility training',
              subtitle: 'Completed, certificate saved to your profile',
              tone: Tone.gold,
              tile: 42,
              titleSize: 15,
            ),
          ],
        ),
      ],
    );
  }
}

/// Forgot password.
class DriverForgotPasswordScreen extends StatelessWidget {
  const DriverForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Reset Password',
      parent: Routes.driverLogin,
      footer: const [DriverButton('Send Code', to: DriverRoutes.otp)],
      children: [
        TrText(
          'Enter the phone number on your driver account. We will text you '
          'a 6-digit code.',
          style: AppText.regular(15),
        ),
        const SizedBox(height: 20),
        const DriverField(
          'Phone Number',
          hint: '+20 1XX XXX XXXX',
          icon: AppIcons.phoneDevice,
          keyboard: TextInputType.phone,
        ),
      ],
    );
  }
}

/// Enter verification code.
class DriverOtpScreen extends StatelessWidget {
  const DriverOtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Enter the Code',
      parent: DriverRoutes.forgotPassword,
      footer: const [DriverButton('Verify', to: DriverRoutes.newPassword)],
      children: [
        TrText(
          'We sent a 6-digit code to',
          style: AppText.regular(15),
        ),
        TrText('+20 100 123 4567', style: AppText.semi(15)),
        const SizedBox(height: 22),
        const CodeBoxes(entered: '472'),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TrText('No code yet?', style: AppText.regular(14.5)),
            const SizedBox(width: 4),
            const DriverLink('Send again', say: 'A new code is on its way.'),
          ],
        ),
        const SizedBox(height: 10),
        const DriverNote(
          "MA'AK will never call you to ask for this code.",
          tone: Tone.gold,
          icon: AppIcons.shieldAlert,
        ),
      ],
    );
  }
}

/// Set a new password.
class DriverNewPasswordScreen extends StatelessWidget {
  const DriverNewPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'New Password',
      parent: DriverRoutes.otp,
      footer: [DriverButton('Save New Password', to: Routes.driverLogin)],
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DriverField(
              'New Password',
              hint: 'At least 8 characters',
              icon: AppIcons.lock,
              password: true,
            ),
            SizedBox(height: 16),
            DriverField(
              'Confirm New Password',
              hint: 'Re-enter your password',
              icon: AppIcons.lockCheck,
              password: true,
            ),
          ],
        ),
      ],
    );
  }
}
