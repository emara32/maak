import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../settings/app_settings.dart';

/// Free public map servers. They are meant for trying the app and for light
/// use, so change these addresses before the app has many users.
abstract final class MapServers {
  static const tiles = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const roads = 'router.project-osrm.org';
  static const addresses = 'nominatim.openstreetmap.org';
  static const headers = {'User-Agent': 'MAAK/1.2 (com.maak.maak)'};
}

/// Finds roads and addresses.
abstract final class MapService {
  static final Map<String, List<LatLng>> _roads = {};
  static final Map<String, String> _addresses = {};

  static Future<Map<String, dynamic>?> _get(Uri address) async {
    try {
      final answer = await http
          .get(address, headers: MapServers.headers)
          .timeout(const Duration(seconds: 8));
      if (answer.statusCode != 200) return null;
      return jsonDecode(utf8.decode(answer.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      return null; // No internet, or the server is busy.
    }
  }

  /// The road between two points, or null when it cannot be found.
  static Future<List<LatLng>?> road(LatLng from, LatLng to) async {
    final ends = '${from.longitude},${from.latitude};'
        '${to.longitude},${to.latitude}';
    final known = _roads[ends];
    if (known != null) return known;
    final data = await _get(
      Uri.https(MapServers.roads, '/route/v1/driving/$ends', {
        'overview': 'full',
        'geometries': 'geojson',
      }),
    );
    try {
      final routes = data!['routes'] as List;
      final line = (routes.first as Map)['geometry'] as Map;
      final points = [
        for (final point in line['coordinates'] as List)
          LatLng(
            ((point as List)[1] as num).toDouble(),
            (point[0] as num).toDouble(),
          ),
      ];
      if (points.length < 2) return null;
      return _roads[ends] = points;
    } catch (_) {
      return null;
    }
  }

  /// A short address for a point, in the language of the app.
  static Future<String?> address(LatLng at) async {
    final language = AppSettings.instance.language;
    // Four decimals are about ten metres.
    final lat = at.latitude.toStringAsFixed(4);
    final lon = at.longitude.toStringAsFixed(4);
    final key = '$language $lat $lon';
    final known = _addresses[key];
    if (known != null) return known;
    final data = await _get(
      Uri.https(MapServers.addresses, '/reverse', {
        'format': 'jsonv2',
        'lat': lat,
        'lon': lon,
        'zoom': '18',
        'accept-language': language,
      }),
    );
    final parts = data?['address'];
    if (parts is! Map) return null;
    String? first(List<String> names) {
      for (final name in names) {
        final value = parts[name];
        if (value is String && value.isNotEmpty) return value;
      }
      return null;
    }

    final number = first(const ['house_number']);
    final street = first(const ['road', 'pedestrian', 'amenity', 'building']);
    final area =
        first(const ['suburb', 'neighbourhood', 'city_district', 'village']);
    final city = first(const ['city', 'town', 'state']);
    final words = <String>{
      if (street != null) number == null ? street : '$number $street',
      if (area != null) area,
      if (city != null) city,
    };
    if (words.isEmpty) return null;
    return _addresses[key] =
        words.join(AppSettings.instance.isArabic ? '، ' : ', ');
  }
}

enum GpsProblem { off, denied, blocked, failed }

/// Asks the phone where it is.
abstract final class Gps {
  static Future<Position> _position() async {
    const limit = Duration(seconds: 15);
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: limit),
      );
    } catch (_) {
      if (defaultTargetPlatform != TargetPlatform.android) rethrow;
      // Google's location service is missing or was refused, so the phone's
      // own GPS is asked.
      return Geolocator.getCurrentPosition(
        locationSettings: AndroidSettings(
          forceLocationManager: true,
          timeLimit: limit,
        ),
      );
    }
  }

  /// Gives the place, or the reason it is not known.
  static Future<(LatLng?, GpsProblem?)> find() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return (null, GpsProblem.off);
      }
      var allowed = await Geolocator.checkPermission();
      if (allowed == LocationPermission.denied) {
        allowed = await Geolocator.requestPermission();
      }
      if (allowed == LocationPermission.deniedForever) {
        return (null, GpsProblem.blocked);
      }
      if (allowed == LocationPermission.denied) {
        return (null, GpsProblem.denied);
      }
      final here = await _position();
      return (LatLng(here.latitude, here.longitude), null);
    } catch (_) {
      return (null, GpsProblem.failed);
    }
  }
}
