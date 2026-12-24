import 'package:flutter/material.dart';

import '../../widgets/driver/driver.dart';

// Past, active and booked trips.

/// Trips – Active.
class DriverTripsActiveScreen extends StatelessWidget {
  const DriverTripsActiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'My Trips',
      actions: const [
        HeaderAction(
          AppIcons.search,
          'Search trips by date',
          to: DriverRoutes.tripDate,
        ),
        HeaderAction(
          AppIcons.filter,
          'Filter trips',
          to: DriverRoutes.tripFilter,
        ),
      ],
      tab: DriverTab.trips,
      children: [
        const RouteTabs(
          [
            ('Active', DriverRoutes.tripsActive),
            ('Upcoming', DriverRoutes.tripsUpcoming),
            ('Completed', DriverRoutes.tripsCompleted),
            ('Cancelled', DriverRoutes.tripsCancelled),
          ],
          index: 0,
        ),
        const SizedBox(height: 14),
        DriverCard(
          line: AppColors.emerald,
          gap: 14,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Pill('Trip in progress', dot: true),
                const SizedBox(width: 12),
                Flexible(
                  child: TrText(
                    'Arriving at 10:35 AM',
                    style: AppText.medium(13.5, color: AppColors.textSoft),
                  ),
                ),
              ],
            ),
            const PictureFrame(
              height: 120,
              child: Art(
                'map_share',
                width: double.infinity,
                height: 120,
                fit: BoxFit.cover,
                label: 'Live position on the way to Cairo University',
              ),
            ),
            const PersonRow(
              'avatar_sara',
              'Mariam Adel',
              subtitle: 'Wheelchair user',
              rating: '4.8',
            ),
            const TripRoute('Nasr City, Cairo', 'Cairo University, Giza'),
            const DriverButton(
              'Return to Trip',
              icon: AppIcons.navigation,
              height: 52,
              size: 16,
              to: DriverRoutes.activeTrip,
            ),
          ],
        ),
        const SectionTitle(
          'After this trip',
          trailing: DriverLink('See upcoming', to: DriverRoutes.tripsUpcoming),
        ),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.calendar,
              'Today, 1:30 PM',
              subtitle: 'Youssef Samir to City Stars Mall',
              tone: Tone.turquoise,
              value: 'EGP 80',
              to: DriverRoutes.tripUpcomingDetails,
            ),
          ],
        ),
      ],
    );
  }
}

/// Trips – Upcoming.
class DriverTripsUpcomingScreen extends StatelessWidget {
  const DriverTripsUpcomingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'My Trips',
      actions: [
        HeaderAction(
          AppIcons.search,
          'Search trips by date',
          to: DriverRoutes.tripDate,
        ),
        HeaderAction(
          AppIcons.filter,
          'Filter trips',
          to: DriverRoutes.tripFilter,
        ),
      ],
      tab: DriverTab.trips,
      children: [
        RouteTabs(
          [
            ('Active', DriverRoutes.tripsActive),
            ('Upcoming', DriverRoutes.tripsUpcoming),
            ('Completed', DriverRoutes.tripsCompleted),
            ('Cancelled', DriverRoutes.tripsCancelled),
          ],
          index: 1,
        ),
        SizedBox(height: 14),
        TripCard(
          date: 'Today, 1:30 PM',
          avatar: 'avatar_mohamed',
          name: 'Youssef Samir',
          from: 'Abbas El Akkad',
          to: 'City Stars Mall',
          fare: 'EGP 80',
          status: Pill('Confirmed', tone: Tone.turquoise, icon: AppIcons.check),
          opens: DriverRoutes.tripUpcomingDetails,
          fareLabel: 'Estimated fare',
        ),
        SizedBox(height: 12),
        TripCard(
          date: 'Tomorrow, 9:00 AM',
          avatar: 'avatar_hanan',
          name: 'Nadia Fouad',
          from: 'Makram Ebeid',
          to: 'Al Salam Hospital',
          fare: 'EGP 110',
          status: Pill('Confirmed', tone: Tone.turquoise, icon: AppIcons.check),
          opens: DriverRoutes.tripUpcomingDetails,
          fareLabel: 'Estimated fare',
        ),
        SizedBox(height: 12),
        DriverNote(
          'We remind you 30 minutes before each booked trip.',
          icon: AppIcons.bell,
        ),
      ],
    );
  }
}

