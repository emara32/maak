import 'package:flutter/material.dart';

import '../../services/safety_service.dart';
import '../../widgets/driver/driver.dart';

// Safety, SOS and emergency contacts.

/// Safety center.
class DriverSafetyScreen extends StatelessWidget {
  const DriverSafetyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Safety Center',
      parent: DriverRoutes.profile,
      children: [
        DriverCard(
          to: DriverRoutes.sos,
          color: AppColors.emergency,
          line: AppColors.emergency,
          children: [
            IconTitle(
              AppIcons.shieldAlert,
              'Emergency SOS',
              subtitle: 'Get help now, day or night',
              tile: 52,
              titleSize: 18,
              color: AppColors.onDark,
              subtitleColor: AppColors.onDark,
              trailing: Chevron(color: AppColors.onDark),
              tileColor: Color(0x2EFFFFFF),
              iconColor: AppColors.onDark,
            ),
          ],
        ),
        SectionTitle('During a trip'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.pinLive,
              'Share my live trip',
              subtitle: 'Let someone follow your route',
              tone: Tone.turquoise,
              to: DriverRoutes.shareTrip,
            ),
            DriverRow(
              AppIcons.people,
              'Emergency contacts',
              subtitle: '2 people',
              to: DriverRoutes.contacts,
            ),
          ],
        ),
        SectionTitle('Report'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.shieldAlert,
              'An incident',
              subtitle: 'Anything that felt unsafe',
              tone: Tone.gold,
              to: DriverRoutes.incident,
            ),
            DriverRow(
              AppIcons.crash,
              'An accident',
              subtitle: 'With or without injuries',
              tone: Tone.red,
              to: DriverRoutes.accident,
            ),
            DriverRow(
              AppIcons.caregiverHeart,
              'A worry about a passenger',
              subtitle: 'Health, abuse or neglect',
              to: DriverRoutes.passengerConcern,
            ),
          ],
        ),
        SectionTitle('Learn'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.graduation,
              'Safety guidelines',
              subtitle: 'Ramps, straps and first steps',
              tone: Tone.neutral,
              to: DriverRoutes.safetyGuide,
            ),
          ],
        ),
      ],
    );
  }
}

/// Emergency SOS.
class DriverSosScreen extends StatefulWidget {
  const DriverSosScreen({super.key});

  @override
  State<DriverSosScreen> createState() => _DriverSosScreenState();
}

enum _Sos { ready, holding, sent }

