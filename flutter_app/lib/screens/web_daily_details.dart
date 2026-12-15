part of 'weather_screen.dart';

const _inkDaily = Color(0xFF132D53);
const _mutedDaily = Color(0xFF486282);
const _blueDaily = Color(0xFF235BB8);
const _lineDaily = Color(0xFFD8E5F5);

class _WebDailyDetails extends StatefulWidget {
  const _WebDailyDetails({
    required this.item,
    required this.city,
    required this.summary,
    required this.switcher,
    required this.humidity,
    required this.cloudCover,
    required this.precipitationDetails,
    required this.selectedPeriod,
    required this.availablePeriods,
    required this.forecasts,
    required this.onPeriodSelected,
  });

  final DailyForecast item;
  final String city, precipitationDetails;
  final bool summary;
  final Widget switcher;
  final int? humidity, cloudCover;
  final _DailyHourPeriod selectedPeriod;
  final Set<_DailyHourPeriod> availablePeriods;
  final List<HourlyForecast> forecasts;
  final ValueChanged<_DailyHourPeriod> onPeriodSelected;

  @override
  State<_WebDailyDetails> createState() => _WebDailyDetailsState();
}

class _WebDailyDetailsState extends State<_WebDailyDetails> {
  final _scroll = DashboardController();
  DailyForecast get day => widget.item;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scroll.reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final size = MediaQuery.sizeOf(context);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final compact = math.min(size.width, 1000.0) / scale < 660;
    final margin = size.width < 600 ? 14.0 : 28.0;
    final inside = compact ? 14.0 : 20.0;
    final back = Navigator.of(context).pop;
    final header = SizedBox(
      key: const ValueKey('daily-details-heading-card'),
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 56 : 128 * scale,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${day.dayLabel}, ${day.dateLabel}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: compact ? 19 : 27,
                    height: 1.16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.city,
                  key: const ValueKey('daily-details-location'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFFE6F4FF),
                    fontSize: compact ? 13 : 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: compact
                ? IconButton.filledTonal(
                    key: const ValueKey('daily-details-back'),
                    onPressed: back,
                    tooltip: s.back,
                    icon: const Icon(Icons.arrow_back_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _blueDaily,
                    ),
                  )
                : TextButton.icon(
                    key: const ValueKey('daily-details-back'),
                    onPressed: back,
                    icon: const Icon(Icons.arrow_back_rounded, size: 19),
                    label: Text(s.back),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _blueDaily,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
    return Scaffold(
      key: const ValueKey('daily-details-page'),
      backgroundColor: Colors.transparent,
      body: BrandSkyBackground(
        key: const ValueKey('daily-details-background'),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 1000 + 2 * margin),
              child: Padding(
                padding: EdgeInsets.fromLTRB(margin, 12, margin, 0),
                child: Column(
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: math.max(56, size.height * .30),
                      ),
                      child: SingleChildScrollView(child: header),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: _scroll.view(
                        scrollKey: const ValueKey('daily-details-scroll'),
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DashboardSurface(
                              padding: inside,
                              child: _overview(s),
                            ),
                            const SizedBox(height: 16),
                            widget.switcher,
                            const SizedBox(height: 16),
                            if (widget.summary)
                              DashboardSurface(
                                key: const ValueKey('daily-summary-content'),
                                padding: inside,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _heading(
                                      s.futureDayOverview,
                                      Icons.wb_twilight_rounded,
                                    ),
                                    const SizedBox(height: 12),
                                    _webPeriods(day, s),
                                    const SizedBox(height: 20),
                                    _heading(s.keyData, Icons.tune_rounded),
                                    const SizedBox(height: 10),
                                    _metrics(s),
                                  ],
                                ),
                              )
                            else
                              DashboardSurface(
                                key: const ValueKey('daily-hourly-content'),
                                padding: inside,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _heading(
                                      s.hourlyForecast,
                                      Icons.schedule_rounded,
                                    ),
                                    const SizedBox(height: 12),
                                    if (day.hourlyForecast.isEmpty)
                                      const _DetailsUnavailableNotice()
                                    else ...[
                                      _periodFilter(s),
                                      const SizedBox(height: 8),
                                      for (final hour in widget.forecasts) ...[
                                        const Divider(
                                          color: _lineDaily,
                                          height: 1,
                                        ),
                                        RepaintBoundary(child: _hour(hour, s)),
                                      ],
                                    ],
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heading(String label, IconData icon) => Row(
    children: [
      Icon(icon, size: 21, color: _blueDaily),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: _inkDaily,
          ),
        ),
      ),
    ],
  );

  Widget _overview(AppStrings s) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
      final wide = width >= 640;
      final condition = Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _dailyImage(day.iconUrl, wide ? 72 : 54),
          const SizedBox(width: 14),
          Flexible(
            child: Text(
              day.description,
              style: TextStyle(
                color: _inkDaily,
                fontSize: wide ? 23 : 19,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      );
      Widget stat(String label, String value, Color color) => Column(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: width >= 236 && width < 310
                  ? MediaQuery.textScalerOf(context).scale(34)
                  : 0,
            ),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _mutedDaily,
                ),
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: wide ? 25 : 19,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      );
      final values = [
        stat(
          s.text('Minima', 'Low'),
          '${day.minimumTemperature}${day.temperatureUnit}',
          _blueDaily,
        ),
        stat(
          s.maximumTemperatureShort,
          '${day.maximumTemperature}${day.temperatureUnit}',
          const Color(0xFFBB4D14),
        ),
        stat(
          s.precipitationChanceShort,
          '${day.precipitationProbability}%',
          const Color(0xFF006E95),
        ),
      ];
      final stats = width < 236
          ? Column(
              children: [
                for (final value in values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: value,
                  ),
              ],
            )
          : Row(
              children: [
                for (final value in values) ...[
                  if (wide || value != values.first) const _DailyInfoDivider(),
                  Expanded(child: value),
                ],
              ],
            );
      if (wide)
        return Row(
          children: [
            Expanded(flex: 4, child: condition),
            Expanded(flex: 6, child: stats),
          ],
        );
      return Column(
        children: [
          condition,
          const Divider(height: 22, color: _lineDaily),
          stats,
        ],
      );
    },
  );

  Widget _metrics(AppStrings s) {
    final missing = s.notAvailable;
    final uv = day.uvIndex == null ? missing : _decimal(day.uvIndex);
    Widget metric(
      String id,
      IconData icon,
      String name,
      String value, {
      String? note,
      Color color = _blueDaily,
    }) => Container(
      key: ValueKey('daily-stat-$id'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        color: Colors.white,
        border: Border.all(color: _lineDaily),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.sizeOf(context).width < 560
                  ? MediaQuery.textScalerOf(context).scale(34)
                  : 0,
            ),
            child: Row(
              children: [
                Icon(icon, size: 17, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      color: _mutedDaily,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: _inkDaily,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                note,
                style: const TextStyle(fontSize: 12, color: _mutedDaily),
              ),
            ),
        ],
      ),
    );
    return _DailyGrid(
      minWidth: 132,
      columns: 3,
      children: [
        metric(
          'feels',
          Icons.thermostat_rounded,
          s.feelsLike,
          _temperatureRange(
            day.minimumApparentTemperature,
            day.maximumApparentTemperature,
            missing,
          ),
          color: const Color(0xFFC65316),
        ),
        metric(
          'humidity',
          Icons.water_drop_outlined,
          s.averageHumidity,
          widget.humidity == null ? missing : '${widget.humidity}%',
        ),
        metric(
          'clouds',
          Icons.cloud_outlined,
          s.averageCloudCover,
          widget.cloudCover == null ? missing : '${widget.cloudCover}%',
        ),
        metric(
          'amount',
          Icons.water_rounded,
          s.expectedAccumulation,
          day.precipitationAmount == null
              ? missing
              : formatPrecipitation(
                  day.precipitationAmount!,
                  day.precipitationUnit,
                  s,
                ),
          note: widget.precipitationDetails.isEmpty
              ? null
              : widget.precipitationDetails,
        ),
        metric(
          'wind',
          Icons.air_rounded,
          s.maximumWind,
          day.maximumWindSpeed == null
              ? missing
              : '${day.maximumWindSpeed} ${day.windSpeedUnit}',
          note: s.maximumWindExplanation,
        ),
        metric(
          'gusts',
          Icons.storm_rounded,
          s.maximumGusts,
          day.maximumWindGust == null
              ? missing
              : '${day.maximumWindGust} ${day.windSpeedUnit}',
          note: s.maximumGustExplanation,
        ),
        metric(
          'sunrise',
          Icons.wb_twilight_rounded,
          s.sunrise,
          day.sunriseLabel ?? missing,
          color: const Color(0xFFB96809),
        ),
        metric(
          'sunset',
          Icons.nights_stay_outlined,
          s.sunset,
          day.sunsetLabel ?? missing,
          color: const Color(0xFF6150B1),
        ),
        metric(
          'uv',
          Icons.wb_sunny_outlined,
          s.maximumUv,
          s.isEnglish ? uv : uv.replaceAll('.', ','),
          color: const Color(0xFFC65316),
        ),
      ],
    );
  }

  Widget _periodFilter(AppStrings s) {
    final names = [s.night, s.morning, s.afternoon, s.evening];
    return _DailyGrid(
      minWidth: 120,
      columns: 4,
      children: [
        for (final p in _DailyHourPeriod.values)
          FilledButton.tonal(
            key: ValueKey('daily-hour-period-${p.name}'),
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
              backgroundColor: p == widget.selectedPeriod
                  ? _blueDaily
                  : const Color(0xFFEAF2FF),
              foregroundColor: p == widget.selectedPeriod
                  ? Colors.white
                  : _blueDaily,
            ),
            onPressed: widget.availablePeriods.contains(p)
                ? () => widget.onPeriodSelected(p)
                : null,
            child: Semantics(
              selected: p == widget.selectedPeriod,
              child: Text(names[p.index], textAlign: TextAlign.center),
            ),
          ),
      ],
    );
  }

  Widget _hour(HourlyForecast hour, AppStrings s) {
    final readings = Wrap(
      spacing: 16,
      runSpacing: 6,
      children: [
        _dailyReading(
          Icons.water_drop_outlined,
          '${hour.precipitationProbability}%${hour.precipitationAmount == null ? '' : ' · ${formatPrecipitation(hour.precipitationAmount!, hour.precipitationUnit, s)}'}',
          s.precipitation,
        ),
        if (hour.humidity != null)
          _dailyReading(Icons.water_rounded, '${hour.humidity}%', s.humidity),
        if (hour.windSpeed != null)
          _dailyReading(
            Icons.air_rounded,
            '${hour.windSpeed} ${hour.windSpeedUnit}',
            s.wind,
          ),
        if (hour.cloudCover != null)
          _dailyReading(
            Icons.cloud_outlined,
            '${hour.cloudCover}%',
            s.cloudCover,
          ),
      ],
    );
    final conditions = Row(
      children: [
        Flexible(
          flex: 2,
          child: Text(
            hour.timeLabel,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: _blueDaily,
            ),
          ),
        ),
        const SizedBox(width: 8),
        _dailyImage(hour.iconUrl, 36),
        const SizedBox(width: 8),
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hour.description,
                style: const TextStyle(
                  color: _inkDaily,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (hour.apparentTemperature != null)
                Text(
                  s.feelsLikeValue(hour.apparentTemperature!),
                  style: const TextStyle(fontSize: 13, color: _mutedDaily),
                ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          flex: 2,
          child: Text(
            '${hour.temperature}${hour.temperatureUnit}',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: _inkDaily,
            ),
          ),
        ),
      ],
    );
    return Padding(
      key: ValueKey(
        'daily-hour-${(hour.instant ?? hour.localDateTime).toIso8601String()}',
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: LayoutBuilder(
        builder: (context, box) {
          if (box.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 770) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [conditions, const SizedBox(height: 9), readings],
            );
          }
          return Row(
            children: [
              Expanded(child: conditions),
              const SizedBox(width: 24),
              Expanded(child: readings),
            ],
          );
        },
      ),
    );
  }
}

