import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart' as maps;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:maak/main.dart';
import 'package:maak/routing/app_router.dart';
import 'package:maak/routing/driver_routes.dart';
import 'package:maak/routing/routes.dart';
import 'package:maak/screens/onboarding/welcome_screen.dart';
import 'package:maak/settings/access.dart';
import 'package:maak/settings/app_settings.dart';
import 'package:maak/widgets/live_map.dart';

const _passengerRoutes = [
  Routes.splash,
  Routes.welcome,
  Routes.role,
  Routes.login,
  Routes.register,
  Routes.driverLogin,
  Routes.driverRegister,
  Routes.home,
  Routes.search,
  Routes.mapSelect,
  Routes.rideSelect,
  Routes.preferences,
  Routes.confirm,
  Routes.finding,
  Routes.driverDetails,
  Routes.arriving,
  Routes.tracking,
  Routes.tripProgress,
  Routes.completed,
  Routes.payment,
  Routes.paySuccess,
  Routes.receipt,
  Routes.rating,
  Routes.report,
  Routes.profile,
  Routes.accessProfile,
  Routes.savedPlaces,
  Routes.savedPlacesEmpty,
  Routes.trips,
  Routes.notifications,
  Routes.notificationsEmpty,
  Routes.settings,
  Routes.accessSettings,
  Routes.language,
  Routes.emergency,
  Routes.trustedContacts,
  Routes.shareTrip,
  Routes.help,
  Routes.chat,
  Routes.caregiver,
  Routes.voice,
  Routes.comms,
  Routes.matching,
];

const _routes = [..._passengerRoutes, ...DriverRoutes.all];

/// A map without internet: every street picture is empty.
class _NoTiles extends maps.TileProvider {
  @override
  ImageProvider getImage(
    maps.TileCoordinates coordinates,
    maps.TileLayer options,
  ) =>
      MemoryImage(maps.TileProvider.transparentImage);
}

