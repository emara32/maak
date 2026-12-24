import 'package:flutter/material.dart';

import '../../widgets/driver/driver.dart';

// Notifications.

/// Notifications center.
class DriverNotificationsScreen extends StatelessWidget {
  const DriverNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Notifications',
      tab: DriverTab.notifications,
      values: {'type': 'all'},
      actions: [
        HeaderAction(
          AppIcons.check,
          'Mark all as read',
          say: 'All notifications are marked as read.',
        ),
        HeaderAction(
          AppIcons.gear,
          'Notification settings',
          to: DriverRoutes.setNotif,
        ),
      ],
      children: [
        ValueTabs(
          'type',
          [
            ('all', 'All'),
            ('rides', 'Rides'),
            ('payments', 'Payments'),
            ('account', 'Account'),
          ],
        ),
        _NoticeList(),
      ],
    );
  }
}

class _Notice {
  const _Notice({
    required this.type,
    required this.icon,
    required this.title,
    required this.text,
    required this.time,
    required this.opens,
    this.tone = Tone.emerald,
    this.today = false,
  });

  final String type;
  final AppIconData icon;
  final Tone tone;
  final String title;
  final String text;
  final String time;

  /// Route opened by a tap.
  final String opens;

  /// Today's notices are unread.
  final bool today;
}

class _NoticeList extends StatelessWidget {
  const _NoticeList();

  static const _notices = [
    _Notice(
      type: 'rides',
      icon: AppIcons.car,
      title: 'Trip booked for 1:30 PM',
      text: 'Youssef Samir, Abbas El Akkad to City Stars Mall.',
      time: '9:20 AM',
      opens: DriverRoutes.tripUpcomingDetails,
      today: true,
    ),
    _Notice(
      type: 'payments',
      icon: AppIcons.wallet,
      tone: Tone.gold,
      title: 'You received EGP 85',
      text: 'Trip to Heliopolis Club, paid by mobile wallet.',
      time: '9:08 AM',
      opens: DriverRoutes.notifDetail,
      today: true,
    ),
    _Notice(
      type: 'account',
      icon: AppIcons.calendar,
      tone: Tone.turquoise,
      title: 'Your license expires soon',
      text: 'Upload the new one before 9 February 2027.',
      time: '8:00 AM',
      opens: DriverRoutes.verification,
      today: true,
    ),
    _Notice(
      type: 'payments',
      icon: AppIcons.bank,
      title: 'Weekly payout sent',
      text: 'EGP 3,420 to Bank Misr ending 4821.',
      time: '13 Dec',
      opens: DriverRoutes.transaction,
    ),
    _Notice(
      type: 'account',
      icon: AppIcons.verified,
      title: 'Ramp inspection approved',
      text: 'Valid until 2 November 2027.',
      time: '2 Dec',
      opens: DriverRoutes.verification,
    ),
    _Notice(
      type: 'account',
      icon: AppIcons.megaphone,
      tone: Tone.neutral,
      title: 'New: sign language calls',
      text: 'You can now reach support by video in sign language.',
      time: '1 Dec',
      opens: DriverRoutes.support,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final type = DriverValues.of(context)['type'];
    final shown = [
      for (final notice in _notices)
        if (type == 'all' || notice.type == type) notice,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final today in const [true, false])
          if (shown.any((notice) => notice.today == today)) ...[
            GroupLabel(today ? 'Today' : 'Earlier'),
            for (final notice in shown)
              if (notice.today == today)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _card(notice),
                ),
          ],
      ],
    );
  }

  Widget _card(_Notice notice) {
    return DriverCard(
      to: notice.opens,
      padding: const EdgeInsets.all(12),
      color: notice.today ? AppColors.mintSelected : AppColors.white,
      line: notice.today ? AppColors.mintBorder : AppColors.border,
      children: [
        Row(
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
                        child: TrText(notice.title, style: AppText.semi(15)),
                      ),
                      const SizedBox(width: 8),
                      TrText(
                        notice.time,
                        style:
                            AppText.medium(12.5, color: AppColors.textSoft),
                      ),
                      if (notice.today) ...[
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
      ],
    );
  }
}

/// Notification details.
class DriverNotifDetailScreen extends StatelessWidget {
  const DriverNotifDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Payment Received',
      subtitle: 'Today, 9:08 AM',
      parent: DriverRoutes.notifications,
      footer: const [
        DriverButton('Open Trip', to: DriverRoutes.tripDetails),
        DriverButton(
          'Go to Wallet',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.wallet,
        ),
      ],
      children: [
        DriverCard(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
          gap: 10,
          center: true,
          children: [
            const IconTile(
              AppIcons.wallet,
              tone: Tone.gold,
              size: 60,
              radius: 20,
            ),
            TrText('You received EGP 85.00', style: AppText.bold(22)),
            TrText(
              'Mariam Adel paid by mobile wallet for the trip to '
              'Heliopolis Club. The money is in your wallet now.',
              style: AppText.regular(15),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            Fact('Trip fare', 'EGP 100.00'),
            Fact("MA'AK service fee (15%)", '− EGP 15.00'),
            Fact(
              'Added to wallet',
              'EGP 85.00',
              color: AppColors.emeraldText,
              size: 17,
              bold: true,
              last: true,
            ),
          ],
        ),
      ],
    );
  }
}

/// Notifications – Empty state.
class DriverNotifEmptyScreen extends StatelessWidget {
  const DriverNotifEmptyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Notifications',
      actions: [
        HeaderAction(
          AppIcons.gear,
          'Notification settings',
          to: DriverRoutes.setNotif,
        ),
      ],
      tab: DriverTab.notifications,
      unread: false,
      children: [
        SizedBox(height: 90),
        PageIntro(
          Art('empty_notifications', height: 200),
          "You're all caught up",
          'New requests, payments and account updates will appear here.',
          size: 22,
        ),
      ],
    );
  }
}
