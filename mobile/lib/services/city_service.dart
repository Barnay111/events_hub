import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/event.dart';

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

  /// All cities of Kazakhstan; ids are the server's city codes. Same list as backend migration 0003.
  static const List<CityItem> kazakhstanCities = [
    CityItem(id: 'kyzylorda', nameRu: 'Кызылорда', nameKk: 'Қызылорда', nameEn: 'Kyzylorda'),
    CityItem(id: 'astana', nameRu: 'Астана', nameKk: 'Астана', nameEn: 'Astana'),
    CityItem(id: 'almaty', nameRu: 'Алматы', nameKk: 'Алматы', nameEn: 'Almaty'),
    CityItem(id: 'shymkent', nameRu: 'Шымкент', nameKk: 'Шымкент', nameEn: 'Shymkent'),
    CityItem(id: 'abai', nameRu: 'Абай', nameKk: 'Абай', nameEn: 'Abai'),
    CityItem(id: 'akkol', nameRu: 'Акколь', nameKk: 'Ақкөл', nameEn: 'Akkol'),
    CityItem(id: 'aksai', nameRu: 'Аксай', nameKk: 'Ақсай', nameEn: 'Aksai'),
    CityItem(id: 'aksu', nameRu: 'Аксу', nameKk: 'Ақсу', nameEn: 'Aksu'),
    CityItem(id: 'aktau', nameRu: 'Актау', nameKk: 'Ақтау', nameEn: 'Aktau'),
    CityItem(id: 'aktobe', nameRu: 'Актобе', nameKk: 'Ақтөбе', nameEn: 'Aktobe'),
    CityItem(id: 'alga', nameRu: 'Алга', nameKk: 'Алға', nameEn: 'Alga'),
    CityItem(id: 'altai', nameRu: 'Алтай', nameKk: 'Алтай', nameEn: 'Altai'),
    CityItem(id: 'aral', nameRu: 'Аральск', nameKk: 'Арал', nameEn: 'Aral'),
    CityItem(id: 'arkalyk', nameRu: 'Аркалык', nameKk: 'Арқалық', nameEn: 'Arkalyk'),
    CityItem(id: 'arys', nameRu: 'Арыс', nameKk: 'Арыс', nameEn: 'Arys'),
    CityItem(id: 'atbasar', nameRu: 'Атбасар', nameKk: 'Атбасар', nameEn: 'Atbasar'),
    CityItem(id: 'atyrau', nameRu: 'Атырау', nameKk: 'Атырау', nameEn: 'Atyrau'),
    CityItem(id: 'ayagoz', nameRu: 'Аягоз', nameKk: 'Аягөз', nameEn: 'Ayagoz'),
    CityItem(id: 'baikonur', nameRu: 'Байконур', nameKk: 'Байқоңыр', nameEn: 'Baikonur'),
    CityItem(id: 'balkhash', nameRu: 'Балхаш', nameKk: 'Балқаш', nameEn: 'Balkhash'),
    CityItem(id: 'bulayevo', nameRu: 'Булаево', nameKk: 'Булаев', nameEn: 'Bulayevo'),
    CityItem(id: 'derzhavinsk', nameRu: 'Державинск', nameKk: 'Державин', nameEn: 'Derzhavinsk'),
    CityItem(id: 'ereymentau', nameRu: 'Ерейментау', nameKk: 'Ерейментау', nameEn: 'Ereymentau'),
    CityItem(id: 'esik', nameRu: 'Есик', nameKk: 'Есік', nameEn: 'Esik'),
    CityItem(id: 'esil', nameRu: 'Есиль', nameKk: 'Есіл', nameEn: 'Esil'),
    CityItem(id: 'zhanaozen', nameRu: 'Жанаозен', nameKk: 'Жаңаөзен', nameEn: 'Zhanaozen'),
    CityItem(id: 'zhanatas', nameRu: 'Жанатас', nameKk: 'Жаңатас', nameEn: 'Zhanatas'),
    CityItem(id: 'zharkent', nameRu: 'Жаркент', nameKk: 'Жаркент', nameEn: 'Zharkent'),
    CityItem(id: 'zhezkazgan', nameRu: 'Жезказган', nameKk: 'Жезқазған', nameEn: 'Zhezkazgan'),
    CityItem(id: 'zhem', nameRu: 'Жем', nameKk: 'Жем', nameEn: 'Zhem'),
    CityItem(id: 'zhetysai', nameRu: 'Жетысай', nameKk: 'Жетісай', nameEn: 'Zhetysai'),
    CityItem(id: 'zhitikara', nameRu: 'Житикара', nameKk: 'Жітіқара', nameEn: 'Zhitikara'),
    CityItem(id: 'zaisan', nameRu: 'Зайсан', nameKk: 'Зайсаң', nameEn: 'Zaisan'),
    CityItem(id: 'kazaly', nameRu: 'Казалинск', nameKk: 'Қазалы', nameEn: 'Kazaly'),
    CityItem(id: 'kandyagash', nameRu: 'Кандыагаш', nameKk: 'Қандыағаш', nameEn: 'Kandyagash'),
    CityItem(id: 'karaganda', nameRu: 'Караганда', nameKk: 'Қарағанды', nameEn: 'Karaganda'),
    CityItem(id: 'karazhal', nameRu: 'Каражал', nameKk: 'Қаражал', nameEn: 'Karazhal'),
    CityItem(id: 'karatau', nameRu: 'Каратау', nameKk: 'Қаратау', nameEn: 'Karatau'),
    CityItem(id: 'karkaraly', nameRu: 'Каркаралинск', nameKk: 'Қарқаралы', nameEn: 'Karkaraly'),
    CityItem(id: 'kaskelen', nameRu: 'Каскелен', nameKk: 'Қаскелең', nameEn: 'Kaskelen'),
    CityItem(id: 'kentau', nameRu: 'Кентау', nameKk: 'Кентау', nameEn: 'Kentau'),
    CityItem(id: 'kokshetau', nameRu: 'Кокшетау', nameKk: 'Көкшетау', nameEn: 'Kokshetau'),
    CityItem(id: 'konaev', nameRu: 'Конаев', nameKk: 'Қонаев', nameEn: 'Konaev'),
    CityItem(id: 'kostanay', nameRu: 'Костанай', nameKk: 'Қостанай', nameEn: 'Kostanay'),
    CityItem(id: 'kosshy', nameRu: 'Косшы', nameKk: 'Қосшы', nameEn: 'Kosshy'),
    CityItem(id: 'kulsary', nameRu: 'Кульсары', nameKk: 'Құлсары', nameEn: 'Kulsary'),
    CityItem(id: 'kurchatov', nameRu: 'Курчатов', nameKk: 'Курчатов', nameEn: 'Kurchatov'),
    CityItem(id: 'lenger', nameRu: 'Ленгер', nameKk: 'Ленгір', nameEn: 'Lenger'),
    CityItem(id: 'lisakovsk', nameRu: 'Лисаковск', nameKk: 'Лисаков', nameEn: 'Lisakovsk'),
    CityItem(id: 'makinsk', nameRu: 'Макинск', nameKk: 'Макинск', nameEn: 'Makinsk'),
    CityItem(id: 'mamlyutka', nameRu: 'Мамлютка', nameKk: 'Мамлют', nameEn: 'Mamlyutka'),
    CityItem(id: 'pavlodar', nameRu: 'Павлодар', nameKk: 'Павлодар', nameEn: 'Pavlodar'),
    CityItem(id: 'petropavl', nameRu: 'Петропавловск', nameKk: 'Петропавл', nameEn: 'Petropavl'),
    CityItem(id: 'priozersk', nameRu: 'Приозерск', nameKk: 'Приозерск', nameEn: 'Priozersk'),
    CityItem(id: 'ridder', nameRu: 'Риддер', nameKk: 'Риддер', nameEn: 'Ridder'),
    CityItem(id: 'rudny', nameRu: 'Рудный', nameKk: 'Рудный', nameEn: 'Rudny'),
    CityItem(id: 'saran', nameRu: 'Сарань', nameKk: 'Саран', nameEn: 'Saran'),
    CityItem(id: 'sarkand', nameRu: 'Сарканд', nameKk: 'Сарқан', nameEn: 'Sarkand'),
    CityItem(id: 'saryagash', nameRu: 'Сарыагаш', nameKk: 'Сарыағаш', nameEn: 'Saryagash'),
    CityItem(id: 'satpayev', nameRu: 'Сатпаев', nameKk: 'Сәтбаев', nameEn: 'Satpayev'),
    CityItem(id: 'semey', nameRu: 'Семей', nameKk: 'Семей', nameEn: 'Semey'),
    CityItem(id: 'sergeyevka', nameRu: 'Сергеевка', nameKk: 'Сергеев', nameEn: 'Sergeyevka'),
    CityItem(id: 'serebryansk', nameRu: 'Серебрянск', nameKk: 'Серебрянск', nameEn: 'Serebryansk'),
    CityItem(id: 'stepnogorsk', nameRu: 'Степногорск', nameKk: 'Степногорск', nameEn: 'Stepnogorsk'),
    CityItem(id: 'stepnyak', nameRu: 'Степняк', nameKk: 'Степняк', nameEn: 'Stepnyak'),
    CityItem(id: 'taiynsha', nameRu: 'Тайынша', nameKk: 'Тайынша', nameEn: 'Taiynsha'),
    CityItem(id: 'talgar', nameRu: 'Талгар', nameKk: 'Талғар', nameEn: 'Talgar'),
    CityItem(id: 'taldykorgan', nameRu: 'Талдыкорган', nameKk: 'Талдықорған', nameEn: 'Taldykorgan'),
    CityItem(id: 'taraz', nameRu: 'Тараз', nameKk: 'Тараз', nameEn: 'Taraz'),
    CityItem(id: 'tekeli', nameRu: 'Текели', nameKk: 'Текелі', nameEn: 'Tekeli'),
    CityItem(id: 'temir', nameRu: 'Темир', nameKk: 'Темір', nameEn: 'Temir'),
    CityItem(id: 'temirtau', nameRu: 'Темиртау', nameKk: 'Теміртау', nameEn: 'Temirtau'),
    CityItem(id: 'tobyl', nameRu: 'Тобыл', nameKk: 'Тобыл', nameEn: 'Tobyl'),
    CityItem(id: 'turkestan', nameRu: 'Туркестан', nameKk: 'Түркістан', nameEn: 'Turkistan'),
    CityItem(id: 'oral', nameRu: 'Уральск', nameKk: 'Орал', nameEn: 'Oral'),
    CityItem(id: 'oskemen', nameRu: 'Усть-Каменогорск', nameKk: 'Өскемен', nameEn: 'Oskemen'),
    CityItem(id: 'usharal', nameRu: 'Ушарал', nameKk: 'Үшарал', nameEn: 'Usharal'),
    CityItem(id: 'ushtobe', nameRu: 'Уштобе', nameKk: 'Үштөбе', nameEn: 'Ushtobe'),
    CityItem(id: 'fort-shevchenko', nameRu: 'Форт-Шевченко', nameKk: 'Форт-Шевченко', nameEn: 'Fort-Shevchenko'),
    CityItem(id: 'khromtau', nameRu: 'Хромтау', nameKk: 'Хромтау', nameEn: 'Khromtau'),
    CityItem(id: 'shalkar', nameRu: 'Шалкар', nameKk: 'Шалқар', nameEn: 'Shalkar'),
    CityItem(id: 'shardara', nameRu: 'Шардара', nameKk: 'Шардара', nameEn: 'Shardara'),
    CityItem(id: 'shakhtinsk', nameRu: 'Шахтинск', nameKk: 'Шахтинск', nameEn: 'Shakhtinsk'),
    CityItem(id: 'shemonaikha', nameRu: 'Шемонаиха', nameKk: 'Шемонаиха', nameEn: 'Shemonaikha'),
    CityItem(id: 'shu', nameRu: 'Шу', nameKk: 'Шу', nameEn: 'Shu'),
    CityItem(id: 'shchuchinsk', nameRu: 'Щучинск', nameKk: 'Щучинск', nameEn: 'Shchuchinsk'),
    CityItem(id: 'ekibastuz', nameRu: 'Экибастуз', nameKk: 'Екібастұз', nameEn: 'Ekibastuz'),
    CityItem(id: 'emba', nameRu: 'Эмба', nameKk: 'Ембі', nameEn: 'Emba'),
  ];

  static const _prefsKey = 'selected_city';

  CityItem _selectedCity = kazakhstanCities[0]; // Default: Kyzylorda

  CityItem get selectedCity => _selectedCity;

  /// Restores the city chosen last time.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefsKey);
      _selectedCity = kazakhstanCities.firstWhere((c) => c.id == saved, orElse: () => kazakhstanCities[0]);
    } catch (_) {
      // keep the default
    }
  }

  void selectCity(CityItem city) {
    if (_selectedCity.id != city.id) {
      _selectedCity = city;
      notifyListeners();
      SharedPreferences.getInstance().then((p) => p.setString(_prefsKey, city.id)).ignore();
    }
  }

  void selectCityById(String cityId) {
    final match = kazakhstanCities.firstWhere(
      (c) => c.id == cityId,
      orElse: () => kazakhstanCities[0],
    );
    selectCity(match);
  }

  /// Whether the event takes place in the selected city (by server code, or by name for old saved events).
  bool isInSelectedCity(EventItem event) => event.cityCode.isNotEmpty
      ? event.cityCode == _selectedCity.id
      : event.city == _selectedCity.nameRu;
}
