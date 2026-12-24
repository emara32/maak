import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';

/// 34 - Language
class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  static const _languages = [
    ('ar', 'العربية', 'Arabic'),
    ('en', 'English', 'English'),
  ];

  String _selected = AppSettings.instance.language;

  void _apply() {
    goBack(context);
    AppSettings.instance.setLanguage(_selected);
  }

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      title: 'Language',
      decor: const Decor(
        'language_blob',
        width: 180,
        height: 150,
        bottom: 90,
        right: -90,
      ),
      footer: AppButton('Apply Language', onTap: _apply),
      children: [
        TrText(
          "Choose your preferred language for using MA'AK.",
          style: AppText.regular(15),
        ),
        const SizedBox(height: 16),
        for (final (code, name, english) in _languages) ...[
          _card(code, name, english),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 6),
        const InfoNote(
          'Your selected language will be used throughout the application.',
        ),
      ],
    );
  }

  Widget _card(String code, String name, String english) {
    final on = code == _selected;
    return AppCard(
      selected: on,
      padding: const EdgeInsets.all(12),
      onTap: () => setState(() => _selected = code),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? AppColors.emerald : AppColors.neutral,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(
              code.toUpperCase(),
              style: AppText.semi(
                13,
                color: on ? AppColors.deepTeal : AppColors.text,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppText.semi(17)),
                TrText(english, style: AppText.regular(13)),
              ],
            ),
          ),
          SelectMark(on: on, radio: true),
        ],
      ),
    );
  }
}
