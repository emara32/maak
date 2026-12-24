import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// 07 - Create driver account
class DriverRegisterScreen extends StatefulWidget {
  const DriverRegisterScreen({super.key});

  @override
  State<DriverRegisterScreen> createState() => _DriverRegisterScreenState();
}

class _DriverRegisterScreenState extends State<DriverRegisterScreen> {
  int? _year;
  bool _committed = false;

  @override
  Widget build(BuildContext context) {
    return OpenScreen(
      decor: const [
        Decor('login_right', width: 190, height: 170, top: -70, left: -70),
        Decor('register_right', width: 170, height: 150, top: 40, right: -80),
      ],
      children: [
        const AspectRatio(
          aspectRatio: 404 / 154,
          child: Art(
            'driver_team',
            label: "A smiling MA'AK driver beside an accessible van, with two "
                'passengers',
          ),
        ),
        const SizedBox(height: 20),
        TrText(
          "Become a MA'AK Driver",
          textAlign: TextAlign.center,
          style: AppText.bold(28),
        ),
        const SizedBox(height: 8),
        TrText(
          'Join us and make transportation accessible for everyone.',
          textAlign: TextAlign.center,
          style: AppText.regular(15),
        ),
        const SizedBox(height: 28),
        const StepTitle(1, 'Personal Information'),
        const SizedBox(height: 16),
        const PersonalFields(),
        const _Rule(),
        const StepTitle(2, 'Required Documents'),
        const SizedBox(height: 8),
        TrText(
          'Clear photos or scans in JPG, PNG or PDF. Your documents are '
          "reviewed privately by the MA'AK safety team.",
          style: AppText.regular(13.5),
        ),
        const SizedBox(height: 14),
        _criminalRecord(context),
        const SizedBox(height: 14),
        _twoSides(context, AppIcons.idCard, 'Upload National ID'),
        const SizedBox(height: 14),
        _twoSides(context, AppIcons.carFront, 'Upload Driving License'),
        const _Rule(),
        const StepTitle(3, 'Vehicle Information'),
        const SizedBox(height: 16),
        const AppField(
          label: 'Car Make & Model',
          hint: 'e.g. Toyota Hiace',
          icon: AppIcons.car,
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _yearField()),
            const SizedBox(width: 12),
            const Expanded(
              child: AppField(
                label: 'Vehicle Color',
                hint: 'e.g. White',
                icon: AppIcons.palette,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const AppField(
          label: 'Vehicle Plate Number',
          hint: 'e.g. ABC 1234',
          icon: AppIcons.plate,
        ),
        const SizedBox(height: 18),
        _vehiclePhotos(context),
        const _Rule(),
        _commitment(),
        const SizedBox(height: 24),
        AppButton(
          'Create Driver Account',
          onTap: () => goBack(context),
        ),
        const SizedBox(height: 14),
        const FootNote('Your account is activated once your documents are '
            'verified.'),
        const SizedBox(height: 10),
        AccountPrompt(
          question: 'Already have an account?',
          action: 'Login',
          onTap: () => goBack(context),
        ),
      ],
    );
  }

  Widget _yearField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TrText('Model Year', style: AppText.medium(14)),
        const SizedBox(height: 6),
        Container(
          height: 56,
          padding: const EdgeInsetsDirectional.only(start: 16, end: 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.fieldLine, width: 1.5),
          ),
          child: Row(
            children: [
              const AppIcon(
                AppIcons.calendar,
                stroke: 1.9,
                color: AppColors.textSoft,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _year,
                    isExpanded: true,
                    hint: TrText('Select', style: AppText.medium(16)),
                    style: AppText.medium(16),
                    borderRadius: BorderRadius.circular(18),
                    dropdownColor: AppColors.white,
                    icon: const AppIcon(
                      AppIcons.chevronDown,
                      size: 18,
                      color: AppColors.textSoft,
                    ),
                    items: [
                      for (var year = 2026; year >= 2020; year--)
                        DropdownMenuItem(value: year, child: TrText('$year')),
                    ],
                    onChanged: (year) => setState(() => _year = year),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _uploadCard(AppIconData icon, String title, Widget child,
      {String? subtitle}) {
    return AppCard(
      shadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconTile(icon, tone: Tone.turquoise),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText(title, style: AppText.semi(15)),
                    if (subtitle != null)
                      TrText(subtitle, style: AppText.regular(12.5)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _criminalRecord(BuildContext context) {
    return _uploadCard(
      AppIcons.shieldCheck,
      'Upload Criminal Record Certificate',
      Column(
        children: [
          DashedBox(
            height: 124,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Art('doc_page', width: 44, height: 56),
                const SizedBox(width: 14),
                Flexible(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText('No file yet', style: AppText.semi(14)),
                      TrText(
                        'Preview appears here',
                        style: AppText.regular(12.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _smallButton(
                  AppIcons.upload,
                  'Upload File',
                  () => showMessage(context, 'Choose a JPG, PNG or PDF.'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _smallButton(
                  AppIcons.camera,
                  'Take Photo',
                  () => showMessage(context, 'Opening your camera…'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _smallButton(AppIconData icon, String label, VoidCallback onTap) {
    return AppCard(
      radius: 16,
      line: AppColors.emerald,
      lineWidth: 1.5,
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppIcon(icon, size: 18, color: AppColors.emeraldText),
          const SizedBox(width: 8),
          Flexible(
            child: TrText(
              label,
              style: AppText.semi(14, color: AppColors.emeraldText),
            ),
          ),
        ],
      ),
    );
  }

  Widget _twoSides(BuildContext context, AppIconData icon, String title) {
    Widget side(String art, String label, String message) {
      return Expanded(
        child: DashedBox(
          height: 124,
          onTap: () => showMessage(context, message),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Art(art, width: 56, height: 36),
              const SizedBox(height: 8),
              TrText(label, style: AppText.semi(13.5)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppIcon(
                    AppIcons.upload,
                    size: 14,
                    color: AppColors.emeraldText,
                  ),
                  const SizedBox(width: 5),
                  TrText(
                    'Upload',
                    style: AppText.semi(12.5, color: AppColors.emeraldText),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return _uploadCard(
      icon,
      title,
      Row(
        children: [
          side('id_front', 'Front Side', 'Choose a photo of the front side.'),
          const SizedBox(width: 10),
          side('id_back', 'Back Side', 'Choose a photo of the back side.'),
        ],
      ),
    );
  }

  Widget _vehiclePhotos(BuildContext context) {
    const views = [
      ('Front View', 'Add a photo of the front of your vehicle.'),
      ('Side View', 'Add a photo of the side of your vehicle.'),
      ('Interior', 'Add a photo of the interior.'),
      ('Ramp / Lift', 'Add a photo of the ramp or lift.'),
    ];
    return _uploadCard(
      AppIcons.image,
      'Upload Vehicle Photos',
      TwoColumns(
        children: [
          for (final (label, message) in views)
            DashedBox(
              height: 96,
              onTap: () => showMessage(context, message),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const AppIcon(
                    AppIcons.plus,
                    size: 22,
                    color: AppColors.emeraldText,
                  ),
                  const SizedBox(height: 6),
                  TrText(label, style: AppText.semi(13.5)),
                ],
              ),
            ),
        ],
      ),
      subtitle: 'Include the ramp or lift if your vehicle has one.',
    );
  }

  Widget _commitment() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.mintSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.emerald, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const IconTile(AppIcons.wheelchair, filled: true),
              const SizedBox(width: 12),
              Expanded(
                child: TrText('Accessibility Commitment', style: AppText.semi(17)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Semantics(
            checked: _committed,
            child: AppCard(
              radius: 18,
              line: _committed ? AppColors.emerald : AppColors.mintRing,
              lineWidth: 2,
              onTap: () => setState(() => _committed = !_committed),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectMark(on: _committed, size: 28),
                  const SizedBox(width: 14),
                  Expanded(
                    child: TrText(
                      'My vehicle is equipped and prepared to safely '
                      'accommodate and serve people with disabilities and '
                      'special accessibility needs.',
                      style: AppText.medium(15, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 26),
      child: Divider(height: 1, color: AppColors.border),
    );
  }
}
