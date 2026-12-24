import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../l10n/tr.dart';
import '../routing/driver_routes.dart';
import '../routing/routes.dart';
import 'access.dart';
import 'app_settings.dart';

/// Reads text aloud with the voice of the phone.
abstract final class Voice {
  static const _channel = MethodChannel('maak/voice');

  static Future<void> speak(String text) async {
    final settings = AppSettings.instance;
    try {
      await _channel.invokeMethod<void>('speak', {
        'text': text,
        'language': settings.language,
        'rate': const [0.7, 1.0, 1.35][settings.access.voiceSpeed],
      });
    } catch (_) {
      // This phone has no voice. The text is still on the screen.
    }
  }
}

/// Says where the ride is each time one of these screens opens, while voice
/// guidance is on.
class VoiceGuide extends NavigatorObserver {
  static const _words = {
    Routes.finding: 'Searching for Drivers...',
    Routes.driverDetails: 'Your Ride is Ready',
    Routes.arriving: 'Your driver is arriving in 3 minutes.',
    Routes.tracking: "You're on Your Way",
    Routes.completed: "You've Arrived!",
    Routes.emergency: 'Emergency Assistance',
    DriverRoutes.toPickup: 'Route to the pickup point',
    DriverRoutes.arrived: 'You are at the pickup point',
    DriverRoutes.activeTrip: 'Trip in progress',
  };

  void _say(Route<dynamic>? route) {
    if (!AppSettings.instance.access.has(Access.voiceGuidance)) return;
    final words = _words[route?.settings.name];
    if (words != null) Voice.speak(tr(words));
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _say(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _say(newRoute);
}
