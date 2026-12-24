import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 23 - Rate your ride
class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  static const _words = ['Poor', 'Fair', 'Good', 'Great', 'Excellent'];
  static const _allTags = [
    'Friendly Driver',
    'Safe Driving',
    'On-Time Arrival',
    'Clean Vehicle',
    'Helpful Assistance',
    'Comfortable Ride',
  ];

  int _rating = 4;
  final Set<String> _tags = {'Friendly Driver', 'Helpful Assistance'};

  void _finish() => restartAt(context, Routes.home);

  @override
  Widget build(BuildContext context) {
    return OpenScreen(
      decor: const [
        Decor('rating_blob', width: 180, height: 150, top: 280, left: -90),
      ],
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 46),
          child: AspectRatio(
            aspectRatio: 336 / 154,
            child: Art(
              'driver_van',
              label: 'Your driver waving beside the accessible van',
            ),
          ),
        ),
        const SizedBox(height: 14),
        Semantics(
          header: true,
          child: TrText(
            'How Was Your Ride?',
            textAlign: TextAlign.center,
            style: AppText.bold(28),
          ),
        ),
        const SizedBox(height: 6),
        TrText(
          'Your feedback helps us improve accessible transportation.',
          textAlign: TextAlign.center,
          style: AppText.regular(15),
        ),
        const SizedBox(height: 18),
        AppCard(
          padding: const EdgeInsets.all(9),
          child: Row(
            children: [
              const Avatar('avatar_driver', size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText('Ahmed Mohamed', style: AppText.semi(16)),
                    TrText('Toyota Hiace', style: AppText.regular(13.5)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [for (var n = 1; n <= 5; n++) _star(n)],
        ),
        const SizedBox(height: 4),
        Semantics(
          liveRegion: true,
          child: TrText(
            trf('{0} · {1} out of 5', [_words[_rating - 1], _rating]),
            textAlign: TextAlign.center,
            style: AppText.semi(15, color: AppColors.goldText),
          ),
        ),
        const SectionTitle('What went well?'),
        TwoColumns(
          children: [
            for (final tag in _allTags)
              ChoiceTag(
                tag,
                on: _tags.contains(tag),
                solid: false,
                icon: _tags.contains(tag) ? AppIcons.check : null,
                onTap: () => setState(() {
                  if (!_tags.remove(tag)) _tags.add(tag);
                }),
              ),
          ],
        ),
        const SizedBox(height: 20),
        const AppTextArea(
          label: 'Share your experience (Optional)',
          hint: 'Tell us what made your ride comfortable, or what we could '
              'do better.',
          lines: 3,
        ),
        const SizedBox(height: 22),
        AppButton('Submit Rating', onTap: _finish),
        const SizedBox(height: 6),
        AppButton(
          'Skip',
          kind: ButtonKind.text,
          height: 48,
          onTap: _finish,
        ),
      ],
    );
  }

  Widget _star(int n) {
    final on = n <= _rating;
    return Semantics(
      button: true,
      selected: n == _rating,
      label: n == 1 ? tr('1 star') : trf('{0} stars', [n]),
      child: InkResponse(
        onTap: () => setState(() => _rating = n),
        radius: 30,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (on)
                const AppIcon(
                  AppIcons.starSolid,
                  size: 44,
                  color: AppColors.gold,
                ),
              AppIcon(
                AppIcons.star,
                size: 44,
                stroke: 1.6,
                color: on ? const Color(0xFFD99A00) : AppColors.borderStrong,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
