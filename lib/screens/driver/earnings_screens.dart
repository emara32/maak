import 'package:flutter/material.dart';

import '../../widgets/driver/driver.dart';

// Earnings, wallet and withdrawals.

/// Earnings dashboard.
class DriverEarningsScreen extends StatelessWidget {
  const DriverEarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Earnings',
      actions: [
        HeaderAction(AppIcons.wallet, 'Wallet', to: DriverRoutes.wallet),
      ],
      tab: DriverTab.earnings,
      children: [
        RouteTabs(
          [
            ('Overview', DriverRoutes.earnings),
            ('Day', DriverRoutes.earnDaily),
            ('Week', DriverRoutes.earnWeekly),
            ('Month', DriverRoutes.earnMonthly),
          ],
          index: 0,
        ),
        SizedBox(height: 14),
        EarningsSummary(
          period: 'This week, 12–18 December',
          total: 'EGP 3,850',
          detail: '+13% on last week',
          parts: [('Today', 'EGP 440'), ('Trips', '38'), ('Online', '31 h')],
        ),
        SizedBox(height: 12),
        BarChart(
          'Weekly earnings',
          'EGP per day',
          values: [420, 560, 610, 480, 700, 640, 440],
          labels: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
          highlight: 6,
          height: 104,
        ),
        SizedBox(height: 12),
        DriverCard(
          to: DriverRoutes.wallet,
          padding: EdgeInsets.all(14),
          children: [
            IconTitle(
              AppIcons.wallet,
              'Available to withdraw',
              subtitle: 'EGP 2,100.00',
              titleSize: 13,
              color: AppColors.textSoft,
              trailing: Chevron(),
            ),
          ],
        ),
        SectionTitle('More'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.receipt,
              'Earnings by trip',
              subtitle: 'See the fare and fee for each trip',
              to: DriverRoutes.tripBreakdown,
            ),
            DriverRow(
              AppIcons.percent,
              'How the service fee works',
              subtitle: '15% of each trip fare',
              tone: Tone.gold,
              to: DriverRoutes.commission,
            ),
            DriverRow(
              AppIcons.clock,
              'Transaction history',
              subtitle: 'Payouts, trips and fees',
              tone: Tone.turquoise,
              to: DriverRoutes.transactions,
            ),
          ],
        ),
      ],
    );
  }
}

/// Daily earnings.
class DriverEarnDailyScreen extends StatelessWidget {
  const DriverEarnDailyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Earnings',
      actions: [
        HeaderAction(AppIcons.wallet, 'Wallet', to: DriverRoutes.wallet),
      ],
      tab: DriverTab.earnings,
      children: [
        RouteTabs(
          [
            ('Overview', DriverRoutes.earnings),
            ('Day', DriverRoutes.earnDaily),
            ('Week', DriverRoutes.earnWeekly),
            ('Month', DriverRoutes.earnMonthly),
          ],
          index: 1,
        ),
        SizedBox(height: 14),
        EarningsSummary(
          period: 'Today, 18 December',
          total: 'EGP 440',
          detail: '5 trips',
          parts: [
            ('Fares', 'EGP 500'),
            ('Fee', '− EGP 75'),
            ('Tips', 'EGP 15'),
          ],
        ),
        SectionTitle(
          "Today's trips",
          trailing: DriverLink('Details', to: DriverRoutes.tripBreakdown),
        ),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.car,
              'Heliopolis Club',
              subtitle: '8:50 AM · Mobile wallet',
              value: 'EGP 85',
              to: DriverRoutes.tripDetails,
            ),
            DriverRow(
              AppIcons.car,
              'Makram Ebeid',
              subtitle: '8:05 AM · Cash',
              tone: Tone.turquoise,
              value: 'EGP 68',
              to: DriverRoutes.tripDetails,
            ),
            DriverRow(
              AppIcons.car,
              'Al-Azhar Park',
              subtitle: '7:20 AM · Card',
              value: 'EGP 119',
              to: DriverRoutes.tripDetails,
            ),
            DriverRow(
              AppIcons.car,
              'Al Salam Hospital',
              subtitle: '6:45 AM · Card',
              value: 'EGP 102',
              to: DriverRoutes.tripDetails,
            ),
            DriverRow(
              AppIcons.car,
              'Nasr City',
              subtitle: '6:10 AM · Cash',
              tone: Tone.turquoise,
              value: 'EGP 51',
              to: DriverRoutes.tripDetails,
            ),
          ],
        ),
        SizedBox(height: 12),
        Columns(
          count: 3,
          children: [
            StatTile('Online', '3 h 30 m'),
            StatTile('Per hour', 'EGP 126'),
            StatTile('Per trip', 'EGP 88'),
          ],
        ),
      ],
    );
  }
}

