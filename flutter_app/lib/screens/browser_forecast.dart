part of 'weather_screen.dart';

extension _BrowserForecast on _WeatherCardState {
  WebNode _browserForecast() {
    final w = _w, s = _s;
    final means = [
      w.yesterdayMeanTemperature,
      w.todayMeanTemperature,
      w.tomorrowMeanTemperature,
    ];
    final labels = [s.yesterday, s.today, s.tomorrow];
    final available = w.hourlyForecast.length;
    final limit = available <= 24
        ? 24
        : available <= 48
        ? 48
        : 72;
    final horizon = math.min(_hours, limit);
    final hours = forecastWindow(w.hourlyForecast, horizon);
    final today = w.localNow;
    final date = DateTime.utc(today.year, today.month, today.day + 1);
    final tomorrow = w.dailyForecast
        .where((d) => d.date != null && _isSameLocalDate(d.date!, date))
        .firstOrNull;
    void details(DailyForecast d) => _showDailyForecastDetails(
      context,
      item: d,
      locationLabel: w.locationLabel,
    );
    return _box('stack', [
      if (means.any((m) => m != null))
        _box('panel', [
          _box('bar', [
            _heading(s.yesterdayTodayTomorrowComparison),
            _action(
              'ⓘ',
              () => _meanInfo(context),
              classes: 'info',
              title: s.openDailyMeanTemperatureInfo,
            ),
          ]),
          _box('thirds means', [
            for (int i = 0; i < 3; i++)
              _stat(
                labels[i],
                s.dailyMeanTemperatureValue(means[i], w.temperatureUnit),
                s.dailyMeanTemperature,
              ),
          ]),
        ]),
      _box('panel hours', [
        _box('bar', [
          _box('labels', [
            _heading(s.text('Prossime $horizon ore', 'Next $horizon hours')),
            _txt(
              hours.isNotEmpty && hours.length < horizon
                  ? s.text(
                      'Ora locale della città · Previsione parziale',
                      'City local time · Partial forecast',
                    )
                  : s.text('Ora locale della città', 'City local time'),
              'muted',
              'small',
            ),
          ]),
          _refresh(),
        ]),
        if (limit > 24)
          _box('filters', [
            for (final n in [24, 48, 72])
              if (n <= limit)
                _action('$n h', () => _changeHours(n), selected: n == horizon),
          ]),
        if (hours.isEmpty) ...[
          _txt(
            today.hour < 23
                ? s.hourlyForecastUnavailable
                : tomorrow != null
                ? s.todayForecastEnded
                : '${s.todayForecastEnded} ${s.tomorrowForecastUnavailable}',
          ),
          if (tomorrow != null)
            _action(s.viewTomorrow, () => details(tomorrow)),
        ] else ...[
          _box(
            'strip',
            [
              for (final (i, hour) in hours.indexed) ...[
                if (i != 0 &&
                    !DateUtils.isSameDay(
                      hour.localDateTime,
                      hours[i - 1].localDateTime,
                    ))
                  _txt(
                    MaterialLocalizations.of(
                      context,
                    ).formatShortDate(hour.localDateTime),
                    'day-break',
                  ),
                _box(
                  'hour-card ${hour.iconUrl.contains('/day/') ? 'light' : 'dark'}',
                  [
                    _box('bar', [
                      _txt(hour.timeLabel, '', 'strong'),
                      if (i == 0) _txt(s.nextHour, 'accent', 'small'),
                    ]),
                    _box('reading', [
                      _image(hour.iconUrl, 36),
                      _txt('${hour.temperature}°', '', 'strong'),
                    ]),
                    _txt(hour.description, '', 'small'),
                    _txt(
                      '${hour.precipitationProbability}%',
                      'chance',
                      'small',
                    ),
                  ],
                  attrs: {
                    'title':
                        '${s.precipitationChance} ${hour.precipitationProbability}%',
                  },
                ),
              ],
            ],
            key: 'hours-$horizon',
            attrs: {
              'tabindex': '0',
              'role': 'group',
              'aria-label': s.hourlyForecast,
            },
          ),
          _heading(s.text('Andamento orario', 'Hourly trends')),
          _chart(hours),
        ],
      ]),
      if (w.dailyForecast.isNotEmpty)
        _box('panel week', [
          _heading(s.next7Days),
          for (final d in w.dailyForecast)
            _action(
              '',
              () => details(d),
              classes: 'day',
              title: s.openWeatherDetails(d.dayLabel, d.dateLabel),
              children: [
                _box('day-bar', [
                  _box('labels', [
                    _txt(d.dayLabel, '', 'strong'),
                    _txt(d.dateLabel, '', 'small'),
                  ]),
                  _image(d.iconUrl, 42, d.description),
                  _box('labels', [
                    _txt(
                      '${d.minimumTemperature}° / ${d.maximumTemperature}°',
                      '',
                      'strong',
                    ),
                    _txt('max ${d.precipitationProbability}%', '', 'small'),
                  ]),
                  _txt('›', 'arrow'),
                ]),
                _periods(d, s),
              ],
            ),
        ]),
    ], key: 'forecast');
  }