Widget _dailyImage(String path, double size) => Image.asset(
  path,
  width: size,
  height: size,
  excludeFromSemantics: true,
  errorBuilder: (_, _, _) =>
      Icon(Icons.cloud_outlined, size: size, color: _blueDaily),
);

Widget _webPeriods(
  DailyForecast day,
  AppStrings s, {
  bool showPlaceholder = true,
}) {
  final periods = _webDayPeriods(day, s);
  if (periods.isEmpty) {
    return showPlaceholder
        ? const _DetailsUnavailableNotice()
        : const SizedBox.shrink();
  }
  return _DailyGrid(
    minWidth: 205,
    columns: periods.length,
    children: [for (final period in periods) _periodTile(period, s)],
  );
}

List<DailyPeriodForecast> _webDayPeriods(DailyForecast day, AppStrings s) {
  // Use the provider's morning/evening summaries. Derive the missing
  // afternoon from the same local hours used by the home day brief.
  final hours = day.hourlyForecast
      .where((h) => _DailyHourPeriod.afternoon.includes(h.localDateTime.hour))
      .toList();
  final typical = hours.isEmpty ? null : prevailingForecast(hours);
  return [
    if (day.morningForecast != null) day.morningForecast!,
    if (typical != null)
      DailyPeriodForecast(
        label: s.afternoon,
        timeRangeLabel: '12–18',
        minimumTemperature: hours.map((h) => h.temperature).reduce(math.min),
        maximumTemperature: hours.map((h) => h.temperature).reduce(math.max),
        precipitationProbability: hours
            .map((h) => h.precipitationProbability)
            .reduce(math.max),
        iconUrl: typical.iconUrl,
        description: typical.description,
      ),
    if (day.eveningForecast != null) day.eveningForecast!,
  ];
}

