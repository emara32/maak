import 'package:flutter/material.dart';

import '../../widgets/driver/driver.dart';

// Settings of the driver app.

/// Settings center.
class DriverSettingsScreen extends StatelessWidget {
  const DriverSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Settings',
      parent: DriverRoutes.profile,
      children: [
        const DriverCard(
          to: DriverRoutes.personal,
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          children: [
            PersonRow(
              'avatar_driver',
              'Ahmed Mohamed',
              subtitle: '+20 100 123 4567',
              size: 54,
              trailing: Chevron(),
            ),
          ],
        ),
        const GroupLabel('Account'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.user,
              'Account',
              subtitle: 'Name, phone, email and password',
              tone: Tone.turquoise,
              to: DriverRoutes.setAccount,
            ),
            DriverRow(
              AppIcons.van,
              'Vehicle',
              subtitle: 'Details, maintenance and documents',
              to: DriverRoutes.setVehicle,
            ),
          ],
        ),
        const GroupLabel('Work'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.car,
              'Driving preferences',
              subtitle: 'Trip types, distance and area',
              to: DriverRoutes.setDrive,
            ),
            DriverRow(
              AppIcons.navigation,
              'Navigation',
              subtitle: 'Map, route and voice directions',
              tone: Tone.turquoise,
              to: DriverRoutes.setNav,
            ),
            DriverRow(
              AppIcons.clock,
              'Working hours',
              subtitle: 'Week, breaks and daily goal',
              tone: Tone.gold,
              to: DriverRoutes.setHours,
            ),
            DriverRow(
              AppIcons.cash,
              'Payments and payouts',
              subtitle: 'Cash, cards and weekly payout',
              to: DriverRoutes.setPay,
            ),
          ],
        ),
        const GroupLabel('Preferences'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.bell,
              'Notifications',
              subtitle: 'Requests, earnings and sounds',
              tone: Tone.gold,
              to: DriverRoutes.setNotif,
            ),
            DriverRow(
              AppIcons.globe,
              'Language and appearance',
              subtitle: 'English, light',
              tone: Tone.turquoise,
              to: DriverRoutes.language,
            ),
          ],
        ),
        const GroupLabel('Privacy'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.shieldLock,
              'Privacy and security',
              subtitle: 'Two-step sign-in and location',
              tone: Tone.turquoise,
              to: DriverRoutes.setPrivacy,
            ),
            DriverRow(
              AppIcons.shieldAlert,
              'Safety center',
              subtitle: 'SOS, contacts and reports',
              tone: Tone.red,
              to: DriverRoutes.safety,
            ),
          ],
        ),
        const GroupLabel('Support'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.help,
              'Help and support',
              tone: Tone.neutral,
              to: DriverRoutes.help,
            ),
            DriverRow(
              AppIcons.doc,
              'Legal information',
              tone: Tone.neutral,
              to: DriverRoutes.legal,
            ),
            DriverRow(
              AppIcons.info,
              "About MA'AK",
              tone: Tone.neutral,
              to: DriverRoutes.about,
            ),
          ],
        ),
        const SizedBox(height: 22),
        const DriverButton(
          'Log Out',
          kind: ButtonKind.dangerOutlined,
          icon: AppIcons.logout,
          to: DriverRoutes.logout,
        ),
        const SizedBox(height: 14),
        TrText(
          "MA'AK Driver · Version 1.0",
          textAlign: TextAlign.center,
          style: AppText.medium(12.5, color: AppColors.textSoft),
        ),
      ],
    );
  }
}

/// Account settings.
class DriverSetAccountScreen extends StatelessWidget {
  const DriverSetAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Account',
      parent: DriverRoutes.settings,
      children: [
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.camera,
              'Profile photo',
              subtitle: 'Approved',
              to: DriverRoutes.photo,
            ),
            DriverRow(
              AppIcons.user,
              'Personal information',
              subtitle: 'Ahmed Mohamed',
              tone: Tone.turquoise,
              to: DriverRoutes.editProfile,
            ),
            DriverRow(
              AppIcons.phoneDevice,
              'Phone number',
              subtitle: '+20 100 123 4567',
              to: DriverRoutes.changePhone,
            ),
            DriverRow(
              AppIcons.mail,
              'Email',
              subtitle: 'ahmed@example.com',
              tone: Tone.turquoise,
              to: DriverRoutes.changeEmail,
            ),
            DriverRow(
              AppIcons.lock,
              'Password',
              subtitle: 'Changed 3 months ago',
              tone: Tone.neutral,
              to: DriverRoutes.changePassword,
            ),
          ],
        ),
        GroupLabel('Manage account'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.pause,
              'Pause my account',
              subtitle: 'Take a longer break',
              tone: Tone.gold,
              to: DriverRoutes.deactivate,
            ),
            DriverRow(
              AppIcons.trash,
              'Delete my account',
              subtitle: 'Remove your data for good',
              tone: Tone.red,
              to: DriverRoutes.delete,
            ),
          ],
        ),
      ],
    );
  }
}