/// Trips – Completed.
class DriverTripsCompletedScreen extends StatelessWidget {
  const DriverTripsCompletedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'My Trips',
      actions: [
        HeaderAction(
          AppIcons.search,
          'Search trips by date',
          to: DriverRoutes.tripDate,
        ),
        HeaderAction(
          AppIcons.filter,
          'Filter trips',
          to: DriverRoutes.tripFilter,
        ),
      ],
      tab: DriverTab.trips,
      children: [
        RouteTabs(
          [
            ('Active', DriverRoutes.tripsActive),
            ('Upcoming', DriverRoutes.tripsUpcoming),
            ('Completed', DriverRoutes.tripsCompleted),
            ('Cancelled', DriverRoutes.tripsCancelled),
          ],
          index: 2,
        ),
        SizedBox(height: 14),
        TripCard(
          date: 'Today, 8:50 AM',
          avatar: 'avatar_sara',
          name: 'Mariam Adel',
          from: 'Nasr City',
          to: 'Heliopolis Club',
          fare: 'EGP 85.00',
          status: Pill('Completed', icon: AppIcons.check),
          opens: DriverRoutes.tripDetails,
        ),
        SizedBox(height: 12),
        TripCard(
          date: 'Today, 8:05 AM',
          avatar: 'avatar_hanan',
          name: 'Nadia Fouad',
          from: 'Heliopolis',
          to: 'Makram Ebeid',
          fare: 'EGP 68.00',
          status: Pill('Completed', icon: AppIcons.check),
          opens: DriverRoutes.tripDetails,
        ),
        SizedBox(height: 12),
        TripCard(
          date: 'Today, 7:20 AM',
          avatar: 'avatar_mohamed',
          name: 'Youssef Samir',
          from: 'Nasr City',
          to: 'Al-Azhar Park',
          fare: 'EGP 119.00',
          status: Pill('Completed', icon: AppIcons.check),
          opens: DriverRoutes.tripDetails,
        ),
        SizedBox(height: 12),
        DriverButton(
          'Load Earlier Trips',
          kind: ButtonKind.mint,
          height: 50,
          size: 15.5,
          say: 'Loading earlier trips…',
        ),
      ],
    );
  }
}

/// Trips – Cancelled.
class DriverTripsCancelledScreen extends StatelessWidget {
  const DriverTripsCancelledScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'My Trips',
      actions: [
        HeaderAction(
          AppIcons.search,
          'Search trips by date',
          to: DriverRoutes.tripDate,
        ),
        HeaderAction(
          AppIcons.filter,
          'Filter trips',
          to: DriverRoutes.tripFilter,
        ),
      ],
      tab: DriverTab.trips,
      children: [
        RouteTabs(
          [
            ('Active', DriverRoutes.tripsActive),
            ('Upcoming', DriverRoutes.tripsUpcoming),
            ('Completed', DriverRoutes.tripsCompleted),
            ('Cancelled', DriverRoutes.tripsCancelled),
          ],
          index: 3,
        ),
        SizedBox(height: 14),
        TripCard(
          date: '10 December 2026, 4:10 PM',
          avatar: 'avatar_hanan',
          name: 'Nadia Fouad',
          from: 'Makram Ebeid',
          to: 'Heliopolis',
          fare: 'EGP 0.00',
          status: Pill('By passenger', tone: Tone.red, icon: AppIcons.close),
          opens: DriverRoutes.tripCancelledDetails,
        ),
        SizedBox(height: 12),
        TripCard(
          date: '3 December 2026, 11:30 AM',
          avatar: 'avatar_mohamed',
          name: 'Youssef Samir',
          from: 'Abbas El Akkad',
          to: 'City Stars Mall',
          fare: 'EGP 20.00',
          status: Pill('No-show', tone: Tone.gold, icon: AppIcons.clock),
          opens: DriverRoutes.tripCancelledDetails,
          fareLabel: 'Waiting fee',
        ),
        SizedBox(height: 12),
      ],
    );
  }
}

