import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import 'browser_surface.dart';
import 'browser_view_web.dart';

Widget surface(WebNode page, {required bool disabled, String? restoreId}) =>
    _Surface(page, disabled, restoreId);

class _Surface extends StatefulWidget {
  const _Surface(this.page, this.disabled, this.restoreId);
  final WebNode page;
  final bool disabled;
  final String? restoreId;
  @override
  State<_Surface> createState() => _SurfaceState();
}

class _SurfaceState extends State<_Surface> {
  late final _Element tree;
  bool active = true;
  double? offset;

  @override
  void initState() {
    super.initState();
    tree = _Element(widget.page);
    isolateBrowserEvents(tree.root);
    tree.root.onKeyDown.listen((event) {
      if (!mounted ||
          !active ||
          event.key != 'Escape' ||
          event.defaultPrevented ||
          event.target.isA<web.HTMLSelectElement>()) {
        return;
      }
      Navigator.of(context).maybePop();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ModalRoute.isCurrentOf(context) ?? true;
    final root = tree.root;
    root.style.setProperty(
      '--wa-scale',
      MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 3.0).toString(),
    );
    root.lang = Localizations.localeOf(context).languageCode;
    if (active && !current) {
      offset = root.scrollTop;
    } else if (!active && current && offset != null) {
      final saved = offset!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && active && root.scrollTop == 0) root.scrollTop = saved;
      });
    }
    active = current;
    root.inert = !active || widget.disabled;
  }

  @override
  void didUpdateWidget(_Surface previous) {
    super.didUpdateWidget(previous);
    tree.update(widget.page);
    tree.root.inert = !active || widget.disabled;
    if (widget.restoreId != previous.restoreId) {
      tree.root.scrollTop = 0;
      offset = null;
    }
  }

  @override
  Widget build(BuildContext context) => browserView(tree.root);
}

/// Patch existing elements in place so live readings, chart selections and
/// asynchronous updates never remount a scrolling panel or drop focus.
class _Element {
  _Element(WebNode initial)
    : model = initial,
      element = initial.tag == 'svg' || initial.tag == 'line'
          ? web.document.createElementNS(
              'http://www.w3.org/2000/svg',
              initial.tag,
            )
          : web.document.createElement(initial.tag) {
    if (initial.tap != null)
      element.onClick.listen((_) {
        model.tap?.call();
      });
    if (initial.input != null) {
      element.onInput.listen((_) {
        final field = element;
        model.input?.call(
          field.isA<web.HTMLSelectElement>()
              ? (field as web.HTMLSelectElement).value
              : (field as web.HTMLInputElement).value,
        );
      });
    }
    if (initial.move != null) _enableReorder();
    _render(initial, null);
  }
  final web.Element element;
  web.HTMLElement get root => element as web.HTMLElement;
  WebNode model;
  final children = <_Element>[];

  bool matches(WebNode other) =>
      model.tag == other.tag &&
      model.key == other.key &&
      (model.tap == null) == (other.tap == null) &&
      (model.input == null) == (other.input == null) &&
      (model.move == null) == (other.move == null);

  void update(WebNode next) {
    if (identical(next, model)) return;
    final old = model;
    model = next;
    _render(next, old);
  }

  void _render(WebNode next, WebNode? old) {
    if (next.classes != old?.classes)
      element.setAttribute('class', next.classes);
    if (old != null) {
      for (final name in old.attrs.keys) {
        if (!next.attrs.containsKey(name)) element.removeAttribute(name);
      }
    }
    for (final entry in next.attrs.entries) {
      if (old?.attrs[entry.key] != entry.value)
        element.setAttribute(entry.key, entry.value);
    }
    if (next.text != (old?.text ?? '')) {
      element.textContent = next.text;
      children.clear();
    }
    while (children.length > next.children.length) {
      children.removeLast().element.remove();
    }
    for (final (i, node) in next.children.indexed) {
      if (i == children.length) {
        final child = _Element(node);
        children.add(child);
        element.append(child.element);
      } else if (!children[i].matches(node)) {
        final child = _Element(node);
        children[i].element.replaceWith(child.element);
        children[i] = child;
      } else {
        children[i].update(node);
      }
    }
    if (next.input != null) {
      final value = next.attrs['value']!;
      if (next.tag == 'select') {
        final select = element as web.HTMLSelectElement;
        if (select.value != value) select.value = value;
      } else {
        final slider = element as web.HTMLInputElement;
        if (slider.value != value) slider.value = value;
      }
    }
  }

  // Only the handle captures a drag. A swipe elsewhere stays a native pan.
  void _enableReorder() {
    int? pointer;
    double start = 0;
    element.addEventListener(
      'pointerdown',
      ((web.PointerEvent e) {
        if (!e.isPrimary || e.button != 0) return;
        pointer = e.pointerId;
        start = e.clientY.toDouble();
        element.setPointerCapture(e.pointerId);
      }).toJS,
    );
    element.addEventListener(
      'pointermove',
      ((web.PointerEvent e) {
        if (e.pointerId == pointer) {
          (element.parentElement! as web.HTMLElement).style.transform =
              'translateY(${e.clientY - start}px)';
          (element.parentElement! as web.HTMLElement).style.zIndex = '1';
        }
      }).toJS,
    );
    void end(web.PointerEvent e) {
      if (pointer != e.pointerId) return;
      pointer = null;
      final row = element.parentElement! as web.HTMLElement;
      row.style.removeProperty('transform');
      row.style.removeProperty('z-index');
      if (e.type != 'pointerup') return;
      final rows = row.parentElement!.children;
      int target = 0;
      for (int i = 0; i < rows.length; i++) {
        final bounds = rows.item(i)!.getBoundingClientRect();
        if (e.clientY >= bounds.top) target = i;
      }
      if ((e.clientY - start).abs() > 6) model.move?.call(target);
    }

    element.addEventListener('pointerup', end.toJS);
    element.addEventListener('pointercancel', end.toJS);
  }
}