/// Change phone number.
class DriverChangePhoneScreen extends StatelessWidget {
  const DriverChangePhoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Change Phone Number',
      parent: DriverRoutes.setAccount,
      footer: [DriverButton('Send Code', to: DriverRoutes.phoneCode)],
      children: [
        DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          children: [Fact('Current number', '+20 100 123 4567', last: true)],
        ),
        SizedBox(height: 18),
        DriverField(
          'New Phone Number',
          hint: '+20 1XX XXX XXXX',
          icon: AppIcons.phoneDevice,
          keyboard: TextInputType.phone,
        ),
        SizedBox(height: 12),
        DriverNote(
          'We will text a 6-digit code to the new number. You use this '
          'number to sign in.',
        ),
      ],
    );
  }
}

/// Confirm new phone number.
class DriverPhoneCodeScreen extends StatelessWidget {
  const DriverPhoneCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Confirm New Number',
      parent: DriverRoutes.changePhone,
      footer: const [DriverButton('Confirm', to: DriverRoutes.saved)],
      children: [
        TrText(
          'Enter the 6-digit code we sent to your new number.',
          style: AppText.regular(15, height: 1.5),
        ),
        const SizedBox(height: 22),
        const CodeBoxes(),
        const SizedBox(height: 16),
        TrText(
          'You can ask for a new code in 0:42.',
          textAlign: TextAlign.center,
          style: AppText.regular(14),
        ),
      ],
    );
  }
}

/// Change email.
class DriverChangeEmailScreen extends StatelessWidget {
  const DriverChangeEmailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Change Email',
      parent: DriverRoutes.setAccount,
      footer: [DriverButton('Send Link', to: DriverRoutes.saved)],
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DriverField(
              'New Email',
              hint: 'name@example.com',
              icon: AppIcons.mail,
              keyboard: TextInputType.emailAddress,
              help: 'We will send you a link to confirm it.',
            ),
            SizedBox(height: 16),
            DriverField(
              'Your Password',
              hint: 'Enter your password',
              icon: AppIcons.lock,
              password: true,
            ),
          ],
        ),
      ],
    );
  }
}

/// Change password.
class DriverChangePasswordScreen extends StatelessWidget {
  const DriverChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Change Password',
      parent: DriverRoutes.setAccount,
      footer: [
        DriverButton('Save Password', to: DriverRoutes.saved),
        DriverButton(
          'Forgot Password?',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.forgotPassword,
        ),
      ],
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DriverField(
              'Current Password',
              value: 'password123',
              icon: AppIcons.lock,
              password: true,
            ),
            SizedBox(height: 16),
            DriverField(
              'New Password',
              value: 'short',
              icon: AppIcons.lock,
              password: true,
              error: 'Use at least 8 characters.',
            ),
            SizedBox(height: 16),
            DriverField(
              'Confirm New Password',
              hint: 'Re-enter your password',
              icon: AppIcons.lockCheck,
              password: true,
            ),
          ],
        ),
        SectionTitle('Your new password needs'),
        DriverCard(
          gap: 12,
          children: [
            IconLine(
              AppIcons.checkRing,
              '8 characters or more',
              color: AppColors.outline,
            ),
            IconLine(
              AppIcons.checkRing,
              'At least one number',
              color: AppColors.outline,
            ),
            IconLine(AppIcons.checkCircle, 'Lowercase letters'),
          ],
        ),
      ],
    );
  }
}

/// Changes saved.
class DriverSavedScreen extends StatelessWidget {
  const DriverSavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverDialogPage(
      under: DriverSetAccountScreen(),
      icon: AppIcons.check,
      title: 'Changes saved',
      text: 'Your account details are up to date.',
      children: [DriverButton('Done', to: DriverRoutes.setAccount)],
    );
  }
}

/// Vehicle settings.
class DriverSetVehicleScreen extends StatelessWidget {
  const DriverSetVehicleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Vehicle Settings',
      parent: DriverRoutes.settings,
      children: [
        DriverCard(
          padding: const EdgeInsets.all(12),
          children: [
            Row(
              children: [
                const SizedBox(
                  width: 92,
                  child: PictureFrame(
                    height: 66,
                    color: AppColors.turquoiseTint,
                    child: Art('van_white', height: 57),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText('Toyota Hiace', style: AppText.semi(17)),
                      TrText('White · ABC 1234', style: AppText.regular(13.5)),
                      const SizedBox(height: 4),
                      const Pill('Active', dot: true),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        const GroupLabel('Vehicle'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.car,
              'Vehicle details',
              subtitle: 'Model, year, color and seats',
              to: DriverRoutes.vehicle,
            ),
            DriverRow(
              AppIcons.van,
              'Vehicle type',
              subtitle: 'Accessible van',
              tone: Tone.turquoise,
              to: DriverRoutes.vehicleEdit,
            ),
            DriverRow(
              AppIcons.doc,
              'Registration',
              subtitle: 'Valid until 30 June 2027',
              tone: Tone.gold,
              to: DriverRoutes.registration,
            ),
            DriverRow(
              AppIcons.image,
              'Photos',
              subtitle: '4 approved',
              to: DriverRoutes.vehiclePhotos,
            ),
          ],
        ),
        const GroupLabel('Care'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.tool,
              'Maintenance reminders',
              subtitle: 'Oil change in 800 km',
              tone: Tone.gold,
              to: DriverRoutes.setMaint,
            ),
            DriverRow(
              AppIcons.shieldCheck,
              'Insurance',
              subtitle: 'Valid until 31 March 2027',
              tone: Tone.turquoise,
              to: DriverRoutes.setMaint,
            ),
          ],
        ),
        const GroupLabel('Documents'),
        const RowGroup(
          children: [
            DriverRow(
              AppIcons.shieldCheck,
              'Vehicle documents',
              subtitle: 'All approved',
              tone: Tone.neutral,
              to: DriverRoutes.verification,
            ),
          ],
        ),
      ],
    );
  }
}

