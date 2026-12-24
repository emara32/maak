import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 42 - Communication assistance
class CommsScreen extends StatefulWidget {
  const CommsScreen({super.key});

  @override
  State<CommsScreen> createState() => _CommsScreenState();
}

class _CommsScreenState extends State<CommsScreen> {
  static const _modes = [
    Choice(
      'text',
      'Text Communication',
      AppIcons.message,
      subtitle: 'Type messages to your driver.',
    ),
    Choice(
      'stt',
      'Speech to Text',
      AppIcons.speechToText,
      tone: Tone.turquoise,
      subtitle: 'Convert spoken words into readable text.',
    ),
    Choice(
      'tts',
      'Text to Speech',
      AppIcons.volume,
      tone: Tone.gold,
      subtitle: 'Read written messages aloud.',
    ),
    Choice(
      'visual',
      'Visual Communication',
      AppIcons.symbols,
      tone: Tone.neutral,
      subtitle: 'Use simple visual messages and instructions.',
    ),
  ];

  static const _quick = [
    ('Please wait for me.', AppIcons.clock, Tone.turquoise),
    ('I need assistance.', AppIcons.hand, Tone.gold),
    ('Please use the ramp.', AppIcons.ramp, Tone.emerald),
    ('I am ready.', AppIcons.checkRing, Tone.emerald),
    ('Please speak slowly.', AppIcons.minusText, Tone.turquoise),
    ('I prefer written communication.', AppIcons.edit, Tone.neutral),
    ('Please stop here.', AppIcons.pinStop, Tone.red),
  ];

  final _draft = TextEditingController();
  String _mode = 'text';
  String? _picked;
  String? _sent;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  void _pick(String text) => setState(() {
        _picked = text;
        _sent = null;
        _draft.text = text;
      });

  void _send() {
    final text = _draft.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _sent = text;
      _picked = null;
      _draft.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Communication Assistance',
      actions: const [
        IconTile(AppIcons.wheelchair, tone: Tone.turquoise, filled: true),
      ],
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
          decoration: BoxDecoration(
            color: AppColors.softMint,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Art(
                  'comms',
                  height: 110,
                  label: 'A passenger and a driver chatting with speech '
                      'bubbles',
                ),
              ),
              const SizedBox(height: 8),
              TrText("Let's Communicate Easily", style: AppText.bold(20)),
              const SizedBox(height: 4),
              TrText(
                'Choose the communication method that works best for you and '
                'your driver.',
                style: AppText.regular(14.5),
              ),
            ],
          ),
        ),
        const SectionTitle('Communication Mode'),
        TwoColumns(
          children: [
            for (final mode in _modes)
              OptionCard(
                choice: mode,
                on: _mode == mode.id,
                tick: true,
                onTap: () => setState(() => _mode = mode.id),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: TrText('Quick Messages', style: AppText.semi(16)),
        ),
        TrText(
          'Tap a message to send it to your driver.',
          style: AppText.regular(13.5),
        ),
        const SizedBox(height: 10),
        TwoColumns(
          lastIsWide: true,
          children: [
            for (final (text, icon, tone) in _quick)
              AppCard(
                selected: _picked == text,
                radius: 18,
                padding: const EdgeInsets.all(12),
                onTap: () => _pick(text),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconTile(icon, tone: tone),
                    const SizedBox(height: 10),
                    TrText(text, style: AppText.semi(14.5)),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        AppTextArea(
          label: 'Custom message',
          hint: 'Write a custom message...',
          lines: 2,
          controller: _draft,
          onChanged: (_) {
            if (_sent != null) setState(() => _sent = null);
          },
        ),
        const SizedBox(height: 10),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: AppButton(
            'Send',
            icon: AppIcons.send,
            height: 48,
            expand: false,
            onTap: _send,
          ),
        ),
        if (_sent != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Semantics(
              liveRegion: true,
              child: TrText(
                trf('✓ Sent to your driver: “{0}”', [_sent!]),
                style: AppText.semi(14, color: AppColors.emeraldText),
              ),
            ),
          ),
        const SizedBox(height: 18),
        const FootNote(
          'Communication preferences can be adjusted at any time.',
          icon: AppIcons.info,
        ),
      ],
    );
  }
}
