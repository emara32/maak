import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 37 - Share your trip
class ShareTripScreen extends StatefulWidget {
  const ShareTripScreen({super.key});

  @override
  State<ShareTripScreen> createState() => _ShareTripScreenState();
}

class _ShareTripScreenState extends State<ShareTripScreen> {
  static const _durations = ['Until Trip Ends', '30 Minutes', '1 Hour'];

  bool _active = false;
  bool _link = true;
  bool _contacts = true;
  int _duration = 0;

  String get _summary {
    final targets = [
      if (_contacts) '3 trusted contacts',
      if (_link) 'a live link',
    ];
    final who = targets.isEmpty
        ? tr('no one yet')
        : targets.map(tr).join(tr(' and '));
    return trf('With {0} · {1}', [who, _durations[_duration]]);
  }

  void _setActive(bool value) => setState(() => _active = value);

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Share Your Trip',
      footer: _active
          ? AppButton(
              'Stop Sharing',
              kind: ButtonKind.dangerOutlined,
              onTap: () => _setActive(false),
            )
          : AppButton(
              'Start Sharing',
              icon: AppIcons.share,
              onTap: () => _setActive(true),
            ),
      children: [
        if (_active) ...[_status(), const SizedBox(height: 12)],
        MapPreview(
          'map_share',
          height: 150,
          label: 'Live map of your trip to Cairo University',
          badge: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppShadows.card,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LiveDot(color: AppColors.errorRed),
                const SizedBox(width: 5),
                TrText(
                  'LIVE',
                  style: AppText.semi(12, color: AppColors.redText),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const TripFacts(
          title: 'Trip Details',
          facts: [
            ('Driver', 'Ahmed Mohamed'),
            ('Vehicle', 'Toyota Hiace'),
            ('Destination', 'Cairo University'),
            ('Estimated Arrival', '10:35 AM'),
          ],
        ),
        const SectionTitle('How would you like to share?'),
        _method(
          icon: AppIcons.link,
          tone: Tone.turquoise,
          title: 'Share Live Link',
          subtitle: 'Generate a secure trip tracking link.',
          on: _link,
          onTap: () => setState(() => _link = !_link),
        ),
        const SizedBox(height: 8),
        _method(
          icon: AppIcons.people,
          tone: Tone.emerald,
          title: 'Share With Trusted Contacts',
          subtitle: 'Select people to receive your trip information.',
          on: _contacts,
          onTap: () => setState(() => _contacts = !_contacts),
        ),
        const SectionTitle('Sharing Duration'),
        SegmentBar(
          labels: _durations,
          index: _duration,
          onChanged: (index) => setState(() => _duration = index),
        ),
      ],
    );
  }

  Widget _status() {
    return Semantics(
      liveRegion: true,
      child: AppCard(
        color: AppColors.softMint,
        line: AppColors.emerald,
        padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 10, 8),
        child: Row(
          children: [
            const LiveDot(size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TrText('Sharing is active', style: AppText.semi(15)),
                  TrText(_summary, style: AppText.regular(13)),
                ],
              ),
            ),
            TextLink(
              'Stop',
              color: AppColors.redText,
              onTap: () => _setActive(false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _method({
    required AppIconData icon,
    required Tone tone,
    required String title,
    required String subtitle,
    required bool on,
    required VoidCallback onTap,
  }) {
    return AppCard(
      selected: on,
      radius: 18,
      padding: const EdgeInsetsDirectional.fromSTEB(10, 9, 14, 9),
      onTap: onTap,
      child: Row(
        children: [
          IconTile(icon, tone: tone, size: 44, radius: 13),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(title, style: AppText.semi(15)),
                TrText(subtitle, style: AppText.regular(13)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SelectMark(on: on),
        ],
      ),
    );
  }
}
