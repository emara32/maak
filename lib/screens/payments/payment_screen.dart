import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 20 - Payment methods
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  static const _methods = [
    Choice(
      'cash',
      'Cash',
      AppIcons.cash,
      tone: Tone.gold,
      subtitle: 'Pay your driver directly.',
    ),
    Choice(
      'card',
      'Credit or Debit Card',
      AppIcons.card,
      tone: Tone.turquoise,
      subtitle: 'Visa, Mastercard and supported cards.',
    ),
    Choice(
      'wallet',
      'Mobile Wallet',
      AppIcons.wallet,
      tone: Tone.emerald,
      subtitle: 'Pay using your mobile wallet.',
    ),
  ];

  String _method = 'cash';

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Payment Methods',
      subtitle: 'Choose how you would like to pay.',
      footer: AppButton(
        'Continue',
        onTap: () => go(context, Routes.paySuccess),
      ),
      children: [
        _fareCard(),
        const SectionTitle('Select a payment method'),
        for (final method in _methods) ...[
          AppCard(
            selected: _method == method.id,
            padding: const EdgeInsets.all(12),
            onTap: () => setState(() => _method = method.id),
            child: Row(
              children: [
                IconTile(
                  method.icon,
                  tone: method.tone ?? Tone.emerald,
                  size: 48,
                  radius: 14,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText(method.label, style: AppText.semi(16)),
                      TrText(method.subtitle ?? '', style: AppText.regular(13)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                SelectMark(on: _method == method.id, radio: true),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        DashedBox(
          color: AppColors.cream,
          padding: const EdgeInsets.all(12),
          onTap: () => showMessage(context, 'Choose a card or wallet to add.'),
          child: Row(
            children: [
              const IconTile(
                AppIcons.plus,
                size: 48,
                radius: 14,
                background: AppColors.white,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText('Add New Payment Method', style: AppText.semi(16)),
                    TrText(
                      'Add another payment option.',
                      style: AppText.regular(13),
                    ),
                  ],
                ),
              ),
              const Chevron(),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const FootNote(
          'Your payment information is handled securely.',
          icon: AppIcons.shieldCheck,
        ),
      ],
    );
  }

  Widget _fareCard() {
    return AppCard(
      color: AppColors.darkTeal,
      line: AppColors.darkTeal,
      shadow: true,
      child: Row(
        children: [
          const IconTile(
            AppIcons.receipt,
            size: 44,
            radius: 13,
            background: Color(0x24FFFFFF),
            color: AppColors.onDark,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(
                  'Total Trip Fare',
                  style: AppText.medium(14, color: AppColors.onBand),
                ),
                TrText(
                  'Nasr City → Cairo University',
                  style: AppText.regular(13, color: AppColors.onBand),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          TrText('EGP 120', style: AppText.bold(25, color: AppColors.onDark)),
        ],
      ),
    );
  }
}
