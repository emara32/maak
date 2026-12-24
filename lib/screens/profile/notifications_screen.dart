import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

class _Notice {
  const _Notice(
    this.id, {
    required this.kind,
    required this.group,
    required this.title,
    required this.text,
    required this.time,
    required this.icon,
    required this.tone,
  });

  final int id;
  final String kind;
  final String group;
  final String title;
  final String text;
  final String time;
  final AppIconData icon;
  final Tone tone;
}

const _filters = ['All', 'Rides', 'Payments', 'Updates'];

/// 30 - Notifications
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const _notices = [
    _Notice(
      1,
      kind: 'Rides',
      group: 'Today',
      title: 'Ride Confirmed',
      text: 'Your accessible ride has been confirmed.',
      time: '10:15 AM',
      icon: AppIcons.car,
      tone: Tone.emerald,
    ),
    _Notice(
      2,
      kind: 'Rides',
      group: 'Earlier',
      title: 'Driver Arriving',
      text: 'Ahmed Mohamed is approaching your pickup location.',
      time: 'Yesterday',
      icon: AppIcons.pinClock,
      tone: Tone.turquoise,
    ),
    _Notice(
      3,
      kind: 'Payments',
      group: 'Earlier',
      title: 'Payment Successful',
      text: 'Your payment of EGP 120 was completed.',
      time: '12 Dec',
      icon: AppIcons.cardCheck,
      tone: Tone.gold,
    ),
    _Notice(
      4,
      kind: 'Updates',
      group: 'Earlier',
      title: 'Accessibility Update',
      text: 'Your accessibility preferences have been successfully updated.',
      time: '10 Dec',
      icon: AppIcons.wheelchair,
      tone: Tone.emerald,
    ),
  ];

  String _filter = 'All';
  final Set<int> _unread = {1, 2};

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final notice in _notices)
        if (_filter == 'All' || notice.kind == _filter) notice,
    ];
    return _NotificationsPage(
      filter: _filter,
      onFilter: (filter) => setState(() => _filter = filter),
      onReadAll: () => setState(_unread.clear),
      children: [
        for (var i = 0; i < shown.length; i++) ...[
          if (i == 0 || shown[i - 1].group != shown[i].group)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 8),
              child: TrText(
                shown[i].group,
                style: AppText.semi(14, color: AppColors.textSoft),
              ),
            ),
          _card(shown[i]),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _card(_Notice notice) {
    final unread = _unread.contains(notice.id);
    return AppCard(
      color: unread ? AppColors.mintSelected : AppColors.white,
      line: unread ? AppColors.mintBorder : AppColors.border,
      padding: const EdgeInsets.all(12),
      onTap: () {
        setState(() => _unread.remove(notice.id));
        goToTab(context, Routes.trips);
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(notice.icon, tone: notice.tone, size: 44, radius: 14),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TrText(notice.title, style: AppText.semi(15.5)),
                    ),
                    const SizedBox(width: 8),
                    TrText(
                      notice.time,
                      style: AppText.medium(12.5, color: AppColors.textSoft),
                    ),
                    if (unread) ...[
                      const SizedBox(width: 8),
                      Semantics(
                        label: tr('Unread'),
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: AppColors.emerald,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                TrText(notice.text, style: AppText.regular(13.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 31 - Notifications, when there is nothing new
class NotificationsEmptyScreen extends StatefulWidget {
  const NotificationsEmptyScreen({super.key});

  @override
  State<NotificationsEmptyScreen> createState() =>
      _NotificationsEmptyScreenState();
}

class _NotificationsEmptyScreenState extends State<NotificationsEmptyScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    return _NotificationsPage(
      filter: _filter,
      onFilter: (filter) => setState(() => _filter = filter),
      onReadAll: () {},
      children: [
        const SizedBox(height: 130),
        const Art('empty_notifications', height: 200),
        const SizedBox(height: 18),
        TrText(
          "You're all caught up!",
          textAlign: TextAlign.center,
          style: AppText.bold(22),
        ),
        const SizedBox(height: 6),
        TrText(
          'No new notifications.',
          textAlign: TextAlign.center,
          style: AppText.regular(15),
        ),
      ],
    );
  }
}

/// Header and filters shared by both screens.
class _NotificationsPage extends StatelessWidget {
  const _NotificationsPage({
    required this.filter,
    required this.onFilter,
    required this.onReadAll,
    required this.children,
  });

  final String filter;
  final ValueChanged<String> onFilter;
  final VoidCallback onReadAll;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Notifications',
      showBack: false,
      tab: 2,
      actions: [
        TextLink(
          'Mark all as read',
          size: 13,
          color: AppColors.onBand,
          onTap: onReadAll,
        ),
        CircleButton.onBand(
          AppIcons.gear,
          label: 'Notification settings',
          onTap: () => go(context, Routes.settings),
        ),
      ],
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final name in _filters)
              ChoiceTag(
                name,
                on: name == filter,
                onTap: () => onFilter(name),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    );
  }
}
