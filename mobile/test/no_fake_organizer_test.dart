import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile/models/event.dart';
import 'package:mobile/screens/event_details_screen.dart';

EventItem _film({Map<String, dynamic> extra = const {}}) => EventItem.fromJson({
      'id': 'f1',
      'title': 'Три богатыря и гуси-лебеди',
      'description': 'Гуси-лебеди похитили детей.',
      'startAt': '2030-12-28T07:10:00Z',
      'endAt': '2030-12-28T12:00:00Z',
      'city': {'name': 'Кызылорда'},
      'location': 'Left Cinema, Левый берег, строение 7',
      'format': 'OFFLINE',
      'price': 700.0,
      'isFree': false,
      'organizationName': null,
      'organizationId': null,
      'categories': [
        {'name': 'Кино', 'code': 'cinema'},
      ],
      'tags': [],
      ...extra,
    });

void main() {
  test('an event without an organization has no organizer name', () {
    final event = _film();
    expect(event.organizerName, '');
    expect(event.organizationId, isNull);
    expect(event.isOrganizerVerified, isFalse);
  });

  testWidgets('details page invents no organizer, source or rules', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(2400, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: EventDetailsScreen(event: _film(), onBack: () {})));
    await tester.pump();

    expect(find.textContaining('Tolqyn'), findsNothing);
    expect(find.textContaining('TOLQYN'), findsNothing);
    expect(find.textContaining('kyzylorda-hub'), findsNothing);
    expect(find.textContaining('Kyzylorda Hub'), findsNothing);
    expect(find.textContaining('Открытие дверей'), findsNothing);
    expect(find.textContaining('регистрация доступна в приложении'), findsNothing);
    // real data is there
    expect(find.text('Left Cinema, Левый берег, строение 7'), findsOneWidget);
    expect(find.text('Гуси-лебеди похитили детей.'), findsOneWidget);
  });

  testWidgets('organizers and maps are not shown for now', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(2400, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final event = _film(extra: {'organizationName': 'ФК «Кайсар»', 'organizationId': 'o1'});
    await tester.pumpWidget(MaterialApp(home: EventDetailsScreen(event: event, onBack: () {})));
    await tester.pump();
    expect(find.text('ФК «Кайсар»'), findsNothing);
    expect(find.textContaining('2ГИС'), findsNothing);
    expect(find.textContaining('2GIS'), findsNothing);
    // the address itself stays
    expect(find.text('Left Cinema, Левый берег, строение 7'), findsOneWidget);
  });
}
