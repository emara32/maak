import 'package:flutter/material.dart';

import '../../widgets/driver/driver.dart';
import 'home_screens.dart';

// From a new request to the end of the trip.

/// New ride request.
class DriverRequestAlertScreen extends StatelessWidget {
  const DriverRequestAlertScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverMapPage(
      map: const DriverMap(
        scene: MapScene.arriving,
        label: 'Map with the pickup point',
        area: Size(440, 560),
        route: [Offset(300, 390), Offset(300, 292), Offset(86, 292)],
        marks: [MapMark.van(300, 390), MapMark(86, 280, 'Pickup')],
      ),
      bar: const LiveBar('New request for you'),
      children: [
        Row(
          children: [
            const _AnswerTimer(),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TrText('New Ride Request', style: AppText.bold(19)),
                  TrText(
                    '1.2 km away · 4 min to pickup',
                    style: AppText.regular(13.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                TrText(
                  'EGP 120',
                  style: AppText.bold(21, color: AppColors.emeraldText),
                ),
                TrText(
                  '12 km · 25 min',
                  style: AppText.medium(13, color: AppColors.textSoft),
                ),
              ],
            ),
          ],
        ),
        const TapArea(
          to: DriverRoutes.requestDetails,
          child: PersonRow(
            'avatar_sara',
            'Mariam Adel',
            subtitle: 'Nasr City → Cairo University',
            rating: '4.8',
            trailing: Chevron(),
          ),
        ),
        const NeedsPanel(
          trailing: Pill(
            '4 of 4 met',
            icon: AppIcons.check,
            background: AppColors.white,
          ),
        ),
        const Columns(
          children: [
            DriverButton(
              'Decline',
              kind: ButtonKind.outlined,
              icon: AppIcons.close,
              height: 58,
              to: DriverRoutes.reject,
            ),
            DriverButton(
              'Accept Ride',
              icon: AppIcons.check,
              height: 58,
              to: DriverRoutes.accepted,
            ),
          ],
        ),
      ],
    );
  }
}

/// Ring that shows how long is left to answer. It is a sample and does not
/// count down.
class _AnswerTimer extends StatelessWidget {
  const _AnswerTimer();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: tr('12 seconds left to answer'),
      excludeSemantics: true,
      child: SizedBox(
        width: 58,
        height: 58,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(
              child: CircularProgressIndicator(
                value: 0.8,
                strokeWidth: 5,
                color: AppColors.turquoise,
                backgroundColor: AppColors.border,
              ),
            ),
            TrText('12s', style: AppText.bold(16)),
          ],
        ),
      ),
    );
  }
}

/// Ride request details.
class DriverRequestDetailsScreen extends StatelessWidget {
  const DriverRequestDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Request Details',
      subtitle: 'Answer within 12 seconds',
      parent: DriverRoutes.requestAlert,
      footer: [
        Columns(
          children: [
            DriverButton(
              'Decline',
              kind: ButtonKind.outlined,
              icon: AppIcons.close,
              to: DriverRoutes.reject,
            ),
            DriverButton(
              'Accept Ride',
              icon: AppIcons.check,
              to: DriverRoutes.accepted,
            ),
          ],
        ),
      ],
      children: [
        PictureFrame(
          child: DriverMap(
            scene: MapScene.trip,
            label: 'Route from Nasr City to Cairo University',
            height: 128,
            area: Size(440, 300),
            route: [
              Offset(86, 292),
              Offset(196, 292),
              Offset(196, 196),
              Offset(350, 196),
            ],
            routeColor: AppColors.emerald,
            marks: [
              MapMark(86, 280, 'Pickup'),
              MapMark(350, 184, 'Cairo University', MarkKind.end),
            ],
            names: false,
            shift: -90,
          ),
        ),
        SizedBox(height: 12),
        Columns(
          count: 3,
          children: [
            StatTile(
              'Estimated fare',
              'EGP 120',
              tone: Tone.emerald,
              color: AppColors.emeraldText,
            ),
            StatTile('Distance', '12 km'),
            StatTile('Duration', '25 min'),
          ],
        ),
        SizedBox(height: 12),
        DriverCard(
          gap: 14,
          children: [
            TapArea(
              to: DriverRoutes.passenger,
              child: PersonRow(
                'avatar_sara',
                'Mariam Adel',
                subtitle: 'Wheelchair user · 64 trips',
                rating: '4.8',
                trailing: Chevron(),
              ),
            ),
            Divider(height: 1, color: AppColors.border),
            TripRoute(
              'Nasr City, Cairo',
              'Cairo University, Giza',
              pickupDetail: '12 El Nasr Street · 1.2 km away',
              destinationDetail: 'Al Orman, main gate',
            ),
          ],
        ),
        SectionTitle('Accessibility requirements'),
        NeedsPanel(title: 'Your vehicle meets 4 of 4'),
        SectionTitle('Vehicle features required'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.ramp,
              'Wheelchair ramp',
              subtitle: 'Your ramp is approved',
              trailing: Pill('Ready', icon: AppIcons.check),
            ),
            DriverRow(
              AppIcons.expand,
              'Extra interior space',
              subtitle: 'One wheelchair place',
              trailing: Pill('Ready', icon: AppIcons.check),
            ),
            DriverRow(
              AppIcons.strap,
              'Securement straps',
              subtitle: 'Checked today',
              trailing: Pill('Ready', icon: AppIcons.check),
            ),
          ],
        ),
      ],
    );
  }
}

