import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';
import '../profile/saved_places_screen.dart';

/// 36 - Trusted contacts
class TrustedContactsScreen extends StatefulWidget {
  const TrustedContactsScreen({super.key});

  @override
  State<TrustedContactsScreen> createState() => _TrustedContactsScreenState();
}

class _TrustedContactsScreenState extends State<TrustedContactsScreen> {
  bool _alerts = true;

  void _add() => showMessage(context, 'Choose a person from your contacts.');

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Trusted Contacts',
      actions: [AddButton(label: 'Add trusted contact', onTap: _add)],
      footer: AppButton(
        'Add Trusted Contact',
        icon: AppIcons.userPlus,
        onTap: _add,
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.softMint,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              const Art('contacts', width: 112, height: 76),
              const SizedBox(width: 12),
              Expanded(
                child: TrText(
                  'Stay connected with people you trust during your journeys.',
                  style: AppText.medium(14.5),
                ),
              ),
            ],
          ),
        ),
        const SectionTitle('Your Contacts'),
        _contact(
          avatar: 'avatar_sara',
          background: AppColors.goldTint,
          name: 'Sara Mohamed',
          relation: 'Sister',
          phone: '+20 100 123 4567',
          primary: true,
          onMore: () => go(context, Routes.caregiver),
        ),
        const SizedBox(height: 10),
        _contact(
          avatar: 'avatar_mohamed',
          background: AppColors.redTint,
          name: 'Mohamed Ali',
          relation: 'Friend',
          phone: '+20 101 234 5678',
          onMore: () =>
              showMessage(context, 'Mohamed Ali: make primary or remove.'),
        ),
        const SizedBox(height: 10),
        _contact(
          avatar: 'avatar_hanan',
          background: AppColors.softMint,
          name: 'Hanan Ahmed',
          relation: 'Caregiver',
          phone: '+20 102 345 6789',
          onMore: () =>
              showMessage(context, 'Hanan Ahmed: make primary or remove.'),
        ),
        const SizedBox(height: 14),
        RowGroup(
          children: [
            SwitchRow(
              AppIcons.shieldAlert,
              'Allow trusted contacts to receive emergency trip alerts.',
              tone: Tone.red,
              on: _alerts,
              onTap: () => setState(() => _alerts = !_alerts),
            ),
          ],
        ),
      ],
    );
  }

  Widget _contact({
    required String avatar,
    required Color background,
    required String name,
    required String relation,
    required String phone,
    required VoidCallback onMore,
    bool primary = false,
  }) {
    final firstName = name.split(' ').first;
    return AppCard(
      line: primary ? AppColors.mintBorder : AppColors.border,
      padding: const EdgeInsetsDirectional.fromSTEB(12, 11, 4, 11),
      child: Row(
        children: [
          Avatar(avatar, size: 52, background: background),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(name, style: AppText.semi(16)),
                if (primary)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 2),
                    child: Pill('Primary', icon: AppIcons.starSolid),
                  ),
                TrText(relation, style: AppText.regular(13.5)),
                Row(
                  children: [
                    const AppIcon(
                      AppIcons.phone,
                      size: 13,
                      color: AppColors.emeraldText,
                    ),
                    const SizedBox(width: 5),
                    Flexible(child: TrText(phone, style: AppText.medium(13.5))),
                  ],
                ),
              ],
            ),
          ),
          CircleButton(
            AppIcons.edit,
            label: trf('Edit {0}', [name]),
            background: Colors.transparent,
            onTap: () => showMessage(
              context,
              trf("You can now edit {0}'s details.", [firstName]),
            ),
          ),
          CircleButton(
            AppIcons.more,
            label: trf('More options for {0}', [name]),
            background: Colors.transparent,
            onTap: onMore,
          ),
        ],
      ),
    );
  }
}
