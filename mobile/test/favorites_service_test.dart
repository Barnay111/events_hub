import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/event.dart';
import 'package:mobile/services/favorites_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

EventItem _event(String id, String title) => EventItem(
      id: id,
      title: title,
      description: 'desc',
      imageUrl: 'https://example.com/$id.jpg',
      organizerName: 'Org',
      city: 'Кызылорда',
      location: 'IT Park',
      format: 'Офлайн',
      price: 'Бесплатно',
      categories: const ['IT'],
      tags: const ['#IT'],
      startAt: DateTime(2026, 12, 28, 10, 0),
      endAt: DateTime(2026, 12, 29, 20, 0),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final service = FavoritesService.instance;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    service.resetForTest();
  });

  test('toggle adds and removes an event', () async {
    final event = _event('e-1', 'Хакатон');
    await service.toggle(event);
    expect(service.isFavorite(event.id), isTrue);
    await service.toggle(event);
    expect(service.isFavorite(event.id), isFalse);
    expect(service.count, 0);
  });

  test('favorites survive a restart, newest first, with the same data', () async {
    final first = _event('e-2', 'TechCup');
    final second = EventItem(
      id: 'api-1',
      title: 'Концерт',
      description: 'desc',
      imageUrl: 'https://example.com/a.jpg',
      organizerName: 'Org',
      organizationId: 'org-1',
      city: 'Алматы',
      location: 'Арена',
      format: 'Онлайн',
      price: '5000 ₸',
      isFree: false,
      categories: const ['Музыка'],
      tags: const ['#Live'],
      startAt: DateTime(2026, 12, 20, 19, 0),
      endAt: DateTime(2026, 12, 20, 22, 0),
      performers: const [Performer(name: 'Артист', role: 'Вокал')],
    );
    await service.add(first);
    await service.add(second);

    service.resetForTest();
    await service.load();

    final saved = service.events;
    expect(saved.map((e) => e.id), ['api-1', first.id]);
    final restored = saved.first;
    expect(restored.price, '5000 ₸');
    expect(restored.isFree, isFalse);
    expect(restored.format, 'Онлайн');
    expect(restored.city, 'Алматы');
    expect(restored.organizationId, 'org-1');
    expect(restored.startAt, DateTime(2026, 12, 20, 19, 0));
    expect(restored.performers.single.name, 'Артист');
    expect(saved.last.title, first.title);
    expect(saved.last.dates, first.dates);
  });

  test('corrupted storage starts with an empty list', () async {
    SharedPreferences.setMockInitialValues({'favorite_events_v1': 'not json'});
    await service.load();
    expect(service.count, 0);
  });
}
