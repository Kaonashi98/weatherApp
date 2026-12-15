part of 'weather_screen.dart';

WebNode _txt(String text, [String classes = '', String tag = 'span']) =>
    WebNode(tag, classes, text: text);
WebNode _box(
  String classes,
  List<WebNode> children, {
  String tag = 'div',
  String? key,
  Map<String, String> attrs = const {},
}) => WebNode(tag, classes, children: children, key: key, attrs: attrs);
WebNode _heading(String label) => _txt(label, 'wa-title', 'h2');
WebNode _action(
  String label,
  VoidCallback? tap, {
  String classes = 'pill',
  String? title,
  bool? selected,
  List<WebNode>? children,
  String? key,
}) => WebNode(
  'button',
  classes,
  key: key,
  tap: tap ?? () {},
  attrs: {
    'type': 'button',
    if (tap == null) 'disabled': '',
    if (title != null) ...{'aria-label': title, 'title': title},
    if (selected != null) 'aria-pressed': selected.toString(),
  },
  children: children ?? [_txt(label)],
);
WebNode _image(String path, int size, [String label = '']) => WebNode(
  'img',
  'weather-image',
  attrs: {
    'alt': label, 'width': '$size', 'height': '$size', 'decoding': 'async',
    // Only serve packaged weather assets, including for cached locations.
    'src':
        RegExp(r'^assets/weather_icons/(day|night)/[\w-]+\.png$').hasMatch(path)
        ? 'assets/$path'
        : 'icons/Icon-192.png',
  },
);
WebNode _link(String name, String url) => WebNode(
  'a',
  '',
  text: name,
  attrs: {'href': url, 'target': '_blank', 'rel': 'noopener noreferrer'},
);
WebNode _stat(String name, String value, [String? hint]) => _box('stat', [
  _txt(name, 'muted'),
  _txt(value, '', 'strong'),
  if (hint != null && hint.isNotEmpty) _txt(hint, 'muted', 'small'),
]);
WebNode _page(String name, String classes, List<WebNode> children) => _box(
  'wa-scroll $classes',
  children,
  attrs: {
    if (classes == 'weather') 'tabindex': '0',
    'role': classes == 'dialog-page' ? 'dialog' : 'region',
    if (classes == 'dialog-page') 'aria-modal': 'true',
    'aria-label': name,
  },
);
WebNode _switch(
  String first,
  String second,
  bool showSecond,
  ValueChanged<bool> select,
) => _box('switcher', [
  _action(first, () => select(false), classes: '', selected: !showSecond),
  _action(second, () => select(true), classes: '', selected: showSecond),
]);

extension _BrowserWeather on _WeatherCardState {
  AppStrings get _s => context.strings;
  WeatherViewModel get _w => widget.weather;
  WebNode _refresh([String? label]) => _action(
    '↻  ${widget.isRefreshing ? _s.waiting : label ?? _s.refreshWeather}',
    widget.isRefreshing ? null : widget.onRefresh,
    classes: 'pill refresh',
  );