/// Driving preferences.
class DriverSetDriveScreen extends StatelessWidget {
  const DriverSetDriveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Driving Preferences',
      subtitle: 'Choose the trips you want',
      parent: DriverRoutes.settings,
      footer: [DriverButton('Save Preferences', to: DriverRoutes.settings)],
      values: {
        'dist': 'k5',
        'dr1': true,
        'dr2': true,
        'dr3': true,
        'dr4': false,
        'dr5': false,
        'dr6': true,
      },
      children: [
        GroupLabel('How far I go for a pickup', first: true),
        ValueTabs(
          'dist',
          [('k3', 'Up to 3 km'), ('k5', 'Up to 5 km'), ('k10', 'Up to 10 km')],
        ),
        GroupLabel('Trips I want'),
        RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow(
              'dr1',
              AppIcons.route,
              'Short trips',
              subtitle: 'Under 5 km',
            ),
            DriverSwitchRow(
              'dr2',
              AppIcons.navigation,
              'Long trips',
              subtitle: 'Over 20 km',
              tone: Tone.turquoise,
            ),
            DriverSwitchRow(
              'dr3',
              AppIcons.calendar,
              'Booked trips',
              subtitle: 'Scheduled ahead of time',
              tone: Tone.gold,
            ),
            DriverSwitchRow(
              'dr4',
              AppIcons.plane,
              'Airport trips',
              subtitle: 'Includes waiting time',
              tone: Tone.neutral,
            ),
          ],
        ),
        GroupLabel('Accepting requests'),
        RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow(
              'dr5',
              AppIcons.flash,
              'Accept automatically',
              subtitle: 'The nearest request that fits my choices',
              tone: Tone.gold,
            ),
            DriverSwitchRow(
              'dr6',
              AppIcons.refresh,
              'Next trip before I finish',
              subtitle: 'Get a new request near the drop-off',
            ),
          ],
        ),
        GroupLabel('My area'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.pin,
              'Preferred area',
              subtitle: 'Nasr City and Heliopolis',
              tone: Tone.turquoise,
              say: 'Choose your area on the map.',
            ),
            DriverRow(
              AppIcons.home,
              'Head home',
              subtitle: 'Only trips toward home, twice a day',
              say: 'You will get trips toward home.',
            ),
          ],
        ),
      ],
    );
  }
}

/// Navigation settings.
class DriverSetNavScreen extends StatelessWidget {
  const DriverSetNavScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Navigation',
      parent: DriverRoutes.settings,
      footer: [DriverButton('Save Navigation', to: DriverRoutes.settings)],
      values: {
        'nav': 'maak',
        'rt': 'fast',
        'nv1': false,
        'nv2': false,
        'nv3': true,
        'nv4': true,
        'nv5': true,
        'nv6': true,
        'nv7': true,
      },
      children: [
        GroupLabel('Open directions in', first: true),
        ChoiceList(
          'nav',
          [
            Choice(
              'maak',
              "MA'AK map",
              AppIcons.navigation,
              subtitle: 'Directions inside the app',
            ),
            Choice(
              'phone',
              'Phone map app',
              AppIcons.map,
              tone: Tone.turquoise,
              subtitle: 'Opens your default map',
            ),
          ],
        ),
        GroupLabel('Route'),
        ValueTabs('rt', [('fast', 'Fastest'), ('short', 'Shortest')]),
        SizedBox(height: 12),
        RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow(
              'nv1',
              AppIcons.cash,
              'Avoid toll roads',
              tone: Tone.gold,
            ),
            DriverSwitchRow(
              'nv2',
              AppIcons.route,
              'Avoid highways',
              tone: Tone.neutral,
            ),
            DriverSwitchRow(
              'nv3',
              AppIcons.refresh,
              'Change route in traffic',
              subtitle: 'When it saves 5 minutes or more',
            ),
          ],
        ),
        GroupLabel('While driving'),
        RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow(
              'nv4',
              AppIcons.volume,
              'Voice directions',
              subtitle: 'Turns and street names',
            ),
            DriverSwitchRow(
              'nv5',
              AppIcons.speaker,
              'Read requests aloud',
              subtitle: 'Keep your eyes on the road',
              tone: Tone.turquoise,
            ),
            DriverSwitchRow(
              'nv6',
              AppIcons.gauge,
              'Speed alert',
              subtitle: 'When you go over the limit',
              tone: Tone.red,
            ),
            DriverSwitchRow(
              'nv7',
              AppIcons.sun,
              'Keep the screen on',
              subtitle: 'During a trip',
              tone: Tone.gold,
            ),
          ],
        ),
      ],
    );
  }
}

