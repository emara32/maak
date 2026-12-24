import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 03 - Choose your role
class RoleScreen extends StatefulWidget {
  const RoleScreen({super.key});

  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  bool _isDriver = false;

  void _pick({required bool driver}) {
    setState(() => _isDriver = driver);
    go(context, driver ? Routes.driverLogin : Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    return OpenScreen(
      top: 30,
      decor: const [
        Decor('role_top', width: 180, height: 160, top: -60, right: -60),
        Decor('role_bottom', width: 160, height: 140, bottom: -50, left: -60),
      ],
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AppIcon(
            AppIcons.heartFilled,
            size: 16,
            color: AppColors.emeraldText,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: TrText(
              'Together, we make every journey possible.',
              style: AppText.medium(14, color: AppColors.textSoft),
            ),
          ),
        ],
      ),
      children: [
        TrText(
          "How would you like to use MA'AK?",
          textAlign: TextAlign.center,
          style: AppText.bold(26),
        ),
        const SizedBox(height: 8),
        TrText(
          'Choose the option that best describes you.',
          textAlign: TextAlign.center,
          style: AppText.regular(15),
        ),
        const SizedBox(height: 24),
        _RoleCard(
          art: 'role_customer',
          background: AppColors.softMint,
          title: "I'm a Customer",
          subtitle: 'Find accessible rides that fit your needs.',
          selected: !_isDriver,
          onTap: () => _pick(driver: false),
        ),
        const SizedBox(height: 20),
        _RoleCard(
          art: 'role_driver',
          background: AppColors.turquoiseTint,
          title: "I'm a Driver",
          subtitle: 'Help people travel comfortably and safely.',
          selected: _isDriver,
          onTap: () => _pick(driver: true),
        ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.art,
    required this.background,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String art;
  final Color background;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      selected: selected,
      radius: 24,
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 144,
            width: double.infinity,
            padding: const EdgeInsets.only(top: 14),
            alignment: Alignment.bottomCenter,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(16),
            ),
            clipBehavior: Clip.antiAlias,
            child: Art(art, fit: BoxFit.contain),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText(title, style: AppText.semi(18)),
                    TrText(subtitle, style: AppText.regular(14)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SelectMark(on: selected, tick: true, size: 24),
              const SizedBox(width: 4),
            ],
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
