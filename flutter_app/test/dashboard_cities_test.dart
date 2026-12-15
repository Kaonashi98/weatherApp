import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app_flutter/l10n/app_strings.dart';
import 'package:weather_app_flutter/main.dart';
import 'package:weather_app_flutter/services/recent_cities_store.dart';
import 'package:weather_app_flutter/widgets/city_landmark.dart';

void main() {
  testWidgets('il comando è centrato sotto Madrid e apre le altre 30 città', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 750);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      WeatherApp(
        useDashboardLayout: true,
        recentCitiesRepository: RecentCitiesStore(preferences: _EmptyRecents()),
      ),
    );
    await tester.pump();
    final toggle = find.byKey(const ValueKey('toggle-suggested-cities'));
    final madrid = find.byKey(const ValueKey('suggested-city-Madrid'));
    expect(find.byType(CityLandmarkTile), findsNWidgets(6));
    expect(
      tester.getCenter(toggle).dx,
      closeTo(tester.getCenter(madrid).dx, 1),
    );
    expect(
      tester.getRect(toggle).top,
      greaterThan(tester.getRect(madrid).bottom),
    );
    await tester.tap(toggle);
    await tester.pump();
    expect(find.byType(CityLandmarkTile), findsNWidgets(36));
    await tester.ensureVisible(toggle);
    await tester.pump();
    await tester.tap(toggle);
    await tester.pump();
    expect(find.byType(CityLandmarkTile), findsNWidgets(6));
    await tester.pumpWidget(const SizedBox.shrink());
  });
  for (final language in ['it', 'en']) {
    test('la lista web contiene 36 monumenti distinti in $language', () {
      final strings = AppStrings(Locale(language));
      final paths = <String>{};
      for (final name in strings.quickCities) {
        final art = CityLandmarkTile.illustration(name, strings);
        expect(art.country, isNotEmpty, reason: name);
        expect(art.color, matches(RegExp(r'^#[a-f0-9]{6}$')));
        expect(art.outline, startsWith('M'));
        expect(art.outline, isNot(contains('NaN')));
        paths.add(art.outline);
      }
      expect(paths, hasLength(36));
    });

    testWidgets('illustrazioni e Paesi in $language anche su schermi stretti', (
      tester,
    ) async {
      final locale = Locale(language);
      final cities = AppStrings(locale).quickCities;
      expect(cities.toSet().length, 36);
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: [locale],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: 150,
                child: Column(
                  children: [
                    for (final city in cities)
                      CityLandmarkTile(city: city, onPressed: () {}),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      for (final city in cities) {
        final tile = find.widgetWithText(CityLandmarkTile, city);
        expect(
          find.descendant(of: tile, matching: find.byType(Text)),
          findsNWidgets(2),
          reason: city,
        );
        expect(
          find.descendant(
            of: tile,
            matching: find.byWidgetPredicate(
              (w) => w is CustomPaint && w.painter != null,
            ),
          ),
          findsOneWidget,
          reason: city,
        );
      }
      expect(tester.takeException(), isNull);
    });
  }
}

class _EmptyRecents implements RecentCitiesPreferences {
  @override
  Future<List<String>?> getStringList(String key) async => null;
  @override
  Future<void> setStringList(String key, List<String> value) async {}
  @override
  Future<void> remove(String key) async {}
}
