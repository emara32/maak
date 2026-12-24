import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 27 - Accessibility profile
class AccessProfileScreen extends StatefulWidget {
  const AccessProfileScreen({super.key});

  @override
  State<AccessProfileScreen> createState() => _AccessProfileScreenState();
}

class _AccessProfileScreenState extends State<AccessProfileScreen> {
  static const _needChoices = [
    Choice('wheelchair', 'Wheelchair User', AppIcons.wheelchair),
    Choice('visual', 'Visual Impairment', AppIcons.eyeOffSimple),
    Choice('hearing', 'Hearing Impairment', AppIcons.ear),
    Choice('mobility', 'Mobility Assistance', AppIcons.walker),
    Choice('motor', 'Limited Motor Control', AppIcons.hand),
    Choice('other', 'Other Needs', AppIcons.plusCircle),
  ];

  static const _assistChoices = [
    Choice('ramp', 'Wheelchair Ramp', AppIcons.ramp),
    Choice('lift', 'Wheelchair Lift', AppIcons.lift),
    Choice('boarding', 'Boarding Assistance', AppIcons.hand),
    Choice('space', 'Extra Space', AppIcons.expand),
    Choice('caregiver', 'Caregiver Support', AppIcons.caregiverHeart),
    Choice('signlang', 'Sign Language Communication', AppIcons.hand),
    Choice('voice', 'Voice Guidance', AppIcons.volume),
  ];

  static const _commChoices = [
    Choice('verbal', 'Verbal Instructions', AppIcons.chatDots),
    Choice('written', 'Written Instructions', AppIcons.message),
    Choice('sign', 'Sign Language', AppIcons.hand),
    Choice('assistant', 'Voice Assistant', AppIcons.mic),
  ];

  final Set<String> _needs = {'wheelchair', 'mobility'};
  final Set<String> _assists = {'ramp', 'boarding', 'caregiver'};
  String _comm = 'written';

  void _toggle(Set<String> set, String id) => setState(() {
        if (!set.remove(id)) set.add(id);
      });

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Accessibility Profile',
      actions: const [
        IconTile(AppIcons.wheelchair, tone: Tone.turquoise, filled: true),
      ],
      children: [
        TrText(
          'Customize your preferences to make every ride comfortable and '
          'suitable for your needs.',
          style: AppText.regular(15),
        ),
        const SizedBox(height: 18),
        OptionPanel(
          icon: AppIcons.wheelchair,
          title: 'Your Accessibility Needs',
          subtitle: 'Select all that describe you. Only shared with your '
              'driver for your trips.',
          child: TwoColumns(
            children: [
              for (final choice in _needChoices)
                OptionCard(
                  choice: choice,
                  on: _needs.contains(choice.id),
                  onTap: () => _toggle(_needs, choice.id),
                  onPanel: true,
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OptionPanel(
          icon: AppIcons.hand,
          title: 'Preferred Assistance',
          subtitle: 'Choose the support you would like on every ride.',
          tone: Tone.turquoise,
          child: OptionList(
            choices: _assistChoices,
            selected: _assists,
            onToggle: (id) => _toggle(_assists, id),
            tone: Tone.turquoise,
          ),
        ),
        const SizedBox(height: 16),
        OptionPanel(
          icon: AppIcons.chat,
          title: 'Communication Preferences',
          subtitle: 'How should your driver communicate with you? Choose one.',
          tone: Tone.gold,
          child: OptionList(
            choices: _commChoices,
            selected: {_comm},
            onToggle: (id) => setState(() => _comm = id),
            tone: Tone.gold,
            radio: true,
          ),
        ),
        const SizedBox(height: 16),
        const OptionPanel(
          icon: AppIcons.edit,
          title: 'Additional Notes',
          plain: true,
          child: AppTextArea(
            label: 'Additional accessibility information',
            hint: 'For example: I travel with a service dog, or I need extra '
                'time when boarding.',
            background: AppColors.cream,
          ),
        ),
        const SizedBox(height: 24),
        AppButton('Save Changes', onTap: () => goBack(context)),
      ],
    );
  }
}
