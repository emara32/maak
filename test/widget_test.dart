import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:maak/main.dart';
import 'package:maak/routing/app_router.dart';
import 'package:maak/routing/routes.dart';
import 'package:maak/screens/onboarding/welcome_screen.dart';

const _routes = [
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

  void usePhone(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(tester.view.reset);
  }

  test('every screen has its own route', () {
    expect(_routes.toSet().length, 43);
    final screens = {
      for (final route in _routes) AppRouter.screenFor(route).runtimeType,
    };
    expect(screens.length, 43);
  });

  // The design size, and a small phone.
  for (final size in const [Size(440, 956), Size(360, 720)]) {
    for (final route in _routes) {
      testWidgets('$route fits ${size.width.round()} wide', (tester) async {
        usePhone(tester, size);
        await tester.pumpWidget(MaakApp(initialRoute: route));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);

        // Remove the screen, so that its timers and animations stop.
        await tester.pumpWidget(const SizedBox());
      });
    }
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
