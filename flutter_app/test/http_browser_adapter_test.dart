import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_app_flutter/services/http_browser.dart' as browser;

void main() {
  test(
    'browser transport forwards JSON headers but lets browser own User-Agent',
    () async {
      final client = browser.HttpClient(
        client: MockClient((request) async {
          expect(request.headers['accept'], 'application/json');
          expect(request.headers.containsKey('user-agent'), isFalse);
          return http.Response(
            '{"temperature":21}',
            200,
            headers: {'date': 'Mon, 26 Oct 2026 12:00:00 GMT'},
          );
        }),
      );
      addTearDown(client.close);
      final request = await client.getUrl(
        Uri.parse('https://example.test/weather'),
      );
      request.headers.set(browser.HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(browser.HttpHeaders.userAgentHeader, 'Android only');
      final response = await request.close();
      expect(response.statusCode, 200);
      expect(jsonDecode(await response.transform(utf8.decoder).join()), {
        'temperature': 21,
      });
      expect(
        browser.HttpDate.parse(response.headers.value('date')!),
        DateTime.utc(2026, 10, 26, 12),
      );
    },
  );

  test(
    'missing CORS date uses UTC browser clock without rejecting valid weather',
    () {
      final before = DateTime.now().toUtc().subtract(
        const Duration(seconds: 2),
      );
      final parsed = browser.HttpDate.parse(
        browser.HttpHeaders({}).value('date')!,
      );
      expect(parsed.isAfter(before), isTrue);
      expect(
        parsed.isBefore(DateTime.now().toUtc().add(const Duration(seconds: 2))),
        isTrue,
      );
    },
  );

  test(
    'network errors remain distinguishable from HTTP status failures',
    () async {
      final failed = browser.HttpClient(
        client: MockClient((_) async => throw http.ClientException('offline')),
      );
      addTearDown(failed.close);
      final request = await failed.getUrl(
        Uri.parse('https://example.test/weather'),
      );
      await expectLater(
        request.close(),
        throwsA(isA<browser.SocketException>()),
      );
      final rejected = browser.HttpClient(
        client: MockClient((_) async => http.Response('busy', 429)),
      );
      addTearDown(rejected.close);
      final retry = await rejected.getUrl(
        Uri.parse('https://example.test/weather'),
      );
      expect((await retry.close()).statusCode, 429);
    },
  );

  test('headers timeout is bounded and abort is safe to repeat', () async {
    final client = browser.HttpClient(
      client: MockClient((_) => Completer<http.Response>().future),
    );
    addTearDown(client.close);
    client.connectionTimeout = const Duration(milliseconds: 20);
    final request = await client.getUrl(
      Uri.parse('https://example.test/weather'),
    );
    await expectLater(request.close(), throwsA(isA<TimeoutException>()));
    expect(() {
      request.abort();
      request.abort();
    }, returnsNormally);
  });
}
