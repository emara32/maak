import 'package:flutter/material.dart';

import '../../widgets/driver/driver.dart';

// Home, nearby requests and busy areas.

/// Home – Online.
class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const DriverHomePage(state: HomeState.online);
}

/// Home – Offline.
class DriverHomeOfflineScreen extends StatelessWidget {
  const DriverHomeOfflineScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const DriverHomePage(state: HomeState.offline);
}

/// Home – No requests available.
class DriverNoRequestsScreen extends StatelessWidget {
  const DriverNoRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const DriverHomePage(state: HomeState.empty);
}

enum HomeState { online, offline, empty }

/// The driver's home: online switch, today's figures, map and requests.
class DriverHomePage extends StatelessWidget {
  const DriverHomePage({super.key, required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final online = state != HomeState.offline;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Stack(
                children: [
                  const HeaderBand(bottom: 62, child: _Greeting()),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppTheme.margin,
                      MediaQuery.paddingOf(context).top + 78,
                      AppTheme.margin,
                      24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _OnlineSwitch(online: online),
                        const SizedBox(height: 12),
                        const _Today(),
                        const SizedBox(height: 14),
                        _HomeMap(state: state),
                        ...switch (state) {
                          HomeState.online => _requests,
                          HomeState.offline => _getReady(),
                          HomeState.empty => _noRequests(),
                        },
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const DriverTabBar(active: DriverTab.home),
        ],
      ),
    );
  }

  static const _requests = <Widget>[
    SectionTitle(
      'Nearby requests',
      trailing: DriverLink('See all (3)', to: DriverRoutes.requests),
    ),
    RequestCard.mariam,
    SizedBox(height: 10),
    RequestCard.nadia,
  ];

