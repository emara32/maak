import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 16 - Driver arriving
class ArrivingScreen extends StatelessWidget {
  const ArrivingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MapPage(
      map: const MapBackground(
        'map_arriving',
        aspectRatio: 432 / 600,
        label: 'Map showing your driver three minutes from your pickup point',
      ),
      bar: Row(
        children: [
          CircleButton(
            AppIcons.arrowBack,
            label: 'Back',
            background: AppColors.neutral,
            onTap: () => goBack(context),
          ),
          const SizedBox(width: 12),
          // Stands in for the "driver has arrived" event from the server.
          Expanded(
            child: Semantics(
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => go(context, Routes.tracking),
                child: TrText(
                  'Your Driver is on the Way',
                  style: AppText.semi(17),
                ),
              ),
            ),
          ),
        ],
      ),
      controls: [
        Positioned(
          right: 24,
          bottom: 20,
          child: CircleButton(
            AppIcons.locate,
            label: 'Recenter map',
            size: 52,
            shadow: true,
            color: AppColors.turquoiseText,
            onTap: () =>
                showMessage(context, 'Map centred on your pickup point.'),
          ),
        ),
      ],
      sheet: MapSheet(
        children: [
          Text.rich(
            TextSpan(
              text: '${tr('Arriving in')} ',
              style: AppText.bold(23),
              children: [
                TextSpan(
                  text: tr('3 Minutes'),
                  style: AppText.bold(23, color: AppColors.emeraldText),
                ),
              ],
            ),
          ),
          TrText(
            'Your driver is approaching your pickup location.',
            style: AppText.regular(14.5),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Avatar('avatar_driver', size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TrText('Ahmed Mohamed', style: AppText.semi(16)),
                        const RatingBadge('4.9'),
                      ],
                    ),
                    TrText('Toyota Hiace – White', style: AppText.regular(13.5)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const PlateBadge('ABC 1234'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  'Call',
                  icon: AppIcons.phone,
                  stacked: true,
                  height: 60,
                  onTap: () => callDriver(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  'Message',
                  kind: ButtonKind.turquoise,
                  icon: AppIcons.chat,
                  stacked: true,
                  height: 60,
                  onTap: () => go(context, Routes.comms),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  'Share Trip',
                  kind: ButtonKind.neutral,
                  icon: AppIcons.share,
                  stacked: true,
                  height: 60,
                  onTap: () => go(context, Routes.shareTrip),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppCard(
            radius: 18,
            color: AppColors.mintSurface,
            line: AppColors.mintBorder,
            padding: const EdgeInsets.all(12),
            child: Row(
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
                    'Your driver has been notified of your accessibility '
                    'requirements.',
                    style: AppText.medium(14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          AppButton(
            'View Driver Details',
            kind: ButtonKind.outlined,
            height: 52,
            trailing: AppIcons.chevronRight,
            onTap: () => go(context, Routes.driverDetails),
          ),
        ],
      ),
    );
  }
}
