import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/services/city_service.dart';
import 'package:mobile/widgets/city_selector.dart';

List<String> search(String q) {
  final n = normalizeCityQuery(q);
  return CityService.kazakhstanCities.where((c) => cityMatches(c, n)).map((c) => c.id).toList();
}

void main() {
  test('"Ас" finds Астана, not Алматы', () {
    final r = search('Ас');
    expect(r, contains('astana'));
    expect(r, isNot(contains('almaty')));
  });

  test('case and spaces do not matter', () {
    expect(search('  аСТ '), contains('astana'));
  });

  test('Kazakh letters fold to Russian: "Ақ" and "Ак" both find Актобе', () {
    expect(search('Ақ'), contains('aktobe'));
    expect(search('Ак'), contains('aktobe'));
    expect(search('Қыз'), contains('kyzylorda'));
  });

  test('English names work', () {
    expect(search('shym'), contains('shymkent'));
  });

  test('second word of a hyphenated name matches', () {
    expect(search('Камен'), contains('oskemen'));
  });

  test('Kazakh name of a city with a different Russian name: "Өск" finds Усть-Каменогорск', () {
    expect(search('Өск'), contains('oskemen'));
  });

  test('nothing found returns empty, empty query is handled by the sheet', () {
    expect(search('Москва'), isEmpty);
  });
}
