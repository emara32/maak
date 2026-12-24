import 'package:flutter/widgets.dart';

/// Remembers the names of the open screens, from the first to the last.
///
/// The app uses it to return to a screen that is already open, and to keep
/// the person where they are when the language or the appearance changes.
class ScreenStack extends NavigatorObserver {
  ScreenStack([Iterable<String> names = const []]) : _start = [...names] {
    current = this;
  }

  /// The stack of the navigator on screen.
  static ScreenStack current = ScreenStack();

  final List<String> _start;
  final List<Route<dynamic>> _routes = [];

  /// Names to open first, before any screen is shown.
  List<String> get start => _start;

  List<String> get names => [
        for (final route in _routes)
          if (route.settings.name != null) route.settings.name!,
      ];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _routes.add(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _routes.remove(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _routes.remove(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final at = oldRoute == null ? -1 : _routes.indexOf(oldRoute);
    if (newRoute == null) return;
    if (at < 0) {
      _routes.add(newRoute);
    } else {
      _routes[at] = newRoute;
    }
  }
}
