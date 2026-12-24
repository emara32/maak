import 'package:flutter/material.dart';

import '../../widgets/driver/driver.dart';

// Pages for problems and waiting.

/// No internet connection.
class DriverOfflineScreen extends StatelessWidget {
  const DriverOfflineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      footer: const [
        DriverButton(
          'Try Again',
          icon: AppIcons.refresh,
          to: DriverRoutes.home,
        ),
        DriverButton(
          'Call Support',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          say: 'Calling the driver team…',
        ),
      ],
      top: 88,
      children: [
        const PageIntro(
          RoundBadge(
            AppIcons.wifiOff,
            background: AppColors.goldTint,
            color: AppColors.goldText,
            ring: AppColors.white,
            size: 120,
          ),
          'No internet connection',
          'We will reconnect as soon as you have a signal.',
          size: 25,
        ),
        const SizedBox(height: 26),
        DriverCard(
          gap: 12,
          children: [
            TrText('Still available', style: AppText.semi(16)),
            const IconLine(
              AppIcons.checkCircle,
              'Directions for your current trip',
            ),
            const IconLine(AppIcons.checkCircle, "Your passenger's needs"),
            const IconLine(
              AppIcons.checkCircle,
              'Emergency calls to 122 and 123',
            ),
          ],
        ),
      ],
    );
  }
}

/// GPS disabled.
class DriverGpsOffScreen extends StatelessWidget {
  const DriverGpsOffScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      footer: [
        DriverButton(
          'Open Phone Settings',
          icon: AppIcons.gear,
          say: 'Opening your phone settings…',
        ),
        DriverButton(
          'Stay Offline',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.homeOffline,
        ),
      ],
      top: 88,
      children: [
        PageIntro(
          RoundBadge(
            AppIcons.locate,
            background: AppColors.turquoiseTint,
            color: AppColors.turquoiseText,
            ring: AppColors.white,
            size: 120,
          ),
          'Turn on location',
          'Your GPS is off, so we cannot send you requests or show directions.',
          size: 25,
        ),
        SizedBox(height: 26),
        DriverCard(
          padding: EdgeInsets.all(18),
          children: [
            StepList(
              [
                ('Open Settings', 'Tap the button below', StepPhase.next),
                (
                  'Turn on Location',
                  'Choose “While using the app”',
                  StepPhase.next,
                ),
                (
                  "Come back to MA'AK",
                  'You will be ready to go online',
                  StepPhase.next,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// Loading state.
class DriverLoadingScreen extends StatelessWidget {
  const DriverLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Nearby Requests',
      subtitle: 'Looking for passengers near you',
      parent: DriverRoutes.home,
      tab: DriverTab.home,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 3.5,
                color: AppColors.emeraldText,
                backgroundColor: AppColors.mintRing,
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: TrText(
                'Finding requests that match your vehicle…',
                style: AppText.semi(15),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < 4; i++) ...[
          const ExcludeSemantics(child: _WaitingCard()),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

/// Empty shapes in the place of a request.
class _WaitingCard extends StatelessWidget {
  const _WaitingCard();

  @override
  Widget build(BuildContext context) {
    return DriverCard(
      gap: 14,
      children: [
        Row(
          children: [
            _shape(44, 44, radius: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _shape(130, 14),
                  const SizedBox(height: 8),
                  _shape(170, 12),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _shape(58, 18),
          ],
        ),
        Row(
          children: [
            _shape(74, 26, radius: 13),
            const SizedBox(width: 8),
            _shape(106, 26, radius: 13),
          ],
        ),
      ],
    );
  }

  Widget _shape(double width, double height, {double radius = 8}) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}

/// Something went wrong.
class DriverErrorScreen extends StatelessWidget {
  const DriverErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      footer: [
        DriverButton(
          'Try Again',
          icon: AppIcons.refresh,
          to: DriverRoutes.home,
        ),
        DriverButton(
          'Report the Problem',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.reportProblem,
        ),
      ],
      top: 88,
      children: [
        PageIntro(
          RoundBadge(
            AppIcons.refresh,
            background: AppColors.redTint,
            color: AppColors.redText,
            ring: AppColors.white,
            size: 120,
          ),
          'This page did not load',
          'The problem is on our side. Your trips and money are safe.',
          size: 25,
        ),
      ],
    );
  }
}

/// Account suspended.
class DriverSuspendedScreen extends StatelessWidget {
  const DriverSuspendedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      footer: [
        DriverButton(
          'Upload New License',
          icon: AppIcons.upload,
          to: DriverRoutes.docUpload,
        ),
        DriverButton(
          'This Is a Mistake',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.support,
        ),
      ],
      top: 38,
      children: [
        PageIntro(
          RoundBadge(
            AppIcons.pause,
            background: AppColors.redTint,
            color: AppColors.redText,
            ring: AppColors.white,
          ),
          'Your account is on hold',
          'You cannot take rides until this is solved.',
        ),
        SizedBox(height: 22),
        DriverCard(
          line: AppColors.redLine,
          children: [
            IconTitle(
              AppIcons.calendar,
              'Driving license expired',
              subtitle: 'It expired on 9 February 2027. Upload your new license to '
                  'drive again.',
              tone: Tone.red,
              tile: 42,
              top: true,
            ),
          ],
        ),
        SizedBox(height: 12),
        DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            Fact('On hold since', '10 February 2027'),
            Fact('Review time', 'Up to 1 working day'),
            Fact('Your wallet', 'You can still withdraw', last: true),
          ],
        ),
      ],
    );
  }
}

/// Maintenance.
class DriverMaintenanceScreen extends StatelessWidget {
  const DriverMaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      footer: [
        DriverButton(
          'Check Again',
          icon: AppIcons.refresh,
          to: DriverRoutes.home,
        ),
        DriverButton(
          'Emergency SOS',
          kind: ButtonKind.dangerOutlined,
          icon: AppIcons.shieldAlert,
          height: 52,
          size: 16,
          to: DriverRoutes.sos,
        ),
      ],
      top: 88,
      children: [
        PageIntro(
          Art(
            'driver_van',
            height: 154,
            label: 'Driver waving beside an accessible van',
          ),
          "We're making MA'AK better",
          'The app will be back today at 4:00 AM. Trips that are running '
          'now continue as normal.',
          size: 25,
        ),
      ],
    );
  }
}

/// Update required.
class DriverUpdateScreen extends StatelessWidget {
  const DriverUpdateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      footer: [
        DriverButton(
          'Update Now',
          icon: AppIcons.download,
          say: 'Opening the app store…',
        ),
      ],
      top: 88,
      children: [
        PageIntro(
          RoundBadge(
            AppIcons.download,
            background: AppColors.softMint,
            color: AppColors.emeraldText,
            ring: AppColors.mintSelected,
            size: 120,
          ),
          'Update to keep driving',
          'This version is no longer supported. The new one has clearer '
          'directions and faster SOS.',
          size: 25,
        ),
      ],
    );
  }
}