/// Working hours.
class DriverSetHoursScreen extends StatelessWidget {
  const DriverSetHoursScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Working Hours',
      subtitle: 'We remind you when to go online',
      parent: DriverRoutes.settings,
      values: {
        'sat': true,
        'sun': true,
        'mon': true,
        'tue': true,
        'wed': true,
        'thu': true,
        'fri': true,
        'rest': true,
        'end': true,
      },
      footer: [DriverButton('Save Hours', to: DriverRoutes.settings)],
      children: [
        GroupLabel('My week', first: true),
        RowGroup(
          indent: 16,
          children: [
            _DayRow('sat', 'Saturday', '6 AM – 2 PM'),
            _DayRow('sun', 'Sunday', '6 AM – 2 PM'),
            _DayRow('mon', 'Monday', '6 AM – 2 PM'),
            _DayRow('tue', 'Tuesday', '6 AM – 2 PM'),
            _DayRow('wed', 'Wednesday', '6 AM – 4 PM'),
            _DayRow('thu', 'Thursday', '6 AM – 4 PM'),
            _DayRow('fri', 'Friday', '6 AM – 11 AM'),
          ],
        ),
        SizedBox(height: 12),
        DriverButton(
          'Change Times',
          kind: ButtonKind.mint,
          icon: AppIcons.clock,
          height: 48,
          say: 'Choose your start and end times.',
        ),
        GroupLabel('Breaks'),
        RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow(
              'rest',
              AppIcons.pause,
              'Remind me to rest',
              subtitle: 'After 4 hours of driving',
              tone: Tone.gold,
            ),
            DriverSwitchRow(
              'end',
              AppIcons.power,
              'Go offline at the end',
              subtitle: 'When my hours finish',
              tone: Tone.neutral,
            ),
          ],
        ),
        GroupLabel('My goal'),
        DriverCard(
          gap: 12,
          padding: EdgeInsets.all(14),
          children: [
            IconTitle(
              AppIcons.trend,
              'Daily goal',
              subtitle: 'EGP 440 of EGP 600 today',
              titleSize: 15.5,
              trailing: Pill('73%', size: 14),
            ),
            ThinBar(0.73),
          ],
        ),
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow(this.id, this.day, this.hours);

  final String id;
  final String day;
  final String hours;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 9, 14, 9),
      child: Row(
        children: [
          Expanded(child: TrText(day, style: AppText.semi(15))),
          const SizedBox(width: 10),
          TrText(hours, style: AppText.regular(14)),
          const SizedBox(width: 14),
          ValueSwitch(id, day),
        ],
      ),
    );
  }
}

/// Payment and payout settings.
class DriverSetPayScreen extends StatelessWidget {
  const DriverSetPayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Payments and Payouts',
      parent: DriverRoutes.settings,
      footer: [DriverButton('Save', to: DriverRoutes.settings)],
      values: {
        'pay': 'pw',
        'py1': true,
        'py2': true,
        'py3': true,
        'py4': true,
        'py5': true,
      },
      children: [
        GroupLabel('Passengers can pay me by', first: true),
        RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow(
              'py1',
              AppIcons.cash,
              'Cash',
              subtitle: 'You collect it at the drop-off',
              tone: Tone.gold,
            ),
            DriverSwitchRow(
              'py2',
              AppIcons.card,
              'Card',
              subtitle: 'Goes to your wallet',
              tone: Tone.turquoise,
            ),
            DriverSwitchRow(
              'py3',
              AppIcons.wallet,
              'Mobile wallet',
              subtitle: 'Goes to your wallet',
            ),
          ],
        ),
        GroupLabel('Automatic payout'),
        ValueTabs(
          'pay',
          [('pd', 'Every day'), ('pw', 'Every week'), ('po', 'Off')],
        ),
        SizedBox(height: 12),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.bank,
              'Send to',
              subtitle: 'Bank Misr ending 4821',
              to: DriverRoutes.bank,
            ),
            DriverRow(
              AppIcons.calendar,
              'Next payout',
              subtitle: 'Sunday, 20 December',
              tone: Tone.turquoise,
              to: DriverRoutes.wallet,
            ),
          ],
        ),
        GroupLabel('Receipts'),
        RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow(
              'py4',
              AppIcons.receipt,
              'Weekly report by email',
              subtitle: 'ahmed@example.com',
            ),
            DriverSwitchRow(
              'py5',
              AppIcons.percent,
              'Show the fee on each trip',
              tone: Tone.gold,
            ),
          ],
        ),
      ],
    );
  }
}