/// Trip details.
class DriverTripDetailsScreen extends StatelessWidget {
  const DriverTripDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Trip Details',
      subtitle: 'Today, 8:50 AM',
      parent: DriverRoutes.tripsCompleted,
      actions: const [
        HeaderAction(
          AppIcons.share,
          'Share trip',
          say: 'Choose how to share this trip.',
        ),
      ],
      children: [
        const PictureFrame(
          child: DriverMap(
            scene: MapScene.trip,
            label: 'Trip route',
            height: 128,
            area: Size(480, 300),
            route: [
              Offset(86, 292),
              Offset(196, 292),
              Offset(196, 196),
              Offset(398, 196),
            ],
            routeColor: AppColors.emerald,
            marks: [
              MapMark(86, 280, 'Start'),
              MapMark(398, 184, 'End', MarkKind.end),
            ],
            names: false,
            shift: -90,
          ),
        ),
        const SizedBox(height: 12),
        DriverCard(
          gap: 14,
          children: [
            Row(
              children: [
                Expanded(
                  child: TrText(
                    'Trip MAK-2026-001298',
                    style: AppText.medium(14, color: AppColors.textSoft),
                  ),
                ),
                const SizedBox(width: 12),
                const Pill('Completed', icon: AppIcons.check),
              ],
            ),
            const TripRoute(
              'Nasr City, Cairo',
              'Heliopolis Club, Cairo',
              pickupDetail: 'Picked up at 8:50 AM',
              destinationDetail: 'Dropped off at 9:08 AM',
            ),
          ],
        ),
        const SectionTitle('Passenger'),
        const DriverCard(
          gap: 12,
          children: [
            PersonRow(
              'avatar_sara',
              'Mariam Adel',
              subtitle: 'Wheelchair user',
              rating: '4.8',
            ),
            PillWrap(
              children: [
                Pill('Ramp', tone: Tone.neutral, icon: AppIcons.ramp),
                Pill('Boarding help', tone: Tone.neutral, icon: AppIcons.hand),
                Pill('Written', tone: Tone.neutral, icon: AppIcons.message),
              ],
            ),
          ],
        ),
        const SectionTitle('Your earnings'),
        const DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            Fact('Trip fare', 'EGP 100.00'),
            Fact("MA'AK service fee (15%)", '− EGP 15.00'),
            Fact(
              'You earned',
              'EGP 85.00',
              color: AppColors.emeraldText,
              size: 18,
              bold: true,
              last: true,
            ),
          ],
        ),
        const SizedBox(height: 14),
        const Columns(
          children: [
            DriverButton(
              'View Receipt',
              kind: ButtonKind.mint,
              icon: AppIcons.receipt,
              height: 52,
              size: 15.5,
              to: DriverRoutes.receipt,
            ),
            DriverButton(
              'Get Help',
              kind: ButtonKind.outlined,
              icon: AppIcons.help,
              height: 52,
              size: 15.5,
              to: DriverRoutes.reportProblem,
            ),
          ],
        ),
      ],
    );
  }
}

/// Upcoming trip details.
class DriverTripUpcomingDetailsScreen extends StatelessWidget {
  const DriverTripUpcomingDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Booked Trip',
      subtitle: 'Today, 1:30 PM',
      parent: DriverRoutes.tripsUpcoming,
      footer: [
        DriverButton(
          'Set a Reminder',
          icon: AppIcons.bell,
          say: 'We will remind you at 1:00 PM.',
        ),
        DriverButton(
          'Cancel This Booking',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.cancelTrip,
        ),
      ],
      children: [
        DriverCard(
          line: AppColors.turquoiseLine,
          children: [
            IconTitle(
              AppIcons.calendar,
              'Starts in 3 h 49 min',
              subtitle: 'Leave by 1:10 PM to arrive on time.',
              tone: Tone.turquoise,
              tile: 48,
              titleSize: 17,
            ),
          ],
        ),
        SectionTitle('Passenger'),
        DriverCard(
          gap: 14,
          children: [
            PersonRow(
              'avatar_mohamed',
              'Youssef Samir',
              subtitle: 'Blind, uses a white cane',
              rating: '4.7',
            ),
            Divider(height: 1, color: AppColors.border),
            TripRoute(
              'Abbas El Akkad Street',
              'City Stars Mall',
              pickupDetail: 'Building 45, main door',
              destinationDetail: 'Gate 3',
            ),
          ],
        ),
        SectionTitle('How to help'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.volume,
              'Say your name when you arrive',
              subtitle: 'Tell him the car color and where the door is.',
            ),
            DriverRow(
              AppIcons.hand,
              'Offer your arm',
              subtitle: 'Let him hold you, do not pull.',
              tone: Tone.turquoise,
            ),
            DriverRow(
              AppIcons.door,
              'Walk him to the entrance',
              subtitle: 'He asked for door-to-door help.',
              tone: Tone.gold,
            ),
          ],
        ),
      ],
    );
  }
}