class _DriverSosScreenState extends State<DriverSosScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
    reverseDuration: const Duration(milliseconds: 250),
    // Keep the full three seconds when the phone turns animations off.
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener((status) {
      if (status == AnimationStatus.completed) _send();
    });

  _Sos _state = _Sos.ready;

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  void _start() {
    if (_state != _Sos.ready) return;
    setState(() => _state = _Sos.holding);
    _hold.forward(from: 0);
  }

  void _stop() {
    // Once the three seconds are over, the request is on its way.
    if (_state != _Sos.holding || _hold.isCompleted) return;
    setState(() => _state = _Sos.ready);
    _hold.reverse();
  }

  Future<void> _send() async {
    try {
      await SafetyService.sendSos();
      if (!mounted) return;
      setState(() => _state = _Sos.sent);
    } catch (_) {
      if (!mounted) return;
      setState(() => _state = _Sos.ready);
      _hold.value = 0;
      showMessage(
        context,
        'Your SOS was not sent. Call emergency services now.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Emergency SOS',
      parent: DriverRoutes.safety,
      children: [
        Center(child: _button()),
        const SizedBox(height: 14),
        Semantics(
          liveRegion: true,
          child: _state == _Sos.sent
              ? const DriverButton(
                  'Help is coming. See details',
                  kind: ButtonKind.danger,
                  to: DriverRoutes.sosSent,
                )
              : TrText(
                  _state == _Sos.holding
                      ? 'Keep holding to send your SOS…'
                      : 'Press and hold to call for help.',
                  textAlign: TextAlign.center,
                  style: AppText.semi(16),
                ),
        ),
        const SizedBox(height: 14),
        TrText(
          "MA'AK gets your live location, your vehicle and your passenger's "
          'needs.',
          textAlign: TextAlign.center,
          style: AppText.regular(14.5, height: 1.5),
        ),
        const SectionTitle('Call directly'),
        const Columns(
          children: [
            DriverButton(
              'Ambulance 123',
              kind: ButtonKind.dangerOutlined,
              icon: AppIcons.pulse,
              height: 58,
              size: 15,
              say: 'Calling ambulance, 123…',
            ),
            DriverButton(
              'Police 122',
              kind: ButtonKind.dangerOutlined,
              icon: AppIcons.shieldAlert,
              height: 58,
              size: 15,
              say: 'Calling police, 122…',
            ),
          ],
        ),
        const SectionTitle('Your trip now'),
        const DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            Fact('Passenger', 'Mariam Adel'),
            Fact('Vehicle', 'Toyota Hiace · ABC 1234'),
            Fact('Location', 'Salah Salem Road, Cairo'),
            Fact('Heading to', 'Cairo University', last: true),
          ],
        ),
      ],
    );
  }

  Widget _button() {
    final hint = switch (_state) {
      _Sos.ready => 'Hold 3 sec',
      _Sos.holding => 'Keep holding',
      _Sos.sent => 'Sent',
    };
    return Semantics(
      button: true,
      label: trf('SOS. {0}', [hint]),
      excludeSemantics: true,
      // Screen readers cannot hold: one activation starts the three seconds,
      // a second one cancels them.
      onTap: _state == _Sos.holding ? _stop : _start,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _start(),
        onPointerUp: (_) => _stop(),
        onPointerCancel: (_) => _stop(),
        child: SizedBox(
          width: 172,
          height: 172,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.redRing,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.expand(),
              ),
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _hold,
                  builder: (context, _) => CircularProgressIndicator(
                    value: _hold.value,
                    strokeWidth: 9,
                    color: AppColors.redText,
                    backgroundColor: Colors.transparent,
                  ),
                ),
              ),
              Container(
                width: 134,
                height: 134,
                decoration: const BoxDecoration(
                  color: AppColors.emergency,
                  shape: BoxShape.circle,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'SOS',
                      style: AppText.bold(38, color: AppColors.onDark),
                    ),
                    TrText(
                      hint,
                      style: AppText.semi(13, color: AppColors.onDark),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Emergency confirmation.
class DriverSosSentScreen extends StatelessWidget {
  const DriverSosSentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      top: 22,
      footer: [
        DriverButton(
          'Call Ambulance 123',
          kind: ButtonKind.danger,
          icon: AppIcons.phone,
          say: 'Calling ambulance, 123…',
        ),
        DriverButton(
          'I Am Safe Now',
          kind: ButtonKind.outlined,
          icon: AppIcons.check,
          height: 52,
          size: 16,
          to: DriverRoutes.home,
        ),
      ],
      children: [
        PageIntro(
          RoundBadge(
            AppIcons.shieldCheck,
            background: AppColors.emergency,
            color: AppColors.onDark,
            ring: AppColors.redTint,
            size: 104,
          ),
          'Your SOS was received',
          "MA'AK's safety team will call you in less than a minute. Stay in "
              'a safe place.',
        ),
        SizedBox(height: 22),
        DriverCard(
          padding: EdgeInsets.all(18),
          children: [
            StepList([
              ('Location shared', 'Salah Salem Road, Cairo', StepPhase.done),
              ('Safety team alerted', 'Case SOS-2026-0093', StepPhase.done),
              ('Your contacts were told', 'Mona and Khaled', StepPhase.done),
              (
                'Safety team is calling you',
                'Keep your phone close',
                StepPhase.now
              ),
            ]),
          ],
        ),
        SizedBox(height: 12),
        DriverNote(
          'They know that your passenger uses a wheelchair and may need help '
          'to leave the vehicle.',
          icon: AppIcons.wheelchair,
        ),
      ],
    );
  }
}

