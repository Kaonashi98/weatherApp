import 'dart:convert';
import 'dart:io' as native;
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app_flutter/services/cache_compression_browser.dart'
    as browser;

void main() {
  test(
    'browser reads compressed Android forecasts and Android reads browser snapshots',
    () {
      final data = utf8.encode(
        jsonEncode({
          'version': 2,
          'city': 'Bisceglie',
          'hours': List.generate(48, (i) => {'hour': i, 'temperature': 18}),
        }),
      );
      expect(browser.gzip.decode(native.gzip.encode(data)), data);
      expect(native.gzip.decode(browser.gzip.encode(data)), data);
    },
  );
  test('corrupt compressed data is rejected', () {
    expect(() => browser.gzip.decode([1, 2, 3]), throwsA(anything));
  });
}
