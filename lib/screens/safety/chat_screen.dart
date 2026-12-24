import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

class _Message {
  const _Message(this.text, this.time, {this.mine = false});

  final String text;
  final String time;
  final bool mine;
}

/// 39 - Support chat
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const _replies = [
    'Booking Problem',
    'Driver Assistance',
    'Payment Issue',
    'Accessibility Support',
  ];

  final _draft = TextEditingController();
  final _scroll = ScrollController();
  final List<_Message> _messages = [
    const _Message(
      "Hello! Welcome to MA'AK Support. How can we help you today?",
      '10:42 AM',
    ),
    const _Message(
      'I need help with my accessible ride booking.',
      '10:43 AM',
      mine: true,
    ),
    const _Message("Of course! I'd be happy to assist you.", '10:43 AM'),
  ];

  @override
  void dispose() {
    _draft.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String text) {
    final message = text.trim();
    if (message.isEmpty) return;
    setState(() {
      _messages.add(_Message(message, 'Just now', mine: true));
      _draft.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          HeaderBand(child: _header()),
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.all(AppTheme.margin),
              children: [
                const Center(child: Pill('Today', tone: Tone.neutral)),
                const SizedBox(height: 12),
                for (final message in _messages) _bubble(message),
              ],
            ),
          ),
          _composer(),
        ],
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        CircleButton.onBand(
          AppIcons.arrowBack,
          label: 'Back',
          onTap: () => goBack(context),
        ),
        const SizedBox(width: 12),
        const Avatar('avatar_support'),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrText(
                "MA'AK Support",
                style: AppText.semi(17, color: AppColors.onDark),
              ),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.emerald,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  TrText(
                    'Online',
                    style: AppText.medium(13, color: AppColors.onBand),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bubble(_Message message) {
    final mine = message.mine;
    const round = Radius.circular(20);
    const tail = Radius.circular(6);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment:
            mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          TrText(
            mine ? 'You' : "MA'AK Support",
            style: AppText.medium(12.5, color: AppColors.textSoft),
          ),
          const SizedBox(height: 4),
          FractionallySizedBox(
            widthFactor: 0.86,
            alignment: mine
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: Align(
              alignment: mine
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: mine ? AppColors.emerald : AppColors.white,
                  borderRadius: BorderRadiusDirectional.only(
                    topStart: round,
                    topEnd: round,
                    bottomStart: mine ? round : tail,
                    bottomEnd: mine ? tail : round,
                  ),
                  border: mine
                      ? null
                      : Border.all(color: AppColors.border),
                ),
                child: TrText(
                  message.text,
                  style: AppText.medium(
                    15.5,
                    color: mine ? AppColors.deepTeal : AppColors.text,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TrText(
                message.time,
                style: AppText.medium(12, color: AppColors.textSoft),
              ),
              if (mine) ...[
                const SizedBox(width: 6),
                const AppIcon(
                  AppIcons.doubleCheck,
                  size: 14,
                  color: AppColors.emeraldText,
                ),
                const SizedBox(width: 3),
                TrText(
                  'Read',
                  style: AppText.semi(12, color: AppColors.emeraldText),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _composer() {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(0, 10, 0, safeBottom + 10),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.margin),
            child: Row(
              children: [
                for (final reply in _replies) ...[
                  ChoiceTag(
                    reply,
                    ink: AppColors.emeraldText,
                    onTap: () => _send(reply),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                CircleButton(
                  AppIcons.clip,
                  label: 'Attach a file',
                  background: Colors.transparent,
                  onTap: () =>
                      showMessage(context, 'Choose a photo or file to attach.'),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: AppField(
                    hint: 'Type your message...',
                    semanticLabel: 'Message',
                    controller: _draft,
                    minHeight: 50,
                    radius: 26,
                    background: AppColors.neutralSoft,
                    onSubmitted: _send,
                    trailing: IconButton(
                      tooltip: 'Record a voice message',
                      onPressed: () =>
                          showMessage(context, 'Recording a voice message…'),
                      icon: const AppIcon(AppIcons.mic),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleButton(
                  AppIcons.send,
                  label: 'Send message',
                  size: 50,
                  background: AppColors.emerald,
                  color: AppColors.deepTeal,
                  onTap: () => _send(_draft.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