/// Weekly earnings.
class DriverEarnWeeklyScreen extends StatelessWidget {
  const DriverEarnWeeklyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Earnings',
      actions: [
        HeaderAction(AppIcons.wallet, 'Wallet', to: DriverRoutes.wallet),
      ],
      tab: DriverTab.earnings,
      children: [
        RouteTabs(
          [
            ('Overview', DriverRoutes.earnings),
            ('Day', DriverRoutes.earnDaily),
            ('Week', DriverRoutes.earnWeekly),
            ('Month', DriverRoutes.earnMonthly),
          ],
          index: 2,
        ),
        SizedBox(height: 14),
        EarningsSummary(
          period: '12–18 December',
          total: 'EGP 3,850',
          detail: '+13%',
          parts: [
            ('Fares', 'EGP 4,400'),
            ('Fee', '− EGP 660'),
            ('Tips', 'EGP 110'),
          ],
        ),
        SizedBox(height: 12),
        BarChart(
          'By day',
          'EGP',
          values: [420, 560, 610, 480, 700, 640, 440],
          labels: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
          highlight: 4,
        ),
        SectionTitle('What stood out'),
        RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.trend,
              'Best day: Wednesday',
              subtitle: 'EGP 700 from 7 trips',
            ),
            DriverRow(
              AppIcons.wheelchair,
              '31 accessible trips',
              subtitle: '82% of your trips this week',
              tone: Tone.turquoise,
            ),
            DriverRow(
              AppIcons.clock,
              '31 hours online',
              subtitle: 'About EGP 124 per hour',
              tone: Tone.gold,
            ),
          ],
        ),
      ],
    );
  }
}

/// Monthly earnings.
class DriverEarnMonthlyScreen extends StatelessWidget {
  const DriverEarnMonthlyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Earnings',
      actions: const [
        HeaderAction(AppIcons.wallet, 'Wallet', to: DriverRoutes.wallet),
      ],
      tab: DriverTab.earnings,
      children: [
        const RouteTabs(
          [
            ('Overview', DriverRoutes.earnings),
            ('Day', DriverRoutes.earnDaily),
            ('Week', DriverRoutes.earnWeekly),
            ('Month', DriverRoutes.earnMonthly),
          ],
          index: 3,
        ),
        const SizedBox(height: 14),
        const EarningsSummary(
          period: '1–18 December 2026',
          total: 'EGP 9,250',
          detail: '92 trips',
          parts: [
            ('Fares, EGP', '10,600'),
            ('Fee, EGP', '− 1,590'),
            ('Tips, EGP', '240'),
          ],
        ),
        const SizedBox(height: 12),
        const BarChart(
          'By week',
          'EGP',
          values: [1980, 3420, 3850],
          labels: ['1–4 Dec', '5–11 Dec', '12–18 Dec'],
          highlight: 2,
        ),
        const SectionTitle('How passengers paid'),
        DriverCard(
          gap: 14,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TrText('Mobile wallet', style: AppText.medium(14)),
                    ),
                    const SizedBox(width: 12),
                    TrText('EGP 4,240 · 40%', style: AppText.semi(14)),
                  ],
                ),
                const SizedBox(height: 6),
                const ThinBar(0.4),
              ],
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: TrText('Cash', style: AppText.medium(14))),
                    const SizedBox(width: 12),
                    TrText('EGP 4,028 · 38%', style: AppText.semi(14)),
                  ],
                ),
                const SizedBox(height: 6),
                const ThinBar(0.38, color: AppColors.gold),
              ],
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: TrText('Card', style: AppText.medium(14))),
                    const SizedBox(width: 12),
                    TrText('EGP 2,332 · 22%', style: AppText.semi(14)),
                  ],
                ),
                const SizedBox(height: 6),
                const ThinBar(0.22, color: AppColors.turquoise),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// Completed trips breakdown.
