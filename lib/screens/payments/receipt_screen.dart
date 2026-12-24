import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 22 - Trip receipt
class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key});

  static const _rule = Padding(
    padding: EdgeInsets.symmetric(vertical: 14),
    child: Divider(height: 1, color: AppColors.borderStrong),
  );

  void _share(BuildContext context) =>
      showMessage(context, 'Choose how to share your receipt.');

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Trip Receipt',
      actions: [
        CircleButton.onBand(
          AppIcons.share,
          label: 'Share receipt',
          onTap: () => _share(context),
        ),
      ],
      children: [
        AppCard(
          radius: 24,
          shadow: true,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const LogoTile(size: 52),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TrText('Trip Receipt', style: AppText.semi(18)),
                        Text.rich(
                          TextSpan(
                            text: '${tr('Receipt No.')} ',
                            style: AppText.regular(13),
                            children: [
                              TextSpan(
                                text: 'MAK-2026-001245',
                                style: AppText.semi(13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Pill('Paid', icon: AppIcons.check, size: 13),
                ],
              ),
              _rule,
              const _GroupTitle(AppIcons.pin, 'Journey Details'),
              const DetailRow('Pickup', 'Nasr City, Cairo'),
              const DetailRow('Destination', 'Cairo University, Giza'),
              const DetailRow('Date', '14 December 2026'),
              const DetailRow('Time', '10:10 AM'),
              const DetailRow('Duration', '25 Minutes'),
              _rule,
              const _GroupTitle(AppIcons.user, 'Driver Details'),
              const DetailRow('Driver', 'Ahmed Mohamed'),
              const DetailRow('Vehicle', 'Toyota Hiace'),
              const DetailRow(
                'Vehicle Plate',
                '',
                child: PlateBadge('ABC 1234'),
              ),
              _rule,
              const _GroupTitle(AppIcons.receipt, 'Fare Breakdown'),
              const DetailRow('Base Fare', 'EGP 80.00'),
              const DetailRow('Distance Charge', 'EGP 25.00'),
              const DetailRow('Accessibility Service', 'EGP 0.00'),
              const DetailRow('Other Fees', 'EGP 15.00'),
              _rule,
              Row(
                children: [
                  TrText('Total', style: AppText.semi(17)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TrText(
                      'EGP 120.00',
                      textAlign: TextAlign.end,
                      style: AppText.bold(26, color: AppColors.emeraldText),
                    ),
                  ),
                ],
              ),
              DetailRow(
                'Payment Status',
                '',
                child: TrText(
                  'Paid · Cash',
                  style: AppText.semi(14, color: AppColors.emeraldText),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Opens the rating screen.
        TextLink(
          "Thank you for riding with MA'AK.",
          size: 13,
          color: AppColors.textSoft,
          onTap: () => go(context, Routes.rating),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: AppButton(
                'Download Receipt',
                icon: AppIcons.download,
                fontSize: 14.5,
                onTap: () =>
                    showMessage(context, 'Receipt saved to your files.'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppButton(
                'Share Receipt',
                kind: ButtonKind.outlined,
                icon: AppIcons.share,
                fontSize: 14.5,
                onTap: () => _share(context),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.icon, this.text);

  final AppIconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          AppIcon(icon, size: 16, color: AppColors.emeraldText),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              header: true,
              label: tr(text),
              excludeSemantics: true,
              child: TrText(
                tr(text).toUpperCase(),
                style: AppText.semi(12.5, color: AppColors.emeraldText)
                    .copyWith(letterSpacing: AppText.spaced),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