  WebNode _chart(List<HourlyForecast> hours) {
    final s = _s, selected = _sample.clamp(0, hours.length - 1);
    final h = hours[selected];
    final series = chartSeries(s, h);
    final (label, unit, read) = series[_metric];
    final values = hours.map(read).toList();
    final known = values.whereType<num>();
    final bars = _metric == 2 || _metric == 3;
    final low = known.isEmpty ? 0 : known.reduce(math.min),
        high = known.isEmpty ? 0 : known.reduce(math.max);
    final min = unit == '%' || _metric == 3 ? 0 : low,
        max = unit == '%' ? 100 : high;
    String reading(num? value) => value == null
        ? '—'
        : _metric == 3
        ? formatPrecipitation(value.toDouble(), unit, s)
        : unit == '%'
        ? '$value%'
        : '$value $unit';
    String date(HourlyForecast hour) =>
        '${MaterialLocalizations.of(context).formatMediumDate(hour.localDateTime)} ${hour.timeLabel}';
    final value = '${date(h)} · ${reading(values[selected])}';
    final step = 1000 / math.max(1, hours.length - 1);
    double y(num v) =>
        min == max ? (bars ? 100 : 50) : 100 - 100 * (v - min) / (max - min);
    return _box('chart', [
      WebNode(
        'select',
        '',
        input: (v) => _changeSeries(int.parse(v)),
        attrs: {
          'aria-label': s.text('Dato del grafico', 'Chart metric'),
          'value': '$_metric',
        },
        children: [
          for (final (i, option) in series.indexed)
            WebNode('option', '', text: option.$1, attrs: {'value': '$i'}),
        ],
      ),
      if (known.isEmpty)
        _txt(s.text('Dati non disponibili', 'No data available'))
      else ...[
        _txt(value, 'chart-value', 'strong'),
        _box('plot', [
          _box(
            'trend',
            [
              for (final (i, v) in values.indexed)
                if (v != null)
                  WebNode(
                    'line',
                    '',
                    attrs: {
                      'x1':
                          '${bars || i == 0 || values[i - 1] == null ? step * i : step * (i - 1)}',
                      'y1':
                          '${bars
                              ? 100
                              : i == 0 || values[i - 1] == null
                              ? y(v)
                              : y(values[i - 1]!)}',
                      'x2': '${i * step}',
                      'y2': '${y(v)}',
                      'stroke-width': bars ? '7' : '2.5',
                      'vector-effect': 'non-scaling-stroke',
                    },
                  ),
            ],
            tag: 'svg',
            attrs: {
              'viewBox': '0 0 1000 100',
              'preserveAspectRatio': 'none',
              'aria-hidden': 'true',
            },
          ),
          WebNode(
            'span',
            'marker',
            attrs: {'style': 'left:${selected * step / 10}%'},
          ),
          WebNode(
            'span',
            'point',
            attrs: {
              if (values[selected] == null)
                'hidden': ''
              else
                'style':
                    'left:${selected * step / 10}%;top:${y(values[selected]!)}%',
            },
          ),
          WebNode(
            'input',
            '',
            attrs: {
              'type': 'range',
              'min': '0',
              'max': '${hours.length - 1}',
              'value': '$selected',
              'aria-label': label,
              'aria-valuetext': value,
            },
            input: (v) => _changeSample(int.parse(v)),
          ),
        ]),
        _box('bar bounds', [
          _txt(date(hours.first)),
          _txt(
            low == high ? reading(high) : '${reading(low)} – ${reading(high)}',
            '',
            'strong',
          ),
          if (hours.length > 1) _txt(date(hours.last)),
        ]),
        _txt(
          s.text('Tocca o scorri sul grafico', 'Tap or drag across the chart'),
          'muted',
          'small',
        ),
      ],
    ]);
  }
}

WebNode _periods(DailyForecast day, AppStrings s) {
  final periods = _webDayPeriods(day, s);
  if (periods.isEmpty) return _txt(s.noPeriodDetails, 'muted');
  return _box('periods', [
    for (final p in periods)
      _box(
        'part ${p.timeRangeLabel == '06–12'
            ? 'am'
            : p.timeRangeLabel == '12–18'
            ? 'pm'
            : 'eve'}',
        [
          _box('bar', [
            _txt(p.label, '', 'strong'),
            _txt(p.timeRangeLabel, '', 'small'),
          ]),
          _box('reading', [
            _image(p.iconUrl, 38),
            _box('labels', [
              _txt(p.description, '', 'small'),
              _txt(
                '${p.minimumTemperature}° / ${p.maximumTemperature}°  ·  ${p.precipitationProbability}%',
                '',
                'strong',
              ),
            ]),
          ]),
        ],
      ),
  ]);
}