class DriverTripBreakdownScreen extends StatelessWidget {
  const DriverTripBreakdownScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Earnings by Trip',
      subtitle: 'Today, amounts in EGP',
      parent: DriverRoutes.earnings,
      footer: [
        DriverButton(
          'Download Report',
          kind: ButtonKind.mint,
          icon: AppIcons.download,
          say: 'Report saved to your files.',
        ),
      ],
      children: [
        DriverCard(
          children: [
            _TripTable(),
            Fact('Total fares', 'EGP 500.00'),
            Fact("MA'AK service fee (15%)", '− EGP 75.00'),
            Fact('Tips, all yours', 'EGP 15.00'),
            Fact(
              'You earned today',
              'EGP 440.00',
              color: AppColors.emeraldText,
              size: 19,
              bold: true,
              last: true,
            ),
          ],
        ),
        SizedBox(height: 12),
        DriverNote(
          'No fee is taken from tips.',
          tone: Tone.emerald,
          icon: AppIcons.heart,
        ),
      ],
    );
  }
}

class _TripTable extends StatelessWidget {
  const _TripTable();

  /// Place, time and fare. The fee is 15% of the fare.
  static const _trips = [
    ('Heliopolis Club', '8:50 AM', 100),
    ('Makram Ebeid', '8:05 AM', 80),
    ('Al-Azhar Park', '7:20 AM', 140),
    ('Al Salam Hospital', '6:45 AM', 120),
    ('Nasr City', '6:10 AM', 60),
  ];

  @override
  Widget build(BuildContext context) {
    return Table(
      columnWidths: const {0: FlexColumnWidth(2.2)},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: const TableBorder(
        horizontalInside: BorderSide(color: AppColors.border),
        bottom: BorderSide(color: AppColors.border),
      ),
      children: [
        TableRow(
          children: [
            _cell('Trip', head: true, start: true),
            _cell('Fare', head: true),
            _cell('Fee', head: true),
            _cell('You earn', head: true),
          ],
        ),
        for (final (place, time, fare) in _trips)
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText(place, style: AppText.semi(14)),
                    TrText(time, style: AppText.regular(12.5)),
                  ],
                ),
              ),
              _cell('$fare'),
              _cell('− ${fare * 15 ~/ 100}'),
              _cell('${fare * 85 ~/ 100}', color: AppColors.emeraldText),
            ],
          ),
      ],
    );
  }

  Widget _cell(
    String text, {
    bool head = false,
    bool start = false,
    Color? color,
  }) {
    final TextStyle style;
    if (head) {
      style = AppText.semi(12.5, color: AppColors.textSoft);
    } else if (color != null) {
      style = AppText.semi(14, color: color);
    } else {
      style = AppText.regular(14, color: AppColors.text);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TrText(
        text,
        textAlign: start ? TextAlign.start : TextAlign.end,
        style: style,
      ),
    );
  }
}

/// Commission details.
class DriverCommissionScreen extends StatelessWidget {
  const DriverCommissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Service Fee',
      parent: DriverRoutes.earnings,
      children: [
        DriverCard(
          center: true,
          gap: 6,
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              '15%',
              style: AppText.bold(46, color: AppColors.emeraldText),
            ),
            TrText(
              'of each trip fare',
              style: AppText.medium(15, color: AppColors.textSoft),
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: const SizedBox(
                height: 16,
                child: Row(
                  children: [
                    Expanded(
                      flex: 85,
                      child: ColoredBox(
                        color: AppColors.emerald,
                        child: SizedBox.expand(),
                      ),
                    ),
                    Expanded(
                      flex: 15,
                      child: ColoredBox(
                        color: AppColors.gold,
                        child: SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: TrText(
                    'You keep 85%',
                    style: AppText.semi(14, color: AppColors.emeraldText),
                  ),
                ),
                TrText(
                  'Fee 15%',
                  style: AppText.semi(14, color: AppColors.goldText),
                ),
              ],
            ),
          ],
        ),
        const SectionTitle('Example'),
        const DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            Fact('Trip fare', 'EGP 120.00'),
            Fact("MA'AK service fee (15%)", '− EGP 18.00'),
            Fact(
              'You earn',
              'EGP 102.00',
              color: AppColors.emeraldText,
              size: 18,
              bold: true,
              last: true,
            ),
          ],
        ),
        const SectionTitle('What the fee pays for'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.headset,
              'Support, day and night',
              subtitle: 'For you and your passengers',
            ),
            DriverRow(
              AppIcons.shieldCheck,
              'Safety checks',
              subtitle: 'Drivers, ramps and vehicles',
              tone: Tone.turquoise,
            ),
            DriverRow(
              AppIcons.graduation,
              'Accessibility training',
              subtitle: 'Free for every driver',
              tone: Tone.gold,
            ),
          ],
        ),
        const SizedBox(height: 12),
        const DriverNote(
          'Tips and waiting fees are yours in full.',
          tone: Tone.emerald,
          icon: AppIcons.heart,
        ),
      ],
    );
  }
}

