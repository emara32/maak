import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 13 - Confirm your ride
class ConfirmScreen extends StatelessWidget {
  const ConfirmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Confirm Your Ride',
      whiteFooter: true,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppButton(
            'Confirm Booking',
            trailing: AppIcons.arrowRight,
            onTap: () => go(context, Routes.finding),
          ),
          const SizedBox(height: 4),
          AppButton(
            'Edit Ride Details',
            kind: ButtonKind.text,
            height: 46,
            onTap: () => go(context, Routes.rideSelect),
          ),
        ],
      ),
      children: [
        const AppCard(
          child: RouteSteps(
            pickup: 'Nasr City, Cairo',
            destination: 'Cairo University, Giza',
          ),
        ),
        const SizedBox(height: 10),
        const AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Art('ride_van', width: 76, height: 54),
                  SizedBox(width: 14),
                  Expanded(
                    child: LabelValue(
                      'Selected Vehicle',
                      'Accessible Van',
                      valueSize: 17,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  Pill('Wheelchair Ramp'),
                  Pill('Extra Passenger Space', tone: Tone.turquoise),
                ],
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(height: 1, color: AppColors.border),
              ),
              StatsRow([
                ('Est. Duration', '25 min'),
                ('Est. Distance', '12 km'),
                ('Est. Fare', 'EGP 120'),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 10),
        AppCard(
          color: AppColors.mintSurface,
          line: AppColors.emerald,
          child: Column(
            children: [
              Row(
                children: [
                  const IconTile(
                    AppIcons.wheelchair,
                    filled: true,
                    size: 34,
                    radius: 11,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TrText(
                      'Your Assistance Preferences',
                      style: AppText.semi(16),
                    ),
                  ),
                  CircleButton(
                    AppIcons.edit,
                    label: 'Edit assistance preferences',
                    size: 44,
                    radius: 14,
                    onTap: () => go(context, Routes.preferences),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const CheckLine('Wheelchair Ramp'),
              const CheckLine('Assistance During Boarding'),
              const CheckLine('Written Communication'),
            ],
          ),
        ),
        const SizedBox(height: 10),
        AppCard(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 10, 6),
          child: Row(
            children: [
              const IconTile(AppIcons.cash, tone: Tone.gold, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: '${tr('Payment Method')}: ',
                    style: AppText.medium(15),
                    children: [
                      TextSpan(text: tr('Cash'), style: AppText.semi(15)),
                    ],
                  ),
                ),
              ),
              TextLink('Change', onTap: () => go(context, Routes.payment)),
            ],
          ),
        ),
      ],
    );
  }
}
