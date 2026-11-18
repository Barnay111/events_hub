import 'package:flutter/material.dart';
import '../services/localization_service.dart';
import '../theme/app_theme.dart';

class LanguageSelectorDropdown extends StatelessWidget {
  final bool compact;

  const LanguageSelectorDropdown({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: LocalizationService.instance,
      builder: (context, _) {
        final currentLang = LocalizationService.instance.currentLanguage;

        if (compact) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: currentLang,
                dropdownColor: AppColors.surface,
                icon: const Icon(Icons.language, color: AppColors.primaryLight, size: 16),
                isDense: true,
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                items: const [
                  DropdownMenuItem(value: 'ru', child: Text('RU')),
                  DropdownMenuItem(value: 'kk', child: Text('КҚ')),
                  DropdownMenuItem(value: 'en', child: Text('EN')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    LocalizationService.instance.setLanguage(val);
                  }
                },
              ),
            ),
          );
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: currentLang,
              dropdownColor: AppColors.card,
              icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.primaryLight),
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
              items: const [
                DropdownMenuItem(
                  value: 'ru',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('🇷🇺 ', style: TextStyle(fontSize: 14)),
                      Text('Русский (RU)'),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'kk',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('🇰🇿 ', style: TextStyle(fontSize: 14)),
                      Text('Қазақша (KK)'),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'en',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('🇬🇧 ', style: TextStyle(fontSize: 14)),
                      Text('English (EN)'),
                    ],
                  ),
                ),
              ],
              onChanged: (val) {
                if (val != null) {
                  LocalizationService.instance.setLanguage(val);
                }
              },
            ),
          ),
        );
      },
    );
  }
}
