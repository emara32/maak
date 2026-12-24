import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 33 - Accessibility settings
class AccessSettingsScreen extends StatefulWidget {
  const AccessSettingsScreen({super.key});

  @override
  State<AccessSettingsScreen> createState() => _AccessSettingsScreenState();
}

class _AccessSettingsScreenState extends State<AccessSettingsScreen> {
  static const _sizes = [
    ('Small', 13.0),
    ('Default', 15.0),
    ('Large', 18.0),
    ('Extra Large', 21.0),
  ];

  int _size = 2;
  int _speed = 1;
  final Set<String> _on = {
    'Screen Reader Support',
    'Larger Touch Targets',
    'Extended Interaction Time',
    'Voice Guidance',
    'Written Communication',
    'Visual Notifications',
  };

  SwitchRow _row(AppIconData icon, String title, String subtitle, Tone tone) {
    return SwitchRow(
      icon,
      title,
      subtitle: subtitle,
      tone: tone,
      on: _on.contains(title),
      onTap: () => setState(() {
        if (!_on.remove(title)) _on.add(title);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 24);
    const small = SizedBox(height: 12);
    return AppScreen(
      title: 'Accessibility Settings',
      children: [
        TrText(
          "Make MA'AK easier and more comfortable to use.",
          style: AppText.regular(15),
        ),
        const SizedBox(height: 20),
        const StepTitle(1, 'Visual Accessibility'),
        small,
        RowGroup(
          children: [
            _textSize(),
            _row(
              AppIcons.contrast,
              'High Contrast Mode',
              'Stronger colors and outlines for easier reading.',
              Tone.neutral,
            ),
            _row(
              AppIcons.speaker,
              'Screen Reader Support',
              'Optimized labels for TalkBack and VoiceOver.',
              Tone.turquoise,
            ),
            _row(
              AppIcons.pulse,
              'Reduce Animations',
              'Minimize motion and moving effects.',
              Tone.turquoise,
            ),
          ],
        ),
        gap,
        const StepTitle(2, 'Interaction Accessibility'),
        small,
        RowGroup(
          children: [
            _row(
              AppIcons.touch,
              'Larger Touch Targets',
              'Bigger buttons and spacing for easier tapping.',
              Tone.emerald,
            ),
            _row(
              AppIcons.gridView,
              'Simplified Navigation',
              'Show only the most important options.',
              Tone.emerald,
            ),
            _row(
              AppIcons.timer,
              'Extended Interaction Time',
              'More time before messages and prompts close.',
              Tone.gold,
            ),
          ],
        ),
        gap,
        const StepTitle(3, 'Audio Accessibility'),
        small,
        RowGroup(
          children: [
            _row(
              AppIcons.volume,
              'Voice Guidance',
              'Hear directions and ride updates read aloud.',
              Tone.emerald,
            ),
            _row(
              AppIcons.bell,
              'Spoken Notifications',
              'Notifications are read out when they arrive.',
              Tone.gold,
            ),
            _voiceSpeed(),
          ],
        ),
        gap,
        const StepTitle(4, 'Communication'),
        small,
        RowGroup(
          children: [
            _row(
              AppIcons.message,
              'Written Communication',
              'Drivers message you in text instead of calling.',
              Tone.turquoise,
            ),
            _row(
              AppIcons.eye,
              'Visual Notifications',
              'Flash and on-screen alerts in place of sounds.',
              Tone.turquoise,
            ),
            SettingRow(
              AppIcons.hand,
              'Sign Language Support Preferences',
              subtitle: 'Choose your sign language and video call options.',
              tone: Tone.gold,
              onTap: () => go(context, Routes.comms),
            ),
          ],
        ),
        gap,
        AppButton('Save Settings', onTap: () => goBack(context)),
      ],
    );
  }

  Widget _heading(
    AppIconData icon,
    Tone tone,
    String title,
    String subtitle,
  ) {
    return Row(
      children: [
        IconTile(icon, tone: tone),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrText(title, style: AppText.semi(15)),
              TrText(subtitle, style: AppText.regular(13)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _textSize() {
    final (name, points) = _sizes[_size];
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _heading(
                  AppIcons.textSize,
                  Tone.turquoise,
                  'Text Size',
                  'Make words easier to read across the app.',
                ),
              ),
              const SizedBox(width: 8),
              Pill(name, tone: Tone.turquoise, size: 13),
            ],
          ),
          Row(
            children: [
              TrText('A', style: AppText.semi(13)),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 8,
                    activeTrackColor: AppColors.emerald,
                    inactiveTrackColor: AppColors.fieldLine,
                    thumbColor: AppColors.tealInk,
                    overlayColor: const Color(0x2216B89A),
                    activeTickMarkColor: Colors.transparent,
                    inactiveTickMarkColor: Colors.transparent,
                  ),
                  child: Slider(
                    value: _size.toDouble(),
                    max: 3,
                    divisions: 3,
                    semanticFormatterCallback: (value) =>
                        trf('Text size: {0}', [_sizes[value.round()].$1]),
                    onChanged: (value) =>
                        setState(() => _size = value.round()),
                  ),
                ),
              ),
              TrText('A', style: AppText.semi(23)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.neutralSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TrText(
              'Your driver is arriving in 3 minutes.',
              style: AppText.medium(points),
            ),
          ),
        ],
      ),
    );
  }

  Widget _voiceSpeed() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          _heading(
            AppIcons.gauge,
            Tone.emerald,
            'Adjustable Voice Speed',
            'Choose how fast spoken guidance is read.',
          ),
          const SizedBox(height: 10),
          SegmentBar(
            labels: const ['Slow', 'Normal', 'Fast'],
            index: _speed,
            onChanged: (index) => setState(() => _speed = index),
          ),
        ],
      ),
    );
  }
}