/// Passenger information.
class DriverPassengerScreen extends StatelessWidget {
  const DriverPassengerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Passenger',
      parent: DriverRoutes.requestDetails,
      footer: const [
        DriverButton(
          'Send a Message',
          kind: ButtonKind.turquoise,
          icon: AppIcons.chat,
          to: DriverRoutes.chat,
        ),
      ],
      children: [
        DriverCard(
          gap: 8,
          center: true,
          children: [
            const Avatar(
              'avatar_sara',
              size: 88,
              background: AppColors.goldTint,
            ),
            TrText('Mariam Adel', style: AppText.bold(21)),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const StarRating('4.8'),
                const SizedBox(width: 10),
                Flexible(
                  child: TrText(
                    '64 trips · Joined March 2025',
                    style: AppText.regular(13.5),
                  ),
                ),
              ],
            ),
            const PillWrap(
              center: true,
              children: [
                Pill(
                  'Wheelchair user',
                  tone: Tone.turquoise,
                  icon: AppIcons.wheelchair,
                ),
                Pill('Written messages', icon: AppIcons.message),
              ],
            ),
          ],
        ),
        const SectionTitle('How to help'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.ramp,
              'Use the rear ramp',
              subtitle: 'She enters facing forward.',
            ),
            DriverRow(
              AppIcons.hand,
              'Offer your help first',
              subtitle: 'Ask before you touch the wheelchair.',
              tone: Tone.turquoise,
            ),
            DriverRow(
              AppIcons.strap,
              'Four securement straps',
              subtitle: 'Then fasten the seat belt.',
            ),
            DriverRow(
              AppIcons.message,
              'Write, do not call',
              subtitle: 'She is hard of hearing.',
              tone: Tone.gold,
            ),
          ],
        ),
        const SectionTitle('Her note to you'),
        const DriverNote(
          'Please park close to the entrance. I use a folding wheelchair '
          'and I travel alone.',
          tone: Tone.neutral,
          icon: AppIcons.chat,
        ),
        const SizedBox(height: 14),
        const DriverNote(
          "Her phone number stays private. Calls and messages go through "
          "MA'AK.",
          icon: AppIcons.lock,
        ),
      ],
    );
  }
}

/// Decline request – reason.
class DriverRejectScreen extends StatelessWidget {
  const DriverRejectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverDialogPage(
      under: DriverRequestAlertScreen(),
      title: 'Why are you declining?',
      text: 'Your answer helps us send you better matches. It does not affect '
          'your rating.',
      values: {'why': 'far'},
      children: [
        ChoiceList(
          'why',
          [
            Choice(
              'far',
              'Pickup is too far',
              AppIcons.pin,
              tone: Tone.turquoise,
            ),
            Choice(
              'break_',
              'I am taking a break',
              AppIcons.clock,
              tone: Tone.gold,
            ),
            Choice(
              'equip',
              'My ramp is not working',
              AppIcons.ramp,
              tone: Tone.red,
              subtitle: 'We will pause ramp requests for you',
            ),
            Choice(
              'other',
              'Another reason',
              AppIcons.help,
              tone: Tone.neutral,
            ),
          ],
        ),
        DriverButton(
          'Decline Request',
          kind: ButtonKind.danger,
          to: DriverRoutes.home,
        ),
        DriverButton(
          'Go Back to Request',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.requestAlert,
        ),
      ],
    );
  }
}

