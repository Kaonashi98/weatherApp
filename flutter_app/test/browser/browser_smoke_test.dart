@TestOn('browser')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app_flutter/models/weather_models.dart';
import 'package:weather_app_flutter/services/weather_service.dart';

void main() {
  test(
    'browser: geocoding, current weather, forecast and unit conversion',
    () async {
      final service = WeatherService();
      addTearDown(service.dispose);
      service.setLanguageCode('it');
      final suggestions = await service.searchCities('Bisceglie');
      expect(suggestions, isNotEmpty);
      final place = suggestions.firstWhere((city) => city.countryCode == 'IT');
      final weather = await service.getWeatherForSuggestion(place);
      expect(weather.locationLabel, contains('Bisceglie'));
      expect(weather.temperatureUnit, '°C');
      expect(weather.hourlyForecast, isNotEmpty);
      expect(weather.dailyForecast, isNotEmpty);
      expect(weather.sunRise, isNotNull);
      service.setUnitSystem(WeatherUnitSystem.imperial);
      final imperial = await service.getWeatherForSuggestion(place);
      expect(imperial.temperatureUnit, '°F');
      expect(imperial.hourlyForecast, isNotEmpty);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test(
    'browser: actual preferences plugin persists and removes data',
    () async {
      final preferences = SharedPreferencesAsync();
      const key = 'weatherapp_browser_smoke_only';
      await preferences.setString(key, 'locale-cache');
      expect(await SharedPreferencesAsync().getString(key), 'locale-cache');
      await preferences.remove(key);
      expect(await preferences.getString(key), isNull);
    },
  );
}
