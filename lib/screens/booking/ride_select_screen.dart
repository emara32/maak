import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

class _Ride {
  const _Ride({
    required this.name,
    required this.summary,
    required this.art,
    required this.icon,
    required this.feature,
    required this.price,
    required this.seats,
    required this.wait,
    this.recommended = false,
  });

  final String name;
  final String summary;
  final String art;
  final AppIconData icon;
  final String feature;
  final int price;
  final int seats;
  final int wait;
  final bool recommended;
}

/// 11 - Choose your ride
class RideSelectScreen extends StatefulWidget {
  const RideSelectScreen({super.key});

  @override
  State<RideSelectScreen> createState() => _RideSelectScreenState();
}

class _RideSelectScreenState extends State<RideSelectScreen> {
  static const _rides = [
    _Ride(
      name: 'Accessible Van',
      summary: 'Accessible Van',
      art: 'ride_van',
      icon: AppIcons.wheelchair,
      feature: 'Wheelchair ramp available',
      price: 120,
      seats: 4,
      wait: 5,
      recommended: true,
    ),
    _Ride(
      name: 'Comfort Ride',
      summary: 'Comfort',
      art: 'ride_sedan',
      icon: AppIcons.seat,
      feature: 'Extra comfortable seating',
      price: 95,
      seats: 3,
      wait: 7,
    ),
    _Ride(
      name: 'Standard Ride',
      summary: 'Standard',
      art: 'ride_taxi',
      icon: AppIcons.taxi,
      feature: 'Standard transportation',
      price: 80,
      seats: 3,
      wait: 4,
    ),
  ];

  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final ride = _rides[_selected];
    return AppScreen(
      title: 'Choose Your Ride',
      subtitle: 'Select the vehicle that suits your journey.',
      whiteFooter: true,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const AppIcon(
                AppIcons.clock,
                size: 18,
                color: AppColors.emeraldText,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TrText(
                  'Estimated Trip: 25 min',
                  style: AppText.medium(14.5),
                ),
              ),
              Flexible(
                child: TextLink(
                  trf('{0} · EGP {1}', [ride.summary, ride.price]),
                  size: 13.5,
                  color: AppColors.textSoft,
                  onTap: () => go(context, Routes.matching),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AppButton('Continue', onTap: () => go(context, Routes.preferences)),
        ],
      ),
      children: [
        const MapPreview(
          'map_route',
          label: 'Route preview from your pickup in Nasr City to Cairo '
              'University',
        ),
        const SizedBox(height: 24),
        for (var i = 0; i < _rides.length; i++) ...[
          _rideCard(i),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _rideCard(int i) {
    final ride = _rides[i];
    final card = AppCard(
      selected: i == _selected,
      radius: 22,
      padding: const EdgeInsets.all(14),
      onTap: () => setState(() => _selected = i),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Art(ride.art, width: 76, height: 54),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText(ride.name, style: AppText.semi(16)),
                    Row(
                      children: [
                        AppIcon(
                          ride.icon,
                          size: 14,
                          color: ride.recommended
                              ? AppColors.emeraldText
                              : AppColors.textSoft,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: TrText(
                            ride.feature,
                            style: AppText.medium(
                              13,
                              color: ride.recommended
                                  ? AppColors.emeraldText
                                  : AppColors.textSoft,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TrText(trf('EGP {0}', [ride.price]), style: AppText.semi(16)),
                  const SizedBox(height: 4),
                  SelectMark(on: i == _selected, radio: true, size: 24),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Pill(
                trf('{0} passengers', [ride.seats]),
                icon: AppIcons.people,
                tone: Tone.neutral,
              ),
              Pill(trf('Arrives in {0} min', [ride.wait]), icon: AppIcons.clock),
            ],
          ),
        ],
      ),
    );
    if (!ride.recommended) return card;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        card,
        const PositionedDirectional(
          top: -12,
          end: 16,
          child: Pill('Recommended', icon: AppIcons.starSolid, filled: true),
        ),
      ],
    );
  }
}
