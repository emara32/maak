import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../l10n/tr.dart';
import '../maps/map_service.dart';
import '../maps/places.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'app_icons.dart';

/// Moves the live map of the screen on top.
class MapRemote extends ChangeNotifier {
  MapRemote._();

  static final instance = MapRemote._();

  /// Steps to zoom, or null to go back to the first view.
  double? step;

  /// A place to go to. Used once.
  LatLng? place;

  void _send({double? step, LatLng? place}) {
    this.step = step;
    this.place = place;
    notifyListeners();
  }

  void zoom(double step) => _send(step: step);
  void recenter() => _send();
  void show(LatLng place) => _send(place: place);
}

/// A street map with real places and roads.
class LiveMap extends StatefulWidget {
  const LiveMap(
    this.scene, {
    super.key,
    required this.label,
    this.routeColor = AppColors.turquoise,
    this.page = false,
    this.onPick,
  });

  /// Tests turn this off, and the app then shows its drawn maps.
  static bool enabled = true;

  /// Where the street pictures come from. Tests replace it.
  static TileProvider Function() tiles =
      () => NetworkTileProvider(silenceExceptions: true);

  final MapScene scene;

  /// Read by screen readers.
  final String label;
  final Color routeColor;

  /// Fills the screen behind a bar and a sheet, and can be moved by hand.
  final bool page;

  /// Set when the person chooses a place: the map moves under a fixed pin.
  final ValueChanged<LatLng>? onPick;

  /// How far down the map the fixed pin stands.
  static const pinHeight = 0.32;

  @override
  State<LiveMap> createState() => _LiveMapState();
}

class _LiveMapState extends State<LiveMap> {
  final _map = MapController();
  late final TileProvider _tiles = LiveMap.tiles();
  List<LatLng>? _road;
  bool _ready = false;
  Timer? _rest;

  bool get _picks => widget.onPick != null;

  @override
  void initState() {
    super.initState();
    MapRemote.instance.addListener(_obey);
    _findRoad();
  }

  @override
  void didUpdateWidget(LiveMap old) {
    super.didUpdateWidget(old);
    if (old.scene != widget.scene) {
      _road = null;
      _findRoad();
      WidgetsBinding.instance.addPostFrameCallback((_) => _firstView());
    }
  }

  @override
  void dispose() {
    MapRemote.instance.removeListener(_obey);
    _rest?.cancel();
    _map.dispose();
    super.dispose();
  }

  Future<void> _findRoad() async {
    final scene = widget.scene;
    final from = scene.from;
    final to = scene.to;
    if (from == null || to == null) return;
    final road = await MapService.road(from, to);
    if (!mounted || road == null || scene != widget.scene) return;
    setState(() => _road = road);
    _firstView();
  }

  void _obey() {
    if (!_ready || !mounted) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    final remote = MapRemote.instance;
    final MapCamera camera = _map.camera;
    final place = remote.place;
    final step = remote.step;
    if (place != null) {
      _map.move(place, 16.5, offset: _lift);
      _picked();
    } else if (step != null) {
      final zoom = (camera.zoom + step).clamp(4.0, 18.5);
      if (_picks) {
        _map.move(_target, zoom, offset: _lift);
      } else {
        _map.move(camera.center, zoom);
      }
    } else {
      _firstView();
      _picked();
    }
  }

  /// From the middle of the map up to the fixed pin.
  Offset get _lift => _picks
      ? Offset(
          0,
          _map.camera.nonRotatedSize.height * (LiveMap.pinHeight - 0.5),
        )
      : Offset.zero;

  /// The place under the fixed pin.
  LatLng get _target {
    final size = _map.camera.nonRotatedSize;
    return _map.camera.screenOffsetToLatLng(
      Offset(size.width / 2, size.height * LiveMap.pinHeight),
    );
  }

