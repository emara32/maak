import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'routing/app_router.dart';
import 'routing/routes.dart';
import 'routing/screen_stack.dart';
import 'settings/access.dart';
import 'settings/app_settings.dart';
import 'settings/voice.dart';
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
  SemanticsHandle? _semantics;

  @override
  void initState() {
    super.initState();
    _settings.addListener(_rebuild);
    _keepSemantics();
  }

  @override
  void dispose() {
    _settings.removeListener(_rebuild);
    _semantics?.dispose();
    super.dispose();
  }

  /// Builds every open screen again in the new language or appearance.
  void _rebuild() {
    _keepSemantics();
    final open = _stack.names;
    setState(() {
      _stack = ScreenStack(open.isEmpty ? [widget.initialRoute] : open);
      _key = UniqueKey();
    });
  }

  /// Keeps the labels ready for tools that do not announce themselves.
  void _keepSemantics() {
    final wanted = !kIsWeb && _settings.access.has(Access.screenReader);
    if (wanted && _semantics == null) {
      _semantics = SemanticsBinding.instance.ensureSemantics();
    } else if (!wanted) {
      _semantics?.dispose();
      _semantics = null;
    }
  }

  /// Applies the text size and motion choices to every screen. In a wide
  /// browser window, it also shows the app at the width of a phone.
  Widget _frame(BuildContext context, Widget? child) {
    const width = 440.0;
    final access = _settings.access;
    final phone = MediaQuery.of(context);
    final media = phone.copyWith(
      // The size chosen in the phone settings still counts.
      textScaler: TextScaler.linear(
        phone.textScaler.scale(16) / 16 * access.textScale,
      ),
      disableAnimations:
          phone.disableAnimations || access.has(Access.reduceMotion),
    );
    final app = child ?? const SizedBox.shrink();
    if (!kIsWeb || media.size.width <= 600) {
      return MediaQuery(data: media, child: app);
    }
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
      builder: _frame,
      navigatorObservers: [_stack, VoiceGuide()],
      initialRoute: _stack.start.last,
      onGenerateInitialRoutes: (_) => [
        for (final name in _stack.start)
          AppRouter.onGenerateRoute(RouteSettings(name: name)),
      ],
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
