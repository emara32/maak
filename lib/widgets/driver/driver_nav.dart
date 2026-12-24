import 'package:flutter/material.dart';

import '../../routing/driver_routes.dart';
import '../../routing/routes.dart';
import '../../routing/screen_stack.dart';
import '../app_screen.dart';

/// Opens a driver page.
///
/// A page that is already open comes back to the front, so "Save" and "Done"
/// return to it instead of opening a second copy.
void openDriver(BuildContext context, String route) {
  const starts = {
    DriverRoutes.home,
    DriverRoutes.homeOffline,
    Routes.driverLogin,
  };
  if (starts.contains(route)) {
    restartAt(context, route);
  } else if (ScreenStack.current.names.contains(route)) {
    Navigator.of(context).popUntil((page) => page.settings.name == route);
  } else {
    go(context, route);
  }
}

/// Goes back, or to [parent] when this page was opened on its own.
void driverBack(BuildContext context, String parent) {
  final navigator = Navigator.of(context);
  if (navigator.canPop()) {
    navigator.pop();
  } else {
    navigator.pushReplacementNamed(parent);
  }
}

/// What a tap does: open the page [to], or show the message [say].
VoidCallback? driverTap(BuildContext context, {String? to, String? say}) {
  if (to != null) return () => openDriver(context, to);
  if (say != null) return () => showMessage(context, say);
  return null;
}
