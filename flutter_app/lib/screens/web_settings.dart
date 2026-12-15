part of 'weather_screen.dart';

typedef _WebPreferences = ({AppLanguageMode language, WeatherUnitSystem units});

/// Keep both changes local to the dialog until Apply. Escape and barrier
/// dismissal are identical to Cancel, including during a weather refresh.
class _WebSettings extends StatefulWidget {
  const _WebSettings({required this.initial});
  final _WebPreferences initial;
  @override
  State<_WebSettings> createState() => _WebSettingsState();
}

class _WebSettingsState extends State<_WebSettings> {
  late var language = widget.initial.language;
  late var units = widget.initial.units;
  final _scroll = DashboardController();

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
    final browserItalian =
        WidgetsBinding
            .instance
            .platformDispatcher
            .locales
            .firstOrNull
            ?.languageCode ==
        'it';
    final draft = (language: language, units: units);
    if (kIsWeb)
      return _browserSettings(
        context,
        widget.initial,
        draft,
        browserItalian,
        (mode) => setState(() => language = mode),
        (unit) => setState(() => units = unit),
      );
    final compact = MediaQuery.sizeOf(context).width < 560;
    final inset = compact ? 16.0 : 24.0;
    void close() => Navigator.of(context).pop();
    final actions = Wrap(
      alignment: WrapAlignment.end,
      runSpacing: 6,
      spacing: 10,
      children: [
        TextButton(onPressed: close, child: Text(s.cancel)),
        FilledButton(
          key: const ValueKey('web-settings-apply'),
          onPressed: draft == widget.initial
              ? null
              : () => Navigator.pop(context, draft),
          style: FilledButton.styleFrom(
            minimumSize: const Size(100, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
          child: Text(s.text('Applica', 'Apply')),
        ),
      ],
    );
    final content = [
      _section(s.language, Icons.translate_rounded),
      _options<AppLanguageMode>(
        current: language,
        choices: [
          (
            AppLanguageMode.system,
            'Browser',
            browserItalian
                ? s.text('Automatico · IT', 'Automatic · IT')
                : s.text('Automatico · EN', 'Automatic · EN'),
          ),
          (AppLanguageMode.italian, s.italian, null),
          (AppLanguageMode.english, s.english, null),
        ],
        select: (v) => setState(() => language = v),
      ),
      const SizedBox(height: 22),
      _section(s.measurementUnits, Icons.straighten_rounded),
      _options<WeatherUnitSystem>(
        current: units,
        choices: [
          (WeatherUnitSystem.metric, s.metricUnits, s.metricUnitsDescription),
          (
            WeatherUnitSystem.imperial,
            s.imperialUnits,
            s.imperialUnitsDescription,
          ),
        ],
        select: (v) => setState(() => units = v),
      ),
      const SizedBox(height: 20),
      Row(
        children: [
          const Icon(Icons.web_outlined, size: 18, color: Color(0xFF526783)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              s.text(
                'Le preferenze restano salvate in questo browser.',
                'Preferences are saved in this browser.',
              ),
              style: const TextStyle(fontSize: 13, color: Color(0xFF526783)),
            ),
          ),
        ],
      ),
    ];
    return Dialog(
      key: const ValueKey('web-settings'),
      insetPadding: const EdgeInsets.all(14),
      backgroundColor: const Color(0xFFFAFCFF),
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580),
        child: LayoutBuilder(
          builder: (context, box) {
            final scale = MediaQuery.textScalerOf(context).scale(1);
            final short = box.maxHeight / scale < 360;
            final header = Padding(
              padding: EdgeInsets.fromLTRB(inset, 14, 12, 12),
              child: Row(
                children: [
                  if (box.maxWidth / scale > 260) ...[
                    const Icon(Icons.tune_rounded, color: Color(0xFF235BB8)),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        s.settings,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF11294E),
                          fontSize: compact ? 21 : 24,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('web-settings-close'),
                    tooltip: s.close,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: close,
                  ),
                ],
              ),
            );
            final footer = Padding(
              padding: EdgeInsets.symmetric(horizontal: inset, vertical: 14),
              child: actions,
            );
            const divider = Divider(height: 1, color: Color(0xFFD8E5F5));
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!short) ...[header, divider],
                Flexible(
                  child: _scroll.view(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (short) ...[header, divider],
                        Padding(
                          padding: EdgeInsets.all(inset),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: content,
                          ),
                        ),
                        if (short) ...[divider, footer],
                      ],
                    ),
                  ),
                ),
                if (!short) ...[divider, footer],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _section(String label, IconData icon) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Icon(icon, size: 19, color: const Color(0xFF235BB8)),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF132D53),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _options<T extends Enum>({
    required T current,
    required List<(T, String, String?)> choices,
    required ValueChanged<T> select,
  }) => LayoutBuilder(
    builder: (context, box) {
      final wide =
          box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
          choices.length * 148;
      Widget option((T, String, String?) entry) {
        final (value, title, subtitle) = entry;
        final selected = value == current;
        const blue = Color(0xFF215AB9);
        return Semantics(
          selected: selected,
          inMutuallyExclusiveGroup: true,
          button: true,
          child: Material(
            color: selected ? const Color(0xFFE9F2FF) : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: selected
                    ? const Color(0xFF568EF5)
                    : const Color(0xFFC9D8EB),
                width: 1.3,
              ),
            ),
            child: InkWell(
              key: ValueKey('web-setting-${value.name}'),
              borderRadius: BorderRadius.circular(14),
              onTap: () => select(value),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                constraints: BoxConstraints(minHeight: wide ? 74 : 48),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: selected ? blue : const Color(0xFF132D53),
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 3),
                            Text(
                              subtitle,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF486282),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 5),
                    Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      color: selected ? blue : const Color(0xFF8DA4C2),
                      size: 19,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      if (!wide)
        return Column(
          children: [
            for (final choice in choices) ...[
              if (choice != choices.first) const SizedBox(height: 8),
              option(choice),
            ],
          ],
        );
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final choice in choices) ...[
              if (choice != choices.first) const SizedBox(width: 10),
              Expanded(child: option(choice)),
            ],
          ],
        ),
      );
    },
  );
}
