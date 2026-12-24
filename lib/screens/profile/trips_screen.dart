import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

class _Trip {
  const _Trip({
    required this.date,
    required this.pickup,
    required this.destination,
    this.ride,
    this.fare,
  });

  final String date;
  final String pickup;
  final String destination;

  /// Empty for cancelled trips.
  final String? ride;
  final String? fare;

  bool get cancelled => fare == null;
}

/// 25 - My trips
class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  static const _trips = [
    _Trip(
      date: '14 December 2026',
      pickup: 'Nasr City, Cairo',
      destination: 'Cairo University',
      ride: 'Accessible Van',
      fare: 'EGP 120',
    ),
    _Trip(
      date: '12 December 2026',
      pickup: 'Home@@place',
      destination: 'City Stars Mall',
      ride: 'Comfort Ride',
      fare: 'EGP 95',
    ),
    _Trip(
      date: '10 December 2026',
      pickup: 'Nasr City',
      destination: 'Cairo International Airport',
    ),
  ];

  /// 0 shows all, 1 completed, 2 cancelled.
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final trip in _trips)
        if (_filter == 0 || trip.cancelled == (_filter == 2)) trip,
    ];
    return AppScreen(
      title: 'My Trips',
      showBack: false,
      tab: 1,
      actions: [
        CircleButton.onBand(
          AppIcons.search,
          label: 'Search trips',
          onTap: () => showMessage(context, 'Search by place or date.'),
        ),
        CircleButton.onBand(
          AppIcons.filter,
          label: 'Filter trips',
          onTap: () =>
              showMessage(context, 'Use the tabs to filter your trips.'),
        ),
      ],
      children: [
        SegmentBar(
          labels: const ['All', 'Completed', 'Cancelled'],
          index: _filter,
          onChanged: (index) => setState(() => _filter = index),
        ),
        const SizedBox(height: 14),
        for (final trip in shown) ...[
          _tripCard(trip),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  Widget _tripCard(_Trip trip) {
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              const AppIcon(
                AppIcons.calendar,
                size: 16,
                color: AppColors.textSoft,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: TrText(
                  trip.date,
                  style: AppText.medium(13.5, color: AppColors.textSoft),
                ),
              ),
              Pill(
                trip.cancelled ? 'Cancelled' : 'Completed',
                tone: trip.cancelled ? Tone.red : Tone.emerald,
                icon: trip.cancelled ? AppIcons.close : AppIcons.check,
                size: 13,
              ),
            ],
          ),
          const SizedBox(height: 8),
          RouteSteps(pickup: trip.pickup, destination: trip.destination),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: AppColors.border),
          ),
          Row(
            children: [
              if (trip.ride == null)
                Expanded(child: TrText('No charge', style: AppText.regular(14)))
              else ...[
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Pill(trip.ride!, tone: Tone.neutral),
                  ),
                ),
                const SizedBox(width: 6),
                TrText(trip.fare!, style: AppText.semi(16)),
              ],
              const SizedBox(width: 10),
              AppButton(
                'View Details',
                kind: ButtonKind.mint,
                trailing: AppIcons.chevronRight,
                height: 44,
                fontSize: 14,
                expand: false,
                onTap: () => go(context, Routes.receipt),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
