import 'package:archive/archive.dart';

// Keep the same persisted gzip format on Android and in every browser.
const gzip = BrowserGzipCodec();

class BrowserGzipCodec {
  const BrowserGzipCodec();
  List<int> encode(List<int> input) => const GZipEncoder().encode(input);
  List<int> decode(List<int> input) => const GZipDecoder().decodeBytes(input);
}
