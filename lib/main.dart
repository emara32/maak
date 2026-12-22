import 'package:flutter/material.dart';

import 'routing/app_router.dart';
import 'routing/routes.dart';
import 'theme/app_theme.dart';

void main() => runApp(const MaakApp());

class MaakApp extends StatelessWidget {
  const MaakApp({super.key, this.initialRoute = Routes.splash});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "MA'AK",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: initialRoute,
      // Open only the named screen, without building its parent paths.
      onGenerateInitialRoutes: (name) => [
        AppRouter.onGenerateRoute(RouteSettings(name: name)),
      ],
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