/// Cancelled trip details.
class DriverTripCancelledDetailsScreen extends StatelessWidget {
  const DriverTripCancelledDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Cancelled Trip',
      subtitle: '10 December 2026, 4:10 PM',
      parent: DriverRoutes.tripsCancelled,
      footer: [
        DriverButton(
          'Something Is Wrong',
          kind: ButtonKind.outlined,
          icon: AppIcons.help,
          to: DriverRoutes.reportProblem,
        ),
      ],
      children: [
        DriverCard(
          children: [
            IconTitle(
              AppIcons.calendarX,
              'Cancelled by the passenger',
              subtitle: '4 minutes after you accepted',
              tone: Tone.red,
              tile: 48,
              titleSize: 16.5,
            ),
          ],
        ),
        SizedBox(height: 12),
        DriverCard(
          gap: 14,
          children: [
            PersonRow(
              'avatar_hanan',
              'Nadia Fouad',
              subtitle: 'Uses a walker',
              rating: '4.9',
            ),
            Divider(height: 1, color: AppColors.border),
            TripRoute('Makram Ebeid Street', 'Heliopolis, Cairo'),
          ],
        ),
        SizedBox(height: 12),
        DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            Fact('Reason', 'Change of plans'),
            Fact('Waiting time', '0 min'),
            Fact('Paid to you', 'EGP 0.00', last: true),
          ],
        ),
        SizedBox(height: 12),
        DriverNote(
          'This does not affect your rating or your acceptance rate.',
          tone: Tone.emerald,
          icon: AppIcons.checkCircle,
        ),
      ],
    );
  }
}

/// Trip receipt.
class DriverReceiptScreen extends StatelessWidget {
  const DriverReceiptScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Trip Receipt',
      subtitle: 'MAK-2026-001298',
      parent: DriverRoutes.tripDetails,
      footer: const [
        Columns(
          children: [
            DriverButton(
              'Download',
              icon: AppIcons.download,
              say: 'Receipt saved to your files.',
            ),
            DriverButton(
              'Share',
              kind: ButtonKind.outlined,
              icon: AppIcons.share,
              say: 'Choose how to share your receipt.',
            ),
          ],
        ),
      ],
      children: [
        DriverCard(
          padding: const EdgeInsets.all(18),
          children: [
            Row(
              children: [
                const LogoTile(size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText('Driver receipt', style: AppText.semi(17)),
                      TrText('18 December 2026', style: AppText.regular(13)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Pill('Paid', icon: AppIcons.check),
              ],
            ),
            const Divider(height: 13, color: AppColors.border),
            const Fact('Driver', 'Ahmed Mohamed'),
            const Fact('Vehicle', 'Toyota Hiace · ABC 1234'),
            const Fact('Passenger', 'Mariam Adel'),
            const Fact('Route', 'Nasr City → Heliopolis Club'),
            const Fact('Distance and time', '8 km · 18 min'),
            const Fact('Payment', 'Mobile wallet'),
            const Fact('Trip fare', 'EGP 100.00'),
            const Fact("MA'AK service fee (15%)", '− EGP 15.00'),
            const Fact(
              'You earned',
              'EGP 85.00',
              color: AppColors.emeraldText,
              size: 20,
              bold: true,
              last: true,
            ),
          ],
        ),
      ],
    );
  }
}

/// Filter trips.
class DriverTripFilterScreen extends StatelessWidget {
  const DriverTripFilterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverDialogPage(
      under: const DriverTripsCompletedScreen(),
      title: 'Filter Trips',
      text: 'Show only the trips you need.',
      values: const {
        'fdate': 'd2',
        'f1': true,
        'f2': false,
        'f3': false,
        'f4': false,
        'f5': false,
        'f6': true,
        'f7': true,
        'f8': true,
      },
      children: [
        TrText('Date', style: AppText.semi(15)),
        const ValueTabs(
          'fdate',
          [('d1', 'Today'), ('d2', 'This week'), ('d3', 'This month')],
        ),
        const SizedBox(height: 6),
        TrText('Passenger support', style: AppText.semi(15)),
        const ChipList(
          [
            ('f1', 'Wheelchair'),
            ('f2', 'Walker'),
            ('f3', 'Visual'),
            ('f4', 'Hearing'),
            ('f5', 'Older adults'),
          ],
        ),
        const SizedBox(height: 6),
        TrText('Payment', style: AppText.semi(15)),
        const ChipList(
          [('f6', 'Cash'), ('f7', 'Card'), ('f8', 'Mobile wallet')],
        ),
        const SizedBox(height: 4),
        const Columns(
          children: [
            DriverButton(
              'Clear All',
              kind: ButtonKind.outlined,
              to: DriverRoutes.tripsCompleted,
            ),
            DriverButton('Show 14 Trips', to: DriverRoutes.tripsCompleted),
          ],
        ),
      ],
    );
  }
}