Widget _periodTile(DailyPeriodForecast period, AppStrings s) {
  final (tint, accent) = switch (period.timeRangeLabel) {
    '06–12' => (const Color(0xFFFFF6E6), const Color(0xFF995000)),
    '12–18' => (const Color(0xFFEAF6FF), const Color(0xFF155D99)),
    _ => (const Color(0xFFF0EEFF), const Color(0xFF5943AF)),
  };
  return Container(
    key: ValueKey('daily-slot-${period.timeRangeLabel}'),
    decoration: BoxDecoration(
      color: tint,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: accent.withValues(alpha: .17)),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          children: [
            Text(
              period.label,
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            Text(
              period.timeRangeLabel,
              style: const TextStyle(
                color: _mutedDaily,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _dailyImage(period.iconUrl, 42),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    period.description,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _inkDaily,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Wrap(
                    spacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${period.minimumTemperature}° / ${period.maximumTemperature}°',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: _inkDaily,
                        ),
                      ),
                      _dailyReading(
                        Icons.water_drop_rounded,
                        '${period.precipitationProbability}%',
                        s.precipitationChance,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

Widget _dailyReading(IconData icon, String text, String name) => Semantics(
  label: '$name $text',
  excludeSemantics: true,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: _blueDaily),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          text,
          style: const TextStyle(
            color: _mutedDaily,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  ),
);

/// Equally high cells per row, including wrapped translations and large text.
class _DailyGrid extends StatelessWidget {
  const _DailyGrid({
    required this.minWidth,
    required this.columns,
    required this.children,
  });
  final double minWidth;
  final int columns;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = 10.0;
      final available =
          box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
      final count = available >= minWidth * columns + gap * (columns - 1)
          ? columns
          : columns == 4 && available >= minWidth * 2 + gap
          ? 2
          : columns == 3 &&
                children.length > 3 &&
                available >= minWidth * 2 + gap
          ? 2
          : 1;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i += count) ...[
            if (i > 0) const SizedBox(height: gap),
            if (count == 1 || i == children.length - 1)
              children[i]
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (
                      var j = i;
                      j < math.min(i + count, children.length);
                      j++
                    ) ...[
                      if (j != i) const SizedBox(width: gap),
                      Expanded(child: children[j]),
                    ],
                  ],
                ),
              ),
          ],
        ],
      );
    },
  );
}
