import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 21 - Payment successful
class PaySuccessScreen extends StatelessWidget {
  const PaySuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OpenScreen(
      top: 40,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppButton(
            'View Receipt',
            icon: AppIcons.receipt,
            onTap: () => go(context, Routes.receipt),
          ),
          const SizedBox(height: 12),
          AppButton(
            'Back to Home',
            kind: ButtonKind.outlined,
            height: 50,
            onTap: () => restartAt(context, Routes.home),
          ),
        ],
      ),
      children: [
        Stack(
          alignment: const Alignment(0, -0.75),
          children: [
            const AspectRatio(
              aspectRatio: 368 / 170,
              child: Art(
                'pay_success',
                label: 'A cheering passenger beside a payment card',
              ),
            ),
            PopIn(
              child: Container(
                width: 112,
                height: 112,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.emerald,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 6),
                  boxShadow: AppShadows.primary,
                ),
                child: const AppIcon(
                  AppIcons.check,
                  size: 52,
                  stroke: 2.6,
                  color: AppColors.onDark,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Semantics(
          header: true,
          child: TrText(
            'Payment Successful',
            textAlign: TextAlign.center,
            style: AppText.bold(28),
          ),
        ),
        const SizedBox(height: 6),
        TrText(
          'Your payment has been completed successfully.',
          textAlign: TextAlign.center,
          style: AppText.regular(15),
        ),
        const SizedBox(height: 32),
        AppCard(
          radius: 24,
          shadow: true,
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              TrText('Amount', style: AppText.medium(14)),
              TrText('EGP 120.00', style: AppText.bold(33)),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1, color: AppColors.borderStrong),
              ),
              const DetailRow('Payment Method', 'Cash', gap: 7),
              const Divider(height: 1, color: AppColors.border),
              const DetailRow('Transaction ID', 'MAK-2026-001245', gap: 7),
              const Divider(height: 1, color: AppColors.border),
              const DetailRow('Date', '14 December 2026', gap: 7),
              const Divider(height: 1, color: AppColors.border),
              const DetailRow(
                'Status',
                '',
                gap: 7,
                child: Pill('Completed', dot: true),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