/// Wallet.
class DriverWalletScreen extends StatelessWidget {
  const DriverWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Wallet',
      parent: DriverRoutes.earnings,
      children: [
        DriverCard(
          color: AppColors.darkTeal,
          line: AppColors.darkTeal,
          padding: const EdgeInsets.all(20),
          gap: 4,
          children: [
            TrText(
              'Available balance',
              style: AppText.medium(14, color: AppColors.onBand),
            ),
            TrText(
              'EGP 2,100.00',
              style: AppText.bold(36, color: AppColors.onDark),
            ),
            TrText(
              'Next automatic payout: Sunday, 20 December',
              style: AppText.medium(13.5, color: AppColors.onBand),
            ),
            const SizedBox(height: 6),
            const DriverButton(
              'Withdraw Money',
              icon: AppIcons.bank,
              height: 52,
              size: 16,
              to: DriverRoutes.withdraw,
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Columns(
          children: [
            StatTile('Paid in the app', 'EGP 2,650'),
            StatTile('Cash you kept', 'EGP 1,750'),
          ],
        ),
        const SectionTitle('How this balance is made'),
        const DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            Fact('Fares paid in the app', 'EGP 2,650.00'),
            Fact('Tips', '+ EGP 110.00'),
            Fact('Service fee, all trips', '− EGP 660.00'),
            Fact(
              'Available balance',
              'EGP 2,100.00',
              color: AppColors.emeraldText,
              size: 17,
              bold: true,
              last: true,
            ),
          ],
        ),
        const SectionTitle(
          'Recent activity',
          trailing: DriverLink('See all', to: DriverRoutes.transactions),
        ),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.wallet,
              'Trip, Heliopolis Club',
              subtitle: 'Today · Mobile wallet',
              value: '+ EGP 85',
              to: DriverRoutes.transaction,
            ),
            DriverRow(
              AppIcons.percent,
              'Service fee, cash trip',
              subtitle: 'Today · Makram Ebeid',
              tone: Tone.gold,
              value: '− EGP 12',
              to: DriverRoutes.transaction,
            ),
            DriverRow(
              AppIcons.card,
              'Trip, Al-Azhar Park',
              subtitle: 'Today · Card',
              value: '+ EGP 119',
              to: DriverRoutes.transaction,
            ),
          ],
        ),
        const SectionTitle('Manage'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.bank,
              'Bank accounts',
              subtitle: 'Bank Misr ending 4821',
              to: DriverRoutes.bank,
            ),
            DriverRow(
              AppIcons.clock,
              'Withdrawal requests',
              subtitle: '1 in progress',
              tone: Tone.turquoise,
              to: DriverRoutes.withdrawals,
            ),
          ],
        ),
      ],
    );
  }
}

