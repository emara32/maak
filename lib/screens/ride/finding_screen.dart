import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 14 - Finding your driver
class FindingScreen extends StatelessWidget {
  const FindingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Finding Your Driver',
      backIcon: AppIcons.close,
      decor: const Decor(
        'finding_blob',
        width: 170,
        height: 150,
        bottom: 180,
        left: -80,
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Stands in for the "driver found" event from the server.
          Semantics(
            liveRegion: true,
            child: AppCard(
              color: AppColors.softMint,
              line: AppColors.softMint,
              radius: 18,
              onTap: () => go(context, Routes.driverDetails),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: AppColors.emeraldText,
                      backgroundColor: AppColors.mintBorder,
                    ),
                  ),
                  const SizedBox(width: 12),
                  TrText(
                    'Searching for Drivers...',
                    style: AppText.semi(16, color: AppColors.emeraldText),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          AppButton(
            'Cancel Request',
            kind: ButtonKind.outlined,
            height: 52,
            onTap: () => goBack(context),
          ),
        ],
      ),
      children: [
        const AspectRatio(
          aspectRatio: 368 / 228,
          child: Art(
            'finding',
            label: 'A location pin sending out rings, a waiting wheelchair '
                'user and an accessible van on the way',
          ),
        ),
        const SizedBox(height: 32),
        Semantics(
          header: true,
          child: TrText(
            'Looking for an accessible vehicle near you...',
            textAlign: TextAlign.center,
            style: AppText.semi(20),
          ),
        ),
        const SizedBox(height: 6),
        TrText(
          "We're matching your ride with a driver who can meet your "
          'requirements.',
          textAlign: TextAlign.center,
          style: AppText.regular(15),
        ),
        const SizedBox(height: 22),
        AppCard(
          child: TwoColumns(
            gap: 12,
            children: [
              _fact(AppIcons.pickup, 'Pickup', 'Nasr City'),
              _fact(AppIcons.pinFilled, 'Destination', 'Cairo University'),
              _fact(AppIcons.wheelchair, 'Vehicle', 'Accessible Van'),
              _fact(
                AppIcons.cash,
                'Estimated Fare',
                'EGP 120',
                color: AppColors.emeraldText,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fact(
    AppIconData icon,
    String label,
    String value, {
    Color color = AppColors.text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppIcon(icon, size: 16, color: AppColors.emeraldText),
        const SizedBox(width: 8),
        Expanded(child: LabelValue(label, value, valueColor: color)),
      ],
    );
  }
}
