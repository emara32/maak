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

The app has 43 screens that share one design system for colours, type and components.

## Getting started

Requires Flutter 3.19 or later. Tested with Flutter 3.50.4 on an Android emulator.

```
flutter pub get
flutter run
```

## Tests

```
flutter test
```

The tests open every screen at two phone sizes and fail on any layout overflow. They also check the opening flow and the three-second SOS hold.

## Project structure

```
lib/
  main.dart     app entry point
  routing/      route names and navigation
  theme/        colours, text styles and shadows
  widgets/      shared components
  services/     emergency actions
  screens/
    onboarding/  booking/  ride/  payments/  profile/  safety/  advanced/
assets/         images, illustrations and fonts
test/           widget tests
```

## Current limitations

- The SOS button and emergency call are simulated. **They do not contact anyone.**
- Sign-in, payments, maps, chat, voice and file uploads are simulated.
- Language and accessibility settings are not saved or applied across the app.

## Fonts

Poppins and IBM Plex Sans Arabic. Their licences are in `assets/fonts`.