/// Transaction history.
class DriverTransactionsScreen extends StatelessWidget {
  const DriverTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Transactions',
      parent: DriverRoutes.wallet,
      actions: [
        HeaderAction(
          AppIcons.download,
          'Download statement',
          say: 'Statement saved to your files.',
        ),
      ],
      values: {'tx': 'all'},
      children: [
        ValueTabs(
          'tx',
          [
            ('all', 'All'),
            ('in', 'Money in'),
            ('out', 'Fees'),
            ('pay', 'Payouts'),
          ],
        ),
        SizedBox(height: 14),
        When(
          'tx',
          ['all'],
          child: RowGroup(
            indent: 68,
            children: [
              DriverRow(
                AppIcons.wallet,
                'Trip, Heliopolis Club',
                subtitle: 'Today · Mobile wallet',
                value: '+ EGP 85',
                to: DriverRoutes.transaction,
              ),
              DriverRow(
                AppIcons.percent,
                'Service fee, cash trip',
                subtitle: 'Today · Makram Ebeid',
                tone: Tone.gold,
                value: '− EGP 12',
                to: DriverRoutes.transaction,
              ),
              DriverRow(
                AppIcons.card,
                'Trip, Al-Azhar Park',
                subtitle: 'Today · Card',
                value: '+ EGP 119',
                to: DriverRoutes.transaction,
              ),
              DriverRow(
                AppIcons.bank,
                'Weekly payout',
                subtitle: '13 December · Bank Misr',
                tone: Tone.turquoise,
                value: '− EGP 3,420',
                to: DriverRoutes.transaction,
              ),
            ],
          ),
        ),
        When(
          'tx',
          ['in'],
          child: RowGroup(
            indent: 68,
            children: [
              DriverRow(
                AppIcons.wallet,
                'Trip, Heliopolis Club',
                subtitle: 'Today · Mobile wallet',
                value: '+ EGP 85',
                to: DriverRoutes.transaction,
              ),
              DriverRow(
                AppIcons.card,
                'Trip, Al-Azhar Park',
                subtitle: 'Today · Card',
                value: '+ EGP 119',
                to: DriverRoutes.transaction,
              ),
            ],
          ),
        ),
        When(
          'tx',
          ['out'],
          child: RowGroup(
            indent: 68,
            children: [
              DriverRow(
                AppIcons.percent,
                'Service fee, cash trip',
                subtitle: 'Today · Makram Ebeid',
                tone: Tone.gold,
                value: '− EGP 12',
                to: DriverRoutes.transaction,
              ),
            ],
          ),
        ),
        When(
          'tx',
          ['pay'],
          child: RowGroup(
            indent: 68,
            children: [
              DriverRow(
                AppIcons.bank,
                'Weekly payout',
                subtitle: '13 December · Bank Misr',
                tone: Tone.turquoise,
                value: '− EGP 3,420',
                to: DriverRoutes.transaction,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Transaction details.
class DriverTransactionScreen extends StatelessWidget {
  const DriverTransactionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Payout Details',
      parent: DriverRoutes.transactions,
      footer: const [
        DriverButton(
          'Download Receipt',
          kind: ButtonKind.mint,
          icon: AppIcons.download,
          say: 'Receipt saved to your files.',
        ),
        DriverButton(
          'Report a Problem',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.reportProblem,
        ),
      ],
      children: [
        const SizedBox(height: 10),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const IconTile(
              AppIcons.bank,
              tone: Tone.turquoise,
              size: 64,
              radius: 22,
            ),
            const SizedBox(height: 10),
            TrText('EGP 3,420.00', style: AppText.bold(32)),
            const SizedBox(height: 10),
            const Pill('Received', icon: AppIcons.check),
          ],
        ),
        const SizedBox(height: 20),
        const DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            Fact('Type', 'Weekly payout'),
            Fact('Period', '5–11 December 2026'),
            Fact('Sent', '13 December 2026, 9:00 AM'),
            Fact('To', 'Bank Misr ending 4821'),
            Fact('Transfer fee', 'EGP 0.00'),
            Fact('Reference', 'PAY-2026-004417', last: true),
          ],
        ),
      ],
    );
  }
}

/// Withdraw money.
class DriverWithdrawScreen extends StatelessWidget {
  const DriverWithdrawScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Withdraw Money',
      parent: DriverRoutes.wallet,
      values: {'amount': 1500, 'account': 'bank'},
      footer: [DriverButton('Continue', to: DriverRoutes.withdrawConfirm)],
      children: [
        _AmountPicker(),
        SectionTitle('Send to'),
        ChoiceList(
          'account',
          [
            Choice(
              'bank',
              'Bank Misr',
              AppIcons.bank,
              subtitle: 'Account ending 4821',
            ),
            Choice(
              'wallet',
              'Mobile wallet',
              AppIcons.phoneDevice,
              tone: Tone.turquoise,
              subtitle: '+20 100 123 4567',
            ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: DriverLink(
            'Add another account',
            size: 15,
            to: DriverRoutes.bankAdd,
          ),
        ),
        DriverNote(
          'No withdrawal fee. Bank transfers arrive within 1 working day.',
        ),
      ],
    );
  }
}

class _AmountPicker extends StatelessWidget {
  const _AmountPicker();

  static const _balance = 2100;

  static String _money(int value) => value >= 1000
      ? '${value ~/ 1000},${(value % 1000).toString().padLeft(3, '0')}'
      : '$value';

