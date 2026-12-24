import 'package:flutter/material.dart';

import '../../l10n/tr.dart';
import '../../routing/driver_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../app_icon.dart';
import '../app_icons.dart';
import '../cards.dart';
import '../setting_rows.dart';
import '../tr_text.dart';
import 'driver_page.dart';
import 'driver_parts.dart';

/// What the passenger needs, on a mint panel.
class NeedsPanel extends StatelessWidget {
  const NeedsPanel({
    super.key,
    this.title = 'Passenger needs',
    this.count = 4,
    this.trailing,
  });

  final String title;

  /// How many needs to show.
  final int count;
  final Widget? trailing;

  static const _needs = [
    (AppIcons.ramp, 'Wheelchair ramp'),
    (AppIcons.hand, 'Boarding assistance'),
    (AppIcons.expand, 'Extra space for a folding wheelchair'),
    (AppIcons.message, 'Prefers written messages'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.softMint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: spaced(
          [
            Row(
              children: [
                Expanded(child: TrText(title, style: AppText.semi(14.5))),
                if (trailing != null) trailing!,
              ],
            ),
            for (final (icon, need) in _needs.take(count))
              IconLine(icon, need, size: 14),
          ],
          9,
        ),
      ),
    );
  }
}

/// A ride request in the list of nearby requests.
class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.avatar,
    required this.name,
    required this.rating,
    required this.from,
    required this.to,
    required this.fare,
    required this.distance,
    required this.needs,
  });

  static const mariam = RequestCard(
    avatar: 'avatar_sara',
    name: 'Mariam Adel',
    rating: '4.8',
    from: 'Nasr City',
    to: 'Cairo University',
    fare: 'EGP 120',
    distance: '1.2 km away',
    needs: [
      (AppIcons.ramp, 'Ramp'),
      (AppIcons.hand, 'Boarding help'),
      (AppIcons.message, 'Written'),
    ],
  );

  static const nadia = RequestCard(
    avatar: 'avatar_hanan',
    name: 'Nadia Fouad',
    rating: '4.9',
    from: 'Makram Ebeid',
    to: 'Heliopolis',
    fare: 'EGP 75',
    distance: '2.1 km away',
    needs: [
      (AppIcons.walker, 'Walker'),
      (AppIcons.door, 'Door to door'),
    ],
  );

  static const youssef = RequestCard(
    avatar: 'avatar_mohamed',
    name: 'Youssef Samir',
    rating: '4.7',
    from: 'Abbas El Akkad',
    to: 'Al-Azhar Park',
    fare: 'EGP 90',
    distance: '2.8 km away',
    needs: [
      (AppIcons.eyeOffSimple, 'Visual impairment'),
      (AppIcons.volume, 'Voice'),
    ],
  );

  final String avatar;
  final String name;
  final String rating;
  final String from;
  final String to;
  final String fare;
  final String distance;
  final List<(AppIconData, String)> needs;

  @override
  Widget build(BuildContext context) {
    return DriverCard(
      to: DriverRoutes.requestDetails,
      gap: 11,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      children: [
        PersonRow(
          avatar,
          name,
          size: 40,
          rating: rating,
          subtitle: trf('{0} → {1}', [from, to]),
          trailing: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              TrText(
                fare,
                style: AppText.bold(16, color: AppColors.emeraldText),
              ),
              TrText(
                distance,
                style: AppText.medium(12.5, color: AppColors.textSoft),
              ),
            ],
          ),
        ),
        PillWrap(
          children: [
            for (final (icon, need) in needs)
              Pill(need, icon: icon, tone: Tone.neutral),
          ],
        ),
      ],
    );
  }
}

