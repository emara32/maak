import 'package:flutter/material.dart';

import '../../widgets/driver/driver.dart';

// Profile, vehicle and ratings.

/// Driver profile.
class DriverProfileScreen extends StatelessWidget {
  const DriverProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'My Profile',
      actions: const [
        HeaderAction(AppIcons.gear, 'Settings', to: DriverRoutes.settings),
      ],
      tab: DriverTab.profile,
      children: [
        DriverCard(
          gap: 14,
          children: [
            Row(
              children: [
                const Avatar('avatar_driver', size: 82),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText('Ahmed Mohamed', style: AppText.bold(19)),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const StarRating('4.9'),
                          const SizedBox(width: 8),
                          Flexible(
                            child: TrText(
                              '248 reviews',
                              style: AppText.regular(13),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Pill('Verified driver', icon: AppIcons.verified),
                    ],
                  ),
                ),
              ],
            ),
            const Columns(
              count: 3,
              children: [
                StatTile('Trips', '1,248', tone: Tone.neutral),
                StatTile('Accepted', '96%', tone: Tone.neutral),
                StatTile("With MA'AK", '2 years', tone: Tone.neutral),
              ],
            ),
            const DriverButton(
              'Edit Profile',
              kind: ButtonKind.outlined,
              icon: AppIcons.edit,
              height: 48,
              size: 15.5,
              to: DriverRoutes.editProfile,
            ),
          ],
        ),
        const GroupLabel('My details'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.user,
              'Personal information',
              subtitle: 'Name, phone and email',
              to: DriverRoutes.personal,
            ),
            DriverRow(
              AppIcons.verified,
              'Verification and documents',
              subtitle: 'All 6 documents approved',
              tone: Tone.turquoise,
              to: DriverRoutes.verification,
            ),
            DriverRow(
              AppIcons.star,
              'Ratings and reviews',
              subtitle: '4.9 average',
              tone: Tone.gold,
              to: DriverRoutes.ratings,
            ),
          ],
        ),
        const GroupLabel('My vehicle'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.car,
              'Toyota Hiace',
              subtitle: 'White · ABC 1234',
              to: DriverRoutes.vehicle,
            ),
            DriverRow(
              AppIcons.wheelchair,
              'Accessibility features',
              subtitle: 'Ramp, straps and extra space',
              tone: Tone.turquoise,
              to: DriverRoutes.vehicleAccess,
            ),
          ],
        ),
        const GroupLabel('Support and safety'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.shieldCheck,
              'Safety center',
              subtitle: 'SOS, contacts and reports',
              tone: Tone.red,
              to: DriverRoutes.safety,
            ),
            DriverRow(
              AppIcons.help,
              'Help center',
              tone: Tone.neutral,
              to: DriverRoutes.help,
            ),
            DriverRow(
              AppIcons.gear,
              'Settings',
              tone: Tone.neutral,
              to: DriverRoutes.settings,
            ),
          ],
        ),
      ],
    );
  }
}

/// Personal information.
class DriverPersonalScreen extends StatelessWidget {
  const DriverPersonalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Personal Information',
      parent: DriverRoutes.profile,
      footer: [
        DriverButton(
          'Edit Information',
          icon: AppIcons.edit,
          to: DriverRoutes.editProfile,
        ),
      ],
      children: [
        DriverCard(
          children: [
            PersonRow(
              'avatar_driver',
              'Profile photo',
              subtitle: 'Passengers see this photo.',
              size: 64,
              trailing: DriverLink('Change', to: DriverRoutes.photo),
            ),
          ],
        ),
        GroupLabel('About you'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(AppIcons.user, 'Full name', value: 'Ahmed Mohamed'),
            DriverRow(
              AppIcons.calendar,
              'Date of birth',
              tone: Tone.turquoise,
              value: '14 May 1988',
            ),
            DriverRow(
              AppIcons.idCard,
              'National ID',
              tone: Tone.gold,
              value: 'Verified',
            ),
          ],
        ),
        GroupLabel('Contact'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.phoneDevice,
              'Phone',
              value: '+20 100 123 4567',
              to: DriverRoutes.changePhone,
            ),
            DriverRow(
              AppIcons.mail,
              'Email',
              tone: Tone.turquoise,
              value: 'ahmed@example.com',
              to: DriverRoutes.changeEmail,
            ),
          ],
        ),
        GroupLabel('Driver account'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.key,
              'Driver ID',
              tone: Tone.neutral,
              value: 'DRV-20418',
            ),
            DriverRow(
              AppIcons.clock,
              'Member since',
              tone: Tone.neutral,
              value: 'December 2024',
            ),
            DriverRow(
              AppIcons.globe,
              'Languages',
              tone: Tone.neutral,
              value: 'Arabic, English',
            ),
          ],
        ),
      ],
    );
  }
}