/// Emergency contacts.
class DriverContactsScreen extends StatelessWidget {
  const DriverContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Emergency Contacts',
      parent: DriverRoutes.safety,
      footer: const [
        DriverButton(
          'Add Contact',
          icon: AppIcons.userPlus,
          to: DriverRoutes.contactAdd,
        ),
      ],
      values: const {'ec1': true, 'ec2': false},
      children: [
        TrText(
          'We tell these people when you send an SOS.',
          style: AppText.regular(15),
        ),
        const SizedBox(height: 14),
        DriverCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          children: [
            Row(
              children: [
                const Avatar(
                  'avatar_hanan',
                  size: 50,
                  background: AppColors.softMint,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: TrText(
                              'Mona Mohamed',
                              style: AppText.semi(16),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Pill('First', icon: AppIcons.starSolid),
                        ],
                      ),
                      TrText('Wife', style: AppText.regular(13.5)),
                      TrText('+20 101 234 5678', style: AppText.medium(13.5)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const DriverCircle(
                  AppIcons.edit,
                  'Edit Mona Mohamed',
                  size: 46,
                  to: DriverRoutes.contactAdd,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        DriverCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          children: [
            Row(
              children: [
                const Avatar(
                  'avatar_mohamed',
                  size: 50,
                  background: AppColors.redTint,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: TrText(
                              'Khaled Mohamed',
                              style: AppText.semi(16),
                            ),
                          ),
                        ],
                      ),
                      TrText('Brother', style: AppText.regular(13.5)),
                      TrText('+20 102 345 6789', style: AppText.medium(13.5)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const DriverCircle(
                  AppIcons.edit,
                  'Edit Khaled Mohamed',
                  size: 46,
                  to: DriverRoutes.contactAdd,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        const SizedBox(height: 12),
        const RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow(
              'ec1',
              AppIcons.pinLive,
              'Share my location with them',
              subtitle: 'Only after an SOS',
              tone: Tone.turquoise,
            ),
            DriverSwitchRow(
              'ec2',
              AppIcons.route,
              'Tell them when I start a trip',
              tone: Tone.neutral,
            ),
          ],
        ),
      ],
    );
  }
}

/// Add emergency contact.
class DriverContactAddScreen extends StatelessWidget {
  const DriverContactAddScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Add Contact',
      parent: DriverRoutes.contacts,
      footer: const [DriverButton('Save Contact', to: DriverRoutes.contacts)],
      values: const {'rel': 'fa', 'cc': false},
      children: [
        const DriverButton(
          'Choose From My Phone',
          kind: ButtonKind.mint,
          icon: AppIcons.people,
          height: 52,
          size: 15.5,
          say: 'Choose a person from your contacts.',
        ),
        const SizedBox(height: 20),
        const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DriverField(
              'Full Name',
              hint: 'Their full name',
              icon: AppIcons.user,
            ),
            SizedBox(height: 16),
            DriverField(
              'Phone Number',
              hint: '+20 1XX XXX XXXX',
              icon: AppIcons.phoneDevice,
              keyboard: TextInputType.phone,
            ),
          ],
        ),
        const SizedBox(height: 18),
        TrText('Relationship', style: AppText.medium(14)),
        const SizedBox(height: 8),
        const ValueTabs(
          'rel',
          [('fa', 'Family'), ('fr', 'Friend'), ('ot', 'Other')],
        ),
        const SizedBox(height: 12),
        const RowGroup(
          indent: 68,
          children: [
            DriverSwitchRow(
              'cc',
              AppIcons.starSolid,
              'Call this person first',
              tone: Tone.gold,
            ),
          ],
        ),
      ],
    );
  }
}

/// Share live trip location.
class DriverShareTripScreen extends StatelessWidget {
  const DriverShareTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Share My Trip',
      parent: DriverRoutes.safety,
      values: {'s1': true, 's2': false},
      footer: [
        DriverButton(
          'Start Sharing',
          icon: AppIcons.share,
          say: 'Your live trip is shared.',
        ),
      ],
      children: [
        PictureFrame(
          height: 150,
          child: Art(
            'map_share',
            width: double.infinity,
            height: 150,
            fit: BoxFit.cover,
            label: 'Your live position on the way to Cairo University',
          ),
        ),
        SizedBox(height: 12),
        LiveBar(
          'Live until 10:35 AM',
          subtitle: 'Sharing stops when the trip ends.',
          color: AppColors.errorRed,
        ),
        SectionTitle('Share with'),
        CheckList([
          Choice(
            's1',
            'Mona Mohamed',
            AppIcons.userPlus,
            subtitle: 'Wife',
          ),
          Choice(
            's2',
            'Khaled Mohamed',
            AppIcons.userPlus,
            tone: Tone.turquoise,
            subtitle: 'Brother',
          ),
        ]),
        SizedBox(height: 12),
        DriverButton(
          'Copy Live Link',
          kind: ButtonKind.mint,
          icon: AppIcons.link,
          height: 50,
          say: 'Live link copied.',
        ),
        SizedBox(height: 12),
        DriverNote(
          "Your passenger's name and needs are never shared.",
          tone: Tone.neutral,
          icon: AppIcons.lock,
        ),
      ],
    );
  }
}

/// Report an incident.
class DriverIncidentScreen extends StatelessWidget {
  const DriverIncidentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Report an Incident',
      parent: DriverRoutes.safety,
      footer: [DriverButton('Send Report', to: DriverRoutes.reportSent)],
      values: {'in': 'eq'},
      children: [
        DriverNote(
          'If you are in danger, use SOS first.',
          tone: Tone.red,
          icon: AppIcons.shieldAlert,
        ),
        SectionTitle('What kind of incident?'),
        ChoiceList(
          'in',
          [
            Choice(
              'thr',
              'Threat or harassment',
              AppIcons.shieldAlert,
              tone: Tone.red,
            ),
            Choice(
              'fall',
              'A fall or injury',
              AppIcons.walker,
              tone: Tone.gold,
            ),
            Choice(
              'eq',
              'Ramp or strap failure',
              AppIcons.ramp,
              tone: Tone.turquoise,
            ),
            Choice(
              'thf',
              'Theft or lost item',
              AppIcons.bag,
              tone: Tone.neutral,
            ),
          ],
        ),
        SectionTitle('When and where'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.clock,
              'Today, 8:52 AM',
              subtitle: 'Nasr City, Cairo',
              tone: Tone.turquoise,
              value: 'Change',
              to: DriverRoutes.tripDate,
            ),
          ],
        ),
        SizedBox(height: 16),
        AppTextArea(
          label: 'What happened?',
          hint: 'Describe it in your own words',
          lines: 3,
        ),
        SizedBox(height: 12),
        Columns(
          children: [
            DriverButton(
              'Add Photos',
              kind: ButtonKind.mint,
              icon: AppIcons.camera,
              height: 50,
              size: 15,
              say: 'Choose photos to add.',
            ),
            DriverButton(
              'Record Voice',
              kind: ButtonKind.turquoise,
              icon: AppIcons.mic,
              height: 50,
              size: 15,
              say: 'Recording…',
            ),
          ],
        ),
      ],
    );
  }
}

