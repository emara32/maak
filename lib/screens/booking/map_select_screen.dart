import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../maps/map_service.dart';
import '../../widgets/widgets.dart';

/// 10 - Select location
class MapSelectScreen extends StatefulWidget {
  const MapSelectScreen({super.key});

  @override
  State<MapSelectScreen> createState() => _MapSelectScreenState();
}

class _MapSelectScreenState extends State<MapSelectScreen> {
  static const _mapLabel =
      'Street map of Nasr City with the chosen location marked';

  double _zoom = 1;
  String _address = '12 El Nasr Street, Nasr City, Cairo';
  int _search = 0;
  bool _locating = false;

  void _setZoom(double value) => setState(() => _zoom = value.clamp(1.0, 1.75));

  void _zoomBy(int step) {
    MapRemote.instance.zoom(step.toDouble());
    _setZoom(_zoom + 0.25 * step);
  }

  /// Writes the address of the place under the pin.
  Future<void> _pick(LatLng place) async {
    final search = ++_search;
    setState(() => _address = 'Finding the address…');
    final address = await MapService.address(place);
    // A newer place was chosen while this one was looked up.
    if (!mounted || search != _search) return;
    setState(
      () => _address = address ??
          '${place.latitude.toStringAsFixed(5)}, '
              '${place.longitude.toStringAsFixed(5)}',
    );
  }

  Future<void> _useMyPlace() async {
    if (!LiveMap.enabled) {
      _setZoom(1);
      showMessage(context, 'Using your current location: Nasr City, Cairo.');
      return;
    }
    if (_locating) return;
    _locating = true;
    showMessage(context, 'Finding your location…');
    final (place, problem) = await Gps.find();
    _locating = false;
    if (!mounted) return;
    if (place != null) {
      MapRemote.instance.show(place);
      showMessage(context, 'The map now shows your current location.');
      return;
    }
    showMessage(
      context,
      switch (problem) {
        GpsProblem.off => 'Turn on location in your phone, then try again.',
        GpsProblem.blocked =>
          "Allow location for MA'AK in your phone settings, then try again.",
        GpsProblem.denied =>
          'Without location access, move the map to choose the place.',
        _ => 'Your location was not found. Move the map to choose the place.',
      },
    );
  }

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
                  child: LiveMap.enabled
                      ? LiveMap(
                          MapScene.select,
                          label: _mapLabel,
                          onPick: _pick,
                        )
                      : MapBackground(
                          'map_select',
                          aspectRatio: 432 / 770,
                          label: _mapLabel,
                          scale: _zoom,
                        ),
                ),
                Positioned(
                  top: 24,
                  right: AppTheme.margin,
                  child: ZoomControls(
                    onIn: () => _zoomBy(1),
                    onOut: () => _zoomBy(-1),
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
                        onTap: _useMyPlace,
                      ),
                      const SizedBox(height: 10),
                      const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: MapCredit(),
                      ),
                      const SizedBox(height: 4),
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
              Expanded(
                child: LabelValue(
                  'Selected Location',
                  _address,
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
            onTap: _useMyPlace,
          ),
        ],
      ),
    );
  }
}