  Widget _browserWeather() {
    final w = _w, s = _s;
    final forecast = _hasForecast && _selectedView == _WeatherCardView.forecast;
    final favorites = widget.favorites;
    final index = favorites.indexWhere(
      (f) => w.savedLocation.stableKey == f.stableKey,
    );
    void open(int by) => widget.openCity(
      favorites[index < 0 ? 0 : (index + by) % favorites.length],
    );
    final header = _box('location', [
      _box('name', [_txt(s.location), _txt(w.locationLabel, '', 'h1')]),
      _action(
        '⌕  ${s.text("Cambia località", "Change location")}',
        widget.onBack,
        classes: 'change',
      ),
      _box('tools', [
        _action(
          widget.isFavorite ? '★' : '☆',
          widget.onToggleFavorite,
          classes: 'round favorite',
          selected: widget.isFavorite,
          title: widget.isFavorite ? s.removeFavorite : s.addFavorite,
        ),
        _action(
          '⌂',
          widget.onToggleStartupCity,
          classes: 'round',
          selected: widget.isStartupCity,
          title: widget.isStartupCity ? s.removeStartupCity : s.setStartupCity,
        ),
      ]),
      if (favorites.length >= 2 || favorites.length == 1 && index < 0)
        _box('favorites', [
          _action(
            '‹',
            widget.isRefreshing ? null : () => open(-1),
            classes: 'round',
            title: s.text('Preferita precedente', 'Previous favorite'),
          ),
          _txt(s.text('Le tue località preferite', 'Your favorite places')),
          _action(
            '›',
            widget.isRefreshing ? null : () => open(1),
            classes: 'round',
            title: s.text('Preferita successiva', 'Next favorite'),
          ),
        ]),
    ]);
    final before = [
      header,
      if (widget.isOffline || widget.cachedLoadFailure != null)
        _box(
          'notice',
          [
            _txt(widget.cachedLoadFailure ?? s.noConnectionNow, '', 'strong'),
            _txt(s.showingSavedData),
            _txt(
              _hasForecast
                  ? s.text(
                      'Previsioni salvate · potrebbero essere cambiate',
                      'Saved forecasts · conditions may have changed',
                    )
                  : widget.cachedLoadFailure == null
                  ? s.forecastsUnavailableOffline
                  : s.forecastsUnavailable,
            ),
            _txt(
              '${s.observedWeatherAt}: ${_formatFullTimestamp(context, w.updatedAt ?? widget.currentFetchedAt)}',
            ),
            _refresh(s.retry),
          ],
          attrs: {'role': 'status'},
        ),
      if (_hasForecast)
        _switch(
          s.now,
          s.forecasts,
          forecast,
          (next) => _selectView(
            next ? _WeatherCardView.forecast : _WeatherCardView.current,
          ),
        ),
    ];
    final after = [
      if (widget.isDataStale) _txt(s.dataMayBeOutdated, 'notice'),
      _box('credits', [
        _txt(s.modelData),
        _link('Open-Meteo', 'https://open-meteo.com/'),
        _link('CAMS', 'https://atmosphere.copernicus.eu/'),
      ]),
      _action(s.privacyAndSources, widget.onPrivacy, classes: 'privacy'),
    ];
    Widget page(WebNode content) => browserSurface(
      _page(w.locationLabel, 'weather', [
        _box('sheet', [...before, content, ...after], tag: 'main'),
      ]),
      disabled: widget.loading,
      restoreId: forecast ? 'forecast' : 'now',
    );
    // Keep the viewport and tab buttons mounted across view changes.
    // Clock ticks must not rebuild the hourly cards or the SVG chart.
    final forecastContent = forecast ? _browserForecast() : null;
    final brief = forecast ? null : _brief();
    final environment = forecast ? null : _environment();
    return ValueListenableBuilder<WeatherViewModel?>(
      valueListenable: widget.liveWeather,
      builder: (context, live, _) {
        if (forecastContent != null) return page(forecastContent);
        final c = live ?? w;
        return page(
          _box('stack', [
            _box('panel', [
              _box('bar', [_heading(s.now), _refresh()]),
              _box('current', [
                _box('condition', [
                  _box('degrees', [
                    _txt('${c.temperature}', '', 'strong'),
                    _txt(c.temperatureUnit),
                    _txt(c.description, 'description'),
                  ]),
                  _image(c.iconUrl, 82, c.description),
                ]),
                _box('measures', [
                  _stat(
                    s.feelsLike,
                    w.apparentTemperature == null
                        ? '—'
                        : '${w.apparentTemperature}${w.temperatureUnit}',
                  ),
                  _stat(s.humidity, '${w.humidity}%'),
                  _stat(
                    s.wind,
                    '${w.windSpeed} ${w.windSpeedUnit}',
                    w.windGust == null
                        ? null
                        : '${s.gusts}: ${w.windGust} ${w.windSpeedUnit}',
                  ),
                  _stat(s.visibility, formatVisibilityValue(w)),
                ]),
              ]),
              _txt(
                '${c.localDateTime}${c.timezoneLabel.isEmpty ? "" : " · ${c.timezoneLabel}"}',
                'muted time',
                'small',
              ),
              _txt(
                '${s.weatherUpdated}: ${w.updatedAtLabel}',
                'muted',
                'small',
              ),
            ]),
            if (brief != null) brief,
            _box('pair', [
              _box('panel sky-times', [
                _heading(s.astronomyTimeline),
                if (widget.isDataStale &&
                    w.updatedAt != null &&
                    !_isSameLocalDate(w.updatedAt!, w.localNow))
                  _txt(
                    s.text(
                      'Aggiorna il meteo per vedere gli orari di oggi.',
                      'Refresh the weather to see today’s times.',
                    ),
                    'notice',
                  )
                else ...[
                  _track(c.localNow, false),
                  _track(c.localNow, true),
                  _txt(s.estimatedTime, 'muted', 'small'),
                ],
              ]),
              if (environment != null) environment,
            ]),
          ], key: 'now'),
        );
      },
    );
  }