/// Report an accident.
class DriverAccidentScreen extends StatelessWidget {
  const DriverAccidentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Report an Accident',
      parent: DriverRoutes.safety,
      footer: const [DriverButton('Send Report', to: DriverRoutes.reportSent)],
      values: const {'ac1': false, 'ac2': false, 'ac3': false},
      children: [
        DriverCard(
          line: AppColors.redLine,
          gap: 12,
          children: [
            TrText('Is anyone hurt?', style: AppText.bold(18)),
            TrText(
              'Check yourself and your passenger. Do not move anyone who '
              'may have a neck or back injury.',
              style: AppText.regular(14.5),
            ),
            const DriverButton(
              'Yes, Call Ambulance 123',
              kind: ButtonKind.danger,
              icon: AppIcons.phone,
              height: 54,
              size: 16,
              say: 'Calling ambulance, 123…',
            ),
          ],
        ),
        const SectionTitle('If everyone is safe'),
        const CheckList(
          [
            Choice(
              'ac1',
              'Hazard lights are on',
              AppIcons.car,
              tone: Tone.gold,
              subtitle: 'Move off the road if you can',
            ),
            Choice(
              'ac2',
              'I took photos',
              AppIcons.camera,
              tone: Tone.turquoise,
              subtitle: 'Both vehicles and the plates',
            ),
            Choice(
              'ac3',
              "I have the other driver's details",
              AppIcons.user,
              subtitle: 'Name, phone and plate',
            ),
          ],
        ),
        const SizedBox(height: 16),
        const DriverField(
          'Other Vehicle Plate (optional)',
          hint: 'e.g. ABC 1234',
          icon: AppIcons.plate,
        ),
        const SizedBox(height: 14),
        const AppTextArea(
          label: 'What happened?',
          hint: 'Describe the accident',
          lines: 3,
        ),
        const SizedBox(height: 12),
        const DriverNote(
          'Mariam will get another accessible vehicle right away.',
          icon: AppIcons.wheelchair,
        ),
      ],
    );
  }
}

/// Passenger safety concern.
class DriverPassengerConcernScreen extends StatelessWidget {
  const DriverPassengerConcernScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Worried About a Passenger?',
      parent: DriverRoutes.safety,
      footer: const [
        DriverButton('Send to the Care Team', to: DriverRoutes.reportSent),
        DriverButton(
          'They Need Help Now',
          kind: ButtonKind.dangerOutlined,
          icon: AppIcons.shieldAlert,
          height: 52,
          size: 16,
          to: DriverRoutes.sos,
        ),
      ],
      values: const {'pc1': false, 'pc2': false, 'pc3': false, 'pc4': false},
      children: [
        TrText(
          'Tell us if something about a passenger worries you. Our care '
          'team handles it with respect.',
          style: AppText.regular(15),
        ),
        const SectionTitle('What did you notice?'),
        const CheckList(
          [
            Choice('pc1', 'They seem unwell', AppIcons.pulse, tone: Tone.red),
            Choice(
              'pc2',
              'Signs of harm or neglect',
              AppIcons.shieldAlert,
              tone: Tone.red,
            ),
            Choice(
              'pc3',
              'They were left alone',
              AppIcons.companion,
              tone: Tone.gold,
              subtitle: 'No one came to meet them',
            ),
            Choice(
              'pc4',
              'They seem confused or lost',
              AppIcons.help,
              tone: Tone.turquoise,
            ),
          ],
        ),
        const SizedBox(height: 16),
        const AppTextArea(
          label: 'What did you see or hear?',
          hint: 'Only the facts, in your own words',
          lines: 3,
        ),
        const SizedBox(height: 12),
        const DriverNote(
          'Your report is private. We do not tell the passenger or their '
          'caregiver who sent it.',
          tone: Tone.neutral,
          icon: AppIcons.lock,
        ),
      ],
    );
  }
}
