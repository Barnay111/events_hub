import 'package:flutter/material.dart';
import '../services/city_service.dart';
import '../services/localization_service.dart';
import '../theme/app_theme.dart';

class CitySelectorDropdown extends StatelessWidget {
  final bool isChip;

  const CitySelectorDropdown({super.key, this.isChip = false});

  void _showCityModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (modalContext) => const CityPickerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([CityService.instance, LocalizationService.instance]),
      builder: (context, _) {
        final lang = LocalizationService.instance.currentLanguage;
        final selectedCity = CityService.instance.selectedCity;
        final cityName = selectedCity.getName(lang);

        if (isChip) {
          return GestureDetector(
            onTap: () => _showCityModal(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$cityName ▾',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          );
        }

        return GestureDetector(
          onTap: () => _showCityModal(context),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                cityName,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(Icons.arrow_drop_down, color: AppColors.textSecondary, size: 20),
            ],
          ),
        );
      },
    );
  }
}

/// Bottom sheet with a search field: typing "Ас" leaves the cities whose name
/// (in any of the three languages) starts with "Ас".
class CityPickerSheet extends StatefulWidget {
  const CityPickerSheet({super.key});

  @override
  State<CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends State<CityPickerSheet> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<CityItem> get _filtered {
    final q = normalizeCityQuery(_query);
    if (q.isEmpty) return CityService.kazakhstanCities;
    return CityService.kazakhstanCities.where((c) => cityMatches(c, q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService.instance;
    final lang = loc.currentLanguage;
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final maxHeight = media.size.height - keyboard - media.padding.top - 24;
    final height = (media.size.height * 0.75).clamp(0.0, maxHeight);
    final cities = _filtered;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.location_on, color: AppColors.primaryLight, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        loc.tr('city_select_title'),
                        style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: AppColors.card, shape: BoxShape.circle),
                      child: Icon(Icons.close, color: AppColors.textSecondary, size: 18),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                key: const Key('city_search_field'),
                controller: _controller,
                onChanged: (v) => setState(() => _query = v),
                textInputAction: TextInputAction.search,
                textCapitalization: TextCapitalization.words,
                autocorrect: false,
                style: TextStyle(color: AppColors.textPrimary, fontSize: 15),
                decoration: InputDecoration(
                  hintText: loc.tr('city_search_hint'),
                  hintStyle: TextStyle(color: AppColors.textMuted),
                  prefixIcon: Icon(Icons.search, color: AppColors.textMuted, size: 20),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: Icon(Icons.close, color: AppColors.textMuted, size: 18),
                          onPressed: () => setState(() {
                            _controller.clear();
                            _query = '';
                          }),
                        ),
                  filled: true,
                  fillColor: AppColors.card,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppColors.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppColors.cardBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppColors.primaryLight, width: 1.5),
                  ),
                ),
              ),
            ),
            Divider(color: AppColors.cardBorder, height: 24),
            Expanded(
              child: cities.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          loc.tr('city_not_found'),
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
                        ),
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(16, 0, 16, keyboard > 0 ? 8 : media.viewPadding.bottom + 8),
                      itemCount: cities.length,
                      itemBuilder: (context, index) {
                        final city = cities[index];
                        final isSelected = CityService.instance.selectedCity.id == city.id;
                        return GestureDetector(
                          onTap: () {
                            CityService.instance.selectCity(city);
                            Navigator.pop(context);
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary.withValues(alpha: 0.2) : AppColors.card,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected ? AppColors.primaryLight : AppColors.cardBorder,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.location_city,
                                  color: isSelected ? AppColors.primaryLight : AppColors.textMuted,
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    city.getName(lang),
                                    style: TextStyle(
                                      color: isSelected ? AppColors.primaryLight : AppColors.textPrimary,
                                      fontSize: 15,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ),
                                if (isSelected) Icon(Icons.check_circle, color: AppColors.emerald, size: 20),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lower-cases and folds Kazakh letters to their Russian look-alikes,
/// so "ак", "ақ" and "Ақ" all find Актобе / Ақтөбе.
String normalizeCityQuery(String input) {
  const fold = {'ә': 'а', 'ғ': 'г', 'қ': 'к', 'ң': 'н', 'ө': 'о', 'ұ': 'у', 'ү': 'у', 'һ': 'х', 'і': 'и', 'ё': 'е'};
  final lower = input.trim().toLowerCase();
  final buffer = StringBuffer();
  for (final ch in lower.split('')) {
    buffer.write(fold[ch] ?? ch);
  }
  return buffer.toString();
}

/// True when the city's Russian, Kazakh or English name — or any word in it,
/// e.g. "Каменогорск" in "Усть-Каменогорск" — starts with [normalizedQuery].
bool cityMatches(CityItem city, String normalizedQuery) {
  for (final name in [city.nameRu, city.nameKk, city.nameEn]) {
    final n = normalizeCityQuery(name);
    if (n.startsWith(normalizedQuery)) return true;
    for (final word in n.split(RegExp(r'[\s-]+')).skip(1)) {
      if (word.startsWith(normalizedQuery)) return true;
    }
  }
  return false;
}
