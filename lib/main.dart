import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'routing/app_router.dart';
import 'routing/routes.dart';
import 'routing/screen_stack.dart';
import 'settings/app_settings.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.instance.load();
  runApp(const MaakApp());
}

class MaakApp extends StatefulWidget {
  const MaakApp({super.key, this.initialRoute = Routes.splash});

  final String initialRoute;

  @override
  State<MaakApp> createState() => _MaakAppState();
}

class _MaakAppState extends State<MaakApp> {
  final _settings = AppSettings.instance;
  late ScreenStack _stack = ScreenStack([widget.initialRoute]);
  Key _key = UniqueKey();

  @override
  void initState() {
    super.initState();
    _settings.addListener(_rebuild);
  }

  @override
  void dispose() {
    _settings.removeListener(_rebuild);
    super.dispose();
  }

  /// Builds every open screen again in the new language or appearance.
  void _rebuild() {
    final open = _stack.names;
    setState(() {
      _stack = ScreenStack(open.isEmpty ? [widget.initialRoute] : open);
      _key = UniqueKey();
    });
  }

  /// In a wide browser window, shows the app at the width of a phone.
  Widget _phoneWidth(BuildContext context, Widget? child) {
    const width = 440.0;
    final media = MediaQuery.of(context);
    final app = child ?? const SizedBox.shrink();
    if (!kIsWeb || media.size.width <= 600) return app;
    return ColoredBox(
      color: AppColors.border,
      child: Center(
        child: SizedBox(
          width: width,
          child: ClipRect(
            child: MediaQuery(
              data: media.copyWith(size: Size(width, media.size.height)),
              child: app,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      key: _key,
      title: "MA'AK",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.current,
      locale: _settings.locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: _phoneWidth,
      navigatorObservers: [_stack],
      initialRoute: _stack.start.last,
      onGenerateInitialRoutes: (_) => [
        for (final name in _stack.start)
          AppRouter.onGenerateRoute(RouteSettings(name: name)),
      ],
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
