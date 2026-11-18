import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/event.dart';
import 'package:mobile/services/city_service.dart';
import 'package:mobile/services/localization_service.dart';
import 'package:mobile/services/mock_data.dart';

void main() {
  group('EventHub Models and Mock Data Tests', () {
    test('Featured event is loaded with correct title and attributes', () {
      final event = MockDataService.featuredEvent;
      expect(event.title, contains('Kyzylorda TechCup 2026'));
      expect(event.city, equals('Кызылорда'));
      expect(event.isFree, isTrue);
      expect(event.prizePool, equals('3 500 000 ₸'));
    });

    test('Feed events list contains expected count and items', () {
      final feed = MockDataService.feedEvents;
      expect(feed.length, greaterThanOrEqualTo(5));
      expect(feed.any((e) => e.title.contains('Өнер Қырандары')), isTrue);
      expect(feed.any((e) => e.title.contains('Jas Start Kyzylorda')), isTrue);
      expect(feed.any((e) => e.title.contains('Қозы Көрпеш')), isTrue);
    });

    test('EventItem serialization from JSON works correctly', () {
      final jsonMap = {
        'id': 'test-1',
        'title': 'Test Event',
        'description': 'Test Description',
        'cityName': 'Кызылорда',
        'location': 'IT Park',
        'format': 'Офлайн',
        'isFree': true,
        'price': 0,
        'categories': [{'name': 'IT'}],
        'tags': [{'name': '#IT'}],
      };

      final event = EventItem.fromJson(jsonMap);
      expect(event.id, equals('test-1'));
      expect(event.title, equals('Test Event'));
      expect(event.city, equals('Кызылорда'));
      expect(event.isFree, isTrue);
    });

    test('LocalizationService switches translations between RU, KK, and EN', () {
      final loc = LocalizationService.instance;

      loc.setLanguage('ru');
      expect(loc.tr('nav_feed'), equals('Лента'));
      expect(loc.tr('search_placeholder'), contains('Поиск'));

      loc.setLanguage('kk');
      expect(loc.tr('nav_feed'), equals('Таспа'));
      expect(loc.tr('search_placeholder'), contains('іздеу'));

      loc.setLanguage('en');
      expect(loc.tr('nav_feed'), equals('Feed'));
      expect(loc.tr('search_placeholder'), contains('Search'));

      // Revert to RU
      loc.setLanguage('ru');
    });

    test('CityService manages Kazakhstan cities and localization', () {
      final cityService = CityService.instance;
      expect(CityService.kazakhstanCities.length, greaterThanOrEqualTo(14));

      cityService.selectCityById('almaty');
      expect(cityService.selectedCity.getName('ru'), equals('Алматы'));
      expect(cityService.selectedCity.getName('en'), equals('Almaty'));

      cityService.selectCityById('astana');
      expect(cityService.selectedCity.getName('ru'), equals('Астана'));

      cityService.selectCityById('kyzylorda');
      expect(cityService.selectedCity.getName('kk'), equals('Қызылорда'));
    });
  });
}
