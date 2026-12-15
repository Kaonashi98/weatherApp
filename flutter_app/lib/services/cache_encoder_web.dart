import 'dart:convert';
import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'cache_compression_browser.dart';

// Use the browser's streaming codec so Dart doesn't deflate a multi-day
// forecast synchronously on the same thread that draws the first frame.
Future<List<int>> compressForecast(String json) async {
  try {
    final compressor = web.CompressionStream('gzip');
    final stream = web.Response(json.toJS).body!.pipeThrough(
      web.ReadableWritablePair(
        readable: compressor.readable,
        writable: compressor.writable,
      ),
    );
    final bytes = await web.Response(stream).arrayBuffer().toDart;
    return bytes.toDart.asUint8List();
  } catch (_) {
    // Older engines can still write the same offline format.
    return gzip.encode(utf8.encode(json));
  }
}