  WebNode? _brief() {
    final w = _w, s = _s;
    final groups = dayBriefHours(w),
        labels = [s.morning, s.afternoon, s.evening];
    WebNode period(int i) {
      final group = groups[i];
      if (group.isEmpty) return _stat(labels[i], '—', s.notAvailable);
      final h = prevailingForecast(group);
      final temps = group.map((h) => h.temperature);
      final low = temps.reduce(math.min), high = temps.reduce(math.max);
      return _box('period', [
        _txt(labels[i], 'accent'),
        _image(h.iconUrl, 38),
        _txt(
          low == high
              ? '$high${h.temperatureUnit}'
              : '$low° – $high${h.temperatureUnit}',
          '',
          'strong',
        ),
        _txt(h.description, '', 'small'),
      ]);
    }

    final hours = forecastWindow(w.hourlyForecast, 24);
    final chance = w.precipitationProbability, amount = w.precipitationAmount;
    final hasHours = w.todayHours.isNotEmpty || hours.isNotEmpty;
    if (!hasHours && chance == null && amount == null) return null;
    return _box('pair', [
      if (hasHours)
        _box('panel', [
          _heading(s.text('La tua giornata', 'Your day')),
          _box('thirds', [for (int i = 0; i < 3; i++) period(i)]),
        ]),
      if (hours.isNotEmpty || chance != null || amount != null)
        _box('panel rain', [
          _heading(s.precipitation),
          if (chance != null || amount != null) ...[
            _txt(s.text('Adesso', 'Now'), 'accent'),
            if (chance == 0 && amount == 0 && w.weatherCode < 51)
              _txt(s.text('Nessuna precipitazione', 'No precipitation'))
            else ...[
              if (chance != null)
                _txt('${s.text("Probabilità", "Chance")}  $chance%'),
              if (amount != null)
                _txt(
                  '${s.text("Quantità", "Amount")}  ${formatPrecipitation(amount, w.precipitationUnit, s)}',
                ),
            ],
          ],
          if (hours.isNotEmpty) _rainForecast(hours),
        ]),
    ]);
  }