/// Request expired.
class DriverMissedScreen extends StatelessWidget {
  const DriverMissedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverDialogPage(
      under: DriverHomePage(state: HomeState.online),
      icon: AppIcons.clock,
      tone: Tone.gold,
      title: 'This request has expired',
      text: 'You did not answer in time, so it went to another driver. Your '
          'rating has not changed.',
      children: [
        DriverButton('See Nearby Requests', to: DriverRoutes.requests),
        DriverButton(
          'Take a Break',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.homeOffline,
        ),
      ],
    );
  }
}

/// Ride accepted.
class DriverAcceptedScreen extends StatelessWidget {
  const DriverAcceptedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      footer: [
        DriverButton(
          'Navigate to Pickup',
          icon: AppIcons.navigation,
          to: DriverRoutes.toPickup,
        ),
        DriverButton(
          'Cancel This Ride',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.cancelTrip,
        ),
      ],
      top: 34,
      children: [
        PageIntro(
          RoundBadge(AppIcons.check, size: 100),
          'Ride accepted',
          'Mariam knows you are on your way. Your pickup is 4 minutes from '
          'here.',
        ),
        SizedBox(height: 22),
        DriverCard(
          gap: 14,
          children: [
            PersonRow(
              'avatar_sara',
              'Mariam Adel',
              subtitle: 'Wheelchair user',
              rating: '4.8',
              trailing: DriverCircle(
                AppIcons.chat,
                'Message Mariam',
                background: AppColors.turquoiseTint,
                color: AppColors.turquoiseText,
                to: DriverRoutes.chat,
              ),
            ),
            Divider(height: 1, color: AppColors.border),
            TripRoute(
              'Nasr City, Cairo',
              'Cairo University, Giza',
              pickupDetail: '12 El Nasr Street',
              destinationDetail: 'Al Orman, main gate',
            ),
          ],
        ),
        SizedBox(height: 12),
        DriverNote(
          'Check that the ramp area and all four straps are clear before '
          'you arrive.',
          tone: Tone.gold,
          icon: AppIcons.ramp,
        ),
      ],
    );
  }
}

/// Navigate to pickup.
class DriverToPickupScreen extends StatelessWidget {
  const DriverToPickupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverMapPage(
      map: DriverMap(
        scene: MapScene.arriving,
        label: 'Route to the pickup point',
        area: Size(440, 720),
        route: [
          Offset(396, 480),
          Offset(396, 390),
          Offset(196, 390),
          Offset(196, 196),
          Offset(86, 196),
        ],
        marks: [MapMark.van(396, 480), MapMark(86, 184, 'Pickup')],
        shift: 80,
      ),
      bar: TurnCard(
        '400 m',
        'Turn right onto El Nasr Street',
        start: 'To pickup · Mariam Adel',
        end: '4 min · 1.2 km',
      ),
      sos: true,
      children: [
        PassengerContact('Waiting at 12 El Nasr Street'),
        DriverNote(
          'Pickup note: please park close to the entrance.',
          tone: Tone.gold,
          icon: AppIcons.pin,
        ),
        DriverButton(
          'I Have Arrived',
          icon: AppIcons.pinFilled,
          to: DriverRoutes.arrived,
        ),
      ],
    );
  }
}

/// Arrived – waiting for passenger.
class DriverArrivedScreen extends StatelessWidget {
  const DriverArrivedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverMapPage(
      sos: true,
      map: const DriverMap(
        scene: MapScene.arrived,
        label: 'You are at the pickup point',
        area: Size(440, 600),
        shift: 70,
        marks: [MapMark.van(196, 196), MapMark(236, 140, 'Pickup')],
      ),
      bar: const LiveBar('You have arrived', subtitle: '12 El Nasr Street'),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TrText('Mariam has been told', style: AppText.bold(20)),
                  TrText(
                    'Free waiting time ends at 9:56 AM.',
                    style: AppText.regular(14),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Semantics(
              label: tr('Waited 2 minutes 14 seconds'),
              excludeSemantics: true,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: AppColors.turquoiseTint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      '02:14',
                      style: AppText.bold(21, color: AppColors.turquoiseText),
                    ),
                    TrText(
                      'waiting',
                      style: AppText.medium(12.5, color: AppColors.textSoft),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const PassengerContact('On her way to you'),
        const DriverNote(
          'Lower the rear ramp now, so it is ready when she comes out.',
          tone: Tone.emerald,
          icon: AppIcons.ramp,
        ),
        const DriverButton(
          'Passenger Is Here',
          icon: AppIcons.wheelchair,
          to: DriverRoutes.boarding,
        ),
        const DriverButton(
          'Passenger Did Not Come',
          kind: ButtonKind.text,
          height: 44,
          size: 15.5,
          to: DriverRoutes.noShow,
        ),
      ],
    );
  }
}