  @override
  Widget build(BuildContext context) {
    final values = DriverValues.of(context);
    final amount = values['amount'] as int? ?? _balance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DriverCard(
          center: true,
          gap: 2,
          padding: const EdgeInsets.all(20),
          children: [
            TrText(
              'Amount',
              style: AppText.medium(14, color: AppColors.textSoft),
            ),
            TrText(trf('EGP {0}', [_money(amount)]), style: AppText.bold(40)),
            TrText(
              trf(
                'EGP {0} will stay in your wallet',
                [_money(_balance - amount)],
              ),
              textAlign: TextAlign.center,
              style: AppText.regular(14),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Columns(
          count: 4,
          gap: 8,
          children: [
            for (final option in const [500, 1000, 1500, _balance])
              ChoiceTag(
                option == _balance ? 'All' : _money(option),
                on: option == amount,
                solid: false,
                onTap: () => values.pick('amount', option),
              ),
          ],
        ),
      ],
    );
  }
}

/// Withdrawal confirmation.
class DriverWithdrawConfirmScreen extends StatelessWidget {
  const DriverWithdrawConfirmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverDialogPage(
      under: DriverWithdrawScreen(),
      icon: AppIcons.bank,
      tone: Tone.turquoise,
      title: 'Withdraw EGP 1,500?',
      text: 'Check the details before you confirm.',
      children: [
        DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            Fact('Amount', 'EGP 1,500.00'),
            Fact('To', 'Bank Misr ending 4821'),
            Fact('Account name', 'Ahmed Mohamed'),
            Fact('Fee', 'EGP 0.00'),
            Fact('Arrives', 'Within 1 working day', last: true),
          ],
        ),
        DriverButton(
          'Confirm Withdrawal',
          icon: AppIcons.check,
          to: DriverRoutes.withdrawSuccess,
        ),
        DriverButton(
          'Change Details',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.withdraw,
        ),
      ],
    );
  }
}

/// Withdrawal successful.
class DriverWithdrawSuccessScreen extends StatelessWidget {
  const DriverWithdrawSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      footer: [
        DriverButton('Back to Wallet', to: DriverRoutes.wallet),
        DriverButton(
          'Track This Withdrawal',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.withdrawals,
        ),
      ],
      top: 68,
      children: [
        PageIntro(
          RoundBadge(AppIcons.check),
          'Your money is on its way',
          'EGP 1,500 will reach Bank Misr ending 4821 within 1 working day.',
        ),
        SizedBox(height: 26),
        DriverCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            Fact('Reference', 'WDR-2026-000318'),
            Fact('Requested', '18 December 2026, 9:41 AM'),
            Fact('Left in your wallet', 'EGP 600.00', last: true),
          ],
        ),
      ],
    );
  }
}

/// Withdrawal failed.
class DriverWithdrawFailedScreen extends StatelessWidget {
  const DriverWithdrawFailedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      footer: const [
        DriverButton('Check Bank Details', to: DriverRoutes.bank),
        DriverButton(
          'Contact Support',
          kind: ButtonKind.text,
          height: 46,
          size: 15.5,
          to: DriverRoutes.support,
        ),
      ],
      top: 68,
      children: [
        const PageIntro(
          RoundBadge(
            AppIcons.close,
            background: AppColors.redTint,
            color: AppColors.redText,
            ring: AppColors.white,
          ),
          'The transfer did not go through',
          'Your bank did not accept the account number. Your EGP 1,500 is '
          'safe in your wallet.',
        ),
        const SizedBox(height: 26),
        DriverCard(
          gap: 12,
          children: [
            TrText('What you can do', style: AppText.semi(16)),
            const IconLine(
              AppIcons.checkCircle,
              'Check the account number with your bank',
            ),
            const IconLine(
              AppIcons.checkCircle,
              'Make sure the name matches your ID',
            ),
            const IconLine(
              AppIcons.checkCircle,
              'Try again, or use a mobile wallet',
            ),
          ],
        ),
      ],
    );
  }
}

