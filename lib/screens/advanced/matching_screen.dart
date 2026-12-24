import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 43 - Find your perfect ride
class MatchingScreen extends StatefulWidget {
  const MatchingScreen({super.key});

  @override
  State<MatchingScreen> createState() => _MatchingScreenState();
}

class _MatchingScreenState extends State<MatchingScreen> {
  bool _vanPicked = true;

  @override
  Widget build(BuildContext context) {
    void toRides() => go(context, Routes.rideSelect);
    return AppScreen(
      title: 'Find Your Perfect Ride',
      actions: const [IconTile(AppIcons.sparkle, tone: Tone.turquoise)],
      children: [
        TrText('Matching Your Accessibility Needs', style: AppText.bold(20)),
        const SizedBox(height: 4),
        TrText(
          "We're finding a vehicle that meets your mobility and assistance "
          'preferences.',
          style: AppText.regular(14.5),
        ),
        const SizedBox(height: 16),
        _requirements(),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 4,
          children: [
            TrText('Matching Vehicles', style: AppText.semi(16)),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppIcon(
                  AppIcons.shieldCheck,
                  size: 14,
                  color: AppColors.emeraldText,
                ),
                const SizedBox(width: 5),
                TrText(
                  "Features verified by MA'AK",
                  style: AppText.medium(12.5, color: AppColors.emeraldText),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        Stack(
          clipBehavior: Clip.none,
          children: [
            _vehicle(
              art: 'match_van',
              tint: AppColors.turquoiseTint,
              name: 'Accessible Van',
              detail: 'Ramp-equipped · verified driver',
              features: const [
                ('Wheelchair Ramp', 'Available'),
                ('Extra Space', 'Available'),
                ('Boarding Assistance', 'Available'),
                ('Driver Communication', 'Written'),
              ],
              percent: 100,
              verdict: 'Best Match',
              note: 'Meets all 4 of your requirements.',
              tone: Tone.emerald,
              on: _vanPicked,
              onTap: () => setState(() => _vanPicked = true),
            ),
            const PositionedDirectional(
              top: -13,
              start: 18,
              child: Pill(
                'Best Match',
                icon: AppIcons.starSolid,
                filled: true,
                size: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _vehicle(
          art: 'match_mpv',
          tint: AppColors.softMint,
          name: 'Accessible MPV',
          detail: 'Lift-equipped · verified driver',
          features: const [
            ('Wheelchair Lift', 'Available'),
            ('Extra Space', 'Available'),
            ('Wheelchair Ramp', 'Lift instead'),
          ],
          percent: 85,
          verdict: 'Good Match',
          note: 'Has a lift instead of the ramp you asked for.',
          tone: Tone.turquoise,
          on: !_vanPicked,
          onTap: () => setState(() => _vanPicked = false),
        ),
        const SizedBox(height: 18),
        _unsuitable(),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          child: InfoNote(
            _vanPicked
                ? 'This vehicle meets all your selected accessibility '
                    'requirements.'
                : 'This vehicle meets most of your requirements, but uses a '
                    'lift instead of a ramp.',
            title: 'Why this vehicle?',
          ),
        ),
        const SizedBox(height: 20),
        AppButton('Select This Vehicle', onTap: toRides),
        const SizedBox(height: 10),
        AppButton(
          'Compare Vehicles',
          kind: ButtonKind.outlined,
          height: 50,
          onTap: toRides,
        ),
      ],
    );
  }

  Widget _requirements() {
    return AppCard(
      color: AppColors.mintSurface,
      line: AppColors.mintBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TrText('Your Requirements', style: AppText.semi(15.5)),
              ),
              ChoiceTag(
                'Edit Preferences',
                icon: AppIcons.edit,
                ink: AppColors.emeraldText,
                onTap: () => go(context, Routes.accessProfile),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pill(
                'Wheelchair Ramp Required',
                icon: AppIcons.ramp,
                size: 13.5,
                background: AppColors.white,
              ),
              Pill(
                'Extra Interior Space',
                icon: AppIcons.expand,
                size: 13.5,
                background: AppColors.white,
              ),
              Pill(
                'Boarding Assistance',
                icon: AppIcons.hand,
                size: 13.5,
                background: AppColors.white,
              ),
              Pill(
                'Written Communication',
                icon: AppIcons.message,
                size: 13.5,
                background: AppColors.white,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _photo(String art, Color tint) {
    return Container(
      width: 120,
      height: 78,
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Art(art),
    );
  }

  Widget _names(String name, String detail) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrText(name, style: AppText.semi(17)),
          TrText(detail, style: AppText.regular(13)),
        ],
      ),
    );
  }

  Widget _feature(String name, String value, {bool missing = false}) {
    final swapped = value == 'Lift instead';
    final color = missing
        ? AppColors.redText
        : swapped
            ? AppColors.goldText
            : AppColors.emeraldText;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: TrText(name, style: AppText.medium(14))),
          AppIcon(
            missing
                ? AppIcons.crossCircle
                : swapped
                    ? AppIcons.minusCircle
                    : AppIcons.checkCircle,
            size: 16,
            color: swapped ? AppColors.gold : color,
            contrast: swapped ? AppColors.deepTeal : AppColors.white,
          ),
          const SizedBox(width: 6),
          TrText(value, style: AppText.semi(14, color: color)),
        ],
      ),
    );
  }

  Widget _vehicle({
    required String art,
    required Color tint,
    required String name,
    required String detail,
    required List<(String, String)> features,
    required int percent,
    required String verdict,
    required String note,
    required Tone tone,
    required bool on,
    required VoidCallback onTap,
  }) {
    return AppCard(
      selected: on,
      radius: 22,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _photo(art, tint),
              const SizedBox(width: 14),
              _names(name, detail),
              const SizedBox(width: 8),
              SelectMark(on: on, radio: true),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 9),
            child: Divider(height: 1, color: AppColors.border),
          ),
          for (final (feature, value) in features) _feature(feature, value),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: TrText('Compatibility', style: AppText.medium(13))),
              TrText(
                '$percent% · ${tr(verdict)}',
                style: AppText.semi(16, color: tone.ink),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: percent / 100,
              minHeight: 9,
              color: tone.fill,
              backgroundColor: AppColors.border,
            ),
          ),
          const SizedBox(height: 8),
          TrText(note, style: AppText.regular(13)),
        ],
      ),
    );
  }

  Widget _unsuitable() {
    const badge = Pill('NOT SELECTABLE', tone: Tone.neutral, size: 10.5);
    final narrow = MediaQuery.sizeOf(context).width < 420;
    return DashedBox(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _photo('match_sedan', AppColors.neutral),
              const SizedBox(width: 14),
              _names('Comfort Sedan', 'Standard car'),
              if (!narrow) ...[const SizedBox(width: 6), badge],
            ],
          ),
          if (narrow)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: badge,
              ),
            ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 9),
            child: Divider(height: 1, color: AppColors.border),
          ),
          _feature('Comfortable Seating', 'Available'),
          _feature('Wheelchair Access', 'Not Available', missing: true),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.redTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const AppIcon(AppIcons.ban, size: 18, color: AppColors.redText),
                const SizedBox(width: 8),
                Expanded(
                  child: TrText(
                    'Not Suitable',
                    style: AppText.semi(15, color: AppColors.redText),
                  ),
                ),
                TrText(
                  'No wheelchair access',
                  style: AppText.medium(12.5, color: AppColors.redText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