/// Passenger did not come.
class DriverNoShowScreen extends StatelessWidget {
  const DriverNoShowScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverDialogPage(
      under: DriverArrivedScreen(),
      icon: AppIcons.clock,
      tone: Tone.gold,
      title: 'Mariam is not here?',
      text: 'You have waited 10 minutes. She may still need a little more time '
          'to reach you.',
      children: [
        DriverButton(
          'Send “I am outside”',
          kind: ButtonKind.turquoise,
          icon: AppIcons.chat,
          to: DriverRoutes.chat,
        ),
        DriverButton('Keep Waiting', to: DriverRoutes.arrived),
        DriverButton(
          'Cancel as No-Show',
          kind: ButtonKind.dangerOutlined,
          height: 52,
          size: 16,
          to: DriverRoutes.tripCancelled,
        ),
        DriverNote(
          'If you cancel now, you receive a waiting fee of EGP 20.',
          tone: Tone.neutral,
        ),
      ],
    );
  }
}

/// Confirm passenger pickup.
class DriverBoardingScreen extends StatelessWidget {
  const DriverBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Passenger Boarding',
      subtitle: 'Confirm each step before you drive',
      parent: DriverRoutes.arrived,
      footer: [
        Gate(
          ['b1', 'b2', 'b3', 'b4', 'b5'],
          ready: DriverButton(
            'Passenger on Board – Start Trip',
            icon: AppIcons.navigation,
            size: 16,
            to: DriverRoutes.activeTrip,
          ),
          waiting: 'Complete all 5 steps to start',
        ),
      ],
      values: {'b1': true, 'b2': true, 'b3': true, 'b4': false, 'b5': false},
      children: [
        DriverCard(
          padding: EdgeInsets.all(12),
          children: [PassengerContact('Wheelchair user')],
        ),
        SectionTitle('Boarding checklist'),
        CheckList(
          [
            Choice(
              'b1',
              'Ramp is down and stable',
              AppIcons.ramp,
              subtitle: 'Rear door fully open',
            ),
            Choice(
              'b2',
              'I offered boarding help',
              AppIcons.hand,
              tone: Tone.turquoise,
              subtitle: 'Asked before touching the wheelchair',
            ),
            Choice(
              'b3',
              'Wheelchair is secured',
              AppIcons.strap,
              subtitle: 'Four straps tight, brakes on',
            ),
            Choice(
              'b4',
              'Seat belt is fastened',
              AppIcons.seat,
              tone: Tone.gold,
              subtitle: 'Across the hips and shoulder',
            ),
            Choice(
              'b5',
              'Ramp stored, doors closed',
              AppIcons.door,
              tone: Tone.neutral,
            ),
          ],
        ),
        SizedBox(height: 14),
        DriverNote(
          'Ask Mariam if she is comfortable and ready to leave.',
          icon: AppIcons.chat,
        ),
      ],
    );
  }
}

/// Active trip.
class DriverActiveTripScreen extends StatelessWidget {
  const DriverActiveTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverMapPage(
      map: const DriverMap(
        scene: MapScene.riding,
        label: 'Live route to Cairo University',
        area: Size(440, 760),
        route: [
          Offset(196, 440),
          Offset(196, 292),
          Offset(300, 292),
          Offset(300, 130),
        ],
        routeColor: AppColors.emerald,
        marks: [
          MapMark.van(196, 440),
          MapMark(300, 118, 'Cairo University', MarkKind.end),
        ],
        shift: 110,
      ),
      bar: const TurnCard(
        '1.8 km',
        'Continue on Salah Salem Road',
        start: 'To Cairo University',
        end: '15 min · 7 km',
        icon: AppIcons.navigation,
      ),
      sos: true,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TrText('Trip in progress', style: AppText.bold(20)),
                  TrText('Arriving at 10:35 AM', style: AppText.regular(14)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            TrText(
              'EGP 120',
              style: AppText.bold(19, color: AppColors.emeraldText),
            ),
          ],
        ),
        const ThinBar(0.45, label: 'Trip progress'),
        const PassengerContact('Wheelchair user · prefers messages'),
        const Columns(
          children: [
            DriverButton(
              'Share Trip',
              kind: ButtonKind.outlined,
              icon: AppIcons.share,
              height: 52,
              size: 15.5,
              to: DriverRoutes.shareTrip,
            ),
            DriverButton(
              'End Trip',
              icon: AppIcons.checkCircle,
              height: 52,
              size: 15.5,
              to: DriverRoutes.endTrip,
            ),
          ],
        ),
      ],
    );
  }
}

