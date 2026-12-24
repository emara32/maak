import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 18 - Trip in progress
class TripProgressScreen extends StatelessWidget {
  const TripProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MapPage(
      map: const MapBackground(
        'map_progress',
        aspectRatio: 432 / 640,
        label: 'Live map of your trip to Cairo University',
      ),
      bar: Row(
        children: [
          const SizedBox(width: 6),
          const LiveDot(size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: TrText('Your Trip is in Progress', style: AppText.semi(15.5)),
          ),
          CircleButton(
            AppIcons.locate,
            label: 'Recenter map',
            size: 44,
            background: AppColors.turquoiseTint,
            color: AppColors.turquoiseText,
            onTap: () => showMessage(context, 'Map centred on your ride.'),
          ),
        ],
      ),
      sheet: MapSheet(
        handleLabel: 'Show the full map',
        onHandleTap: () => swap(context, Routes.tracking),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText('On Your Way', style: AppText.semi(20)),
                    Text.rich(
                      TextSpan(
                        text: '${tr('Destination')}: ',
                        style: AppText.regular(14.5),
                        children: [
                          TextSpan(
                            text: tr('Cairo University'),
                            style: AppText.semi(14.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Stands in for the "trip finished" event from the server.
              ChoiceTag(
                'ETA 10:35 AM',
                onTap: () => go(context, Routes.completed),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            children: [
              _figure('15 min', 'remaining', AppColors.emeraldText),
              _figure('7 km', 'to go', AppColors.text),
            ],
          ),
          const SizedBox(height: 6),
          const _TripBar(progress: 0.45),
          const SizedBox(height: 8),
          const DriverContactRow(detail: 'Toyota Hiace', rating: '4.9'),
          const SizedBox(height: 10),
          AppCard(
            radius: 18,
            color: AppColors.mintSurface,
            line: AppColors.mintBorder,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const IconTile(
                      AppIcons.wheelchair,
                      filled: true,
                      size: 26,
                      radius: 8,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TrText(
                        'Your Accessibility Preferences Are Active',
                        style: AppText.semi(14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  children: [
                    for (final need in const [
                      'Wheelchair Ramp',
                      'Boarding Assistance',
                      'Written Communication',
                    ])
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AppIcon(
                            AppIcons.checkCircle,
                            size: 16,
                            color: AppColors.emeraldText,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: TrText(need, style: AppText.medium(13.5)),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  'Emergency SOS',
                  kind: ButtonKind.danger,
                  icon: AppIcons.shieldAlert,
                  height: 52,
                  fontSize: 15,
                  onTap: () => go(context, Routes.emergency),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  'Share Live Trip',
                  kind: ButtonKind.outlined,
                  icon: AppIcons.share,
                  height: 52,
                  fontSize: 15,
                  onTap: () => go(context, Routes.shareTrip),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _figure(String value, String unit, Color color) {
    return Text.rich(
      TextSpan(
        text: tr(value),
        style: AppText.semi(17, color: color),
        children: [TextSpan(text: ' ${tr(unit)}', style: AppText.regular(14))],
      ),
    );
  }
}

/// How far along the route the van is.
class _TripBar extends StatelessWidget {
  const _TripBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    Widget line(Color color) => Container(
          height: 7,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        );
    return Semantics(
      label: tr('Trip progress'),
      value: '${(progress * 100).round()}%',
      child: SizedBox(
        height: 24,
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            line(AppColors.neutral),
            FractionallySizedBox(
              widthFactor: progress,
              child: line(AppColors.emerald),
            ),
            Align(
              alignment: AlignmentDirectional(progress * 2 - 1, 0),
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.turquoise,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 3),
                  boxShadow: AppShadows.floating,
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: AppColors.deepTeal,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
