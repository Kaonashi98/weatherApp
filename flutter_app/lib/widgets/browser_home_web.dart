import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import '../models/weather_models.dart';
import 'browser_home.dart';
import 'browser_view_web.dart';
import 'city_landmark.dart';

Widget browserHome(BrowserHome data) => _BrowserHome(data);

class _BrowserHome extends StatefulWidget {
  const _BrowserHome(this.data);
  final BrowserHome data;

  @override
  State<_BrowserHome> createState() => _BrowserHomeState();
}

class _BrowserHomeState extends State<_BrowserHome> {
  BrowserHome get data => widget.data;
  final _root = web.HTMLDivElement()..className = 'wa-home';
  final _input = web.HTMLInputElement();
  final _results = web.HTMLDivElement()..className = 'wa-results';
  final _notice = web.HTMLDivElement()
    ..className = 'wa-error'
    ..setAttribute('role', 'alert');
  final _saved = web.HTMLDivElement();
  final _cities = web.HTMLDivElement()
    ..className = 'wa-grid wa-places'
    ..id = 'wa-places';
  late web.HTMLButtonElement _toggle;
  late web.HTMLButtonElement _clear;
  bool _active = false;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    _root
      ..tabIndex = 0
      ..setAttribute('role', 'region');
    isolateBrowserEvents(_root);
    _input
      ..type = 'search'
      ..autocomplete = 'off'
      ..setAttribute('enterkeyhint', 'search')
      ..setAttribute('aria-controls', 'wa-results');
    _input.onInput.listen((_) {
      _dismissed = false;
      data.onChange(_input.value);
    });
    _input.onKeyDown.listen((e) {
      if (e.isComposing) return;
      if (e.key == 'ArrowDown' && !_results.hasAttribute('hidden')) {
        final first =
            _results.querySelector('button') as web.HTMLButtonElement?;
        if (first != null) {
          e.preventDefault();
          first.focus();
        }
      } else if (e.key == 'Escape' && !_results.hasAttribute('hidden')) {
        e.preventDefault();
        _dismissed = true;
        _results.setAttribute('hidden', '');
      }
    });
    _input.onClick.listen((_) {
      if (_dismissed) {
        _dismissed = false;
        _updateResults();
      }
    });
    _results
      ..id = 'wa-results'
      ..setAttribute('aria-live', 'polite');
    _results.onKeyDown.listen((e) {
      final item = e.target as web.HTMLElement;
      if (e.key == 'Escape') {
        _dismissed = true;
        _results.setAttribute('hidden', '');
        _input.focus();
      } else if (e.key == 'ArrowUp' || e.key == 'ArrowDown') {
        e.preventDefault();
        final next = e.key == 'ArrowUp'
            ? item.previousElementSibling
            : item.nextElementSibling;
        if (next != null) {
          (next as web.HTMLElement).focus();
        } else if (e.key == 'ArrowUp') {
          _input.focus();
        }
      }
    });
    _buildPage();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _active = ModalRoute.isCurrentOf(context) ?? true;
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 3.0);
    _root.style.setProperty('--wa-scale', scale.toString());
    _updateInteraction();
  }

  @override
  void didUpdateWidget(_BrowserHome oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.data;
    if (old.strings.languageCode != data.strings.languageCode) {
      _buildPage();
    } else {
      if (old.recent != data.recent || old.favorites != data.favorites) {
        _updateSaved();
      }
      if (old.expanded != data.expanded) _updateCities();
      if (old.searching != data.searching ||
          old.suggestions != data.suggestions) {
        _updateResults();
      }
      if (_input.value != data.query) _input.value = data.query;
      _clear.toggleAttribute('hidden', data.query.isEmpty);
      if (old.error != data.error) _updateNotice();
    }
    _updateInteraction();
  }

  void _updateInteraction() {
    _root.inert = !_active || data.loading;
    if (_root.inert) _input.blur();
  }

  void _updateNotice() {
    _notice.textContent = data.error;
    _notice.toggleAttribute('hidden', data.error.isEmpty);
    if (data.error.isNotEmpty) _root.scrollTop = 0;
  }

  web.HTMLElement _el(String tag, String classes, [String text = '']) =>
      (web.document.createElement(tag) as web.HTMLElement)
        ..className = classes
        ..textContent = text;

  web.HTMLButtonElement _button(
    String classes,
    String label,
    VoidCallback action, {
    String? icon,
    bool iconOnly = false,
  }) {
    final button = web.HTMLButtonElement()
      ..type = 'button'
      ..className = classes;
    if (icon != null) button.append(_icon(icon));
    if (iconOnly) {
      button.title = label;
      button.setAttribute('aria-label', label);
    } else if (label.isNotEmpty) {
      button.append(_el('span', '', label));
    }
    button.onClick.listen((_) {
      if (mounted && _active && !data.loading) action();
    });
    return button;
  }

  void _buildPage() {
    final s = data.strings;
    final title = s.text('Meteo e previsioni', 'Weather and forecasts');
    _root
      ..textContent = ''
      ..lang = s.languageCode
      ..setAttribute('aria-label', title);
    final card = _el('main', 'wa-card')..append(_el('h1', '', title));
    final form = web.HTMLFormElement()
      ..className = 'wa-search'
      ..setAttribute('role', 'search');
    _input
      ..placeholder = s.text('Cerca una città', 'Search for a city')
      ..value = data.query
      ..setAttribute('aria-label', s.city);
    _clear = _button(
      'wa-icon',
      s.clearText,
      () {
        _input.value = '';
        data.onChange('');
        _input.focus();
      },
      icon: 'clear',
      iconOnly: true,
    )..toggleAttribute('hidden', data.query.isEmpty);
    final field = _el('div', 'wa-input')
      ..append(_icon('search'))
      ..append(_input)
      ..append(_clear);
    form
      ..append(field)
      ..append(
        web.HTMLButtonElement()
          ..className = 'wa-submit'
          ..type = 'submit'
          ..textContent = s.searchButton,
      );
    form.onSubmit.listen((e) {
      e.preventDefault();
      if (mounted && _active && !data.loading) data.onSearch();
    });
    _toggle = _button('wa-more', '', () {
      data.onExpand(!data.expanded);
    })..setAttribute('aria-controls', 'wa-places');
    card
      ..append(form)
      ..append(_results)
      ..append(
        _button(
          'wa-location',
          s.currentLocation,
          () => data.onLocation(),
          icon: 'location',
        ),
      )
      ..append(_notice)
      ..append(_el('div', 'wa-line'))
      ..append(_saved)
      ..append(_heading('world', s.suggestedCities))
      ..append(_cities)
      ..append(_toggle);
    _root
      ..append(card)
      ..append(
        _button(
          'wa-privacy',
          s.privacyAndSources,
          () => data.onPrivacy(),
          icon: 'privacy',
        ),
      );
    _updateResults();
    _updateNotice();
    _updateSaved();
    _cities.textContent = '';
    _updateCities();
  }

  web.HTMLElement _heading(String icon, String title) =>
      _el('div', 'wa-heading')
        ..append(_icon(icon))
        ..append(_el('h2', '', title));

  web.HTMLElement _label(String name, String detail) {
    final text = _el('span', 'wa-name')..append(_el('strong', '', name));
    if (detail.isNotEmpty) text.append(_el('small', '', detail));
    return text;
  }

  void _updateResults() {
    _results.textContent = '';
    _results.toggleAttribute(
      'hidden',
      _dismissed || (!data.searching && data.suggestions.isEmpty),
    );
    if (_results.hasAttribute('hidden')) return;
    if (data.searching) {
      _results.textContent = data.strings.searchingLocations;
    } else {
      for (final city in data.suggestions) {
        _results.append(
          _button('wa-result', '', () => data.onSelect(city), icon: 'pin')
            ..append(
              _label(
                city.name,
                city.label.startsWith('${city.name}, ')
                    ? city.label.substring(city.name.length + 2)
                    : city.country,
              ),
            ),
        );
      }
    }
  }

  void _updateSaved() {
    final s = data.strings;
    _saved.textContent = '';
    void section(List<SavedLocation> places, bool favorites) {
      if (places.isEmpty) return;
      final heading = _heading(
        favorites ? 'star' : 'recent',
        favorites ? s.favorites : s.recent,
      );
      if (favorites) {
        heading
          ..append(
            _button(
              'wa-icon',
              s.openFavoritesOverview,
              () => data.onCompare(),
              icon: 'compare',
              iconOnly: true,
            ),
          )
          ..append(
            _button(
              'wa-icon',
              s.reorderFavorites,
              () => data.onReorder(),
              icon: 'reorder',
              iconOnly: true,
            ),
          );
      } else {
        heading
          ..append(
            _button(
              'wa-icon',
              s.manageRecentCities,
              () => data.onManage(),
              icon: 'edit',
              iconOnly: true,
            ),
          )
          ..append(
            _button(
              'wa-icon wa-delete',
              s.clear,
              () => data.onClear(),
              icon: 'trash',
              iconOnly: true,
            ),
          );
      }
      final grid = _el('div', 'wa-grid wa-saved');
      grid.style.setProperty('--wa-count', places.length.toString());
      for (final place in places) {
        final parts = place.label.split(', ');
        grid.append(
          _button(
            favorites ? 'wa-favorite' : 'wa-recent',
            '',
            () => data.onSaved(place),
            icon: favorites ? 'star' : 'pin',
          )..append(_label(parts.first, parts.skip(1).join(', '))),
        );
      }
      _saved
        ..append(heading)
        ..append(grid);
    }

    section(data.recent, false);
    section(data.favorites, true);
  }

  void _updateCities() {
    final s = data.strings;
    final cities = s.quickCities;
    final count = data.expanded ? cities.length : cities.take(6).length;
    // Keep the first six nodes and their focus when changing the list length.
    while (_cities.childElementCount > count) {
      _cities.lastElementChild!.remove();
    }
    for (int i = _cities.childElementCount; i < count; i++) {
      final city = cities[i];
      final art = CityLandmarkTile.illustration(city, s);
      final tile = _button('wa-city', '', () => data.onCity(city))
        ..append(_label(city, art.country))
        ..append(_icon(art.outline, landmark: true));
      tile.style.setProperty('--wa-accent', art.color);
      _cities.append(tile);
    }
    _toggle
      ..toggleAttribute('hidden', cities.length <= 6)
      ..textContent = ''
      ..setAttribute('aria-expanded', data.expanded.toString())
      ..append(_icon('chevron'))
      ..append(
        _el(
          'span',
          '',
          data.expanded
              ? s.text('Mostra meno', 'Show less')
              : s.text('Tutte le città', 'All cities'),
        ),
      );
  }

  static const _icons = {
    'search': 'M17 10a7 7 0 1 1-14 0a7 7 0 1 1 14 0M15 15l6 6',
    'clear': 'M6 6l12 12M6 18L18 6',
    'location':
        'M20 12a8 8 0 1 1-16 0a8 8 0 1 1 16 0M12 1v3m0 16v3M1 12h3m16 0h3M15 12a3 3 0 1 1-6 0a3 3 0 1 1 6 0',
    'recent': 'M3 11a9 9 0 1 1 2 7M3 6v6h6M12 7v5l3 2',
    'edit': 'M5 15 16 4l4 4L9 19l-5 1zM14 6l4 4',
    'trash': 'M4 6h16M9 3h6M6 6l1 14h10l1-14M10 10v6m4-6v6',
    'world':
        'M22 12a10 10 0 1 1-20 0a10 10 0 1 1 20 0M2 12h20M12 2c-7 6-7 14 0 20 7-6 7-14 0-20Z',
    'pin':
        'M20 10c0 5-8 12-8 12S4 15 4 10a8 8 0 1 1 16 0ZM15 10a3 3 0 1 1-6 0a3 3 0 1 1 6 0',
    'star': 'M12 2l3 6.5 7 1-5 5 1 7-6-3.5-6 3.5 1-7-5-5 7-1Z',
    'compare': 'M2 8h19l-5-5M22 16H3l5 5',
    'reorder': 'M8 3v17m-5-12 5-5 5 5M16 21V4m-5 12 5 5 5-5',
    'chevron': 'M6 9l6 6 6-6',
    'privacy': 'M12 2 3 6v6q0 6 9 10 9-4 9-10V6ZM12 11v5m0-9v.5',
  };

  web.Element _icon(String key, {bool landmark = false}) {
    web.Element svg(String name) =>
        web.document.createElementNS('http://www.w3.org/2000/svg', name);
    final image = svg('svg')
      ..setAttribute('viewBox', landmark ? '0 0 78 60' : '0 0 24 24')
      ..setAttribute('aria-hidden', 'true')
      ..setAttribute('fill', 'none')
      ..setAttribute('stroke', 'currentColor')
      ..setAttribute('stroke-width', landmark ? '1.65' : '2')
      ..setAttribute('stroke-linecap', 'round')
      ..setAttribute('stroke-linejoin', 'round');
    if (landmark) {
      image.append(
        svg('circle')
          ..setAttribute('cx', '38')
          ..setAttribute('cy', '30')
          ..setAttribute('r', '24')
          ..setAttribute('fill', 'currentColor')
          ..setAttribute('opacity', '.13')
          ..setAttribute('stroke', 'none'),
      );
    }
    image.append(svg('path')..setAttribute('d', landmark ? key : _icons[key]!));
    return image;
  }

  @override
  Widget build(BuildContext context) => browserView(_root);
}