/// End trip confirmation.
class DriverEndTripScreen extends StatelessWidget {
  const DriverEndTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverDialogPage(
      under: DriverActiveTripScreen(),
      icon: AppIcons.pinFilled,
      title: 'End this trip?',
      text: 'Confirm that Mariam has left the vehicle safely at Cairo University.',
      values: {'e1': false, 'e2': false},
      children: [
        CheckList(
          [
            Choice('e1', 'I helped her out of the vehicle', AppIcons.hand),
            Choice(
              'e2',
              'No belongings were left behind',
              AppIcons.bag,
              tone: Tone.turquoise,
            ),
          ],
        ),
        Gate(
          ['e1', 'e2'],
          ready: DriverButton('Yes, End Trip', to: DriverRoutes.tripDone),
          waiting: 'Confirm both steps to end',
        ),
        DriverButton(
          'Not Yet',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.activeTrip,
        ),
      ],
    );
  }
}

/// Trip completed.
class DriverTripDoneScreen extends StatelessWidget {
  const DriverTripDoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      footer: const [
        DriverButton(
          'Cash Collected',
          icon: AppIcons.cash,
          to: DriverRoutes.ratePassenger,
        ),
        DriverButton(
          'See Trip Earnings',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.tripEarnings,
        ),
      ],
      top: 26,
      children: [
        const PageIntro(
          Art(
            'completed',
            height: 178,
            label: 'Passenger and driver waving beside the van',
          ),
          'Trip completed',
          'Thank you for helping Mariam reach her destination.',
        ),
        const SizedBox(height: 20),
        DriverCard(
          color: AppColors.darkTeal,
          line: AppColors.darkTeal,
          gap: 4,
          center: true,
          children: [
            TrText(
              'You earned',
              style: AppText.medium(14, color: AppColors.onBand),
            ),
            TrText(
              'EGP 102.00',
              style: AppText.bold(34, color: AppColors.onDark),
            ),
            TrText(
              'Collect EGP 120 in cash from the passenger',
              style: AppText.medium(14, color: AppColors.onBand),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Columns(
          count: 3,
          children: [
            StatTile('Duration', '25 min'),
            StatTile('Distance', '12 km'),
            StatTile('Today', '6 trips'),
          ],
        ),
      ],
    );
  }
}

/// Trip earnings summary.
class DriverTripEarningsScreen extends StatelessWidget {
  const DriverTripEarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Trip Earnings',
      subtitle: 'Nasr City → Cairo University',
      parent: DriverRoutes.tripDone,
      footer: const [DriverButton('Done', to: DriverRoutes.ratePassenger)],
      children: [
        DriverCard(
          children: [
            Row(
              children: [
                Expanded(
                  child: TrText('Fare breakdown', style: AppText.semi(16)),
                ),
                const SizedBox(width: 12),
                const Pill('Paid · Cash', dot: true),
              ],
            ),
            const Fact('Base fare', 'EGP 80.00'),
            const Fact('Distance, 12 km', 'EGP 25.00'),
            const Fact('Booking fee', 'EGP 15.00'),
            const Fact('Accessibility service', 'EGP 0.00'),
            const Fact('Trip fare', 'EGP 120.00', bold: true),
            const Fact("MA'AK service fee (15%)", '− EGP 18.00'),
            const Fact(
              'You earn',
              'EGP 102.00',
              color: AppColors.emeraldText,
              size: 20,
              bold: true,
              last: true,
            ),
          ],
        ),
        const SizedBox(height: 12),
        const DriverNote(
          'Passengers never pay extra for accessibility support.',
          tone: Tone.emerald,
          icon: AppIcons.heart,
        ),
        const SectionTitle('Your day so far'),
        const Columns(
          count: 3,
          children: [
            StatTile(
              'Earnings',
              'EGP 542',
              tone: Tone.emerald,
              color: AppColors.emeraldText,
            ),
            StatTile('Trips', '6'),
            StatTile('Online', '4 h 05 m'),
          ],
        ),
        const SizedBox(height: 12),
        const DriverNote(
          'You hold EGP 120 in cash. The EGP 18 fee is taken from your wallet.',
          icon: AppIcons.wallet,
        ),
      ],
    );
  }
}

