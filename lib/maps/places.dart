import 'package:latlong2/latlong.dart';

/// What stands at a point of a live map.
enum PinKind { place, end, busy, van }

class MapPin {
  const MapPin(this.at, [this.label = '', this.kind = PinKind.place]);

  final LatLng at;
  final String label;
  final PinKind kind;
}

/// The points, busy areas and road that one screen shows on the live map.
///
/// These are the places of the sample trip. When the app is connected to the
/// API, build a scene from the trip it returns.
class MapScene {
  const MapScene(this.pins, {this.from, this.to, this.busy = const []});

  final List<MapPin> pins;

  /// Both ends of the road to draw, if there is one.
  final LatLng? from;
  final LatLng? to;

  /// Busy areas: centre, radius in metres and strength.
  final List<(LatLng, double, double)> busy;

  static const _home = LatLng(30.0605, 31.3405);
  static const _university = LatLng(30.0276, 31.2101);
  static const _van = LatLng(30.0668, 31.3489);
  static const _halfway = LatLng(30.0640, 31.2790);

  static const select = MapScene([MapPin(_home)]);
  static const near = MapScene([MapPin(_home, '', PinKind.van)]);

  static const arriving = MapScene(
    [MapPin(_home, 'Pickup'), MapPin(_van, '', PinKind.van)],
    from: _van,
    to: _home,
  );
  static const arrived = MapScene([
    MapPin(LatLng(30.0607, 31.3409), '', PinKind.van),
    MapPin(_home, 'Pickup'),
  ]);
  static const riding = MapScene(
    [
      MapPin(_university, 'Cairo University', PinKind.end),
      MapPin(_halfway, '', PinKind.van),
    ],
    from: _halfway,
    to: _university,
  );
  static const trip = MapScene(
    [
      MapPin(_home, 'Pickup'),
      MapPin(_university, 'Cairo University', PinKind.end),
    ],
    from: _home,
    to: _university,
  );
  static const saved = MapScene([
    MapPin(_home, 'Home@@place'),
    MapPin(_university, 'Cairo University', PinKind.end),
    MapPin(LatLng(30.1120, 31.3990), 'Cairo International Airport'),
  ]);
  static const requests = MapScene([
    MapPin(_home, '', PinKind.van),
    MapPin(LatLng(30.0560, 31.3290), 'EGP 120'),
    MapPin(LatLng(30.0660, 31.3530), 'EGP 90'),
    MapPin(LatLng(30.0530, 31.3500), 'EGP 75'),
  ]);
  static const demand = MapScene(
    [
      MapPin(LatLng(30.0730, 31.3456), 'High', PinKind.busy),
      MapPin(LatLng(30.0590, 31.3330), 'Medium', PinKind.busy),
      MapPin(LatLng(30.0550, 31.3470), '', PinKind.van),
    ],
    busy: [
      (LatLng(30.0730, 31.3456), 900, 0.38),
      (LatLng(30.0590, 31.3330), 650, 0.24),
    ],
  );

  /// The scene that replaces each drawn map of the passenger screens.
  static const byName = {
    'map_select': select,
    'map_arriving': arriving,
    'map_driver': arriving,
    'map_tracking': riding,
    'map_progress': riding,
    'map_share': riding,
    'map_route': trip,
    'map_places': saved,
  };
}
