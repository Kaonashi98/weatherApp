import 'dart:convert';
import 'dart:io';

Future<List<int>> compressForecast(String json) async =>
    gzip.encode(utf8.encode(json));
