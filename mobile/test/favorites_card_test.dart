import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile/screens/profile_screen.dart';

void main() {
  test('Russian plural forms', () {
    expect(savedEventsLabel(1, 'ru'), 'Сохранено: 1 событие');
    expect(savedEventsLabel(3, 'ru'), 'Сохранено: 3 события');
    expect(savedEventsLabel(5, 'ru'), 'Сохранено: 5 событий');
    expect(savedEventsLabel(11, 'ru'), 'Сохранено: 11 событий');
    expect(savedEventsLabel(22, 'ru'), 'Сохранено: 22 события');
    expect(savedEventsLabel(1, 'en'), '1 saved event');
    expect(savedEventsLabel(2, 'en'), '2 saved events');
  });

  testWidgets('favorites card opens the Favorites tab and hides the bare zero', (tester) async {
    SharedPreferences.setMockInitialValues({});
    // Wide viewport: the test font (Ahem) is much wider than Inter.
    tester.view.physicalSize = const Size(2400, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    var opened = 0;
    await tester.pumpWidget(MaterialApp(home: ProfileScreen(onOpenFavorites: () => opened++)));
    await tester.pump();

    expect(find.text('Избранное'), findsOneWidget);
    expect(find.text('0'), findsNothing);
    await tester.tap(find.byKey(const Key('favorites_card')));
    expect(opened, 1);
  });
}
