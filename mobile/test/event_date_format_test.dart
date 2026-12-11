import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/event.dart';
import 'package:mobile/services/event_date_format.dart';
import 'package:mobile/services/localization_service.dart';

void main() {
  final now = DateTime(2026, 12, 11, 14, 0);

  setUp(() => LocalizationService.instance.setLanguage('ru'));

  group('countdown', () {
    test('минуты, сегодня, завтра, дни', () {
      expect(EventDateFormat.countdown(DateTime(2026, 12, 11, 14, 45), null, now), 'Через 45 мин');
      expect(EventDateFormat.countdown(DateTime(2026, 12, 11, 19, 0), null, now), 'Сегодня в 19:00');
      expect(EventDateFormat.countdown(DateTime(2026, 12, 12, 10, 0), null, now), 'Завтра в 10:00');
      expect(EventDateFormat.countdown(DateTime(2026, 12, 13, 10, 0), null, now), 'Через 2 дня');
      expect(EventDateFormat.countdown(DateTime(2026, 12, 16, 10, 0), null, now), 'Через 5 дней');
      expect(EventDateFormat.countdown(DateTime(2027, 1, 1, 10, 0), null, now), 'Через 21 день');
    });

    test('идёт и завершилось', () {
      expect(EventDateFormat.countdown(DateTime(2026, 12, 11, 10), DateTime(2026, 12, 11, 18), now), 'Идёт сейчас');
      expect(EventDateFormat.countdown(DateTime(2026, 12, 10, 10), DateTime(2026, 12, 10, 18), now), 'Завершилось');
    });

    test('другие языки', () {
      LocalizationService.instance.setLanguage('en');
      expect(EventDateFormat.countdown(DateTime(2026, 12, 16, 10), null, now), 'In 5 days');
      LocalizationService.instance.setLanguage('kk');
      expect(EventDateFormat.countdown(DateTime(2026, 12, 12, 10), null, now), 'Ертең 10:00');
    });
  });

  test('dateRange', () {
    expect(EventDateFormat.dateRange(DateTime(2026, 12, 18, 10), DateTime(2026, 12, 18, 20)), '18 декабря 2026');
    expect(EventDateFormat.dateRange(DateTime(2026, 12, 18, 10), DateTime(2026, 12, 19, 20)), '18 – 19 декабря 2026');
    expect(EventDateFormat.dateRange(DateTime(2026, 11, 30), DateTime(2026, 12, 2)), '30 ноября – 2 декабря 2026');
    expect(EventDateFormat.dateRange(DateTime(2026, 12, 31), DateTime(2027, 1, 2)), '31 декабря 2026 – 2 января 2027');
  });

  test('untilDeadline', () {
    expect(EventDateFormat.untilDeadline(DateTime(2026, 12, 12, 23, 59), now), 'Остался 1 день на регистрацию');
    expect(EventDateFormat.untilDeadline(DateTime(2026, 12, 14, 23, 59), now), 'Осталось 3 дня на регистрацию');
    expect(EventDateFormat.untilDeadline(DateTime(2026, 12, 10, 23, 59), now), 'Регистрация закрыта');
  });

  test('EventItem без дат использует текстовые подписи', () {
    final e = EventItem(
      id: '1', title: 't', description: 'd', imageUrl: '', organizerName: 'o',
      city: 'c', location: 'l', format: 'Офлайн', price: 'Бесплатно',
      categories: const [], tags: const [], dates: 'Скоро', daysLeft: 'Регистрация открыта',
    );
    expect(e.dates, 'Скоро');
    expect(e.daysLeft, 'Регистрация открыта');
    expect(e.hasEnded, isFalse);
  });
}
