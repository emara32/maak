import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 09 - Destination search
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _pickup = TextEditingController(
    text: tr('Current Location – Nasr City, Cairo'),
  );
  final _destination = TextEditingController();

  @override
  void dispose() {
    _pickup.dispose();
    _destination.dispose();
    super.dispose();
  }

  void _choose() => go(context, Routes.rideSelect);

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Where to?',
      actions: const [Art('search_pin', width: 64, height: 52)],
      decor: const Decor(
        'search_blob',
        width: 180,
        height: 150,
        bottom: -60,
        right: -60,
      ),
      children: [
        _routeCard(),
        const SizedBox(height: 12),
        NavCard(
          icon: AppIcons.map,
          title: 'Choose on map',
          tone: Tone.turquoise,
          onTap: () => go(context, Routes.mapSelect),
        ),
        const SectionTitle('Recent Places'),
        NavCard(
          icon: AppIcons.graduation,
          title: 'Cairo University',
          subtitle: 'Giza',
          onTap: _choose,
        ),
        const SizedBox(height: 8),
        NavCard(
          icon: AppIcons.bag,
          tone: Tone.gold,
          title: 'City Stars Mall',
          subtitle: 'Nasr City, Cairo',
          onTap: _choose,
        ),
        const SizedBox(height: 8),
        NavCard(
          icon: AppIcons.plane,
          tone: Tone.turquoise,
          title: 'Cairo International Airport',
          subtitle: 'Heliopolis, Cairo',
          onTap: _choose,
        ),
        const SectionTitle('Suggested Destinations'),
        TwoColumns(
          gap: 12,
          children: [
            _suggestion('place_park', 'Al-Azhar Park', 'Salah Salem, Cairo'),
            _suggestion('place_mall', 'Cairo Festival City', 'New Cairo'),
          ],
        ),
      ],
    );
  }

  Widget _routeCard() {
    return AppCard(
      radius: 22,
      shadow: true,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.neutralSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const LiveDot(size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: _PlainField(
                    label: 'Pickup Location',
                    controller: _pickup,
                    hint: 'Pickup address',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 7, 8, 7),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.emerald, width: 2),
            ),
            child: Row(
              children: [
                const AppIcon(
                  AppIcons.pinFilled,
                  color: AppColors.turquoiseText,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PlainField(
                    label: 'Destination',
                    controller: _destination,
                    hint: 'Search destination or address',
                    onSubmitted: (_) => _choose(),
                  ),
                ),
                CircleButton(
                  AppIcons.close,
                  label: 'Clear search',
                  size: 30,
                  background: AppColors.neutral,
                  color: AppColors.textSoft,
                  onTap: _destination.clear,
                ),
                const SizedBox(width: 10),
                CircleButton(
                  AppIcons.mic,
                  label: 'Search by voice',
                  size: 44,
                  radius: 14,
                  background: AppColors.softMint,
                  color: AppColors.emeraldText,
                  onTap: () => go(context, Routes.voice),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _suggestion(String art, String name, String area) {
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: _choose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Art(art, height: 88, fit: BoxFit.cover),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(name, style: AppText.semi(14)),
                TrText(area, style: AppText.regular(12.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Borderless field with a small label, used inside the route card.
class _PlainField extends StatelessWidget {
  const _PlainField({
    required this.label,
    required this.controller,
    required this.hint,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: TrText(
            label,
            style: AppText.medium(12, color: AppColors.textSoft),
          ),
        ),
        Semantics(
          label: tr(label),
          child: TextField(
            controller: controller,
            onSubmitted: onSubmitted,
            textInputAction: TextInputAction.search,
            style: AppText.semi(14.5),
            decoration: InputDecoration.collapsed(
              hintText: tr(hint),
              hintStyle: AppText.medium(14.5, color: AppColors.textSoft),
            ),
          ),
        ),
      ],
    );
  }
}