/// Edit profile.
class DriverEditProfileScreen extends StatelessWidget {
  const DriverEditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Edit Profile',
      parent: DriverRoutes.personal,
      footer: const [DriverButton('Save Changes', to: DriverRoutes.personal)],
      values: const {'l1': true, 'l2': true, 'l3': true},
      children: [
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Avatar('avatar_driver', size: 96),
            Align(
              child: DriverLink(
                'Change photo',
                size: 15,
                to: DriverRoutes.photo,
              ),
            ),
          ],
        ),
        const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DriverField(
              'Full Name',
              value: 'Ahmed Mohamed',
              icon: AppIcons.user,
              help: 'Changing your name needs a new ID check.',
            ),
            SizedBox(height: 16),
            DriverField(
              'About You',
              value: 'Two years driving accessible vans.',
              icon: AppIcons.edit,
              help: 'Passengers can read this.',
            ),
          ],
        ),
        const SizedBox(height: 18),
        TrText('Languages you speak', style: AppText.medium(14)),
        const SizedBox(height: 8),
        const ChipList(
          [('l1', 'Arabic'), ('l2', 'English'), ('l3', 'Basic sign language')],
        ),
      ],
    );
  }
}

/// Profile photo.
class DriverPhotoScreen extends StatelessWidget {
  const DriverPhotoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Profile Photo',
      parent: DriverRoutes.personal,
      footer: const [
        Columns(
          children: [
            DriverButton(
              'Take Photo',
              icon: AppIcons.camera,
              say: 'Opening your camera…',
            ),
            DriverButton(
              'Choose Photo',
              kind: ButtonKind.outlined,
              icon: AppIcons.image,
              say: 'Choose a photo from your phone.',
            ),
          ],
        ),
        DriverButton(
          'Remove Photo',
          kind: ButtonKind.text,
          height: 44,
          size: 15,
          say: 'A photo is required, so passengers can find you.',
        ),
      ],
      children: [
        const SizedBox(height: 14),
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Avatar('avatar_driver', size: 196),
            SizedBox(height: 14),
            Pill('Approved', icon: AppIcons.check),
          ],
        ),
        const SizedBox(height: 22),
        DriverCard(
          gap: 12,
          children: [
            TrText('A good photo', style: AppText.semi(16)),
            const IconLine(
              AppIcons.checkCircle,
              'Your face is clear, with no sunglasses',
            ),
            const IconLine(AppIcons.checkCircle, 'Taken in good light'),
            const IconLine(AppIcons.checkCircle, 'Only you in the picture'),
          ],
        ),
      ],
    );
  }
}

/// Verification and documents.
class DriverVerificationScreen extends StatelessWidget {
  const DriverVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Verification',
      parent: DriverRoutes.profile,
      footer: [
        DriverButton(
          'Update a Document',
          kind: ButtonKind.mint,
          icon: AppIcons.upload,
          to: DriverRoutes.docUpload,
        ),
      ],
      children: [
        DriverCard(
          color: AppColors.mintSelected,
          line: AppColors.emerald,
          children: [
            IconTitle(
              AppIcons.verified,
              'You are verified',
              subtitle: 'Last checked on 2 December 2026',
              filled: true,
              tile: 52,
              titleSize: 18,
            ),
          ],
        ),
        GroupLabel('Your documents'),
        DocumentRows(
          [
            DocumentState.approved,
            DocumentState.approved,
            DocumentState.approved,
            DocumentState.approved,
            DocumentState.approved,
            DocumentState.approved,
          ],
        ),
        SizedBox(height: 12),
        DriverNote(
          'Your driving license expires on 9 February 2027. Upload the new '
          'one before then.',
          tone: Tone.gold,
          icon: AppIcons.calendar,
        ),
      ],
    );
  }
}