extension _BrowserDaily on _DailyForecastDetailsPageState {
  Widget _browserDaily(
    Set<_DailyHourPeriod> available,
    List<HourlyForecast> hours,
    int? humidity,
    int? cover,
    String precipitation,
  ) {
    final s = context.strings, d = item, missing = context.strings.notAvailable;
    final hourly = _selectedView == _DailyDetailsView.hourly;
    final periods = [s.night, s.morning, s.afternoon, s.evening];
    String wind(int? speed) =>
        speed == null ? missing : '$speed ${d.windSpeedUnit}';
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: browserSurface(
          _page(s.dailyDetails, 'daily', [
            _box('daily-heading', [
              _action(
                '←',
                () => Navigator.of(context).pop(),
                classes: 'round',
                title: s.back,
              ),
              _box('labels', [
                _txt('${d.dayLabel}, ${d.dateLabel}', '', 'h1'),
                _txt(widget.locationLabel),
              ]),
            ], tag: 'header'),
            _box(
              'sheet',
              [
                _box('panel summary', [
                  _box('reading', [
                    _image(d.iconUrl, 62),
                    _txt(d.description, '', 'strong'),
                  ]),
                  _box('thirds', [
                    _stat(
                      s.text('Minima', 'Low'),
                      '${d.minimumTemperature}${d.temperatureUnit}',
                    ),
                    _stat(
                      s.maximumTemperatureShort,
                      '${d.maximumTemperature}${d.temperatureUnit}',
                    ),
                    _stat(
                      s.precipitationChanceShort,
                      '${d.precipitationProbability}%',
                    ),
                  ]),
                ]),
                _switch(
                  s.text('RIEPILOGO', 'SUMMARY'),
                  s.text('ORA PER ORA', 'HOUR BY HOUR'),
                  hourly,
                  _selectDailyView,
                ),
                if (!hourly)
                  _box('panel', [
                    _heading(s.futureDayOverview),
                    _periods(d, s),
                    _heading(s.keyData),
                    _box('data', [
                      _stat(
                        s.feelsLike,
                        _temperatureRange(
                          d.minimumApparentTemperature,
                          d.maximumApparentTemperature,
                          missing,
                        ),
                      ),
                      _stat(
                        s.averageHumidity,
                        humidity == null ? missing : '$humidity%',
                      ),
                      _stat(
                        s.averageCloudCover,
                        cover == null ? missing : '$cover%',
                      ),
                      _stat(
                        s.expectedAccumulation,
                        d.precipitationAmount == null
                            ? missing
                            : formatPrecipitation(
                                d.precipitationAmount!,
                                d.precipitationUnit,
                                s,
                              ),
                        precipitation,
                      ),
                      _stat(
                        s.maximumWind,
                        wind(d.maximumWindSpeed),
                        s.maximumWindExplanation,
                      ),
                      _stat(
                        s.maximumGusts,
                        wind(d.maximumWindGust),
                        s.maximumGustExplanation,
                      ),
                      _stat(s.sunrise, d.sunriseLabel ?? missing),
                      _stat(s.sunset, d.sunsetLabel ?? missing),
                      _stat(
                        s.maximumUv,
                        d.uvIndex == null
                            ? missing
                            : s.isEnglish
                            ? _decimal(d.uvIndex)
                            : _decimal(d.uvIndex).replaceAll('.', ','),
                      ),
                    ]),
                  ], key: 'summary')
                else
                  _box('panel', [
                    _heading(s.hourlyForecast),
                    if (available.isEmpty)
                      _txt(s.noPeriodDetails)
                    else ...[
                      _box('filters', [
                        for (final p in _DailyHourPeriod.values)
                          _action(
                            periods[p.index],
                            available.contains(p)
                                ? () => _selectPeriod(p)
                                : null,
                            selected: _selectedPeriod == p,
                          ),
                      ]),
                      for (final h in hours)
                        _box('hour-line', [
                          _box('reading', [
                            _txt(h.timeLabel, 'accent'),
                            _image(h.iconUrl, 38),
                            _box('labels', [
                              _txt(h.description, '', 'strong'),
                              if (h.apparentTemperature != null)
                                _txt(
                                  s.feelsLikeValue(h.apparentTemperature!),
                                  'muted',
                                  'small',
                                ),
                            ]),
                            _txt(
                              '${h.temperature}${h.temperatureUnit}',
                              '',
                              'strong',
                            ),
                          ]),
                          _box('data', [
                            _stat(
                              s.precipitation,
                              '${h.precipitationProbability}%${h.precipitationAmount == null ? '' : ' · ${formatPrecipitation(h.precipitationAmount!, h.precipitationUnit, s)}'}',
                            ),
                            if (h.humidity != null)
                              _stat(s.humidity, '${h.humidity}%'),
                            if (h.windSpeed != null)
                              _stat(
                                s.wind,
                                '${h.windSpeed} ${h.windSpeedUnit}',
                              ),
                            if (h.cloudCover != null)
                              _stat(s.cloudCover, '${h.cloudCover}%'),
                          ]),
                        ]),
                    ],
                  ], key: 'hourly'),
              ],
              tag: 'main',
              attrs: const {'tabindex': '0'},
            ),
          ]),
        ),
      ),
    );
  }
}
