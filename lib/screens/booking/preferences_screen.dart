import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 12 - Ride preferences
class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  static const _mobilityChoices = [
    Choice('ramp', 'Wheelchair Ramp', AppIcons.ramp),
    Choice('lift', 'Wheelchair Lift', AppIcons.lift),
    Choice('space', 'Extra Space for Mobility Equipment', AppIcons.expand),
    Choice('entry', 'Easy Vehicle Entry', AppIcons.door),
    Choice('assist', 'Assistance Getting In and Out', AppIcons.hand),
  ];

  static const _communicationChoices = [
    Choice('written', 'Written Communication', AppIcons.message),
    Choice('sign', 'Sign Language Support', AppIcons.hand),
    Choice('voice', 'Voice Instructions', AppIcons.volume),
    Choice('simple', 'Simple Verbal Instructions', AppIcons.chatDots),
    Choice('none', 'No Special Communication Support', AppIcons.checkRing),
  ];

  static const _supportChoices = [
    Choice('caregiver', 'Traveling With a Caregiver', AppIcons.caregiverHeart),
    Choice('companion', 'Traveling With a Companion', AppIcons.companion),
    Choice('pickup', 'Assistance During Pickup', AppIcons.pickup),
    Choice('dropoff', 'Assistance During Drop-off', AppIcons.dropoff),
  ];

  final Set<String> _mobility = {'ramp', 'assist'};
  final Set<String> _communication = {'written'};
  final Set<String> _support = {'caregiver'};

  void _toggle(Set<String> set, String id) => setState(() {
        if (!set.remove(id)) set.add(id);
      });

  void _toggleCommunication(String id) => setState(() {
        final wasOn = _communication.contains(id);
        if (id == 'none') {
          _communication.clear();
        } else {
          _communication.remove('none');
        }
        if (wasOn) {
          _communication.remove(id);
        } else {
          _communication.add(id);
        }
      });

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Your Ride Preferences',
      subtitle: 'Tell us what you need for this specific journey.',
      children: [
        Container(
          height: 112,
          alignment: Alignment.bottomCenter,
          decoration: BoxDecoration(
            color: AppColors.softMint,
            borderRadius: BorderRadius.circular(22),
          ),
          clipBehavior: Clip.antiAlias,
          child: const Art('role_customer', height: 112),
        ),
        const SizedBox(height: 16),
        OptionPanel(
          icon: AppIcons.wheelchair,
          title: 'Mobility Requirements',
          subtitle: 'Select everything that will make getting in and out easy '
              'for you.',
          child: OptionList(
            choices: _mobilityChoices,
            selected: _mobility,
            onToggle: (id) => _toggle(_mobility, id),
            tone: Tone.emerald,
          ),
        ),
        const SizedBox(height: 16),
        OptionPanel(
          icon: AppIcons.chat,
          title: 'Communication Preferences',
          subtitle: 'How would you like your driver to communicate with you?',
          tone: Tone.turquoise,
          child: OptionList(
            choices: _communicationChoices,
            selected: _communication,
            onToggle: _toggleCommunication,
            tone: Tone.turquoise,
          ),
        ),
        const SizedBox(height: 16),
        OptionPanel(
          icon: AppIcons.heart,
          title: 'Additional Support',
          subtitle: 'Let us know who is joining you and when you need a hand.',
          tone: Tone.gold,
          child: OptionList(
            choices: _supportChoices,
            selected: _support,
            onToggle: (id) => _toggle(_support, id),
            tone: Tone.gold,
          ),
        ),
        const SizedBox(height: 16),
        const OptionPanel(
          icon: AppIcons.edit,
          title: 'Additional Instructions',
          plain: true,
          child: AppTextArea(
            label: 'Anything else your driver should know?',
            hint: 'For example: I use a folding wheelchair, please park close '
                'to the entrance.',
            background: AppColors.cream,
          ),
        ),
        const SizedBox(height: 20),
        const FootNote(
          'Your preferences will be shared with your assigned driver.',
          icon: AppIcons.info,
        ),
        const SizedBox(height: 14),
        AppButton(
          'Save Preferences & Continue',
          onTap: () => go(context, Routes.confirm),
        ),
      ],
    );
  }
}
