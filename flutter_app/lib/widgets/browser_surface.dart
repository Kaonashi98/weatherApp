import 'package:flutter/widgets.dart';

import 'browser_surface_stub.dart'
    if (dart.library.js_interop) 'browser_surface_web.dart'
    as platform;

/// A small, immutable description of the text and controls inside one viewport.
/// No generated HTML. Weather and geocoder values are always plain text.
class WebNode {
  const WebNode(
    this.tag,
    this.classes, {
    this.text = '',
    this.children = const [],
    this.attrs = const {},
    this.tap,
    this.input,
    this.move,
    this.key,
  });
  final String tag, classes, text;
  final List<WebNode> children;
  final Map<String, String> attrs;
  final VoidCallback? tap;
  final ValueChanged<String>? input;
  final ValueChanged<int>? move;
  final String? key;
}

Widget browserSurface(
  WebNode page, {
  bool disabled = false,
  String? restoreId,
}) => platform.surface(page, disabled: disabled, restoreId: restoreId);
