import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/event.dart';
import 'package:mobile/services/localization_service.dart';
import 'package:mobile/widgets/event_poster.dart';

Map<String, dynamic> _serverEvent({Object? imageUrl, Object? price = 1400.0}) => {
      'id': 'e1',
      'title': 'Подъезд №2',
      'description': 'Комедия',
      'startAt': '2030-12-28T14:00:00Z',
      'endAt': '2030-12-28T15:30:00Z',
      'city': {'name': 'Кызылорда'},
      'location': 'Left Cinema',
      'format': 'OFFLINE',
      'price': price,
      'isFree': false,
      'imageUrl': imageUrl,
      'categories': [
        {'id': 'c7', 'name': 'Кино', 'code': 'cinema'},
      ],
      'tags': [],
    };

void main() {
  tearDown(() => LocalizationService.instance.setLanguage('ru'));

  test('poster URL and category codes come from the server', () {
    final event = EventItem.fromJson(_serverEvent(imageUrl: 'https://api.tolqynapp.kz/uploads/a.jpg'));
    expect(event.imageUrl, 'https://api.tolqynapp.kz/uploads/a.jpg');
    expect(event.categoryCodes, ['cinema']);
    expect(event.categories, ['Кино']);
  });

  test('no poster means an empty imageUrl, not a stock photo', () {
    expect(EventItem.fromJson(_serverEvent()).imageUrl, '');
  });

  test('category codes survive the local favorites snapshot', () {
    final event = EventItem.fromJson(_serverEvent(imageUrl: 'https://x.kz/p.jpg'));
    final restored = EventItem.fromJson(event.toJson());
    expect(restored.categoryCodes, ['cinema']);
    expect(restored.imageUrl, 'https://x.kz/p.jpg');
  });

  test('category labels follow the app language', () {
    final event = EventItem.fromJson(_serverEvent());
    LocalizationService.instance.setLanguage('en');
    expect(event.categoryLabels, ['Cinema']);
    LocalizationService.instance.setLanguage('kk');
    expect(event.categoryLabels, ['Кино']);
    expect(LocalizationService.instance.categoryLabel('culture'), 'Мәдениет');
    expect(LocalizationService.instance.categoryLabel('unknown', fallback: 'Другое'), 'Другое');
  });

  test('prices read like money', () {
    expect(EventItem.fromJson(_serverEvent(price: 700.0)).price, '700 ₸');
    expect(EventItem.fromJson(_serverEvent(price: 1400.0)).price, '1\u202f400 ₸');
    expect(EventItem.fromJson(_serverEvent(price: 3500000)).price, '3\u202f500\u202f000 ₸');
    expect(EventItem.formatPrice('1250.50'), '1\u202f250,50 ₸');
  });

  test('every feed category has a label in every language', () {
    final loc = LocalizationService.instance;
    for (final lang in ['ru', 'kk', 'en']) {
      loc.setLanguage(lang);
      for (final code in LocalizationService.feedCategoryCodes) {
        expect(loc.categoryLabel(code), isNot(code), reason: '$lang/$code');
      }
    }
  });

  testWidgets('poster without a picture shows a placeholder, no network image', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: EventPoster(imageUrl: '', height: 200))));
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.event_outlined), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: EventPosterThumb(imageUrl: ' '))));
    expect(find.byType(Image), findsNothing);
  });
}