/// Vehicle information.
class DriverVehicleScreen extends StatelessWidget {
  const DriverVehicleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'My Vehicle',
      parent: DriverRoutes.profile,
      actions: const [
        HeaderAction(
          AppIcons.edit,
          'Edit vehicle',
          to: DriverRoutes.vehicleEdit,
        ),
      ],
      children: [
        DriverCard(
          gap: 14,
          children: [
            const PictureFrame(
              color: AppColors.turquoiseTint,
              child: Art(
                'van_white',
                height: 118,
                label: 'White accessible van',
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText('Toyota Hiace', style: AppText.bold(20)),
                      TrText(
                        '2024 · White · Accessible van',
                        style: AppText.regular(13.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const PlateBadge('ABC 1234'),
              ],
            ),
            const Columns(
              count: 3,
              children: [
                StatTile('Seats', '4', tone: Tone.neutral),
                StatTile('Wheelchair', '1 place', tone: Tone.neutral),
                StatTile(
                  'Status',
                  'Active',
                  tone: Tone.emerald,
                  color: AppColors.emeraldText,
                ),
              ],
            ),
          ],
        ),
        const GroupLabel('Details'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.image,
              'Vehicle photos',
              subtitle: '4 photos, approved',
              to: DriverRoutes.vehiclePhotos,
            ),
            DriverRow(
              AppIcons.wheelchair,
              'Accessibility features',
              subtitle: 'Ramp, straps and extra space',
              tone: Tone.turquoise,
              to: DriverRoutes.vehicleAccess,
            ),
            DriverRow(
              AppIcons.doc,
              'Registration',
              subtitle: 'Valid until 30 June 2027',
              tone: Tone.gold,
              to: DriverRoutes.registration,
            ),
            DriverRow(
              AppIcons.ramp,
              'Ramp inspection',
              subtitle: 'Valid until 2 November 2027',
              to: DriverRoutes.verification,
            ),
          ],
        ),
        const SizedBox(height: 12),
        const DriverNote(
          'Changing your vehicle pauses your account until we check it.',
          tone: Tone.neutral,
        ),
      ],
    );
  }
}

/// Edit vehicle details.
class DriverVehicleEditScreen extends StatelessWidget {
  const DriverVehicleEditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Edit Vehicle',
      parent: DriverRoutes.vehicle,
      footer: const [DriverButton('Send for Review', to: DriverRoutes.vehicle)],
      values: const {'vt': 'van'},
      children: [
        TrText('Vehicle type', style: AppText.medium(14)),
        const SizedBox(height: 8),
        const ChoiceList(
          'vt',
          [
            Choice('van', 'Accessible van', AppIcons.van, tone: Tone.turquoise),
            Choice('mpv', 'Accessible MPV', AppIcons.carFront),
            Choice('car', 'Standard car', AppIcons.car, tone: Tone.neutral),
          ],
        ),
        const SizedBox(height: 16),
        const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DriverField(
              'Make and Model',
              value: 'Toyota Hiace',
              icon: AppIcons.car,
            ),
            SizedBox(height: 16),
            Columns(
              gap: 12,
              even: false,
              children: [
                DriverField('Year', value: '2024', icon: AppIcons.calendar),
                DriverField('Color', value: 'White', icon: AppIcons.palette),
              ],
            ),
            SizedBox(height: 16),
            DriverField(
              'Plate Number',
              value: 'ABC 1234',
              icon: AppIcons.plate,
            ),
            SizedBox(height: 16),
            DriverField(
              'Passenger Seats',
              value: '4',
              icon: AppIcons.seat,
              keyboard: TextInputType.number,
            ),
          ],
        ),
      ],
    );
  }
}

/// Vehicle photos.
class DriverVehiclePhotosScreen extends StatelessWidget {
  const DriverVehiclePhotosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Vehicle Photos',
      subtitle: '4 of 4 approved',
      parent: DriverRoutes.vehicle,
      children: [
        Columns(
          gap: 12,
          children: [
            _PhotoCard(
              'Front',
              tone: Tone.turquoise,
              picture: AppIcon(
                AppIcons.carFront,
                size: 62,
                stroke: 1.4,
                color: AppColors.turquoiseText,
              ),
            ),
            _PhotoCard(
              'Side',
              tone: Tone.turquoise,
              picture: Art('van_white', height: 84),
            ),
            _PhotoCard(
              'Interior',
              tone: Tone.emerald,
              picture: AppIcon(
                AppIcons.seat,
                size: 62,
                stroke: 1.4,
                color: AppColors.emeraldText,
              ),
            ),
            _PhotoCard(
              'Ramp',
              tone: Tone.gold,
              picture: AppIcon(
                AppIcons.rampPerson,
                size: 66,
                stroke: 1.6,
                color: AppColors.goldText,
              ),
            ),
          ],
        ),
        SizedBox(height: 14),
        DriverNote(
          'Take new photos if your vehicle changes. Passengers use them to '
          'find you.',
        ),
      ],
    );
  }
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard(this.name, {required this.picture, required this.tone});

  final String name;
  final Widget picture;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    return DriverCard(
      gap: 10,
      padding: const EdgeInsets.all(10),
      children: [
        PictureFrame(height: 108, color: tone.tint, child: picture),
        Row(
          children: [
            Expanded(child: TrText(name, style: AppText.semi(14.5))),
            const AppIcon(
              AppIcons.checkCircle,
              color: AppColors.emeraldText,
            ),
          ],
        ),
        const DriverButton(
          'Replace',
          kind: ButtonKind.mint,
          height: 44,
          size: 14,
          say: 'Choose a new photo.',
        ),
      ],
    );
  }
}

