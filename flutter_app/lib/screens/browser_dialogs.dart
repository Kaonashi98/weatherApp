part of 'weather_screen.dart';

Widget _browserDialog(
  BuildContext context,
  String title,
  List<WebNode> content, {
  List<WebNode>? actions,
  double width = 620,
  double maxHeight = 760,
}) {
  final s = context.strings;
  void close() => Navigator.of(context).pop();
  return Dialog(
    clipBehavior: Clip.antiAlias,
    insetPadding: const EdgeInsets.all(14),
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width, maxHeight: maxHeight),
      child: browserSurface(
        _page(title, 'dialog-page', [
          _box('dialog-head', [
            _txt(title, '', 'h1'),
            _action('×', close, classes: 'round', title: s.close),
          ], tag: 'header'),
          _box('dialog-body', content, attrs: const {'tabindex': '0'}),
          if (actions != null)
            _box('dialog-actions', [
              _action(s.cancel, close),
              ...actions,
            ], tag: 'footer'),
        ]),
      ),
    ),
  );
}

Widget _browserPrivacy(BuildContext context) {
  final s = context.strings;
  return _browserDialog(context, s.privacySourcesLicenses, [
    _heading(s.developerAndContacts),
    _txt(s.developerAndContactsBody, '', 'p'),
    _heading(s.processedData),
    _txt(s.processedDataBody, '', 'p'),
    _heading(s.sourcesAndLicenses),
    _txt(s.sourcesAndLicensesBody, '', 'p'),
    _box('links', [
      _link(s.privacyPolicy, Uri.base.resolve('/privacy.html').toString()),
      _link('Open-Meteo', 'https://open-meteo.com/en/terms'),
      _link('GeoNames', 'https://www.geonames.org/'),
      _link('Copernicus CAMS', 'https://atmosphere.copernicus.eu/'),
      _link('Unicode CLDR', 'https://www.unicode.org/license.txt'),
    ]),
    _txt(s.weatherDisclaimer, '', 'strong'),
  ], width: 680);
}

void _meanInfo(BuildContext context) {
  final s = context.strings;
  showDialog<void>(
    context: context,
    builder: (ctx) => _browserDialog(
      ctx,
      s.dailyMeanTemperature,
      [
        _txt(s.dailyMeanTemperatureInfo, '', 'p'),
        _action(s.close, () => Navigator.of(ctx).pop()),
      ],
      width: 510,
      maxHeight: 300,
    ),
  );
}

Widget _browserEnvironment(
  BuildContext context,
  _EnvironmentalDetailsDialog dialog,
) {
  return _browserDialog(context, dialog.title, [
    _txt(dialog.intro, '', 'p'),
    if (dialog.updatedAtLabel.isNotEmpty)
      _txt(
        context.strings.environmentalUpdatedAt(dialog.updatedAtLabel),
        'muted',
      ),
    if (dialog.metrics.isEmpty) _txt(dialog.emptyMessage, 'entry'),
    for (final metric in dialog.metrics)
      _box('entry', [
        _box('labels', [
          _box('bar', [
            _txt(metric.label, '', 'strong'),
            _txt(metric.value, 'accent', 'strong'),
            if (metric.status != null)
              WebNode(
                'strong',
                '',
                text: metric.status!.label,
                attrs: {
                  'style':
                      'color:#${metric.status!.color.toARGB32().toRadixString(16).substring(2)}',
                },
              ),
          ]),
          _txt(metric.explanation, 'muted'),
        ]),
      ]),
    _txt(dialog.footer, 'muted', 'p'),
  ]);
}

