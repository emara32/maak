import 'package:flutter/material.dart';

import '../screens/advanced/caregiver_screen.dart';
import '../screens/advanced/comms_screen.dart';
import '../screens/advanced/matching_screen.dart';
import '../screens/advanced/voice_screen.dart';
import '../screens/booking/confirm_screen.dart';
import '../screens/booking/home_screen.dart';
import '../screens/booking/map_select_screen.dart';
import '../screens/booking/preferences_screen.dart';
import '../screens/booking/ride_select_screen.dart';
import '../screens/booking/search_screen.dart';
import '../screens/onboarding/driver_register_screen.dart';
import '../screens/onboarding/login_screen.dart';
import '../screens/onboarding/register_screen.dart';
import '../screens/onboarding/role_screen.dart';
import '../screens/onboarding/splash_screen.dart';
import '../screens/onboarding/welcome_screen.dart';
import '../screens/payments/pay_success_screen.dart';
import '../screens/payments/payment_screen.dart';
import '../screens/payments/rating_screen.dart';
import '../screens/payments/receipt_screen.dart';
import '../screens/payments/report_screen.dart';
import '../screens/profile/access_profile_screen.dart';
import '../screens/profile/access_settings_screen.dart';
import '../screens/profile/language_screen.dart';
import '../screens/profile/notifications_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/saved_places_screen.dart';
import '../screens/profile/settings_screen.dart';
import '../screens/profile/trips_screen.dart';
import '../screens/ride/arriving_screen.dart';
import '../screens/ride/completed_screen.dart';
import '../screens/ride/driver_details_screen.dart';
import '../screens/ride/finding_screen.dart';
import '../screens/ride/tracking_screen.dart';
import '../screens/ride/trip_progress_screen.dart';
import '../screens/safety/chat_screen.dart';
import '../screens/safety/emergency_screen.dart';
import '../screens/safety/help_screen.dart';
import '../screens/safety/share_trip_screen.dart';
import '../screens/safety/trusted_contacts_screen.dart';
import 'driver_router.dart';
import 'driver_routes.dart';
import 'routes.dart';

/// Turns route names into screens.
abstract final class AppRouter {
  static Route<void> onGenerateRoute(RouteSettings settings) {
    if (DriverRoutes.sheets.contains(settings.name)) {
      return PageRouteBuilder<void>(
        settings: settings,
        transitionDuration: const Duration(milliseconds: 200),
        reverseTransitionDuration: const Duration(milliseconds: 150),
        pageBuilder: (_, __, ___) => screenFor(settings.name),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      );
    }
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => screenFor(settings.name),
    );
  }

  static Widget screenFor(String? route) => switch (route) {
        Routes.splash => const SplashScreen(),
        Routes.welcome => const WelcomeScreen(),
        Routes.role => const RoleScreen(),
        Routes.login => const LoginScreen(),
        Routes.register => const RegisterScreen(),
        Routes.driverLogin => const DriverLoginScreen(),
        Routes.driverRegister => const DriverRegisterScreen(),
        Routes.home => const HomeScreen(),
        Routes.search => const SearchScreen(),
        Routes.mapSelect => const MapSelectScreen(),
        Routes.rideSelect => const RideSelectScreen(),
        Routes.preferences => const PreferencesScreen(),
        Routes.confirm => const ConfirmScreen(),
        Routes.finding => const FindingScreen(),
        Routes.driverDetails => const DriverDetailsScreen(),
        Routes.arriving => const ArrivingScreen(),
        Routes.tracking => const TrackingScreen(),
        Routes.tripProgress => const TripProgressScreen(),
        Routes.completed => const CompletedScreen(),
        Routes.payment => const PaymentScreen(),
        Routes.paySuccess => const PaySuccessScreen(),
        Routes.receipt => const ReceiptScreen(),
        Routes.rating => const RatingScreen(),
        Routes.report => const ReportScreen(),
        Routes.profile => const ProfileScreen(),
        Routes.accessProfile => const AccessProfileScreen(),
        Routes.savedPlaces => const SavedPlacesScreen(),
        Routes.savedPlacesEmpty => const SavedPlacesEmptyScreen(),
        Routes.trips => const TripsScreen(),
        Routes.notifications => const NotificationsScreen(),
        Routes.notificationsEmpty => const NotificationsEmptyScreen(),
        Routes.settings => const SettingsScreen(),
        Routes.accessSettings => const AccessSettingsScreen(),
        Routes.language => const LanguageScreen(),
        Routes.emergency => const EmergencyScreen(),
        Routes.trustedContacts => const TrustedContactsScreen(),
        Routes.shareTrip => const ShareTripScreen(),
        Routes.help => const HelpScreen(),
        Routes.chat => const ChatScreen(),
        Routes.caregiver => const CaregiverScreen(),
        Routes.voice => const VoiceScreen(),
        Routes.comms => const CommsScreen(),
        Routes.matching => const MatchingScreen(),
        _ => driverScreenFor(route) ?? const HomeScreen(),
      };
}