/// Withdrawal requests.
class DriverWithdrawalsScreen extends StatelessWidget {
  const DriverWithdrawalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: 'Withdrawals',
      parent: DriverRoutes.wallet,
      children: [
        DriverCard(
          gap: 16,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText('EGP 1,500.00', style: AppText.bold(21)),
                      TrText(
                        'To Bank Misr ending 4821',
                        style: AppText.regular(13.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Pill(
                  'In progress',
                  tone: Tone.gold,
                  icon: AppIcons.clock,
                ),
              ],
            ),
            const Divider(height: 1, color: AppColors.border),
            const StepList(
              [
                ('Request received', 'Today, 9:41 AM', StepPhase.done),
                (
                  'Bank is processing',
                  'Usually takes a few hours',
                  StepPhase.now,
                ),
                ('Money received', 'By 20 December', StepPhase.next),
              ],
            ),
          ],
        ),
        const SectionTitle('Earlier'),
        const RowGroup(
          indent: 68,
          children: [
            DriverRow(
              AppIcons.bank,
              'EGP 3,420',
              subtitle: '13 December · Weekly payout',
              trailing: Pill('Received', icon: AppIcons.check),
              chevron: false,
              to: DriverRoutes.transaction,
            ),
            DriverRow(
              AppIcons.bank,
              'EGP 800',
              subtitle: '2 December · Bank Misr',
              tone: Tone.red,
              trailing: Pill('Failed', tone: Tone.red, icon: AppIcons.close),
              chevron: false,
              to: DriverRoutes.withdrawFailed,
            ),
            DriverRow(
              AppIcons.bank,
              'EGP 3,565',
              subtitle: '29 November · Weekly payout',
              trailing: Pill('Received', icon: AppIcons.check),
              chevron: false,
              to: DriverRoutes.transaction,
            ),
          ],
        ),
      ],
    );
  }
}

/// Bank account management.
class DriverBankScreen extends StatelessWidget {
  const DriverBankScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Bank Accounts',
      parent: DriverRoutes.wallet,
      footer: [
        DriverButton(
          'Add Account',
          icon: AppIcons.plus,
          to: DriverRoutes.bankAdd,
        ),
      ],
      children: [
        DriverCard(
          gap: 8,
          children: [
            IconTitle(
              AppIcons.bank,
              'Bank Misr',
              subtitle: 'Account ending 4821',
              tile: 48,
              titleSize: 17,
              trailing: Pill('Main', icon: AppIcons.starSolid),
            ),
            Fact('Account name', 'Ahmed Mohamed'),
            Fact(
              'Status',
              '',
              last: true,
              child: Pill('Verified', icon: AppIcons.check),
            ),
          ],
        ),
        SizedBox(height: 12),
        DriverCard(
          gap: 14,
          children: [
            IconTitle(
              AppIcons.phoneDevice,
              'Mobile wallet',
              subtitle: '+20 100 123 4567',
              tone: Tone.turquoise,
              tile: 48,
              titleSize: 17,
              trailing: Pill('Verified', icon: AppIcons.check),
            ),
            Columns(
              children: [
                DriverButton(
                  'Make Main',
                  kind: ButtonKind.mint,
                  height: 46,
                  size: 14.5,
                  say: 'Your mobile wallet is now the main account.',
                ),
                DriverButton(
                  'Remove',
                  kind: ButtonKind.dangerOutlined,
                  height: 46,
                  size: 14.5,
                  say: 'Your mobile wallet was removed.',
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 12),
        DriverNote(
          'The account name must match the name on your national ID.',
          icon: AppIcons.idCard,
        ),
      ],
    );
  }
}

/// Add bank account.
class DriverBankAddScreen extends StatelessWidget {
  const DriverBankAddScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverPage(
      title: 'Add Bank Account',
      parent: DriverRoutes.bank,
      footer: [DriverButton('Save Account', to: DriverRoutes.bank)],
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DriverField(
              'Bank Name',
              hint: 'Choose your bank',
              icon: AppIcons.bank,
            ),
            SizedBox(height: 16),
            DriverField(
              'Account Name',
              value: 'Ahmed Mohamed',
              icon: AppIcons.user,
              help: 'Same as your national ID',
            ),
            SizedBox(height: 16),
            DriverField(
              'IBAN',
              hint: 'EG00 0000 0000 0000 0000',
              icon: AppIcons.card,
            ),
            SizedBox(height: 16),
            DriverField(
              'Confirm IBAN',
              hint: 'Enter it again',
              icon: AppIcons.card,
            ),
          ],
        ),
        SizedBox(height: 16),
        DriverNote(
          'We check new accounts within 1 working day.',
          icon: AppIcons.shieldCheck,
        ),
      ],
    );
  }
}
