import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 08 - Customer home
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: _header(context),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppTheme.margin,
                      MediaQuery.paddingOf(context).top + 158,
                      AppTheme.margin,
                      28,
                    ),
                    child: _body(context),
                  ),
                ],
              ),
            ),
          ),
          const AppTabBar(index: 0),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return HeaderBand(
      bottom: 56,
      child: Column(
        children: [
          Row(
            children: [
              Semantics(
                button: true,
                label: 'Your profile',
                child: GestureDetector(
                  onTap: () => goToTab(context, Routes.profile),
                  child: Avatar(
                    'avatar_ahmed',
                    background: AppColors.softMint,
                    border: Border.all(color: AppColors.onDark, width: 2),
                  ),
                ),
              ),
              const Spacer(),
              CircleButton.onBand(
                AppIcons.bell,
                label: 'Notifications, 2 new',
                badge: true,
                onTap: () => goToTab(context, Routes.notifications),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _oneLine(
                      'Good Morning, Ahmed',
                      AppText.bold(23, color: AppColors.onDark),
                    ),
                    _oneLine(
                      'Where would you like to go today?',
                      AppText.regular(14, color: AppColors.onBand),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Art('home_wave', width: 90, height: 60),
            ],
          ),
        ],
      ),
    );
  }

  /// Shrinks to one line on narrow phones and with large text.
  Widget _oneLine(String text, TextStyle style) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: TrText(text, maxLines: 1, style: style),
      );

  Widget _body(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _whereTo(context),
        if (AppSettings.instance.access.has(Access.simple)) ...[
          const SizedBox(height: 16),
          AppButton('Book a Ride', onTap: () => go(context, Routes.search)),
          const SizedBox(height: 12),
          AppButton(
            'Saved Places',
            kind: ButtonKind.outlined,
            onTap: () => go(context, Routes.savedPlaces),
          ),
        ] else
          ..._more(context),
      ],
    );
  }

  /// Hidden while simplified navigation is on.
  List<Widget> _more(BuildContext context) {
    return [
      const SectionTitle('Quick Actions'),
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _action(context, 'quick_ride', 'Book a Ride', Routes.search),
            const SizedBox(width: 10),
            _action(
              context,
              'quick_places',
              'Saved Places',
              Routes.savedPlaces,
            ),
            const SizedBox(width: 10),
            _action(
              context,
              'quick_access',
              'Accessibility Preferences',
              Routes.accessProfile,
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _profileBanner(context),
      SectionTitle(
        'Recent Destinations',
        trailing: TextLink(
          'See all',
          size: 13,
          onTap: () => goToTab(context, Routes.trips),
        ),
      ),
      for (final (name, area) in const [
        ('Cairo University', 'Giza'),
        ('City Stars Mall', 'Nasr City, Cairo'),
      ]) ...[
        NavCard(
          icon: AppIcons.pin,
          tone: Tone.turquoise,
          title: name,
          subtitle: area,
          onTap: () => go(context, Routes.rideSelect),
        ),
        const SizedBox(height: 8),
      ],
    ];
  }

  Widget _whereTo(BuildContext context) {
    return Column(
      children: [
        AppCard(
          radius: 18,
          shadow: true,
          padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 8, 8),
          child: Row(
            children: [
              const IconTile(AppIcons.pinFilled),
              const SizedBox(width: 12),
              const Expanded(
                child: LabelValue(
                  'Your Current Location',
                  'Nasr City, Cairo',
                  valueSize: 15,
                ),
              ),
              CircleButton(
                AppIcons.edit,
                label: 'Change current location',
                size: 44,
                radius: 12,
                background: AppColors.neutral,
                onTap: () => go(context, Routes.mapSelect),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        AppCard(
          radius: 20,
          line: AppColors.emerald,
          lineWidth: 2,
          shadow: true,
          padding: const EdgeInsetsDirectional.fromSTEB(22, 9, 10, 9),
          onTap: () => go(context, Routes.search),
          child: Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.tealInk, width: 4),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: TrText(
                  'Where are you going?',
                  style: AppText.medium(17, color: AppColors.textSoft),
                ),
              ),
              const IconTile(
                AppIcons.search,
                filled: true,
                size: 44,
                radius: 14,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _action(
    BuildContext context,
    String art,
    String label,
    String route,
  ) {
    return Expanded(
      child: AppCard(
        radius: 18,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        onTap: () => go(context, route),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Art(art, width: 46, height: 40),
            const SizedBox(height: 7),
            TrText(
              label,
              textAlign: TextAlign.center,
              style: AppText.semi(12.5, height: 1.25),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileBanner(BuildContext context) {
    return AppCard(
      color: AppColors.darkTeal,
      line: AppColors.darkTeal,
      shadow: true,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 14, 14),
      onTap: () => go(context, Routes.accessProfile),
      child: Row(
        children: [
          const IconTile(
            AppIcons.wheelchair,
            filled: true,
            size: 44,
            radius: 14,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(
                  'Your Accessibility Profile',
                  style: AppText.semi(15, color: AppColors.onDark),
                ),
                TrText(
                  'Your preferences are ready for your next trip.',
                  style: AppText.regular(13, color: AppColors.onBand),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0x24FFFFFF),
              shape: BoxShape.circle,
            ),
            child: const Chevron(color: AppColors.onDark),
          ),
        ],
      ),
    );
  }
}
