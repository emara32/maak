import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 15 - Driver details
class DriverDetailsScreen extends StatelessWidget {
  const DriverDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Your Driver',
      actions: const [
        Pill('Confirmed', dot: true, size: 13, background: AppColors.softMint),
      ],
      whiteFooter: true,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppIcon(
                AppIcons.clock,
                size: 18,
                color: AppColors.emeraldText,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    text: '${tr('Driver arriving in')} ',
                    style: AppText.medium(15),
                    children: [
                      TextSpan(
                        text: tr('5 minutes'),
                        style: AppText.semi(15, color: AppColors.emeraldText),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppButton(
            'Track My Ride',
            icon: AppIcons.navigation,
            onTap: () => go(context, Routes.arriving),
          ),
        ],
      ),
      children: [
        const MapPreview(
          'map_driver',
          height: 150,
          label: 'Map showing your driver close to your pickup point',
        ),
        const SizedBox(height: 12),
        _driverCard(),
        const SizedBox(height: 12),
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
                    size: 32,
                    radius: 10,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TrText(
                      'Your Ride is Ready',
                      style: AppText.semi(16),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const CheckLine('Wheelchair Ramp Available'),
              const CheckLine('Extra Passenger Space'),
              const CheckLine('Boarding Assistance Available'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AppButton(
                'Call Driver',
                kind: ButtonKind.mint,
                icon: AppIcons.phone,
                onTap: () => callDriver(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppButton(
                'Message Driver',
                kind: ButtonKind.turquoise,
                icon: AppIcons.chat,
                onTap: () => go(context, Routes.comms),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _driverCard() {
    return AppCard(
      radius: 22,
      shadow: true,
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  const Avatar('avatar_driver', size: 60),
                  PositionedDirectional(
                    end: -2,
                    bottom: -2,
                    child: Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.emerald,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.onDark, width: 2),
                      ),
                      child: const AppIcon(
                        AppIcons.check,
                        size: 12,
                        stroke: 3.4,
                        color: AppColors.deepTeal,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TrText('Ahmed Mohamed', style: AppText.semi(18)),
                        const RatingBadge('4.9'),
                      ],
                    ),
                    TrText(
                      'Experienced Accessible Ride Driver',
                      style: AppText.regular(13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: AppColors.border),
          ),
          Row(
            children: [
              Container(
                width: 80,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.turquoiseTint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Art('van_white', width: 70, height: 50),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const LabelValue('Vehicle', 'Toyota Hiace', valueSize: 15),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(
                          child: LabelValue('Color', 'White', valueSize: 15),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TrText(
                                'Plate',
                                style: AppText.medium(
                                  12,
                                  color: AppColors.textSoft,
                                ),
                              ),
                              const PlateBadge('ABC 1234'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