  WebNode _rainForecast(List<HourlyForecast> hours) {
    final s = _s;
    final (:ranges, :probability, :peakTime, :total) = precipitationWindow(
      _w,
      hours,
      s,
    );
    String date(HourlyForecast h) =>
        '${MaterialLocalizations.of(context).formatShortDate(h.localDateTime)} ${h.timeLabel}';
    return _box('outlook', [
      _txt(
        hours.length == 24
            ? s.text('Prossime 24 ore', 'Next 24 hours')
            : s.text(
                'Previsione parziale · ${hours.length} ore disponibili',
                'Partial forecast · ${hours.length} hours available',
              ),
        'accent',
      ),
      if (probability == 0 && total == 0)
        _txt(
          s.text(
            'Nessuna precipitazione prevista',
            'No precipitation expected',
          ),
        )
      else ...[
        if (probability > 0) ...[
          _txt(
            ranges.isEmpty
                ? s.text('Precipitazioni possibili', 'Possible precipitation')
                : s.text('Precipitazioni probabili', 'Precipitation likely'),
            '',
            'strong',
          ),
          for (final range in ranges) _txt(range),
          _txt(
            '${s.text("Probabilità più alta", "Peak chance")}  $probability% $peakTime',
          ),
        ],
        if (total != null)
          _txt(
            total == 0
                ? s.text('Nessun accumulo previsto', 'No accumulation expected')
                : '${s.text("Totale previsto", "Forecast total")}  ${formatPrecipitation(total, _w.precipitationUnit, s)}',
          ),
      ],
      if (probability > 0) ...[
        _txt(
          s.text('Probabilità ora per ora', 'Hourly chance'),
          'accent',
          'small',
        ),
        _box('rain-bars', [
          for (final h in hours)
            WebNode(
              'span',
              '',
              attrs: {
                'title': '${date(h)} · ${h.precipitationProbability}%',
                'style':
                    'height:${2 + 34 * h.precipitationProbability / 100}px',
              },
            ),
        ]),
        _box('bar', [
          _txt(date(hours.first), '', 'small'),
          if (hours.length > 1) _txt(date(hours.last), '', 'small'),
        ]),
      ],
    ]);
  }

  WebNode _track(DateTime now, bool moon) {
    final s = _s, w = _w;
    final start = moon ? w.moonRise : w.sunRise,
        end = moon ? w.moonSet : w.sunSet,
        mid = moon ? w.moonHigh : w.solarNoon;
    final position = _skyProgress(start, end, now);
    return _box('track ${moon ? 'moon' : 'sun'}', [
      _txt(moon ? s.moon : s.sun, '', 'strong'),
      _box('line', [
        if (position != null)
          WebNode('span', '', attrs: {'style': 'left:${position * 100}%'}),
      ]),
      _box('thirds', [
        _stat(
          '↑  ${moon ? s.moonrise : s.sunrise}',
          _eventTime(start, moon ? w.moonRiseLabel : w.sunRiseLabel),
        ),
        _stat(
          '${moon ? "☾" : "☀"}  ${moon ? s.moonHighLabel : s.solarNoonLabel}',
          _civilDateTime(mid) == null
              ? s.notAvailable
              : '≈ ${_eventTime(mid, s.notAvailable)}',
        ),
        _stat(
          '↓  ${moon ? s.moonset : s.sunset}',
          _eventTime(end, moon ? w.moonSetLabel : w.sunSetLabel),
        ),
      ]),
    ]);
  }

  WebNode? _environment() {
    final s = _s, summary = _w.airQuality;
    if (summary == null && widget.airQualityStatus == null) return null;
    final status = switch (widget.airQualityStatus) {
      AirQualityStatus.loading => s.environmentalLoading,
      AirQualityStatus.timedOut => s.environmentalTimeout,
      AirQualityStatus.failed => s.environmentalError,
      _ => s.environmentalUnavailable,
    };
    return _box('panel environment', [
      _heading(s.environmentalData),
      if (summary == null)
        _txt(status)
      else ...[
        _txt(s.environmentalDataIntro, 'muted'),
        for (final (label, info, open) in [
          (s.airQuality, _airLabel(context, summary), _showAirQualityDetails),
          (s.pollen, _pollenLabel(context, summary), _showPollenDetails),
        ])
          _action(
            '',
            () => open(context, summary),
            classes: 'entry',
            children: [
              _box('labels', [
                _txt(label, '', 'strong'),
                _txt(info, 'muted', 'small'),
              ]),
              _txt('›'),
            ],
          ),
      ],
    ]);
  }
}