/// Maintenance reminders.
class DriverSetMaintScreen extends StatelessWidget {
  const DriverSetMaintScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Maintenance',
      subtitle: 'Toyota Hiace · 48,200 km',
      parent: DriverRoutes.setVehicle,
      footer: [
        DriverButton(
          'Add a Service',
          icon: AppIcons.plus,
          say: 'Enter the service and its date.',
        ),
      ],
      values: {'mt1': true, 'mt2': true},
      children: [
        GroupLabel('Coming up', first: true),
        DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          gap: 11,
          children: [
            IconTitle(
              AppIcons.tool,
              'Oil change',
              subtitle: 'Due at 49,000 km',
              tone: Tone.gold,
              tile: 42,
              titleSize: 15.5,
              trailing: Pill('800 km left', tone: Tone.gold),
            ),
            ThinBar(0.92, color: AppColors.gold),
          ],
        ),
        SizedBox(height: 10),
        DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          gap: 11,
          children: [
            IconTitle(
              AppIcons.car,
              'Tire check',
              subtitle: 'Due at 52,000 km',
              tile: 42,
              titleSize: 15.5,
              trailing: Pill('3,800 km left'),
            ),
            ThinBar(0.62),
          ],
        ),
        SizedBox(height: 10),
        DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          gap: 11,
          children: [
            IconTitle(
              AppIcons.shieldCheck,
              'Brake check',
              subtitle: 'Due at 55,000 km',
              tile: 42,
              titleSize: 15.5,
              trailing: Pill('6,800 km left'),
            ),
            ThinBar(0.45),
          ],
        ),
        SizedBox(height: 10),
        GroupLabel('Papers'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.doc,
              'Insurance',
              subtitle: 'Valid until 31 March 2027',
              tone: Tone.turquoise,
              to: DriverRoutes.docUpload,
            ),
            DriverRow(
              AppIcons.carFront,
              'Driving license',
              subtitle: 'Expires on 9 February 2027',
              tone: Tone.gold,
              to: DriverRoutes.docUpload,
            ),
          ],
        ),
        GroupLabel('Reminders'),
        RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow('mt1', AppIcons.bell, 'Remind me 500 km before'),
            DriverSwitchRow(
              'mt2',
              AppIcons.calendar,
              'Remind me 30 days before papers expire',
              tone: Tone.turquoise,
            ),
          ],
        ),
      ],
    );
  }
}

/// Notification settings.
class DriverSetNotifScreen extends StatelessWidget {
  const DriverSetNotifScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Notifications',
      parent: DriverRoutes.settings,
      values: {
        'vol': 'v2',
        'n1': true,
        'n2': true,
        'n3': true,
        'n4': true,
        'n5': true,
        'n6': false,
        'n7': true,
        'n8': true,
        'n9': true,
      },
      children: [
        GroupLabel('Rides', first: true),
        RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow(
              'n1',
              AppIcons.car,
              'Ride requests',
              subtitle: 'New requests near you',
            ),
            DriverSwitchRow(
              'n2',
              AppIcons.calendar,
              'Booked trips',
              subtitle: '30 minutes before you leave',
              tone: Tone.turquoise,
            ),
            DriverSwitchRow('n3', AppIcons.chat, 'Passenger messages'),
          ],
        ),
        GroupLabel('Money and account'),
        RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow(
              'n4',
              AppIcons.wallet,
              'Earnings and payouts',
              subtitle: 'Daily summary and transfers',
            ),
            DriverSwitchRow(
              'n5',
              AppIcons.verified,
              'Verification updates',
              subtitle: 'Documents and expiry dates',
              tone: Tone.turquoise,
            ),
            DriverSwitchRow(
              'n6',
              AppIcons.megaphone,
              'Offers and news',
              subtitle: 'Bonuses and announcements',
              tone: Tone.gold,
            ),
          ],
        ),
        GroupLabel('Sound and vibration'),
        RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow('n7', AppIcons.volume, 'Sound'),
            DriverSwitchRow(
              'n8',
              AppIcons.vibrate,
              'Vibration',
              tone: Tone.turquoise,
            ),
            DriverSwitchRow(
              'n9',
              AppIcons.bell,
              'Keep ringing',
              subtitle: 'Until I answer the request',
              tone: Tone.gold,
            ),
          ],
        ),
        SectionTitle('Request volume'),
        ValueTabs('vol', [('v1', 'Normal'), ('v2', 'Loud'), ('v3', 'Loudest')]),
        SizedBox(height: 12),
        DriverNote(
          'Safety alerts are always on.',
          tone: Tone.red,
          icon: AppIcons.shieldAlert,
        ),
      ],
    );
  }
}

