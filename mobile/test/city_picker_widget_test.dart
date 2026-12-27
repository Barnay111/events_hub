import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile/widgets/city_selector.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('typing "Ас" leaves only Астана; unknown text shows "not found"', (tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: CityPickerSheet())));
    expect(find.text('Алматы'), findsOneWidget);
    expect(find.text('Астана'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('city_search_field')), 'Ас');
    await tester.pump();
    expect(find.text('Астана'), findsOneWidget);
    expect(find.text('Алматы'), findsNothing);
    expect(find.text('Кызылорда'), findsNothing);

    await tester.enterText(find.byKey(const Key('city_search_field')), 'Москва');
    await tester.pump();
    expect(find.text('Город не найден'), findsOneWidget);
  });
}