/// Vehicle accessibility features.
class DriverVehicleAccessScreen extends StatelessWidget {
  const DriverVehicleAccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Accessibility Features',
      subtitle: 'Used to match you with passengers',
      parent: DriverRoutes.vehicle,
      footer: [DriverButton('Save Features', to: DriverRoutes.vehicle)],
      values: {
        'v1': true,
        'v2': false,
        'v3': true,
        'v4': true,
        'v5': true,
        'v6': true,
      },
      children: [
        RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow(
              'v1',
              AppIcons.ramp,
              'Wheelchair ramp',
              subtitle: 'Approved until November 2027',
            ),
            DriverSwitchRow(
              'v2',
              AppIcons.lift,
              'Wheelchair lift',
              subtitle: 'Not equipped',
              tone: Tone.neutral,
            ),
            DriverSwitchRow(
              'v3',
              AppIcons.expand,
              'Extra interior space',
              subtitle: 'Room for one wheelchair',
              tone: Tone.turquoise,
            ),
            DriverSwitchRow(
              'v4',
              AppIcons.strap,
              'Securement straps',
              subtitle: 'Four-point set',
            ),
            DriverSwitchRow(
              'v5',
              AppIcons.door,
              'Low entry step',
              subtitle: 'Good for older passengers',
              tone: Tone.gold,
            ),
            DriverSwitchRow(
              'v6',
              AppIcons.hand,
              'Grab handles',
              subtitle: 'Both sides of the door',
              tone: Tone.turquoise,
            ),
          ],
        ),
        SizedBox(height: 12),
        DriverCard(
          to: DriverRoutes.wheelchair,
          padding: EdgeInsets.all(14),
          children: [
            IconTitle(
              AppIcons.wheelchair,
              'Wheelchair setup',
              subtitle: 'Sizes, weight and position',
              tone: Tone.turquoise,
              titleSize: 15.5,
              trailing: Chevron(),
            ),
          ],
        ),
        SizedBox(height: 12),
        DriverNote(
          'Turn a feature off if it stops working. We then pause requests '
          'that need it.',
          tone: Tone.gold,
          icon: AppIcons.shieldAlert,
        ),
      ],
    );
  }
}

/// Wheelchair accessibility configuration.
class DriverWheelchairScreen extends StatelessWidget {
  const DriverWheelchairScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Wheelchair Setup',
      parent: DriverRoutes.vehicleAccess,
      values: {
        'places': 1,
        'w1': true,
        'w2': true,
        'w3': false,
        'entry': 'rear',
      },
      footer: [DriverButton('Save Setup', to: DriverRoutes.vehicleAccess)],
      children: [
        DriverCard(children: [_PlacesStepper()]),
        SectionTitle('Wheelchairs you can take'),
        CheckList([
          Choice('w1', 'Manual wheelchair', AppIcons.wheelchair),
          Choice(
            'w2',
            'Folding wheelchair',
            AppIcons.expand,
            tone: Tone.turquoise,
          ),
          Choice(
            'w3',
            'Electric wheelchair',
            AppIcons.flash,
            tone: Tone.gold,
            subtitle: 'Needs a ramp for 300 kg',
          ),
        ]),
        SectionTitle('Ramp limits'),
        Row(
          children: [
            Expanded(
              child: DriverField(
                'Width (cm)',
                value: '80',
                keyboard: TextInputType.number,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: DriverField(
                'Weight (kg)',
                value: '250',
                keyboard: TextInputType.number,
              ),
            ),
          ],
        ),
        SectionTitle('Entry side'),
        ValueTabs('entry', [('rear', 'Rear'), ('side', 'Right side')]),
        SizedBox(height: 14),
        DriverNote(
          'Use the numbers printed on your ramp certificate.',
          icon: AppIcons.doc,
        ),
      ],
    );
  }
}