/// Privacy and security.
class DriverSetPrivacyScreen extends StatelessWidget {
  const DriverSetPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Privacy and Security',
      parent: DriverRoutes.settings,
      values: {'q1': true, 'q2': true, 'q3': false},
      children: [
        GroupLabel('Sign-in', first: true),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.lock,
              'Change password',
              subtitle: 'Changed 3 months ago',
              to: DriverRoutes.changePassword,
            ),
            DriverRow(
              AppIcons.key,
              'Two-step sign-in',
              subtitle: 'On, by text message',
              tone: Tone.turquoise,
              to: DriverRoutes.twoFactor,
            ),
            DriverRow(
              AppIcons.phoneDevice,
              'Active sessions',
              subtitle: '2 devices',
              tone: Tone.gold,
              to: DriverRoutes.sessions,
            ),
          ],
        ),
        GroupLabel('Location'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.navigation,
              'Location access',
              subtitle: 'While using the app',
              to: DriverRoutes.locationSettings,
            ),
          ],
        ),
        GroupLabel('What passengers see'),
        RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow(
              'q1',
              AppIcons.image,
              'My photo',
              subtitle: 'Helps them recognize you',
            ),
            DriverSwitchRow('q2', AppIcons.star, 'My reviews', tone: Tone.gold),
            DriverSwitchRow(
              'q3',
              AppIcons.phone,
              'My phone number',
              subtitle: "Calls go through MA'AK when off",
              tone: Tone.neutral,
            ),
          ],
        ),
        GroupLabel('My data'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.download,
              'Download my data',
              subtitle: 'We email you a copy',
              tone: Tone.neutral,
              say: 'We will email your data within 48 hours.',
            ),
          ],
        ),
      ],
    );
  }
}

/// Two-step sign-in.
class DriverTwoFactorScreen extends StatelessWidget {
  const DriverTwoFactorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Two-Step Sign-In',
      parent: DriverRoutes.setPrivacy,
      footer: [DriverButton('Save', to: DriverRoutes.setPrivacy)],
      values: {'way': 'sms', 'tf': true},
      children: [
        DriverCard(
          padding: EdgeInsets.all(14),
          children: [
            IconTitle(
              AppIcons.shieldCheck,
              'Two-step sign-in is on',
              subtitle: 'We ask for a code on each new phone.',
              tile: 50,
              titleSize: 16.5,
              trailing: ValueSwitch('tf', 'Two-step sign-in'),
            ),
          ],
        ),
        SectionTitle('How to get your code'),
        ChoiceList(
          'way',
          [
            Choice(
              'sms',
              'Text message',
              AppIcons.message,
              subtitle: '+20 100 123 4567',
            ),
            Choice(
              'app',
              'Authenticator app',
              AppIcons.phoneDevice,
              tone: Tone.turquoise,
              subtitle: 'Works without a signal',
            ),
            Choice(
              'mail',
              'Email',
              AppIcons.mail,
              tone: Tone.gold,
              subtitle: 'ahmed@example.com',
            ),
          ],
        ),
        SectionTitle('If you lose your phone'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.key,
              'Backup codes',
              subtitle: '8 codes left',
              tone: Tone.neutral,
              say: 'Your backup codes are ready to save.',
            ),
          ],
        ),
      ],
    );
  }
}

/// Active sessions.
class DriverSessionsScreen extends StatelessWidget {
  const DriverSessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Active Sessions',
      parent: DriverRoutes.setPrivacy,
      footer: [
        DriverButton(
          'Sign Out All Other Devices',
          kind: ButtonKind.outlined,
          say: 'All other devices were signed out.',
        ),
      ],
      children: [
        GroupLabel('This phone', first: true),
        DriverCard(
          padding: EdgeInsets.all(14),
          children: [
            IconTitle(
              AppIcons.phoneDevice,
              'iPhone 18 Pro Max',
              subtitle: 'Cairo · Active now',
              tile: 48,
              trailing: Pill('This phone'),
            ),
          ],
        ),
        GroupLabel('Other devices'),
        DriverCard(
          padding: EdgeInsets.all(14),
          gap: 14,
          children: [
            IconTitle(
              AppIcons.phoneDevice,
              'Samsung Galaxy A54',
              subtitle: 'Giza · 11 December, 8:20 PM',
              tone: Tone.neutral,
              tile: 48,
            ),
            DriverButton(
              'Sign Out This Device',
              kind: ButtonKind.dangerOutlined,
              height: 48,
              size: 15,
              say: 'Samsung Galaxy A54 was signed out.',
            ),
          ],
        ),
        SizedBox(height: 12),
        DriverNote(
          'Do not recognize a device? Sign it out and change your password.',
          tone: Tone.gold,
          icon: AppIcons.shieldAlert,
        ),
      ],
    );
  }
}

