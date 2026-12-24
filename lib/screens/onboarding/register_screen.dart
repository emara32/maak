import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';
import 'login_screen.dart';

/// 05 - Create account
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const _needChoices = [
    Choice('wheelchair', 'Wheelchair User', AppIcons.wheelchair),
    Choice('visual', 'Visual Impairment', AppIcons.eyeOffSimple),
    Choice('hearing', 'Hearing Impairment', AppIcons.ear),
    Choice('mobility', 'Mobility Assistance', AppIcons.walker),
    Choice('elderly', 'Elderly Assistance', AppIcons.elderly),
    Choice('other', 'Other Accessibility Needs', AppIcons.plusCircle),
  ];

  static const _assistChoices = [
    Choice('vehicle', 'Wheelchair Accessible Vehicle', AppIcons.van),
    Choice('inout', 'Help Getting In and Out of the Vehicle', AppIcons.enter),
    Choice('journey', 'Assistance During the Journey', AppIcons.route),
    Choice('sign', 'Sign Language Communication', AppIcons.hand),
    Choice('companion', 'Companion / Caregiver Support', AppIcons.companion),
    Choice('none', 'No Special Assistance Required', AppIcons.checkRing),
  ];

  final Set<String> _needs = {'wheelchair'};
  final Set<String> _assists = {'vehicle', 'inout'};

  void _toggleNeed(String id) => setState(() {
        if (!_needs.remove(id)) _needs.add(id);
      });

  void _toggleAssist(String id) => setState(() {
        final wasOn = _assists.contains(id);
        if (id == 'none') {
          _assists.clear();
        } else {
          _assists.remove('none');
        }
        if (wasOn) {
          _assists.remove(id);
        } else {
          _assists.add(id);
        }
      });

  @override
  Widget build(BuildContext context) {
    return OpenScreen(
      decor: const [
        Decor('register_left', width: 190, height: 170, top: -70, left: -70),
        Decor('register_right', width: 170, height: 150, top: 40, right: -80),
      ],
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 34),
          child: AspectRatio(
            aspectRatio: 400 / 187,
            child: Art('friends', label: "The MA'AK friends together"),
          ),
        ),
        const SizedBox(height: 20),
        TrText(
          'Create Your Account',
          textAlign: TextAlign.center,
          style: AppText.bold(28),
        ),
        const SizedBox(height: 8),
        TrText(
          'Tell us a little about yourself so we can make every journey '
          'comfortable.',
          textAlign: TextAlign.center,
          style: AppText.regular(15),
        ),
        const SizedBox(height: 24),
        const PersonalFields(),
        const SizedBox(height: 24),
        OptionPanel(
          icon: AppIcons.heart,
          title: 'Your Accessibility Needs',
          subtitle: 'Select all that apply. This stays private and is only '
              'shared with your driver to prepare for your ride.',
          child: TwoColumns(
            children: [
              for (final choice in _needChoices)
                OptionCard(
                  choice: choice,
                  on: _needs.contains(choice.id),
                  onTap: () => _toggleNeed(choice.id),
                  onPanel: true,
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OptionPanel(
          icon: AppIcons.hand,
          title: 'How can we assist you?',
          subtitle: 'Choose as many as you like. You can change these anytime.',
          tone: Tone.turquoise,
          child: OptionList(
            choices: _assistChoices,
            selected: _assists,
            onToggle: _toggleAssist,
            tone: Tone.turquoise,
          ),
        ),
        const SizedBox(height: 20),
        const AppTextArea(
          label: 'Additional Information (Optional)',
          hint: 'Anything else that would make your ride more comfortable, '
              'such as a service animal or preferred way to communicate.',
          lines: 3,
        ),
        const SizedBox(height: 24),
        AppButton(
          'Create Account',
          onTap: () => restartAt(context, Routes.home),
        ),
        const SizedBox(height: 14),
        const FootNote('Your information is private and securely stored.'),
        const SizedBox(height: 10),
        AccountPrompt(
          question: 'Already have an account?',
          action: 'Login',
          onTap: () => goBack(context),
        ),
      ],
    );
  }
}

/// Name, email, phone and password. Shared with driver registration.
class PersonalFields extends StatelessWidget {
  const PersonalFields({super.key});

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return const Column(
      children: [
        AppField(
          label: 'Full Name',
          hint: 'Your full name',
          icon: AppIcons.user,
          keyboard: TextInputType.name,
        ),
        gap,
        AppField(
          label: 'Email Address',
          hint: 'name@example.com',
          icon: AppIcons.mail,
          keyboard: TextInputType.emailAddress,
        ),
        gap,
        AppField(
          label: 'Phone Number',
          hint: '+20 1XX XXX XXXX',
          icon: AppIcons.phoneDevice,
          keyboard: TextInputType.phone,
        ),
        gap,
        AppField(
          label: 'Password',
          hint: 'At least 8 characters',
          icon: AppIcons.lock,
          password: true,
        ),
        gap,
        AppField(
          label: 'Confirm Password',
          hint: 'Re-enter your password',
          icon: AppIcons.lockCheck,
          password: true,
        ),
      ],
    );
  }
}