Widget _browserSettings(
  BuildContext context,
  _WebPreferences initial,
  _WebPreferences draft,
  bool italian,
  ValueChanged<AppLanguageMode> language,
  ValueChanged<WeatherUnitSystem> unit,
) {
  final s = context.strings;
  WebNode choice(
    String label,
    String? info,
    bool selected,
    VoidCallback onSelect,
  ) => _action(
    '',
    onSelect,
    selected: selected,
    classes: 'entry',
    children: [
      _box('labels', [
        _txt(label, '', 'strong'),
        if (info != null) _txt(info, 'muted', 'small'),
      ]),
      _txt(selected ? '◉' : '○', 'accent'),
    ],
  );
  return _browserDialog(
    context,
    s.settings,
    [
      _heading(s.language),
      choice(
        'Browser',
        '${s.text("Automatico", "Automatic")} · ${italian ? "IT" : "EN"}',
        draft.language == AppLanguageMode.system,
        () => language(AppLanguageMode.system),
      ),
      choice(
        s.italian,
        null,
        draft.language == AppLanguageMode.italian,
        () => language(AppLanguageMode.italian),
      ),
      choice(
        s.english,
        null,
        draft.language == AppLanguageMode.english,
        () => language(AppLanguageMode.english),
      ),
      _heading(s.measurementUnits),
      choice(
        s.metricUnits,
        s.metricUnitsDescription,
        draft.units == WeatherUnitSystem.metric,
        () => unit(WeatherUnitSystem.metric),
      ),
      choice(
        s.imperialUnits,
        s.imperialUnitsDescription,
        draft.units == WeatherUnitSystem.imperial,
        () => unit(WeatherUnitSystem.imperial),
      ),
      _txt(
        s.text(
          'Le preferenze restano salvate in questo browser.',
          'Preferences are saved in this browser.',
        ),
        'muted',
      ),
    ],
    width: 580,
    maxHeight: 660,
    actions: [
      _action(
        s.text('Applica', 'Apply'),
        draft == initial ? null : () => Navigator.of(context).pop(draft),
        classes: 'pill primary',
      ),
    ],
  );
}

Widget _browserCompare(
  BuildContext context,
  List<SavedLocation> places,
  Future<List<WeatherViewModel?>> summaries,
  ValueChanged<SavedLocation> open,
) {
  final s = context.strings;
  return FutureBuilder<List<WeatherViewModel?>>(
    future: summaries,
    builder: (ctx, result) {
      final list = result.data;
      return _browserDialog(ctx, s.favoritesOverview, [
        if (list == null)
          _txt(s.waiting)
        else
          for (final (i, w) in list.indexed)
            _action(
              '',
              w == null
                  ? null
                  : () {
                      Navigator.of(ctx).pop();
                      open(places[i]);
                    },
              classes: 'entry',
              children: [
                if (w != null) _image(w.iconUrl, 42),
                _box('labels', [
                  _txt(places[i].label, '', 'strong'),
                  _txt(
                    w == null
                        ? s.notAvailable
                        : '${w.description}${w.precipitationProbability == null ? '' : ' · ${w.precipitationProbability}%'}',
                    'muted',
                  ),
                ]),
                if (w != null)
                  _txt('${w.temperature}${w.temperatureUnit}', '', 'strong'),
              ],
            ),
      ], width: 540);
    },
  );
}

Widget _browserOrder(
  BuildContext context,
  List<SavedLocation> ordered,
  bool favorites,
) {
  final s = context.strings;
  return StatefulBuilder(
    builder: (ctx, update) {
      void move(int i, int to) {
        if (i != to && to >= 0 && to < ordered.length)
          update(() => ordered.insert(to, ordered.removeAt(i)));
      }

      return _browserDialog(
        ctx,
        favorites ? s.reorderFavorites : s.manageRecentCities,
        [
          _box('order', [
            for (final (i, place) in ordered.indexed)
              _box('entry', [
                WebNode(
                  'span',
                  'handle',
                  text: '☰',
                  attrs: {'title': s.dragToReorder},
                  move: (to) => move(i, to),
                ),
                _txt(place.label, 'place'),
                _box('tools', [
                  _action(
                    '↑',
                    i == 0 ? null : () => move(i, i - 1),
                    classes: 'round',
                    title: '${s.text("Sposta su", "Move up")} ${place.name}',
                  ),
                  _action(
                    '↓',
                    i + 1 == ordered.length ? null : () => move(i, i + 1),
                    classes: 'round',
                    title: '${s.text("Sposta giù", "Move down")} ${place.name}',
                  ),
                  if (!favorites)
                    _action(
                      '×',
                      () => update(() => ordered.removeAt(i)),
                      classes: 'round remove',
                      title: '${s.removeRecentCity} ${place.name}',
                    ),
                ]),
              ]),
          ]),
        ],
        width: 540,
        maxHeight: math.min(760, 200 + ordered.length * 74.0),
        actions: [
          _action(
            s.saveOrder,
            () => Navigator.pop(ctx, List.of(ordered)),
            classes: 'pill primary',
          ),
        ],
      );
    },
  );
}