/// Location permissions.
class DriverLocationSettingsScreen extends StatelessWidget {
  const DriverLocationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Location Access',
      parent: DriverRoutes.setPrivacy,
      footer: [
        DriverButton(
          'Open Phone Settings',
          kind: ButtonKind.outlined,
          icon: AppIcons.gear,
          say: 'Opening your phone settings…',
        ),
      ],
      values: {'loc': 'use', 'prec': true},
      children: [
        ChoiceList(
          'loc',
          [
            Choice(
              'use',
              'While using the app',
              AppIcons.navigation,
              subtitle: 'Recommended',
            ),
            Choice(
              'always',
              'Always',
              AppIcons.pinLive,
              tone: Tone.turquoise,
              subtitle: 'Get requests when the app is closed',
            ),
            Choice(
              'never',
              'Never',
              AppIcons.ban,
              tone: Tone.red,
              subtitle: 'You cannot go online',
            ),
          ],
        ),
        SectionTitle('Accuracy'),
        RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow(
              'prec',
              AppIcons.locate,
              'Precise location',
              subtitle: 'Passengers find you faster',
            ),
          ],
        ),
        SizedBox(height: 12),
        DriverNote(
          'We stop using your location as soon as you go offline.',
          tone: Tone.emerald,
          icon: AppIcons.eyeOff,
        ),
      ],
    );
  }
}

/// Language and appearance.
class DriverLanguageScreen extends StatefulWidget {
  const DriverLanguageScreen({super.key});

  @override
  State<DriverLanguageScreen> createState() => _DriverLanguageScreenState();
}

class _DriverLanguageScreenState extends State<DriverLanguageScreen> {
  static const _sizes = [
    ('Small', 14.0),
    ('Default', 16.0),
    ('Large', 20.0),
    ('Largest', 24.0),
  ];

  static const _modes = [ThemeMode.light, ThemeMode.dark, ThemeMode.system];

  int _size = 1;

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    return DriverPage(
      title: 'Language and Appearance',
      parent: DriverRoutes.settings,
      values: const {'night': true, 'clock': false},
      footer: const [DriverButton('Done', to: DriverRoutes.settings)],
      children: [
        TrText('Language', style: AppText.semi(16.5)),
        const SizedBox(height: 10),
        _language('ar', 'العربية', 'Arabic, right to left'),
        const SizedBox(height: 8),
        _language('en', 'English', 'Left to right'),
        const SectionTitle('Appearance'),
        SegmentBar(
          labels: [for (final mode in _modes) appearanceNames[mode]!],
          index: _modes.indexOf(settings.mode),
          onChanged: (i) => settings.setMode(_modes[i]),
        ),
        const SectionTitle('Text size'),
        SegmentBar(
          labels: [for (final (name, _) in _sizes) name],
          index: _size,
          onChanged: (i) => setState(() => _size = i),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.neutral,
            borderRadius: BorderRadius.circular(16),
          ),
          child: TrText(
            'Turn right onto El Nasr Street.',
            style: AppText.medium(_sizes[_size].$2),
          ),
        ),
        const SectionTitle('On the road'),
        const RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow(
              'night',
              AppIcons.moon,
              'Dark map at night',
              subtitle: 'From sunset to sunrise',
              tone: Tone.neutral,
            ),
            DriverSwitchRow(
              'clock',
              AppIcons.clock,
              '24-hour clock',
              tone: Tone.turquoise,
            ),
          ],
        ),
      ],
    );
  }

  Widget _language(String code, String name, String detail) {
    final on = AppSettings.instance.language == code;
    return AppCard(
      selected: on,
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: () => AppSettings.instance.setLanguage(code),
      child: Row(
        children: [
          const IconTile(AppIcons.globe, size: 42, radius: 13),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Written in its own language, so it is never translated.
                Text(name, style: AppText.semi(15)),
                TrText(detail, style: AppText.regular(13)),
              ],
            ),
          ),
          SelectMark(on: on, radio: true),
        ],
      ),
    );
  }
}

/// Log out confirmation.
class DriverLogoutScreen extends StatelessWidget {
  const DriverLogoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverDialogPage(
      under: DriverSettingsScreen(),
      icon: AppIcons.logout,
      tone: Tone.red,
      title: 'Log out?',
      text: 'You will go offline and stop receiving ride requests on this phone.',
      children: [
        DriverButton(
          'Log Out',
          kind: ButtonKind.danger,
          to: Routes.driverLogin,
        ),
        DriverButton(
          'Stay Signed In',
          kind: ButtonKind.outlined,
          height: 52,
          size: 16,
          to: DriverRoutes.settings,
        ),
      ],
    );
  }
}