class _PlacesStepper extends StatelessWidget {
  const _PlacesStepper();

  @override
  Widget build(BuildContext context) {
    final values = DriverValues.of(context);
    final places = values['places'] as int? ?? 1;
    return IconTitle(
      AppIcons.wheelchair,
      'Wheelchair places',
      subtitle: 'At the same time',
      tone: Tone.turquoise,
      titleSize: 15.5,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DriverCircle(
            AppIcons.minus,
            'Fewer wheelchair places',
            size: 46,
            onTap: () => values.pick('places', places > 1 ? places - 1 : 1),
          ),
          SizedBox(
            width: 38,
            child: Text(
              '$places',
              textAlign: TextAlign.center,
              style: AppText.bold(24),
            ),
          ),
          DriverCircle(
            AppIcons.plus,
            'More wheelchair places',
            size: 46,
            background: AppColors.softMint,
            color: AppColors.emeraldText,
            onTap: () => values.pick('places', places < 2 ? places + 1 : 2),
          ),
        ],
      ),
    );
  }
}

/// Vehicle registration.
class DriverRegistrationScreen extends StatelessWidget {
  const DriverRegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Vehicle Registration',
      parent: DriverRoutes.vehicle,
      footer: [
        DriverButton(
          'Upload New Registration',
          kind: ButtonKind.mint,
          icon: AppIcons.upload,
          to: DriverRoutes.docUpload,
        ),
      ],
      children: [
        PictureFrame(
          height: 170,
          color: AppColors.neutral,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Expanded(
                  child: Art(
                    'id_front',
                    label: 'Front of the registration card',
                  ),
                ),
                SizedBox(width: 18),
                Expanded(
                  child: Art(
                    'id_back',
                    label: 'Back of the registration card',
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 12),
        DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            Fact(
              'Status',
              '',
              child: Pill('Approved', icon: AppIcons.check),
            ),
            Fact('Plate number', 'ABC 1234'),
            Fact('Registered to', 'Ahmed Mohamed'),
            Fact('Issued', '1 July 2024'),
            Fact('Expires', '30 June 2027', last: true),
          ],
        ),
        SizedBox(height: 12),
        DriverNote(
          'We will remind you 30 days before it expires.',
          icon: AppIcons.bell,
        ),
      ],
    );
  }
}

/// Ratings dashboard.
class DriverRatingsScreen extends StatelessWidget {
  const DriverRatingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Ratings and Reviews',
      parent: DriverRoutes.profile,
      children: [
        DriverCard(children: [_RatingSummary()]),
        SectionTitle('What passengers like'),
        PillWrap(
          children: [
            Pill('Helpful assistance · 201', size: 13),
            Pill('Safe driving · 188', tone: Tone.turquoise, size: 13),
            Pill('On time · 164', tone: Tone.gold, size: 13),
            Pill('Clean vehicle · 142', tone: Tone.neutral, size: 13),
          ],
        ),
        SizedBox(height: 14),
        DriverCard(
          to: DriverRoutes.ratingTips,
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          children: [
            IconTitle(
              AppIcons.sparkle,
              'Tips to keep your rating high',
              tone: Tone.gold,
              tile: 42,
              titleSize: 15,
              trailing: Chevron(),
            ),
          ],
        ),
        SectionTitle('Latest reviews'),
        _ReviewCard(
          avatar: 'avatar_sara',
          name: 'Mariam Adel',
          date: '14 December 2026',
          rating: '5.0',
          text: 'He had the ramp ready before I came out, and he wrote '
              'messages instead of calling.',
        ),
        SizedBox(height: 10),
        _ReviewCard(
          avatar: 'avatar_hanan',
          name: 'Nadia Fouad',
          date: '12 December 2026',
          rating: '5.0',
          text: 'Very patient with my walker. He walked me to the door.',
        ),
        SizedBox(height: 10),
        _ReviewCard(
          avatar: 'avatar_mohamed',
          name: 'Youssef Samir',
          date: '9 December 2026',
          rating: '4.0',
          text: 'Good trip. Please tell me earlier when we are close.',
        ),
      ],
    );
  }
}

class _RatingSummary extends StatelessWidget {
  const _RatingSummary();

