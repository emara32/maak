import 'package:flutter/material.dart';

/// Names of the 43 passenger and sign-in screens, in the order of the design.
abstract final class Routes {
  static const splash = '/';
  static const welcome = '/welcome';
  static const role = '/role';
  static const login = '/login';
  static const register = '/register';
  static const driverLogin = '/driver/login';
  static const driverRegister = '/driver/register';

  static const home = '/home';
  static const search = '/search';
  static const mapSelect = '/map-select';
  static const rideSelect = '/ride-select';
  static const preferences = '/preferences';
  static const confirm = '/confirm';
  static const finding = '/finding';
  static const driverDetails = '/driver-details';
  static const arriving = '/arriving';
  static const tracking = '/tracking';
  static const tripProgress = '/trip-progress';
  static const completed = '/completed';

  static const payment = '/payment';
  static const paySuccess = '/payment-success';
  static const receipt = '/receipt';
  static const rating = '/rating';
  static const report = '/report';

  static const profile = '/profile';
  static const accessProfile = '/accessibility-profile';
  static const savedPlaces = '/saved-places';
  static const savedPlacesEmpty = '/saved-places/empty';
  static const trips = '/trips';
  static const notifications = '/notifications';
  static const notificationsEmpty = '/notifications/empty';
  static const settings = '/settings';
  static const accessSettings = '/accessibility-settings';
  static const language = '/language';

  static const emergency = '/emergency';
  static const trustedContacts = '/trusted-contacts';
  static const shareTrip = '/share-trip';
  static const help = '/help';
  static const chat = '/chat';

  static const caregiver = '/caregiver';
  static const voice = '/voice';
  static const comms = '/communication';
  static const matching = '/matching';
}

/// Opens a screen on top of the current one.
void go(BuildContext context, String route) =>
    Navigator.of(context).pushNamed(route);

/// Swaps the current screen, so Back skips it.
void swap(BuildContext context, String route) =>
    Navigator.of(context).pushReplacementNamed(route);

/// Opens a screen and clears everything behind it.
void restartAt(BuildContext context, String route) =>
    Navigator.of(context).pushNamedAndRemoveUntil(route, (_) => false);

/// Switches tabs. Home stays at the bottom of the stack.
void goToTab(BuildContext context, String route) {
  if (route == Routes.home) {
    restartAt(context, route);
    return;
  }
  Navigator.of(context).pushNamedAndRemoveUntil(
    route,
    (screen) => screen.settings.name == Routes.home,
  );
}

/// Goes back, or to Home when there is nothing behind this screen.
void goBack(BuildContext context) {
  final navigator = Navigator.of(context);
  if (navigator.canPop()) {
    navigator.pop();
  } else {
    navigator.pushReplacementNamed(Routes.home);
  }
}
