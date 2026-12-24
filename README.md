# MA'AK (معاك)

A ride-booking app for people with disabilities, older adults and their caregivers, built with Flutter.

Riders describe the support they need once, and every booking is matched with a suitable vehicle and a prepared driver.

> This is a front-end prototype. It runs on sample data and is not connected to a server yet.

## Features

- **Booking:** destination search, map selection, vehicle choice and ride preferences
- **Accessible matching:** vehicles compared by ramp, lift, space and boarding assistance
- **Live trip:** driver details, arrival, tracking and trip progress
- **Payments:** payment methods, receipt, rating and issue reports
- **Accessibility:** needs profile, accessibility settings, voice assistant and communication tools
- **Safety:** emergency screen, trusted contacts, trip sharing and caregiver mode

- **Driver app:** onboarding, documents, ride requests, live trip, earnings, wallet, vehicle, settings, support and safety
- **Languages:** English and Arabic, with a full right-to-left layout
- **Appearance:** light, dark, or the setting of the phone

The app has 174 screens (43 for passengers and sign-in, 131 for drivers) that share one design system for colours, type and components.

## Getting started

Requires Flutter 3.27 or later.

```
flutter pub get
flutter run
```

## Tests

```
flutter test
```

The tests open every screen at two phone sizes, in both languages and appearances, and fail on any layout overflow. They open them again on a small phone with every accessibility option on. They also check the live map, the opening flow, the language switch, Google sign-in buttons and the three-second SOS hold.

## Project structure

```
lib/
  main.dart     app entry point
  routing/      route names and navigation
  theme/        colours, text styles and shadows
  widgets/      shared components
  services/     sign-in and emergency actions
  settings/     language, appearance and accessibility, saved on the phone
  maps/         places, roads, addresses and GPS
  l10n/         Arabic text
  screens/
    onboarding/  booking/  ride/  payments/  profile/  safety/  advanced/
    driver/
assets/         images, illustrations and fonts
test/           widget tests
```

## Backend

`backend/` holds the Laravel API, the database and the staff dashboard. The app is **not connected to it yet**. See `backend/README.md`.

## Current limitations

- The SOS button and emergency call are simulated. **They do not contact anyone.**
- **Continue with Google** is a button only. Connect `lib/services/auth_service.dart` to the `google_sign_in` package, and add Google's own logo as `assets/images/google_logo.png`.
- The app shows sample data. Sign-in, payments, chat and file uploads are simulated.
- The map uses the free public servers of OpenStreetMap, OSRM and Nominatim, which are meant for light use. Change the addresses in `lib/maps/map_service.dart` before a real launch.
- "Use My Current Location" uses the GPS of the phone and sends the chosen point to Nominatim to get its address. Drivers and trips on the map are samples.
- Voice guidance uses the voice of the phone and works on Android only.

## Adding text

Write the English text in the screen with `TrText` or `tr()`, and add its Arabic version to `lib/l10n/ar.dart`.

## Fonts

Poppins and IBM Plex Sans Arabic. Their licences are in `assets/fonts`.