/// Rate the passenger.
class DriverRatePassengerScreen extends StatelessWidget {
  const DriverRatePassengerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      top: 26,
      values: const {
        'stars': 5,
        'g1': true,
        'g2': true,
        'g3': false,
        'g4': false,
      },
      footer: const [
        DriverButton('Submit', to: DriverRoutes.home),
        DriverButton(
          'Skip',
          kind: ButtonKind.text,
          height: 44,
          size: 15.5,
          to: DriverRoutes.home,
        ),
      ],
      children: [
        const Center(
          child: Avatar(
            'avatar_sara',
            size: 92,
            background: AppColors.goldTint,
          ),
        ),
        const SizedBox(height: 10),
        TrText(
          'How was your trip with Mariam?',
          textAlign: TextAlign.center,
          style: AppText.bold(24),
        ),
        const SizedBox(height: 6),
        TrText(
          "Only MA'AK sees your answer.",
          textAlign: TextAlign.center,
          style: AppText.regular(15),
        ),
        const SizedBox(height: 18),
        const _StarPicker(),
        const SectionTitle('What went well?'),
        const ChipList([
          ('g1', 'Friendly'),
          ('g2', 'Ready on time'),
          ('g3', 'Clear instructions'),
          ('g4', 'Respectful'),
        ]),
        const SizedBox(height: 20),
        const AppTextArea(
          label: 'Add a comment (optional)',
          hint: 'Anything that helps the next driver support her?',
          lines: 3,
        ),
        const SizedBox(height: 8),
        const Center(
          child: DriverLink(
            'Report a problem with this trip',
            color: AppColors.redText,
            to: DriverRoutes.reportPassenger,
          ),
        ),
      ],
    );
  }
}

class _StarPicker extends StatelessWidget {
  const _StarPicker();

  @override
  Widget build(BuildContext context) {
    final values = DriverValues.of(context);
    final picked = values['stars'] as int? ?? 0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var n = 1; n <= 5; n++)
          Semantics(
            button: true,
            selected: n == picked,
            label: n == 1 ? tr('1 star') : trf('{0} stars', [n]),
            child: InkResponse(
              radius: 30,
              onTap: () => values.pick('stars', n),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: AppIcon(
                  n <= picked ? AppIcons.starSolid : AppIcons.star,
                  size: 44,
                  stroke: 1.5,
                  color: n <= picked ? AppColors.gold : AppColors.outline,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Cancel ride – reason.
class DriverCancelTripScreen extends StatelessWidget {
  const DriverCancelTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Cancel This Ride?',
      parent: DriverRoutes.toPickup,
      footer: [
        DriverButton(
          'Cancel Ride',
          kind: ButtonKind.danger,
          to: DriverRoutes.tripCancelled,
        ),
        DriverButton(
          'Keep Ride',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.toPickup,
        ),
      ],
      values: {'why': 'veh'},
      children: [
        DriverNote(
          'Mariam is waiting for you and may not find another ramp vehicle '
          'quickly. Cancel only if you cannot go.',
          tone: Tone.gold,
          icon: AppIcons.shieldAlert,
        ),
        SectionTitle('Tell us why'),
        ChoiceList(
          'why',
          [
            Choice(
              'veh',
              'Problem with my vehicle',
              AppIcons.car,
              tone: Tone.turquoise,
            ),
            Choice(
              'ramp',
              'Ramp is not working',
              AppIcons.ramp,
              tone: Tone.red,
            ),
            Choice(
              'unsafe',
              'I do not feel safe',
              AppIcons.shieldAlert,
              tone: Tone.red,
            ),
            Choice(
              'road',
              'Road is closed or blocked',
              AppIcons.route,
              tone: Tone.gold,
            ),
            Choice(
              'other',
              'Another reason',
              AppIcons.help,
              tone: Tone.neutral,
            ),
          ],
        ),
        SizedBox(height: 14),
        AppTextArea(
          label: 'More details (optional)',
          hint: 'What happened?',
          lines: 3,
        ),
      ],
    );
  }
}

/// Ride cancelled.
class DriverTripCancelledScreen extends StatelessWidget {
  const DriverTripCancelledScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      footer: [
        DriverButton('Back to Home', to: DriverRoutes.homeOffline),
        DriverButton(
          'Report a Vehicle Problem',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.reportProblem,
        ),
      ],
      top: 58,
      children: [
        PageIntro(
          RoundBadge(
            AppIcons.close,
            background: AppColors.redTint,
            color: AppColors.redText,
            ring: AppColors.white,
            size: 100,
          ),
          'Ride cancelled',
          'Mariam has been told, and we are finding her another accessible '
          'vehicle.',
        ),
        SizedBox(height: 24),
        DriverCard(
          children: [
            Fact('Reason', 'Problem with my vehicle'),
            Fact('Charge to you', 'EGP 0.00'),
            Fact('Cancellations this month', '1 of 92 trips', last: true),
          ],
        ),
        SizedBox(height: 12),
        DriverNote(
          'You are offline until your vehicle is ready. Go online again '
          'from Home.',
          icon: AppIcons.power,
        ),
      ],
    );
  }
}