/// Pause account.
class DriverDeactivateScreen extends StatelessWidget {
  const DriverDeactivateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Pause My Account',
      parent: DriverRoutes.setAccount,
      footer: const [
        DriverButton('Pause My Account', to: DriverRoutes.paused),
        DriverButton(
          'Keep My Account Active',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.setAccount,
        ),
      ],
      values: const {'dur': 'w1'},
      children: [
        TrText(
          'Take a break without losing your rating, documents or trip history.',
          style: AppText.regular(15.5),
        ),
        const SectionTitle('For how long?'),
        const ChoiceList(
          'dur',
          [
            Choice('w1', '1 week', AppIcons.calendar, tone: Tone.turquoise),
            Choice('m1', '1 month', AppIcons.calendar, tone: Tone.turquoise),
            Choice(
              'open',
              'Until I come back',
              AppIcons.clock,
              tone: Tone.gold,
            ),
          ],
        ),
        const SectionTitle('While you are paused'),
        const DriverCard(
          gap: 12,
          children: [
            IconLine(
              AppIcons.crossCircle,
              'You will not receive ride requests',
              color: AppColors.redText,
            ),
            IconLine(AppIcons.checkCircle, 'You can still withdraw your money'),
            IconLine(
              AppIcons.checkCircle,
              'You can return at any time by signing in',
            ),
          ],
        ),
        const SizedBox(height: 12),
        const DriverNote(
          'You have 2 booked trips. They will go to other drivers.',
          tone: Tone.gold,
          icon: AppIcons.calendar,
        ),
      ],
    );
  }
}

/// Account paused.
class DriverPausedScreen extends StatelessWidget {
  const DriverPausedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      footer: [
        DriverButton('Return to Driving', to: DriverRoutes.homeOffline),
        DriverButton(
          'Open Wallet',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.wallet,
        ),
      ],
      top: 78,
      children: [
        PageIntro(
          RoundBadge(
            AppIcons.pause,
            background: AppColors.gold,
            ring: AppColors.goldTint,
          ),
          'Your account is paused',
          'It opens again on 25 December 2026. You can come back sooner.',
        ),
        SizedBox(height: 26),
        DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            Fact('Rating kept', '4.9'),
            Fact('Wallet balance', 'EGP 2,100.00'),
            Fact('Documents', 'All approved', last: true),
          ],
        ),
      ],
    );
  }
}

/// Delete account.
class DriverDeleteScreen extends StatelessWidget {
  const DriverDeleteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Delete My Account',
      parent: DriverRoutes.setAccount,
      footer: [
        DriverButton(
          'Continue to Delete',
          kind: ButtonKind.danger,
          to: DriverRoutes.deleteConfirm,
        ),
        DriverButton(
          'Pause Instead',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.deactivate,
        ),
      ],
      values: {'d1': false, 'd2': false, 'd3': false, 'd4': false},
      children: [
        DriverNote(
          'This cannot be undone.',
          tone: Tone.red,
          icon: AppIcons.shieldAlert,
        ),
        SectionTitle('Before you go'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.wallet,
              'Withdraw EGP 2,100.00',
              subtitle: 'Your balance must be zero',
              tone: Tone.gold,
              to: DriverRoutes.withdraw,
            ),
            DriverRow(
              AppIcons.calendar,
              '2 booked trips',
              subtitle: 'They will be cancelled',
              tone: Tone.turquoise,
              to: DriverRoutes.tripsUpcoming,
            ),
          ],
        ),
        SectionTitle('What we delete'),
        DriverCard(
          gap: 12,
          children: [
            IconLine(
              AppIcons.trash,
              'Your profile, photo and reviews',
              color: AppColors.redText,
            ),
            IconLine(
              AppIcons.trash,
              'Your documents and vehicle details',
              color: AppColors.redText,
            ),
            IconLine(
              AppIcons.trash,
              'Your saved contacts and settings',
              color: AppColors.redText,
            ),
          ],
        ),
        SizedBox(height: 12),
        DriverNote(
          'We keep payment records for as long as the law requires.',
          tone: Tone.neutral,
        ),
        SectionTitle('Why are you leaving?'),
        ChipList(
          [
            ('d1', 'I stopped driving'),
            ('d2', 'Low earnings'),
            ('d3', 'Problems with the app'),
            ('d4', 'Something else'),
          ],
        ),
      ],
    );
  }
}

/// Delete account confirmation.
class DriverDeleteConfirmScreen extends StatelessWidget {
  const DriverDeleteConfirmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverDialogPage(
      under: DriverDeleteScreen(),
      icon: AppIcons.trash,
      tone: Tone.red,
      title: 'Delete your account for good?',
      text: 'Your driver account and all its data will be removed within 30 '
          'days.',
      values: {'typed': false},
      children: [
        _DeleteField(),
        Gate(
          ['typed'],
          ready: DriverButton(
            'Delete My Account',
            kind: ButtonKind.danger,
            icon: AppIcons.trash,
            to: Routes.driverLogin,
          ),
          waiting: 'Delete My Account',
        ),
        DriverButton(
          'Keep My Account',
          kind: ButtonKind.outlined,
          height: 52,
          size: 16,
          to: DriverRoutes.setAccount,
        ),
      ],
    );
  }
}

/// The word DELETE unlocks the button. It is the same in both languages.
class _DeleteField extends StatelessWidget {
  const _DeleteField();

  @override
  Widget build(BuildContext context) {
    final values = DriverValues.of(context);
    return DriverField(
      'Type DELETE to confirm',
      hint: 'DELETE',
      icon: AppIcons.edit,
      onChanged: (text) =>
          values.pick('typed', text.trim().toUpperCase() == 'DELETE'),
    );
  }
}
