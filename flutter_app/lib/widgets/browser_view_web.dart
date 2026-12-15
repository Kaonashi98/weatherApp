import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// Keep gestures inside the platform view. The browser applies the scroll
/// deltas and inertia. No Dart callback observes or animates scroll offsets.
void isolateBrowserEvents(web.HTMLElement root) {
  for (final name in [
    'wheel',
    'pointerdown',
    'pointermove',
    'pointerup',
    'pointercancel',
    'keydown',
    'keyup',
  ]) {
    root.addEventListener(
      name,
      ((web.Event e) => e.stopPropagation()).toJS,
      web.AddEventListenerOptions(passive: true),
    );
  }
}

Widget browserView(web.HTMLElement root) => HtmlElementView.fromTagName(
  tagName: 'div',
  onElementCreated: (element) {
    final host = element as web.HTMLDivElement;
    host.style.cssText = 'height:100%;width:100%;overflow:hidden;';
    host.append(root);
    // Flutter hides the wrapper until semantics are enabled. These native
    // controls have their own semantics, including keyboard focus.
    final wrapper = host.parentElement;
    if (wrapper != null && wrapper.localName == 'flt-platform-view') {
      wrapper.removeAttribute('aria-hidden');
    }
  },
);