/// Messages with passenger.
class DriverChatScreen extends StatefulWidget {
  const DriverChatScreen({super.key});

  @override
  State<DriverChatScreen> createState() => _DriverChatScreenState();
}

class _DriverChatScreenState extends State<DriverChatScreen> {
  static const _quick = [
    'I am outside',
    'The ramp is ready',
    'I am 2 minutes away',
  ];

  final _draft = TextEditingController();
  final _scroll = ScrollController();

  /// Text, time, and whether the driver wrote it.
  final _messages = <(String, String, bool)>[
    ('Hello, I will wait at the building entrance.', '9:43 AM', false),
    ('Hello Mariam. I am on my way, 4 minutes.', '9:44 AM', true),
    ('Thank you. I use a folding wheelchair.', '9:44 AM', false),
    ('No problem. The ramp and straps are ready for you.', '9:45 AM', true),
  ];

  @override
  void dispose() {
    _draft.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String text) {
    final message = text.trim();
    if (message.isEmpty) return;
    setState(() => _messages.add((message, 'Just now', true)));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  void _sendDraft() {
    _send(_draft.text);
    _draft.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          HeaderBand(
            child: HeaderRow(
              title: 'Mariam Adel',
              subtitle: 'Prefers written messages',
              onBack: () => driverBack(context, DriverRoutes.toPickup),
              leading: const Avatar(
                'avatar_sara',
                size: 44,
                background: AppColors.goldTint,
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              controller: _scroll,
              padding: const EdgeInsets.all(AppTheme.margin),
              itemCount: _messages.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, i) => _bubble(_messages[i]),
            ),
          ),
          _composer(context),
        ],
      ),
    );
  }

  Widget _bubble((String, String, bool) message) {
    final (text, time, mine) = message;
    return Column(
      crossAxisAlignment:
          mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 320),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: mine ? AppColors.emerald : AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: mine ? null : Border.all(color: AppColors.border),
          ),
          child: TrText(
            text,
            style: AppText.medium(
              15.5,
              color: mine ? AppColors.deepTeal : AppColors.text,
            ),
          ),
        ),
        const SizedBox(height: 4),
        TrText(time, style: AppText.medium(12.5, color: AppColors.textSoft)),
      ],
    );
  }

  Widget _composer(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(0, 12, 0, safeBottom + 10),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: AppShadows.sheet,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.margin),
            child: Row(
              children: [
                for (final text in _quick)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceTag(text, onTap: () => _send(text)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.margin),
            child: Row(
              children: [
                Expanded(
                  child: AppField(
                    hint: 'Type a message',
                    semanticLabel: 'Message',
                    controller: _draft,
                    radius: 26,
                    minHeight: 52,
                    background: AppColors.neutralSoft,
                    onSubmitted: (_) => _sendDraft(),
                  ),
                ),
                const SizedBox(width: 10),
                DriverCircle(
                  AppIcons.send,
                  'Send message',
                  size: 52,
                  background: AppColors.emerald,
                  color: AppColors.deepTeal,
                  onTap: _sendDraft,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
