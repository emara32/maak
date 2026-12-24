import 'package:flutter/material.dart';

import '../../services/safety_service.dart';
import '../../widgets/widgets.dart';

enum _Sos { ready, holding, sent }

/// 35 - Emergency assistance
class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen>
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

  Future<void> _call() async {
    showMessage(context, 'Calling emergency services…');
    await SafetyService.callEmergency();
  }

  @override
  Widget build(BuildContext context) {
    final status = switch (_state) {
      _Sos.ready => 'Press and hold to request emergency assistance.',
      _Sos.holding => 'Keep holding to send your SOS...',
      _Sos.sent => 'Help requested. Your location has been shared with '
          "MA'AK support.",
    };
    return AppScreen(
      title: 'Emergency Assistance',
      actions: const [IconTile(AppIcons.shieldCheck, tone: Tone.turquoise)],
      children: [
        Center(child: _sosButton()),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: TrText(
            status,
            textAlign: TextAlign.center,
            style: AppText.semi(
              15,
              color:
                  _state == _Sos.sent ? AppColors.redText : AppColors.text,
            ),
          ),
        ),
        const SizedBox(height: 14),
        NavCard(
          icon: AppIcons.phone,
          title: 'Call Emergency Services',
          titleSize: 16,
          subtitle: 'Contact emergency assistance.',
          line: AppColors.redLine,
          tile: const IconTile(
            AppIcons.phone,
            tone: Tone.red,
            size: 46,
            radius: 14,
            background: AppColors.emergency,
            color: AppColors.onDark,
          ),
          onTap: _call,
        ),
        const SizedBox(height: 8),
        NavCard(
          icon: AppIcons.pinLive,
          title: 'Share My Live Location',
          titleSize: 16,
          subtitle: 'Send your current location to trusted contacts.',
          tone: Tone.red,
          onTap: () => go(context, Routes.shareTrip),
        ),
        const SizedBox(height: 8),
        NavCard(
          icon: AppIcons.userPlus,
          title: 'Contact Trusted Person',
          titleSize: 16,
          subtitle: 'Reach someone you trust.',
          tone: Tone.red,
          onTap: () => go(context, Routes.trustedContacts),
        ),
        const SizedBox(height: 14),
        const TripFacts(
          title: 'Your Trip',
          facts: [
            ('Current Driver', 'Ahmed Mohamed'),
            ('Vehicle', 'Toyota Hiace · ABC 1234'),
            ('Current Location', 'Salah Salem Rd, Cairo'),
            ('Destination', 'Cairo University'),
          ],
        ),
        const SizedBox(height: 12),
        const InfoNote(
          'Stay in a safe location whenever possible and communicate your '
          'situation clearly.',
        ),
      ],
    );
  }

  Widget _sosButton() {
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
          width: 150,
          height: 150,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.redRing,
                  shape: BoxShape.circle,
                ),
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
                width: 120,
                height: 120,
                decoration: const BoxDecoration(
                  color: AppColors.emergency,
                  shape: BoxShape.circle,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TrText(
                      'SOS',
                      style: AppText.bold(33, color: AppColors.onDark),
                    ),
                    TrText(
                      hint,
                      style: AppText.medium(12.5, color: AppColors.onDark),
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