/// A past or booked trip.
class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.date,
    required this.avatar,
    required this.name,
    required this.from,
    required this.to,
    required this.fare,
    required this.status,
    required this.opens,
    this.fareLabel = 'You earned',
  });

  final String date;
  final String avatar;
  final String name;
  final String from;
  final String to;
  final String fare;
  final Pill status;

  /// Route of the page with the details.
  final String opens;
  final String fareLabel;

  @override
  Widget build(BuildContext context) {
    return DriverCard(
      to: opens,
      gap: 12,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      children: [
        Row(
          children: [
            const AppIcon(
              AppIcons.calendar,
              size: 16,
              color: AppColors.textSoft,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TrText(
                date,
                style: AppText.medium(13.5, color: AppColors.textSoft),
              ),
            ),
            const SizedBox(width: 8),
            status,
          ],
        ),
        PersonRow(avatar, name, size: 40),
        TripRoute(from, to),
        const Divider(height: 1, color: AppColors.border),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TrText(
                    fareLabel,
                    style: AppText.medium(12.5, color: AppColors.textSoft),
                  ),
                  TrText(fare, style: AppText.bold(17)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.softMint,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TrText(
                    'Details',
                    style: AppText.semi(14, color: AppColors.emeraldText),
                  ),
                  const SizedBox(width: 4),
                  const AppIcon(
                    AppIcons.chevronRight,
                    size: 14,
                    color: AppColors.emeraldText,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Total for a period on a teal card.
class EarningsSummary extends StatelessWidget {
  const EarningsSummary({
    super.key,
    required this.period,
    required this.total,
    required this.detail,
    required this.parts,
  });

  final String period;
  final String total;
  final String detail;
  final List<(String, String)> parts;

  @override
  Widget build(BuildContext context) {
    return DriverCard(
      color: AppColors.darkTeal,
      line: AppColors.darkTeal,
      gap: 10,
      children: [
        TrText(period, style: AppText.medium(14, color: AppColors.onBand)),
        Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            TrText(total, style: AppText.bold(35, color: AppColors.onDark)),
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: TrText(
                detail,
                style: AppText.semi(13.5, color: AppColors.mint),
              ),
            ),
          ],
        ),
        Columns(
          count: parts.length,
          children: [
            for (final (label, value) in parts)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: const Color(0x1FFFFFFF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText(
                      label,
                      style: AppText.medium(12.5, color: AppColors.onBand),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: TrText(
                        value,
                        style: AppText.semi(17, color: AppColors.onDark),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

enum DocumentState {
  approved('Approved', Tone.emerald, AppIcons.check),
  inReview('In review', Tone.gold, AppIcons.clock),
  missing('Add', Tone.turquoise, AppIcons.upload);

  const DocumentState(this.label, this.tone, this.icon);

  final String label;
  final Tone tone;
  final AppIconData icon;
}

/// The six required documents and the state of each one.
class DocumentRows extends StatelessWidget {
  const DocumentRows(this.states, {super.key});

  final List<DocumentState> states;

  static const _documents = [
    (AppIcons.idCard, 'National ID', 'Front and back'),
    (AppIcons.carFront, 'Driving license', 'Front and back'),
    (
      AppIcons.shieldCheck,
      'Criminal record certificate',
      'Issued in the last 3 months'
    ),
    (AppIcons.doc, 'Vehicle registration', 'Front and back'),
    (
      AppIcons.ramp,
      'Ramp safety inspection',
      'Certificate or stamped report'
    ),
    (AppIcons.image, 'Vehicle photos', 'Front, side, interior and ramp'),
  ];

  @override
  Widget build(BuildContext context) {
    return RowGroup(
      indent: 68,
      children: [
        for (var i = 0; i < _documents.length; i++)
          DriverRow(
            _documents[i].$1,
            _documents[i].$2,
            subtitle: _documents[i].$3,
            tone: states[i] == DocumentState.missing
                ? Tone.neutral
                : states[i].tone,
            to: DriverRoutes.docUpload,
            chevron: false,
            trailing: Pill(
              states[i].label,
              tone: states[i].tone,
              icon: states[i].icon,
            ),
          ),
      ],
    );
  }
}

/// A numbered legal page.
class LegalPage extends StatelessWidget {
  const LegalPage({
    super.key,
    required this.title,
    required this.intro,
    required this.sections,
    this.footer = const [],
  });

  final String title;
  final String intro;
  final List<(String, String)> sections;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    return DriverPage(
      title: title,
      subtitle: 'Updated 1 December 2026',
      parent: DriverRoutes.legal,
      footer: footer,
      children: [
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: Pill(
            'Sample text, replace before launch',
            tone: Tone.gold,
            icon: AppIcons.info,
          ),
        ),
        const SizedBox(height: 12),
        TrText(
          intro,
          style: AppText.regular(15.5, color: AppColors.text, height: 1.6),
        ),
        for (var i = 0; i < sections.length; i++) ...[
          SectionTitle('${i + 1}. ${tr(sections[i].$1)}'),
          TrText(sections[i].$2, style: AppText.regular(14.5, height: 1.6)),
        ],
      ],
    );
  }
}
