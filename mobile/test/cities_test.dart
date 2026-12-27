import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile/models/event.dart';
import 'package:mobile/services/city_service.dart';

EventItem _event(String code, String name) => EventItem.fromJson({
      'id': code,
      'title': 't',
      'description': 'd',
      'startAt': '2030-01-01T10:00:00Z',
      'endAt': '2030-01-01T12:00:00Z',
      'city': {'name': name, 'code': code},
      'format': 'OFFLINE',
      'price': 0,
      'isFree': true,
      'categories': [],
      'tags': [],
    });

void main() {
  test('all cities of Kazakhstan, unique, Kyzylorda first', () {
    final cities = CityService.kazakhstanCities;
    expect(cities.length, 88);
    expect(cities.first.id, 'kyzylorda');
    expect(cities.map((c) => c.id).toSet().length, cities.length);
    expect(cities.map((c) => c.nameRu).toSet().length, cities.length);
    for (final id in ['aktau', 'oskemen', 'turkestan', 'taldykorgan', 'zhezkazgan', 'aral', 'baikonur']) {
      expect(cities.any((c) => c.id == id), isTrue, reason: id);
    }
    expect(cities.firstWhere((c) => c.id == 'oskemen').getName('kk'), 'Өскемен');
  });

  test('the feed keeps only events of the selected city', () async {
    SharedPreferences.setMockInitialValues({});
    final service = CityService.instance;
    service.selectCityById('kyzylorda');
    final kzo = _event('kyzylorda', 'Кызылорда');
    final ala = _event('almaty', 'Алматы');
    expect(service.isInSelectedCity(kzo), isTrue);
    expect(service.isInSelectedCity(ala), isFalse);

    service.selectCityById('almaty');
    expect(service.isInSelectedCity(ala), isTrue);
    expect(service.isInSelectedCity(kzo), isFalse);

    // the choice survives a restart
    final prefs = await SharedPreferences.getInstance();
    await Future<void>.delayed(Duration.zero);
    expect(prefs.getString('selected_city'), 'almaty');
    service.selectCityById('kyzylorda');
  });

  test('old saved events without a city code match by name', () {
    final old = EventItem.fromJson({
      'id': 'x', 'title': 't', 'description': 'd', 'startAt': '2030-01-01T10:00:00Z',
      'cityName': 'Кызылорда', 'format': 'OFFLINE', 'categories': [], 'tags': [],
    });
    CityService.instance.selectCityById('kyzylorda');
    expect(old.cityCode, '');
    expect(CityService.instance.isInSelectedCity(old), isTrue);
    expect(EventItem.fromJson(_event('aktau', 'Актау').toJson()).cityCode, 'aktau');
  });
}