  List<Widget> _getReady() => const [
        SizedBox(height: 14),
        DriverCard(
          children: [
            IconTitle(
              AppIcons.pinClock,
              'Busy time ahead',
              subtitle: 'Most requests near you arrive from 12 to 3 PM.',
              tone: Tone.turquoise,
              titleSize: 15.5,
            ),
          ],
        ),
        SectionTitle('Get ready'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.car,
              'Toyota Hiace',
              subtitle: 'Ramp approved, valid to 2 November 2027',
              value: 'ABC 1234',
              to: DriverRoutes.vehicle,
            ),
            DriverRow(
              AppIcons.calendar,
              'Next trip at 1:30 PM',
              subtitle: 'Youssef Samir, City Stars Mall',
              tone: Tone.turquoise,
              to: DriverRoutes.tripsUpcoming,
            ),
          ],
        ),
      ];

  List<Widget> _noRequests() => [
        const SizedBox(height: 14),
        DriverCard(
          center: true,
          gap: 8,
          children: [
            const Art('empty_places', height: 147),
            TrText('No requests nearby yet', style: AppText.bold(18)),
            TrText(
              'Stay online. We will alert you when a passenger who matches '
              'your vehicle needs a ride.',
              textAlign: TextAlign.center,
              style: AppText.regular(14.5, height: 1.5),
            ),
            const DriverButton(
              'See Busy Areas',
              kind: ButtonKind.mint,
              icon: AppIcons.map,
              height: 50,
              to: DriverRoutes.demand,
            ),
          ],
        ),
      ];
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Semantics(
          button: true,
          label: tr('Your profile'),
          child: GestureDetector(
            onTap: () => openDriver(context, DriverRoutes.profile),
            child: Avatar(
              'avatar_driver',
              size: 52,
              border: Border.all(color: AppColors.onDark, width: 2),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TrText(
                'Good morning, Ahmed',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.bold(17.5, color: AppColors.onDark),
              ),
              Row(
                children: [
                  const AppIcon(
                    AppIcons.verified,
                    size: 15,
                    color: AppColors.mint,
                    contrast: AppColors.deepTeal,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: TrText(
                      'Verified driver',
                      maxLines: 1,
                      style: AppText.medium(13, color: AppColors.onBand),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        const HeaderAction(
          AppIcons.gear,
          'Settings',
          to: DriverRoutes.settings,
        ),
        const SizedBox(width: 10),
        const HeaderAction(
          AppIcons.bell,
          'Notifications, 3 new',
          badge: true,
          to: DriverRoutes.notifications,
        ),
      ],
    );
  }
}

/// Large switch that starts and stops new requests.
class _OnlineSwitch extends StatelessWidget {
  const _OnlineSwitch({required this.online});

  final bool online;

  @override
  Widget build(BuildContext context) {
    final ink = online ? AppColors.deepTeal : AppColors.text;
    return Semantics(
      toggled: online,
      child: Material(
        color: online ? AppColors.emerald : AppColors.white,
        elevation: 4,
        shadowColor: const Color(0x66073F40),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: online ? AppColors.emerald : AppColors.fieldLine,
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openDriver(
            context,
            online ? DriverRoutes.homeOffline : DriverRoutes.home,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 13, 16, 13),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: online ? const Color(0x4DFFFFFF) : AppColors.neutral,
                    shape: BoxShape.circle,
                  ),
                  child: AppIcon(AppIcons.power, size: 24, color: ink),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText(
                        online ? "You're Online" : "You're Offline",
                        style: AppText.bold(18, color: ink),
                      ),
                      TrText(
                        online
                            ? 'Receiving ride requests'
                            : 'Tap to start receiving requests',
                        style: AppText.medium(
                          13.5,
                          color:
                              online ? AppColors.deepTeal : AppColors.textSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 62,
                  height: 36,
                  padding: const EdgeInsets.all(4),
                  alignment: online
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  decoration: BoxDecoration(
                    color: online ? const Color(0xFF07585A) : AppColors.track,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: AppColors.onDark,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Today extends StatelessWidget {
  const _Today();

  @override
  Widget build(BuildContext context) {
    return const Columns(
      count: 3,
      children: [
        TapArea(
          to: DriverRoutes.earnDaily,
          child: StatTile(
            'Earned today',
            'EGP 440',
            tone: Tone.emerald,
            color: AppColors.emeraldText,
          ),
        ),
        TapArea(
          to: DriverRoutes.tripsCompleted,
          child: StatTile(
            'Trips done',
            '5',
            tone: Tone.turquoise,
            color: AppColors.turquoiseText,
          ),
        ),
        TapArea(
          to: DriverRoutes.ratings,
          child: StatTile(
            'Rating',
            '4.9 ★',
            tone: Tone.gold,
            color: AppColors.goldText,
          ),
        ),
      ],
    );
  }
}

class _HomeMap extends StatelessWidget {
  const _HomeMap({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 218,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DriverMap(
            scene: state == HomeState.online
                ? MapScene.requests
                : MapScene.near,
            label: state == HomeState.online
                ? 'Map with your location and 3 nearby requests'
                : 'Map with your location',
            area: const Size(440, 400),
            names: false,
            marks: [
              const MapMark.van(196, 196),
              if (state == HomeState.online) ...const [
                MapMark(84, 250, 'EGP 120'),
                MapMark(350, 140, 'EGP 90'),
                MapMark(286, 282, 'EGP 75'),
              ],
            ],
          ),
          PositionedDirectional(
            top: 12,
            start: 12,
            child: switch (state) {
              HomeState.online => const TapArea(
                  to: DriverRoutes.demand,
                  child: Pill(
                    'High demand in Nasr City',
                    tone: Tone.gold,
                    icon: AppIcons.flash,
                  ),
                ),
              HomeState.offline => const Pill(
                  'Offline',
                  tone: Tone.neutral,
                  icon: AppIcons.power,
                ),
              HomeState.empty => const Pill(
                  'Quiet right now',
                  tone: Tone.neutral,
                  icon: AppIcons.clock,
                ),
            },
          ),
          const Positioned(
            bottom: 12,
            right: 12,
            child: LocateButton(size: 48),
          ),
        ],
      ),
    );
  }
}

/// Nearby requests.
class DriverRequestsScreen extends StatelessWidget {
  const DriverRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Nearby Requests',
      subtitle: '3 passengers match your vehicle',
      parent: DriverRoutes.home,
      tab: DriverTab.home,
      values: {'sort': 'near'},
      children: [
        ValueTabs('sort', [('near', 'Nearest'), ('fare', 'Highest fare')]),
        SizedBox(height: 14),
        When(
          'sort',
          ['near'],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RequestCard.mariam,
              RequestCard.nadia,
              RequestCard.youssef,
            ],
          ),
        ),
        When(
          'sort',
          ['fare'],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RequestCard.mariam,
              RequestCard.youssef,
              RequestCard.nadia,
            ],
          ),
        ),
        DriverNote(
          'Requests that need a wheelchair lift are not shown, because '
          'your vehicle has a ramp.',
        ),
      ],
    );
  }
}

/// Busy areas map.
class DriverDemandScreen extends StatelessWidget {
  const DriverDemandScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverMapPage(
      map: const DriverMap(
        scene: MapScene.demand,
        label: 'Map of busy areas',
        busy: [(230, 150, 78, 0.38), (110, 330, 56, 0.22)],
        marks: [
          MapMark(230, 140, 'High', MarkKind.busy),
          MapMark(110, 322, 'Medium', MarkKind.busy),
          MapMark.van(330, 330),
        ],
      ),
      bar: DriverCard(
        radius: 20,
        padding: const EdgeInsets.all(8),
        children: [
          Row(
            children: [
              DriverCircle(
                AppIcons.arrowBack,
                'Back',
                onTap: () => driverBack(context, DriverRoutes.home),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText('Busy Areas', style: AppText.semi(17)),
                    TrText(
                      'Updated 2 minutes ago',
                      style: AppText.regular(13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      children: [
        TrText('Where passengers need you', style: AppText.bold(20)),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.flash,
              'Nasr City',
              subtitle: 'High demand, about 5 minutes away',
              tone: Tone.gold,
              trailing: Pill('High', tone: Tone.gold),
            ),
            DriverRow(
              AppIcons.flash,
              'Mostafa El Nahas',
              subtitle: 'Medium demand, about 9 minutes away',
              tone: Tone.neutral,
              trailing: Pill('Medium', tone: Tone.neutral),
            ),
          ],
        ),
        const DriverButton(
          'Navigate to Nasr City',
          icon: AppIcons.navigation,
          say: 'Starting directions to Nasr City.',
        ),
      ],
    );
  }
}