void main() {
  // Without the real fonts, tests use wide square letters that overflow.
  setUpAll(() async {
    for (final family in const ['Poppins', 'IBMPlexSansArabic']) {
      final loader = FontLoader(family);
      for (final weight in const ['Regular', 'Medium', 'SemiBold', 'Bold']) {
        loader.addFont(rootBundle.load('assets/fonts/$family-$weight.ttf'));
      }
      await loader.load();
    }
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LiveMap.enabled = false;
    AppSettings.instance.reset();
  });

  void usePhone(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(tester.view.reset);
  }

  test('every screen has its own route', () {
    expect(_routes.toSet().length, 43 + 131);
    final screens = {
      for (final route in _routes) AppRouter.screenFor(route).runtimeType,
    };
    expect(screens.length, 43 + 131);
  });

  // The design size and a small phone, in both languages and appearances.
  for (final (size, language, mode) in const [
    (Size(440, 956), 'en', ThemeMode.light),
    (Size(440, 956), 'ar', ThemeMode.dark),
    (Size(360, 720), 'en', ThemeMode.dark),
    (Size(360, 720), 'ar', ThemeMode.light),
  ]) {
    group('${size.width.round()} wide, $language, ${mode.name}:', () {
      for (final route in _routes) {
        testWidgets('$route fits', (tester) async {
          usePhone(tester, size);
          AppSettings.instance.reset(language: language, mode: mode);
          await tester.pumpWidget(MaakApp(initialRoute: route));
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull);

          // Remove the screen, so that its timers and animations stop.
          await tester.pumpWidget(const SizedBox());
        });
      }
    });
  }

  // Everything on: the largest text, bigger buttons and high contrast.
  const allOn = Access(
    textSize: 3,
    on: {
      Access.highContrast,
      Access.reduceMotion,
      Access.screenReader,
      Access.largeTargets,
      Access.simple,
      Access.moreTime,
      Access.voiceGuidance,
      Access.spokenNotifications,
      Access.visualNotifications,
      Access.writtenCommunication,
    },
  );
  for (final language in const ['en', 'ar']) {
    for (final route in _routes) {
      testWidgets('$route fits a small phone with all help on ($language)',
          (tester) async {
        AppSettings.instance.reset(
          language: language,
          mode: ThemeMode.dark,
          access: allOn,
        );
        usePhone(tester, const Size(360, 640));
        await tester.pumpWidget(MaakApp(initialRoute: route));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('accessibility choices apply to the app and are kept',
      (tester) async {
    usePhone(tester, const Size(440, 956));
    await tester.pumpWidget(const MaakApp(initialRoute: Routes.accessSettings));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('High Contrast Mode'));
    await tester.scrollUntilVisible(find.text('Save Settings'), 300);
    await tester.tap(find.text('Save Settings'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(AppSettings.instance.access.has(Access.highContrast), isTrue);

    AppSettings.instance.reset();
    await AppSettings.instance.load();
    expect(AppSettings.instance.access.has(Access.highContrast), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('simplified navigation leaves only the main choices on home',
      (tester) async {
    AppSettings.instance.reset(access: allOn);
    usePhone(tester, const Size(440, 956));
    await tester.pumpWidget(const MaakApp(initialRoute: Routes.home));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Quick Actions'), findsNothing);
    expect(find.text('Book a Ride'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the phone voice reads ride updates', (tester) async {
    final said = <Object?>[];
    const channel = MethodChannel('maak/voice');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
        (call) async {
      said.add((call.arguments as Map)['text']);
      return null;
    });
    AppSettings.instance.reset(access: allOn);
    usePhone(tester, const Size(440, 956));
    await tester.pumpWidget(const MaakApp(initialRoute: Routes.arriving));
    await tester.pump(const Duration(milliseconds: 300));
    expect(said, ['Your driver is arriving in 3 minutes.']);
    tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await tester.pumpWidget(const SizedBox());
  });

  for (final route in const [
    Routes.mapSelect,
    Routes.rideSelect,
    Routes.driverDetails,
    Routes.arriving,
    Routes.tracking,
    Routes.tripProgress,
    Routes.savedPlaces,
    Routes.shareTrip,
    DriverRoutes.home,
    DriverRoutes.demand,
    DriverRoutes.requestAlert,
    DriverRoutes.requestDetails,
    DriverRoutes.toPickup,
    DriverRoutes.arrived,
    DriverRoutes.activeTrip,
    DriverRoutes.tripDetails,
  ]) {
    testWidgets('$route shows the live map and its source', (tester) async {
      LiveMap.enabled = true;
      LiveMap.tiles = _NoTiles.new;
      usePhone(tester, const Size(440, 956));
      await tester.pumpWidget(MaakApp(initialRoute: route));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.byType(LiveMap, skipOffstage: false), findsWidgets);
      expect(
        find.text('© OpenStreetMap contributors', skipOffstage: false),
        findsOneWidget,
      );
      MapRemote.instance.zoom(1);
      MapRemote.instance.recenter();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 12));
    });
  }

  testWidgets('the welcome page switches between Arabic and English',
      (tester) async {
    usePhone(tester, const Size(440, 956));
    await tester.pumpWidget(const MaakApp(initialRoute: Routes.welcome));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('عربي'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(AppSettings.instance.isArabic, isTrue);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('Get Started'), findsNothing);

    await tester.tap(find.text('English'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Get Started'), findsOneWidget);
  });

  for (final route in const [Routes.login, Routes.driverLogin]) {
    testWidgets('$route offers Google sign-in in both languages',
        (tester) async {
      usePhone(tester, const Size(440, 956));
      await tester.pumpWidget(MaakApp(initialRoute: route));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Continue with Google'), findsOneWidget);

      AppSettings.instance.setLanguage('ar');
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('المتابعة باستخدام جوجل'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('splash moves on to welcome', (tester) async {
    usePhone(tester, const Size(440, 956));
    await tester.pumpWidget(const MaakApp());
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(WelcomeScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('SOS needs a full three second hold', (tester) async {
    usePhone(tester, const Size(440, 956));
    await tester.pumpWidget(const MaakApp(initialRoute: Routes.emergency));
    await tester.pump();

    final short = await tester.startGesture(tester.getCenter(find.text('SOS')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Keep holding'), findsOneWidget);
    await short.up();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Hold 3 sec'), findsOneWidget);

    final long = await tester.startGesture(tester.getCenter(find.text('SOS')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 3100));
    await tester.pump();
    expect(find.text('Sent'), findsOneWidget);
    await long.up();
    await tester.pumpWidget(const SizedBox());
  });
}