  void _picked() {
    if (!_picks) return;
    _rest?.cancel();
    // Waits until the map rests, so an address is not asked for on the way.
    _rest = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) widget.onPick?.call(_target);
    });
  }

  void _firstView() {
    if (!_ready || !mounted) return;
    final points = [
      for (final pin in widget.scene.pins) pin.at,
      ...?_road,
    ];
    final size = _map.camera.nonRotatedSize;
    if (points.length == 1) {
      final lift = _picks
          ? _lift
          : Offset(0, widget.page ? -size.height * 0.15 : 0);
      _map.move(points.first, 15.5, offset: lift);
      return;
    }
    final wide = widget.page ? 56.0 : 44.0;
    _map.fitCamera(
      CameraFit.coordinates(
        coordinates: points,
        maxZoom: 16,
        padding: widget.page
            ? EdgeInsets.fromLTRB(
                wide,
                size.height * 0.24,
                wide,
                size.height * 0.5,
              )
            : EdgeInsets.fromLTRB(wide, 48, wide, 22),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scene = widget.scene;
    final from = scene.from;
    final to = scene.to;
    final map = FlutterMap(
      mapController: _map,
      options: MapOptions(
        initialCenter: scene.pins.first.at,
        initialZoom: scene.pins.length == 1 ? 15.5 : 13,
        minZoom: 4,
        maxZoom: 18.5,
        backgroundColor: AppColors.mapLand,
        interactionOptions: InteractionOptions(
          flags: widget.page || _picks
              ? InteractiveFlag.all & ~InteractiveFlag.rotate
              : InteractiveFlag.none,
        ),
        // The map reports its size once more after this call and would drop
        // the streets of a view set now, so the first view waits a frame.
        onMapReady: () => WidgetsBinding.instance
          ..addPostFrameCallback((_) {
            if (!mounted) return;
            _ready = true;
            _firstView();
          })
          ..scheduleFrame(),
        onPositionChanged: (_, byHand) {
          if (byHand) _picked();
        },
      ),
      children: [
        TileLayer(
          urlTemplate: MapServers.tiles,
          userAgentPackageName: 'com.maak.maak',
          tileProvider: _tiles,
          maxNativeZoom: 19,
          tileBuilder: AppColor.dark ? _night : null,
        ),
        if (scene.busy.isNotEmpty)
          CircleLayer(
            circles: [
              for (final (at, metres, strength) in scene.busy)
                CircleMarker(
                  point: at,
                  radius: metres,
                  useRadiusInMeter: true,
                  color:
                      AppColors.gold.withAlpha((255 * strength).round()),
                ),
            ],
          ),
        if (from != null && to != null)
          PolylineLayer(
            polylines: [
              Polyline(
                points: _road ?? [from, to],
                strokeWidth: 6,
                color: widget.routeColor,
                borderStrokeWidth: 2.5,
                borderColor: AppColors.onDark,
              ),
            ],
          ),
        if (!_picks)
          MarkerLayer(
            markers: [
              for (final pin in scene.pins)
                if (pin.kind == PinKind.van)
                  Marker(
                    point: pin.at,
                    width: 64,
                    height: 64,
                    child: const _Van(),
                  )
                else
                  Marker(
                    point: pin.at,
                    width: 210,
                    height: 52,
                    alignment: Alignment.topCenter,
                    child: _Label(pin),
                  ),
            ],
          ),
      ],
    );
    return Semantics(
      image: true,
      label: tr(widget.label),
      excludeSemantics: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          map,
          if (_picks)
            LayoutBuilder(
              builder: (context, box) => Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    // The tip of the pin touches the chosen place.
                    top: box.maxHeight * LiveMap.pinHeight - 46,
                    child: const IgnorePointer(
                      child: AppIcon(
                        AppIcons.pinFilled,
                        size: 50,
                        color: AppColors.errorRed,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (!widget.page && !_picks)
            const PositionedDirectional(
              bottom: 0,
              start: 0,
              child: MapCredit(),
            ),
        ],
      ),
    );
  }

  /// Turns the light street pictures dark and keeps their colours.
  static Widget _night(BuildContext context, Widget tile, TileImage image) {
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix([
        -0.2126, -0.7152, -0.0722, 0, 255, //
        -0.2126, -0.7152, -0.0722, 0, 255, //
        -0.2126, -0.7152, -0.0722, 0, 255, //
        0, 0, 0, 1, 0, //
      ]),
      child: tile,
    );
  }
}

/// Names the source of the map. OpenStreetMap asks for it to stay in sight.
class MapCredit extends StatelessWidget {
  const MapCredit({super.key});

  @override
  Widget build(BuildContext context) {
    if (!LiveMap.enabled) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      color: AppColors.white.withAlpha(215),
      child: Text(
        '© OpenStreetMap contributors',
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
        style: AppText.regular(10, color: AppColors.text),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.pin);

  final MapPin pin;

  @override
  Widget build(BuildContext context) {
    final (Color back, Color ink) = switch (pin.kind) {
      PinKind.end => (const Color(0xFF07585A), AppColors.onDark),
      PinKind.busy => (AppColors.gold, AppColors.deepTeal),
      _ => (AppColors.emerald, AppColors.deepTeal),
    };
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
            decoration: BoxDecoration(
              color: back,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.onDark, width: 2),
            ),
            child: Text(
              tr(pin.label),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textScaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.25),
              style: AppText.semi(12.5, color: ink, height: 1.4),
            ),
          ),
        ),
        CustomPaint(size: const Size(14, 9), painter: _Tip(back)),
      ],
    );
  }
}

class _Tip extends CustomPainter {
  const _Tip(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
        Path()
          ..lineTo(size.width / 2, size.height)
          ..lineTo(size.width, 0)
          ..close(),
        Paint()..color = color,
      );

  @override
  bool shouldRepaint(_Tip old) => old.color != color;
}

class _Van extends StatelessWidget {
  const _Van();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.turquoise.withAlpha(56),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF07585A),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.onDark, width: 3),
          ),
          child: const AppIcon(AppIcons.van, size: 22, color: AppColors.onDark),
        ),
      ),
    );
  }
}
