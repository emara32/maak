import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 33 - Accessibility settings
class AccessSettingsScreen extends StatefulWidget {
  const AccessSettingsScreen({super.key});

  @override
  State<AccessSettingsScreen> createState() => _AccessSettingsScreenState();
}

class _AccessSettingsScreenState extends State<AccessSettingsScreen> {
  static const _sizes = ['Small', 'Default', 'Large', 'Extra Large'];

  // Applied together by Save, so the page does not jump while choosing.
  final _saved = AppSettings.instance.access;
  late int _size = _saved.textSize;
  late int _speed = _saved.voiceSpeed;
  late final Set<String> _on = {..._saved.on};

  void _save() {
    final access = Access(textSize: _size, voiceSpeed: _speed, on: _on);
    goBack(context);
    AppSettings.instance.setAccess(access);
  }

  SwitchRow _row(
    String choice,
    AppIconData icon,
    String title,
    String subtitle,
    Tone tone,
  ) {
    return SwitchRow(
      icon,
      title,
      subtitle: subtitle,
      tone: tone,
      on: _on.contains(choice),
      onTap: () => setState(() {
        if (!_on.remove(choice)) _on.add(choice);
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
              Access.highContrast,
              AppIcons.contrast,
              'High Contrast Mode',
              'Stronger colors and outlines for easier reading.',
              Tone.neutral,
            ),
            _row(
              Access.screenReader,
              AppIcons.speaker,
              'Screen Reader Support',
              'Optimized labels for TalkBack and VoiceOver.',
              Tone.turquoise,
            ),
            _row(
              Access.reduceMotion,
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
              Access.largeTargets,
              AppIcons.touch,
              'Larger Touch Targets',
              'Bigger buttons and spacing for easier tapping.',
              Tone.emerald,
            ),
            _row(
              Access.simple,
              AppIcons.gridView,
              'Simplified Navigation',
              'Show only the most important options.',
              Tone.emerald,
            ),
            _row(
              Access.moreTime,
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
              Access.voiceGuidance,
              AppIcons.volume,
              'Voice Guidance',
              'Hear directions and ride updates read aloud.',
              Tone.emerald,
            ),
            _row(
              Access.spokenNotifications,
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
              Access.writtenCommunication,
              AppIcons.message,
              'Written Communication',
              'Drivers message you in text instead of calling.',
              Tone.turquoise,
            ),
            _row(
              Access.visualNotifications,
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
        AppButton('Save Settings', onTap: _save),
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
    final name = _sizes[_size];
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
                        trf('Text size: {0}', [_sizes[value.round()]]),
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
              style: AppText.medium(
                // Shows the new size before it is saved.
                15 * Access.textScales[_size] / _saved.textScale,
              ),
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
