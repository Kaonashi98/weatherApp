import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' as parser;

// Small browser adapter: all forecast validation and mapping remain shared
// with Android. Native tests still use dart:io through the conditional export.
class HttpClient {
  HttpClient({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  Duration? connectionTimeout;

  Future<HttpClientRequest> getUrl(Uri uri) async =>
      HttpClientRequest(_client, uri, connectionTimeout);

  void close({bool force = false}) => _client.close();
}

class HttpClientRequest {
  HttpClientRequest(this._client, this._uri, this._timeout);
  final http.Client _client;
  final Uri _uri;
  final Duration? _timeout;
  final HttpHeaders headers = HttpHeaders({});
  final Completer<void> _abort = Completer<void>();

  Future<HttpClientResponse> close() async {
    try {
      final request = http.AbortableRequest(
        'GET',
        _uri,
        abortTrigger: _abort.future,
      );
      request.headers.addAll(headers.values);
      final response = await _client
          .send(request)
          .timeout(
            _timeout ?? const Duration(seconds: 12),
            onTimeout: () {
              abort();
              throw TimeoutException('HTTP timeout');
            },
          );
      return HttpClientResponse(response);
    } on http.ClientException {
      throw const SocketException();
    }
  }

  void abort() {
    if (!_abort.isCompleted) _abort.complete();
  }
}

class HttpClientResponse extends StreamView<List<int>> {
  HttpClientResponse(http.StreamedResponse response)
    : statusCode = response.statusCode,
      headers = HttpHeaders(response.headers),
      super(response.stream);
  final int statusCode;
  final HttpHeaders headers;
}

class HttpHeaders {
  HttpHeaders(Map<String, String> source) : values = Map.of(source);
  static const acceptHeader = 'accept';
  static const userAgentHeader = 'user-agent';
  static const dateHeader = 'date';
  static const retryAfterHeader = 'retry-after';
  final Map<String, String> values;
  List<String>? operator [](String name) {
    final result = values[name.toLowerCase()];
    return result == null ? null : [result];
  }

  void set(String name, Object value) {
    // Browsers own User-Agent; sending it would introduce a CORS preflight.
    if (name != userAgentHeader) values[name.toLowerCase()] = '$value';
  }

  String? value(String name) {
    final result = values[name.toLowerCase()];
    // Date is not a CORS-safelisted response header. If the provider does not
    // expose it, use the browser UTC clock rather than rejecting valid weather.
    if (name == dateHeader && result == null) {
      return parser.formatHttpDate(DateTime.now().toUtc());
    }
    return result;
  }
}

class HttpDate {
  static DateTime parse(String value) {
    try {
      return parser.parseHttpDate(value);
    } on FormatException {
      throw const HttpException();
    }
  }
}

class SocketException implements Exception {
  const SocketException();
}

class HandshakeException implements Exception {
  const HandshakeException();
}

class HttpException implements Exception {
  const HttpException();
}
