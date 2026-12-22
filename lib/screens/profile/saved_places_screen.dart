import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// Round plus button used in headers.
class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CircleButton(
      AppIcons.plus,
      label: label,
      background: AppColors.emerald,
      color: AppColors.deepTeal,
      onTap: onTap,
    );
  }
}

/// 28 - Saved places
class SavedPlacesScreen extends StatelessWidget {
  const SavedPlacesScreen({super.key});

  static const _places = [
    ('Cairo University', 'Giza', Tone.emerald),
    ('City Stars Mall', 'Nasr City, Cairo', Tone.gold),
    ('Cairo International Airport', 'Heliopolis, Cairo', Tone.turquoise),
  ];

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Saved Places',
      actions: [
        AddButton(
          label: 'Add a new place',
          onTap: () => go(context, Routes.mapSelect),
        ),
      ],
      children: [
        const MapPreview(
          'map_places',
          height: 142,
          label: 'Map of your saved places',
        ),
        const SizedBox(height: 20),
        TwoColumns(
          gap: 12,
          children: [
            _mainPlace(
              context,
              AppIcons.home,
              Tone.emerald,
              'Home',
              '12 El Nasr Street, Nasr City, Cairo',
            ),
            _mainPlace(
              context,
              AppIcons.work,
              Tone.turquoise,
              'Work',
              'Smart Village, Giza, Egypt',
            ),
          ],
        ),
        const SectionTitle('Other Favorite Places'),
        for (final (name, area, tone) in _places) ...[
          AppCard(
            radius: 18,
            padding: const EdgeInsetsDirectional.fromSTEB(10, 9, 4, 9),
            child: Row(
              children: [
                IconTile(AppIcons.pin, tone: tone),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: AppText.semi(15)),
                      Text(area, style: AppText.regular(12.5)),
                    ],
                  ),
                ),
                CircleButton(
                  AppIcons.edit,
                  label: 'Edit $name',
                  background: Colors.transparent,
                  onTap: () => go(context, Routes.mapSelect),
                ),
                CircleButton(
                  AppIcons.more,
                  label: 'More options for $name',
                  background: Colors.transparent,
                  onTap: () => showMessage(
                    context,
                    '$name: rename or remove this place.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 16),
        AppButton(
          'Add New Place',
          icon: AppIcons.plus,
          onTap: () => go(context, Routes.mapSelect),
        ),
      ],
    );
  }

  Widget _mainPlace(
    BuildContext context,
    AppIconData icon,
    Tone tone,
    String name,
    String address,
  ) {
    return AppCard(
      shadow: true,
      padding: const EdgeInsets.all(14),
      onTap: () => go(context, Routes.rideSelect),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(icon, tone: tone, size: 44, radius: 13),
              const Spacer(),
              const Chevron(),
            ],
          ),
          const SizedBox(height: 8),
          Text(name, style: AppText.semi(17)),
          Text(address, style: AppText.regular(13)),
        ],
      ),
    );
  }
}

/// 29 - Saved places, before anything is saved
class SavedPlacesEmptyScreen extends StatelessWidget {
  const SavedPlacesEmptyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void add() => go(context, Routes.mapSelect);
    return AppScreen(
      title: 'Saved Places',
      actions: [AddButton(label: 'Add a new place', onTap: add)],
      center: true,
      decor: const Decor(
        'places_blob',
        width: 190,
        height: 160,
        bottom: -60,
        left: -80,
      ),
      footer: AppButton('Add New Place', icon: AppIcons.plus, onTap: add),
      children: [
        const Art('empty_places', width: 280, height: 210),
        const SizedBox(height: 8),
        Text(
          'No saved places yet',
          textAlign: TextAlign.center,
          style: AppText.bold(22),
        ),
        const SizedBox(height: 6),
        Text(
          'Save your favorite destinations for faster booking.',
          textAlign: TextAlign.center,
          style: AppText.regular(15),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            ChoiceTag('Add Home', icon: AppIcons.home, onTap: add),
            ChoiceTag('Add Work', icon: AppIcons.work, onTap: add),
          ],
        ),
      ],
    );
  }
}
