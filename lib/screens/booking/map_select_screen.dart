import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 10 - Select location
class MapSelectScreen extends StatefulWidget {
  const MapSelectScreen({super.key});

  @override
  State<MapSelectScreen> createState() => _MapSelectScreenState();
}

class _MapSelectScreenState extends State<MapSelectScreen> {
  double _zoom = 1;

  void _setZoom(double value) => setState(() => _zoom = value.clamp(1.0, 1.75));

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: Column(
        children: [
          HeaderBand(
            child: Column(
              children: [
                const HeaderRow(title: 'Select Location'),
                const SizedBox(height: 16),
                SearchField(
                  hint: 'Search for a place or address',
                  onSubmitted: (_) => go(context, Routes.search),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: MapBackground(
                    'map_select',
                    aspectRatio: 432 / 770,
                    label: 'Street map of Nasr City with the chosen location '
                        'marked',
                    scale: _zoom,
                  ),
                ),
                Positioned(
                  top: 24,
                  right: AppTheme.margin,
                  child: ZoomControls(
                    onIn: () => _setZoom(_zoom + 0.25),
                    onOut: () => _setZoom(_zoom - 0.25),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: safeBottom + 8,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      CircleButton(
                        AppIcons.locate,
                        label: 'Center map on my location',
                        size: 52,
                        shadow: true,
                        color: AppColors.turquoiseText,
                        onTap: () => _setZoom(1),
                      ),
                      const SizedBox(height: 16),
                      _addressCard(context),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _addressCard(BuildContext context) {
    return AppCard(
      radius: 26,
      shadow: true,
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            children: [
              const IconTile(AppIcons.pinFilled, size: 44, radius: 14),
              const SizedBox(width: 12),
              const Expanded(
                child: LabelValue(
                  'Selected Location',
                  '12 El Nasr Street, Nasr City, Cairo',
                  valueSize: 15,
                ),
              ),
              CircleButton(
                AppIcons.edit,
                label: 'Edit address',
                size: 44,
                radius: 12,
                background: AppColors.neutral,
                onTap: () => go(context, Routes.search),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppButton(
            'Confirm Location',
            onTap: () => go(context, Routes.rideSelect),
          ),
          const SizedBox(height: 10),
          AppButton(
            'Use My Current Location',
            kind: ButtonKind.outlined,
            height: 50,
            icon: AppIcons.navigation,
            onTap: () => showMessage(
              context,
              'Using your current location: Nasr City, Cairo.',
            ),
          ),
        ],
      ),
    );
  }
}
