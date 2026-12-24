import 'dart:async';

import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

enum _Mode { listening, processing, idle }

/// 41 - Voice assistant
class VoiceScreen extends StatefulWidget {
  const VoiceScreen({super.key});

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> {
  static const _commands = [
    'Book an accessible ride.',
    'Take me home.',
    'Where is my driver?',
    'Call my driver.',
    'Share my trip.',
  ];

  final _draft = TextEditingController();
  Timer? _timer;
  _Mode _mode = _Mode.listening;
  String _transcript = '“${tr('Book an accessible ride')}…”';

  @override
  void dispose() {
    _timer?.cancel();
    _draft.dispose();
    super.dispose();
  }

  /// Stands in for speech recognition and the assistant's answer.
  void _process(String text) {
    _timer?.cancel();
    setState(() {
      _mode = _Mode.processing;
      _transcript = '“$text”';
    });
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _mode = _Mode.idle);
    });
  }

  void _tapMic() {
    if (_mode == _Mode.listening) {
      _process(tr('Book an accessible ride'));
      return;
    }
    _timer?.cancel();
    setState(() {
      _mode = _Mode.listening;
      _transcript = '“…”';
    });
  }

  void _submit() {
    final text = _draft.text.trim();
    if (text.isEmpty) return;
    _draft.clear();
    _process(text);
  }

  @override
  Widget build(BuildContext context) {
    final (status, tone) = switch (_mode) {
      _Mode.listening => ('Listening...', Tone.emerald),
      _Mode.processing => ('Processing your request...', Tone.turquoise),
      _Mode.idle => ('Tap the microphone to speak', Tone.neutral),
    };
    return AppScreen(
      title: 'Voice Assistant',
      actions: [
        CircleButton.onBand(
          AppIcons.gear,
          label: 'Voice settings',
          onTap: () => go(context, Routes.accessSettings),
        ),
      ],
      children: [
        const AspectRatio(
          aspectRatio: 368 / 190,
          child: Art(
            'voice',
            label: 'A traveller in dark glasses speaking to a phone',
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: TrText(
            'How Can I Help You?',
            textAlign: TextAlign.center,
            style: AppText.bold(25),
          ),
        ),
        const SizedBox(height: 6),
        TrText(
          'Use your voice to book rides, find destinations, and manage your '
          'journeys.',
          textAlign: TextAlign.center,
          style: AppText.regular(15),
        ),
        const SizedBox(height: 18),
        Center(child: _micButton()),
        const SizedBox(height: 10),
        Waveform(
          color: switch (_mode) {
            _Mode.listening => AppColors.emeraldText,
            _Mode.processing => AppColors.turquoiseText,
            _Mode.idle => AppColors.fieldLine,
          },
          moving: _mode == _Mode.listening,
          flat: _mode == _Mode.idle,
        ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Column(
            children: [
              Pill(
                status,
                tone: tone,
                dot: _mode == _Mode.listening,
                size: 15,
              ),
              const SizedBox(height: 8),
              TrText(
                _mode == _Mode.idle
                    ? 'You can also type your request below.'
                    : _transcript,
                textAlign: TextAlign.center,
                style: AppText.medium(15).copyWith(
                  fontStyle: _mode == _Mode.idle ? null : FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _answer(),
        const SectionTitle('Try saying'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final command in _commands)
              ChoiceTag(
                '“${tr(command)}”',
                icon: AppIcons.mic,
                onTap: () =>
                    _process(tr(command).replaceFirst(RegExp(r'\.$'), '')),
              ),
          ],
        ),
        const SizedBox(height: 18),
        AppField(
          hint: 'Type your request instead',
          semanticLabel: 'Type your request',
          icon: AppIcons.keyboard,
          controller: _draft,
          radius: 28,
          onSubmitted: (_) => _submit(),
          trailing: Padding(
            padding: const EdgeInsets.all(6),
            child: CircleButton(
              AppIcons.send,
              label: 'Send request',
              size: 44,
              background: AppColors.emerald,
              color: AppColors.deepTeal,
              onTap: _submit,
            ),
          ),
        ),
      ],
    );
  }

  Widget _micButton() {
    final listening = _mode == _Mode.listening;
    return Semantics(
      button: true,
      label: tr(listening ? 'Stop listening' : 'Start listening'),
      child: GestureDetector(
        onTap: _tapMic,
        child: Container(
          width: 124,
          height: 124,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: listening ? AppColors.mintBorder : AppColors.neutral,
            shape: BoxShape.circle,
          ),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _mode == _Mode.processing
                  ? AppColors.turquoise
                  : AppColors.emerald,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white, width: 6),
            ),
            child: const AppIcon(
              AppIcons.mic,
              size: 38,
              color: AppColors.onDark,
            ),
          ),
        ),
      ),
    );
  }

  Widget _answer() {
    return AppCard(
      line: AppColors.mintBorder,
      lineWidth: 1.5,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const IconTile(AppIcons.speaker, filled: true, size: 36, radius: 11),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(
                  "MA'AK Assistant",
                  style: AppText.semi(12.5, color: AppColors.emeraldText),
                ),
                TrText(
                  'Sure! Where would you like to go?',
                  style: AppText.medium(16.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          CircleButton(
            AppIcons.volume,
            label: 'Read the response aloud',
            size: 44,
            radius: 13,
            background: AppColors.softMint,
            color: AppColors.emeraldText,
            onTap: () => showMessage(context, 'Reading the response aloud…'),
          ),
        ],
      ),
    );
  }
}