/// Search trips by date.
class DriverTripDateScreen extends StatelessWidget {
  const DriverTripDateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Trips by Date',
      parent: DriverRoutes.tripsCompleted,
      values: const {'day': 14},
      children: [
        DriverCard(
          gap: 12,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          children: [
            Row(
              children: [
                const DriverCircle(
                  AppIcons.arrowBack,
                  'Previous month',
                  size: 44,
                  say: 'Showing November 2026.',
                ),
                Expanded(
                  child: TrText(
                    'December 2026',
                    textAlign: TextAlign.center,
                    style: AppText.semi(16.5),
                  ),
                ),
                const DriverCircle(
                  AppIcons.arrowRight,
                  'Next month',
                  size: 44,
                  say: 'There are no trips after today.',
                ),
              ],
            ),
            const _Calendar(),
          ],
        ),
        const _DayTrips(),
      ],
    );
  }
}

/// December 2026. The month starts on a Tuesday, and weeks on a Saturday.
class _Calendar extends StatelessWidget {
  const _Calendar();

  static const _today = 18;
  static const _offset = 3;
  static const _tripDays = {2, 5, 8, 9, 12, 14, 15, 16, 17, 18};

  @override
  Widget build(BuildContext context) {
    final values = DriverValues.of(context);
    return Column(
      children: [
        Row(
          children: [
            for (final day in const [
              'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', //
            ])
              Expanded(
                child: TrText(
                  day,
                  textAlign: TextAlign.center,
                  style: AppText.medium(12.5, color: AppColors.textSoft),
                ),
              ),
          ],
        ),
        for (var week = 0; week < 5; week++)
          Row(
            children: [
              for (var column = 0; column < 7; column++)
                Expanded(
                  child: _day(values, week * 7 + column - _offset + 1),
                ),
            ],
          ),
      ],
    );
  }

  Widget _day(DriverValues values, int day) {
    if (day < 1 || day > 31) return const SizedBox(height: 50);
    final on = values['day'] == day;
    final later = day > _today;
    final Color ink;
    if (on) {
      ink = AppColors.deepTeal;
    } else {
      ink = later ? AppColors.textSoft : AppColors.text;
    }
    return Semantics(
      button: true,
      enabled: !later,
      selected: on,
      label: trf('{0} December 2026', [day]),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Material(
          color: on ? AppColors.emerald : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: later ? null : () => values.pick('day', day),
            child: SizedBox(
              height: 46,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$day',
                    style: later
                        ? AppText.regular(15, color: ink)
                        : AppText.semi(15, color: ink),
                  ),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: _tripDays.contains(day) && !on
                          ? AppColors.emerald
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DayTrips extends StatelessWidget {
  const _DayTrips();

  @override
  Widget build(BuildContext context) {
    final day = DriverValues.of(context)['day'] as int? ?? 14;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(trf('{0} December 2026', [day])),
        if (day == 14)
          const RowGroup(
            indent: 68,
            children: [
              DriverRow(
                AppIcons.car,
                '10:10 AM · Mariam Adel',
                subtitle: 'Nasr City to Cairo University',
                value: 'EGP 102',
                to: DriverRoutes.tripDetails,
              ),
              DriverRow(
                AppIcons.car,
                '11:45 AM · Nadia Fouad',
                subtitle: 'Heliopolis to Makram Ebeid',
                value: 'EGP 68',
                to: DriverRoutes.tripDetails,
              ),
            ],
          )
        else
          const DriverNote(
            'Days with a green dot have trips. Choose 14 December to see an '
            'example.',
            tone: Tone.neutral,
          ),
      ],
    );
  }
}

/// Trips – Empty state.
class DriverTripsEmptyScreen extends StatelessWidget {
  const DriverTripsEmptyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'My Trips',
      tab: DriverTab.trips,
      children: [
        RouteTabs(
          [
            ('Active', DriverRoutes.tripsActive),
            ('Upcoming', DriverRoutes.tripsUpcoming),
            ('Completed', DriverRoutes.tripsCompleted),
            ('Cancelled', DriverRoutes.tripsCancelled),
          ],
          index: 2,
        ),
        SizedBox(height: 60),
        PageIntro(
          Art('empty_places', height: 210),
          'No trips yet',
          'Your completed trips and receipts will appear here.',
          size: 22,
        ),
        SizedBox(height: 28),
        DriverButton('Go Online', icon: AppIcons.power, to: DriverRoutes.home),
      ],
    );
  }
}