  static const _counts = [(5, 228), (4, 15), (3, 3), (2, 2), (1, 0)];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          children: [
            Text('4.9', style: AppText.bold(48, height: 1.05)),
            const SizedBox(height: 6),
            const StarRow(label: '4.9 out of 5 stars'),
            const SizedBox(height: 6),
            TrText(
              '248 reviews',
              style: AppText.medium(13, color: AppColors.textSoft),
            ),
          ],
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            children: [
              for (final (stars, count) in _counts)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3.5),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 12,
                        child: Text('$stars', style: AppText.semi(13.5)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ThinBar(count / 248, color: AppColors.gold),
                      ),
                      SizedBox(
                        width: 40,
                        child: Text(
                          '$count',
                          textAlign: TextAlign.end,
                          style:
                              AppText.medium(13, color: AppColors.textSoft),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.avatar,
    required this.name,
    required this.date,
    required this.rating,
    required this.text,
  });

  final String avatar;
  final String name;
  final String date;
  final String rating;
  final String text;

  @override
  Widget build(BuildContext context) {
    return DriverCard(
      to: DriverRoutes.review,
      gap: 10,
      padding: const EdgeInsets.all(14),
      children: [
        PersonRow(
          avatar,
          name,
          subtitle: date,
          size: 40,
          trailing: StarRating(rating),
        ),
        TrText(
          text,
          style: AppText.regular(14.5, color: AppColors.text, height: 1.5),
        ),
      ],
    );
  }
}

/// Review details.
class DriverReviewScreen extends StatelessWidget {
  const DriverReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Review',
      parent: DriverRoutes.ratings,
      footer: const [
        DriverButton(
          'Send Reply',
          icon: AppIcons.send,
          say: 'Your reply was sent.',
        ),
      ],
      children: [
        DriverCard(
          gap: 14,
          children: [
            const PersonRow(
              'avatar_sara',
              'Mariam Adel',
              subtitle: '14 December 2026',
            ),
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: StarRow(size: 26, label: '5 out of 5 stars'),
            ),
            TrText(
              'He had the ramp ready before I came out, and he wrote messages '
              'instead of calling. I felt safe the whole way.',
              style: AppText.regular(16, color: AppColors.text, height: 1.6),
            ),
            const PillWrap(
              children: [
                Pill('Helpful assistance'),
                Pill('Safe driving', tone: Tone.turquoise),
              ],
            ),
          ],
        ),
        const SectionTitle('The trip'),
        const RowGroup(
          children: [
            DriverRow(
              AppIcons.car,
              'Nasr City to Cairo University',
              subtitle: '14 December, 10:10 AM · 25 min',
              to: DriverRoutes.tripDetails,
            ),
          ],
        ),
        const SectionTitle('Reply'),
        const AppTextArea(
          label: 'Your reply is visible to Mariam',
          hint: 'Write a short thank-you',
          lines: 3,
        ),
        const SizedBox(height: 8),
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: DriverLink(
            'Report this review',
            color: AppColors.redText,
            to: DriverRoutes.reportPassenger,
          ),
        ),
      ],
    );
  }
}

/// Rating improvement tips.
class DriverRatingTipsScreen extends StatelessWidget {
  const DriverRatingTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Tips for Great Trips',
      parent: DriverRoutes.ratings,
      footer: [
        DriverButton(
          'Continue Accessibility Training',
          kind: ButtonKind.mint,
          icon: AppIcons.graduation,
          say: 'Opening your training.',
        ),
      ],
      children: [
        DriverCard(
          color: AppColors.mintSelected,
          line: AppColors.emerald,
          children: [
            IconTitle(
              AppIcons.trend,
              'Your strongest point',
              subtitle: 'Helpful assistance',
              tile: 48,
              titleSize: 13,
              color: AppColors.textSoft,
            ),
          ],
        ),
        SectionTitle('One thing to work on'),
        DriverCard(
          children: [
            IconTitle(
              AppIcons.volume,
              'Say when you are close',
              subtitle: '3 passengers asked to know earlier. Send a message 2 '
                  'minutes before you arrive.',
              tone: Tone.gold,
              top: true,
            ),
          ],
        ),
        SectionTitle('Good habits'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.message,
              'Read the needs before you drive',
              subtitle: 'Prepare the ramp and straps first.',
            ),
            DriverRow(
              AppIcons.hand,
              'Ask, then help',
              subtitle: '“How can I help you?” works for everyone.',
              tone: Tone.turquoise,
            ),
            DriverRow(
              AppIcons.clock,
              'Give people time',
              subtitle: 'Do not rush boarding.',
              tone: Tone.gold,
            ),
            DriverRow(
              AppIcons.car,
              'Keep the ramp area clear',
              subtitle: 'Check it before each trip.',
            ),
          ],
        ),
      ],
    );
  }
}
