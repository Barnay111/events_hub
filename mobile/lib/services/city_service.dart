import 'package:flutter/material.dart';

class CityItem {
  final String id;
  final String nameRu;
  final String nameKk;
  final String nameEn;

  const CityItem({
    required this.id,
    required this.nameRu,
    required this.nameKk,
    required this.nameEn,
  });

  String getName(String langCode) {
    switch (langCode) {
      case 'kk':
        return nameKk;
      case 'en':
        return nameEn;
      case 'ru':
      default:
        return nameRu;
    }
  }
}

class CityService extends ChangeNotifier {
  static final CityService instance = CityService._internal();

  factory CityService() {
    return instance;
  }

  CityService._internal();

  static const List<CityItem> kazakhstanCities = [
    CityItem(id: 'kyzylorda', nameRu: 'Кызылорда', nameKk: 'Қызылорда', nameEn: 'Kyzylorda'),
    CityItem(id: 'almaty', nameRu: 'Алматы', nameKk: 'Алматы', nameEn: 'Almaty'),
    CityItem(id: 'astana', nameRu: 'Астана', nameKk: 'Астана', nameEn: 'Astana'),
    CityItem(id: 'shymkent', nameRu: 'Шымкент', nameKk: 'Шымкент', nameEn: 'Shymkent'),
    CityItem(id: 'aktobe', nameRu: 'Актобе', nameKk: 'Ақтөбе', nameEn: 'Aktobe'),
    CityItem(id: 'karaganda', nameRu: 'Караганда', nameKk: 'Қарағанды', nameEn: 'Karaganda'),
    CityItem(id: 'atyrau', nameRu: 'Атырау', nameKk: 'Атырау', nameEn: 'Atyrau'),
    CityItem(id: 'pavlodar', nameRu: 'Павлодар', nameKk: 'Павлодар', nameEn: 'Pavlodar'),
    CityItem(id: 'oskemen', nameRu: 'Усть-Каменогорск', nameKk: 'Өскемен', nameEn: 'Oskemen'),
    CityItem(id: 'semey', nameRu: 'Семей', nameKk: 'Семей', nameEn: 'Semey'),
    CityItem(id: 'taraz', nameRu: 'Тараз', nameKk: 'Тараз', nameEn: 'Taraz'),
    CityItem(id: 'oral', nameRu: 'Уральск', nameKk: 'Орал', nameEn: 'Oral'),
    CityItem(id: 'kostanay', nameRu: 'Костанай', nameKk: 'Қостанай', nameEn: 'Kostanay'),
    CityItem(id: 'turkestan', nameRu: 'Туркестан', nameKk: 'Түркістан', nameEn: 'Turkestan'),
  ];

  CityItem _selectedCity = kazakhstanCities[0]; // Default: Kyzylorda

  CityItem get selectedCity => _selectedCity;

  void selectCity(CityItem city) {
    if (_selectedCity.id != city.id) {
      _selectedCity = city;
      notifyListeners();
    }
  }

  void selectCityById(String cityId) {
    final match = kazakhstanCities.firstWhere(
      (c) => c.id == cityId,
      orElse: () => kazakhstanCities[0],
    );
    selectCity(match);
  }
}
