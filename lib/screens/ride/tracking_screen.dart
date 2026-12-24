import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 17 - Live trip tracking
class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  double _zoom = 1;

  void _setZoom(double value) => setState(() => _zoom = value.clamp(1.0, 1.75));

  void _zoomBy(int step) {
    MapRemote.instance.zoom(step.toDouble());
    _setZoom(_zoom + 0.25 * step);
  }

  @override
  Widget build(BuildContext context) {
    return MapPage(
      map: MapBackground(
        'map_tracking',
        aspectRatio: 432 / 680,
        label: 'Live map of your route to Cairo University',
        scale: _zoom,
      ),
      bar: Row(
        children: [
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Pill('Trip in Progress', dot: true),
                const SizedBox(height: 3),
                TrText('To Cairo University, Giza', style: AppText.semi(15)),
              ],
            ),
          ),
          CircleButton(
            AppIcons.shieldCheck,
            label: 'Safety center',
            radius: 14,
            background: AppColors.turquoiseTint,
            color: AppColors.turquoiseText,
            onTap: () => go(context, Routes.emergency),
          ),
        ],
      ),
      controls: [
        Positioned(
          top: 16,
          right: 24,
          child: Column(
            children: [
              CircleButton(
                AppIcons.layers,
                label: 'Map layers',
                size: 52,
                radius: 16,
                shadow: true,
                onTap: () => showMessage(context, 'Showing the standard map.'),
              ),
              const SizedBox(height: 10),
              ZoomControls(
                onIn: () => _zoomBy(1),
                onOut: () => _zoomBy(-1),
              ),
            ],
          ),
        ),
        Positioned(
          right: 24,
          bottom: 20,
          child: CircleButton(
            AppIcons.locate,
            label: 'Recenter map',
            size: 52,
            shadow: true,
            color: AppColors.turquoiseText,
            onTap: () {
              MapRemote.instance.recenter();
              _setZoom(1);
            },
          ),
        ),
      ],
      sheet: MapSheet(
        handleLabel: 'Expand trip details',
        onHandleTap: () => swap(context, Routes.tripProgress),
        children: [
          TrText("You're on Your Way", style: AppText.semi(20)),
          const SizedBox(height: 2),
          Row(
            children: [
              const AppIcon(
                AppIcons.pinFilled,
                size: 16,
                color: AppColors.tealInk,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text.rich(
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
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _figure(
                'Estimated Arrival',
                '10:35 AM',
                AppColors.neutral,
                AppColors.text,
              ),
              const SizedBox(width: 10),
              _figure(
                'Remaining Time',
                '15 min',
                AppColors.softMint,
                AppColors.emeraldText,
              ),
            ],
          ),
          const SizedBox(height: 10),
          const DriverContactRow(detail: 'Toyota Hiace · ABC 1234'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  'Share Trip',
                  kind: ButtonKind.outlined,
                  icon: AppIcons.share,
                  height: 52,
                  fontSize: 15,
                  onTap: () => go(context, Routes.shareTrip),
                ),
              ),
              const SizedBox(width: 10),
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
            ],
          ),
        ],
      ),
    );
  }

  Widget _figure(String label, String value, Color background, Color ink) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: LabelValue(label, value, valueSize: 18, valueColor: ink),
      ),
    );
  }
}
