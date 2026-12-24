import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 19 - Trip completed
class CompletedScreen extends StatelessWidget {
  const CompletedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OpenScreen(
      top: 24,
      decor: const [
        Decor(
          'completed_blob',
          width: 170,
          height: 150,
          bottom: 110,
          right: -70,
        ),
      ],
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppButton(
            'Continue to Payment',
            onTap: () => go(context, Routes.payment),
          ),
          const SizedBox(height: 8),
          AppButton(
            'View Trip Details',
            kind: ButtonKind.text,
            height: 50,
            onTap: () => go(context, Routes.receipt),
          ),
        ],
      ),
      children: [
        Stack(
          alignment: Alignment.bottomCenter,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 34),
              child: AspectRatio(
                aspectRatio: 344 / 178,
                child: Art(
                  'completed',
                  label: 'Your driver waving goodbye beside the accessible van',
                ),
              ),
            ),
            PopIn(
              child: Container(
                width: 60,
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.emerald,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 4),
                  boxShadow: AppShadows.floating,
                ),
                child: const AppIcon(
                  AppIcons.check,
                  size: 28,
                  stroke: 3,
                  color: AppColors.onDark,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Semantics(
          header: true,
          child: TrText(
            "You've Arrived!",
            textAlign: TextAlign.center,
            style: AppText.bold(30),
          ),
        ),
        const SizedBox(height: 6),
        TrText(
          'Your journey has been completed successfully.',
          textAlign: TextAlign.center,
          style: AppText.regular(15),
        ),
        const SizedBox(height: 36),
        const AppCard(
          radius: 22,
          shadow: true,
          child: Column(
            children: [
              RouteSteps(
                pickup: 'Nasr City, Cairo',
                destination: 'Cairo University',
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(height: 1, color: AppColors.border),
              ),
              StatsRow([
                ('Trip Duration', '25 min'),
                ('Distance', '12 km'),
                ('Total Fare', 'EGP 120'),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}
