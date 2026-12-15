import 'dart:async';

import 'package:flutter/gestures.dart'
    show PointerDeviceKind, PointerScrollEvent;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/scheduler.dart' show Ticker;

const dashboardSky = ExactAssetImage('assets/images/dawn-banner.webp');
const dashboardLogo = ExactAssetImage('assets/images/weatherapp-logo-web.webp');

/// Start both decodes alongside the language lookup. Exact keys avoid an
/// additional, asynchronous resolution of the asset manifest on first paint.
Future<void> prepareDashboardImages() async {
  Future<void> warm(ImageProvider provider) async {
    final stream = provider.resolve(ImageConfiguration.empty);
    final ready = Completer<void>();
    final listener = ImageStreamListener((image, _) {
      image.dispose();
      ready.complete();
    }, onError: (_, _) => ready.complete());
    stream.addListener(listener);
    try {
      // The app remains usable if an image server stalls.
      await ready.future.timeout(const Duration(seconds: 2), onTimeout: () {});
    } finally {
      stream.removeListener(listener);
    }
  }

  await Future.wait([warm(dashboardLogo), warm(dashboardSky)]);
}

// A late image must not make the header jump or leave the name blank. The
// normal, cached path returns the decoded image without starting a ticker.
ImageFrameBuilder _headerFrame(Widget placeholder) =>
    (context, child, frame, synchronous) {
      if (synchronous) return child;
      final content = frame == null ? placeholder : child;
      if (MediaQuery.disableAnimationsOf(context) ||
          MediaQuery.accessibleNavigationOf(context)) {
        return content;
      }
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        // The default stack loosens constraints, shrinking a late cover
        // image to its intrinsic ratio in the middle of a wide banner.
        layoutBuilder: (current, previous) =>
            Stack(fit: StackFit.expand, children: [...previous, ?current]),
        child: content,
      );
    };

class DashboardLogo extends StatelessWidget {
  const DashboardLogo({super.key});
  static const _label = Center(
    child: FittedBox(
      child: Text(
        'WeatherApp',
        style: TextStyle(
          color: Color(0xFF174991),
          fontSize: 28,
          fontWeight: FontWeight.w900,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 244,
    child: AspectRatio(
      aspectRatio: 3,
      child: Image(
        image: dashboardLogo,
        semanticLabel: 'WeatherApp',
        fit: BoxFit.contain,
        frameBuilder: _headerFrame(_label),
        errorBuilder: (_, _, _) => _label,
      ),
    ),
  );
}

/// A page layout rather than a fixed-height card containing other scroll panes.
class WebDashboardLayout extends StatefulWidget {
  const WebDashboardLayout({
    super.key,
    required this.header,
    required this.search,
    required this.content,
    required this.footer,
    required this.showWeather,
    this.locationId,
    this.browserScroll = false,
    this.keyboardVisible = false,
    this.loading = false,
    this.loadingLabel = '',
    this.cancelLabel = '',
    this.onCancel,
  });
  final Widget header, search, content, footer;
  final bool showWeather;
  final bool browserScroll;
  final String? locationId;
  final bool keyboardVisible;
  final bool loading;
  final String loadingLabel, cancelLabel;
  final VoidCallback? onCancel;

  @override
  State<WebDashboardLayout> createState() => _WebDashboardLayoutState();
}

class _WebDashboardLayoutState extends State<WebDashboardLayout> {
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
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final padding = box.maxWidth < 600 ? 14.0 : 28.0;
      final pageWidth = widget.showWeather ? 1120.0 : 800.0;
      final showBrand =
          box.maxHeight >= (widget.browserScroll ? 240 : 450) &&
          !widget.keyboardVisible;
      return BrandSkyBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeFocus(
              excluding: widget.loading,
              child: AbsorbPointer(
                absorbing: widget.loading,
                child: Column(
                  children: [
                    if (showBrand)
                      Padding(
                        padding: EdgeInsets.fromLTRB(padding, 16, padding, 16),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 800),
                          child: widget.header,
                        ),
                      ),
                    Expanded(
                      key: const ValueKey('dashboard-body'),
                      child: ClipRect(
                        child: DashboardPageTransition(
                          showWeather: widget.showWeather,
                          pageId: widget.showWeather ? widget.locationId : null,
                          // Give the destination its own position before its first
                          // paint, even after selecting the last city in the grid.
                          child: KeyedSubtree(
                            key: ValueKey((
                              widget.showWeather,
                              widget.showWeather ? widget.locationId : null,
                            )),
                            child: widget.browserScroll
                                ? (widget.showWeather
                                      ? widget.content
                                      : widget.search)
                                : _scroll.view(
                                    scrollKey: const ValueKey(
                                      'web-dashboard-scroll',
                                    ),
                                    padding: EdgeInsets.fromLTRB(
                                      padding,
                                      showBrand ? 0 : 16,
                                      padding,
                                      12,
                                    ),
                                    child: Center(
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: pageWidth,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            if (!showBrand &&
                                                !widget.keyboardVisible)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: 16,
                                                ),
                                                child: widget.header,
                                              ),
                                            if (widget.showWeather)
                                              KeyedSubtree(
                                                key: const ValueKey(
                                                  'web-weather-main',
                                                ),
                                                child: widget.content,
                                              )
                                            else
                                              widget.search,
                                            const SizedBox(height: 12),
                                            Center(child: widget.footer),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (widget.loading)
              _PendingForecast(
                key: const ValueKey('loading'),
                label: widget.loadingLabel,
                cancelLabel: widget.cancelLabel,
                onCancel: widget.onCancel,
              ),
          ],
        ),
      );
    },
  );
}

// Gestiamo solo la rotella della pagina. Flutter continua a risolvere i
// gesti annidati, il trascinamento, i tasti e la barra di scorrimento.
class DashboardController extends ScrollController {
  DashboardController() : super(keepScrollOffset: false);
  bool reduceMotion = false;
  bool _trackpad = false;

  // Scrollable resolves the signal after hit testing, but only forwards its
  // delta to pointerScroll. Observe the device without consuming the event
  // so nested scrollables can still win the resolver.
  Widget view({
    Key? scrollKey,
    EdgeInsetsGeometry? padding,
    required Widget child,
  }) => Listener(
    onPointerSignal: (event) {
      _trackpad =
          event is PointerScrollEvent &&
          event.kind == PointerDeviceKind.trackpad;
    },
    child: SingleChildScrollView(
      key: scrollKey,
      controller: this,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
      padding: padding,
      // Reuse the page's drawing commands while only its offset changes.
      child: RepaintBoundary(child: child),
    ),
  );

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _DashboardPosition(
    physics: physics,
    context: context,
    oldPosition: oldPosition,
    controller: this,
  );
}

class _DashboardPosition extends ScrollPositionWithSingleContext {
  _DashboardPosition({
    required super.physics,
    required super.context,
    super.oldPosition,
    required this.controller,
  }) : super(keepScrollOffset: false);

  final DashboardController controller;

  @override
  void pointerScroll(double delta) {
    // Trackpads already include momentum. Keep small, precise deltas direct
    // even when a browser reports them as mouse events.
    final current = activity;
    if (controller.reduceMotion ||
        controller._trackpad ||
        delta == 0 ||
        (delta.abs() < 12 && current is! _WheelMotion)) {
      super.pointerScroll(delta);
      return;
    }
    final start =
        current is _WheelMotion && (current.target - pixels) * delta > 0
        ? current.target
        : pixels;
    final target = (start + delta).clamp(minScrollExtent, maxScrollExtent);
    if (start == target) return;
    updateUserScrollDirection(
      delta > 0 ? ScrollDirection.reverse : ScrollDirection.forward,
    );
    if (current is _WheelMotion) {
      current.moveTo(pixels, target);
    } else {
      beginActivity(_WheelMotion(this, target, delta));
    }
  }
}

// Un unico ticker anche con eventi più frequenti del refresh del display.
// Un cambio di direzione riparte dalla posizione visibile, senza una coda.
class _WheelMotion extends ScrollActivity {
  _WheelMotion(_DashboardPosition position, this.target, double delta)
    : _from = position.pixels,
      _seconds = _initialDuration(delta),
      super(position) {
    _velocity = (target - _from) * _initialSlope / _seconds;
    _ticker = position.context.vsync.createTicker(_tick)..start();
  }

  late final Ticker _ticker;
  double _from;
  double target;
  Duration _start = Duration.zero;
  Duration _last = Duration.zero;
  Duration? _lastTick;
  double _frameMicros = 1000000 / 60;
  // Match the incoming velocity when the next notch arrives mid-flight.
  // A cubic Hermite segment ends at rest, without overshooting its target.
  double _seconds;
  double _initialSlope = 1.25;
  double _velocity = 0;
  double? _period;

  static double _initialDuration(double delta) => delta.abs() < 40 ? .12 : .215;

  void moveTo(double from, double to) {
    // A single short interval followed by a longer one shouldn't accelerate
    // the whole page and then bring it to a halt. Average the cadence and
    // treat multiple events delivered in one frame as a single retarget.
    final interval =
        (_last - _start).inMicroseconds / Duration.microsecondsPerSecond;
    if ((target - from) * (to - from) < 0) {
      _period = null;
      _seconds = _initialDuration(to - from);
      _velocity = (to - from) / _seconds;
    } else if (interval > 0) {
      final previous = _period;
      // Leave space for the next notch, with a shorter lead for wheels
      // that deliver one or more events every display frame.
      final period = previous == null
          ? interval.clamp(interval < .03 ? .038 : .08, .20)
          : previous + (interval - previous) * .25;
      _period = period;
      _seconds = (period * 1.6 + .036).clamp(.078, .295);
    }
    _retarget(from, to);
  }

  void _retarget(double from, double to) {
    final distance = to - from;
    _initialSlope = distance == 0
        ? 0
        : (_velocity * _seconds / distance).clamp(0.0, 3.0);
    _start = _last;
    _from = from;
    target = to;
  }

  void _tick(Duration elapsed) {
    final previous = _lastTick;
    _lastTick = elapsed;
    if (previous == null) {
      // Ticker starts at zero. Show movement on that very first frame.
      _last = const Duration(milliseconds: 8);
    } else {
      final gap = (elapsed - previous).inMicroseconds;
      // Limit catch-up after a missed frame. Adapt to the display cadence,
      // and settle stale motion immediately when returning from a long pause.
      if (gap >= const Duration(milliseconds: 250).inMicroseconds) {
        delegate.setPixels(target);
        delegate.goBallistic(0);
        return;
      }
      if (gap > 0) {
        final step = gap.clamp(0, (_frameMicros * 1.5).round());
        _last += Duration(microseconds: step);
        _frameMicros += (step.clamp(4000, 33333) - _frameMicros) * .25;
      }
    }
    final t =
        ((_last - _start).inMicroseconds /
                (Duration.microsecondsPerSecond * _seconds))
            .clamp(0.0, 1.0);
    final distance = target - _from;
    final progress =
        t * t * (3 - 2 * t) + _initialSlope * t * (1 - t) * (1 - t);
    _velocity =
        distance * (1 - t) * (6 * t + _initialSlope * (1 - 3 * t)) / _seconds;
    final next = _from + distance * progress;
    final overflow = delegate.setPixels(next);
    if (t >= 1 || overflow != 0) delegate.goBallistic(0);
  }

  @override
  void applyNewDimensions() {
    final position = delegate as ScrollPosition;
    final limit = target.clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (limit != target) _retarget(position.pixels, limit);
  }

  @override
  bool get isScrolling => true;
  @override
  bool get shouldIgnorePointer => false;
  @override
  double get velocity => _velocity;

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

class _PendingForecast extends StatefulWidget {
  const _PendingForecast({
    super.key,
    required this.label,
    required this.cancelLabel,
    required this.onCancel,
  });
  final String label, cancelLabel;
  final VoidCallback? onCancel;

  @override
  State<_PendingForecast> createState() => _PendingForecastState();
}

class _PendingForecastState extends State<_PendingForecast> {
  late final Timer _delay;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    // Fast responses never flash a separate loading screen.
    _delay = Timer(
      const Duration(milliseconds: 350),
      () => setState(() => _visible = true),
    );
  }

  @override
  void dispose() {
    _delay.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final reduce =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: DashboardSurface(
          padding: 8,
          child: SingleChildScrollView(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                if (!reduce)
                  const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    widget.label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(
                  onPressed: widget.onCancel,
                  child: Text(widget.cancelLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The button occupies only the right margin, keeping the mark on the axis.
class DashboardBrandHeader extends StatelessWidget {
  const DashboardBrandHeader({
    super.key,
    required this.logo,
    required this.settings,
  });
  final Widget logo, settings;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final compact = box.maxWidth < 520;
      final inset = compact ? 8.0 : 18.0;
      return RepaintBoundary(
        child: Container(
          height: compact ? 80 : 104,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF6FF),
            border: Border.all(color: const Color(0xCBFFFFFF), width: 1.5),
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x20072658),
                offset: Offset(0, 6),
                blurRadius: 16,
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image(
                image: dashboardSky,
                fit: BoxFit.cover,
                alignment: const Alignment(0, .51),
                excludeFromSemantics: true,
                frameBuilder: _headerFrame(const SizedBox.expand()),
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: const [
                      Color(0x40B9E4FF),
                      Color(0xF5F7FCFF),
                      Color(0xF5F7FCFF),
                      Color(0x42DBD5FF),
                    ],
                    stops: compact
                        ? const [0, .20, .80, 1]
                        : const [0, .33, .67, 1],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: inset + 48),
                child: Center(
                  child: SizedBox(
                    key: const ValueKey('dashboard-brand-mark'),
                    child: logo,
                  ),
                ),
              ),
              Positioned(
                right: inset,
                top: 0,
                bottom: 0,
                child: Center(child: settings),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Animates the incoming view without retaining a second interactive page.
class DashboardPageTransition extends StatefulWidget {
  static const duration = Duration(milliseconds: 300);
  const DashboardPageTransition({
    super.key,
    required this.showWeather,
    required this.child,
    this.pageId,
  });
  final bool showWeather;
  final Widget child;
  final Object? pageId;

  @override
  State<DashboardPageTransition> createState() =>
      _DashboardPageTransitionState();
}

class _DashboardPageTransitionState extends State<DashboardPageTransition>
    with SingleTickerProviderStateMixin {
  late final _entry = AnimationController(
    vsync: this,
    value: 1,
    duration: DashboardPageTransition.duration,
  );
  late final _curve = CurvedAnimation(
    parent: _entry,
    curve: Curves.easeOutCubic,
  );
  late final _opacity = Tween<double>(begin: .35, end: 1).animate(_curve);
  var _entryRevision = 0;

  bool get _reduceMotion =>
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.accessibleNavigationOf(context);

  @override
  void didUpdateWidget(covariant DashboardPageTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showWeather != widget.showWeather ||
        oldWidget.pageId != widget.pageId) {
      if (_reduceMotion) {
        _entryRevision++;
        _entry.value = 1;
      } else {
        // Let the destination lay out and paint once before
        // starting the clock. Its first raster pass must not skip the opening
        // part of the animation, especially with cold icons or a long forecast.
        final revision = ++_entryRevision;
        _entry.stop();
        _entry.value = 0;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && revision == _entryRevision && !_reduceMotion) {
            _entry.forward();
          }
        });
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reduceMotion) {
      _entryRevision++;
      _entry.value = 1;
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _entry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    key: const ValueKey('dashboard-page-fade'),
    opacity: _opacity,
    child: AnimatedBuilder(
      animation: _curve,
      child: RepaintBoundary(child: widget.child),
      builder: (context, child) => Transform.translate(
        key: const ValueKey('dashboard-page-translation'),
        offset: Offset(0, 12 * (1 - _curve.value)),
        child: child,
      ),
    ),
  );
}

class DashboardLocationHeader extends StatelessWidget {
  const DashboardLocationHeader({
    super.key,
    required this.caption,
    required this.city,
    required this.actions,
    this.changeLocation,
    this.navigation,
  });
  final String caption, city;
  final List<Widget> actions;
  final Widget? changeLocation, navigation;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('dashboard-location-header'),
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0x66D9EFFF), width: 1.2),
      gradient: const LinearGradient(
        colors: [Color(0x2810275B), Color(0x20271F67)],
      ),
    ),
    child: LayoutBuilder(
      builder: (context, box) {
        final wide =
            box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 850;
        final title = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              caption.toUpperCase(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                letterSpacing: 1.6,
                fontWeight: FontWeight.w700,
                color: Color(0xFFE0F3FF),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              city,
              key: const ValueKey('weather-location-label'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 27,
                height: 1.15,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide)
              Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 180),
                    child: title,
                  ),
                  if (changeLocation != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(width: 168, child: changeLocation),
                    ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: actions,
                    ),
                  ),
                ],
              )
            else ...[
              title,
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (changeLocation != null) changeLocation!,
                  ...actions,
                ],
              ),
            ],
            if (navigation != null) ...[const SizedBox(height: 8), navigation!],
          ],
        );
      },
    ),
  );
}

/// On the web the sky lives behind Flutter from the initial HTML paint.
/// A transparent page lets the browser composite it without a Flutter ticker.
class BrandSkyBackground extends StatelessWidget {
  const BrandSkyBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => RepaintBoundary(child: child);
}

class DashboardSurface extends StatelessWidget {
  const DashboardSurface({super.key, required this.child, this.padding = 20});
  final Widget child;
  final double padding;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: const Color(0xFFFAFCFF),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFADC5E8), width: 1.25),
      // A surface can span the entire city list or a week of forecasts.
      // Keep the edge definition without blurring an oversized rectangle.
      boxShadow: const [
        BoxShadow(color: Color(0x19051B43), offset: Offset(0, 3)),
      ],
    ),
    child: child,
  );
}

class DashboardPair extends StatelessWidget {
  const DashboardPair({
    super.key,
    required this.first,
    required this.second,
    this.firstKey,
    this.secondKey,
  });
  final Widget first, second;
  final Key? firstKey, secondKey;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final left = DashboardSurface(key: firstKey, child: first);
      final right = DashboardSurface(key: secondKey, child: second);
      if (box.maxWidth / scale < 780) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [left, const SizedBox(height: 24), right],
        );
      }
      return Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
        columnWidths: const {
          0: FlexColumnWidth(),
          1: FixedColumnWidth(24),
          2: FlexColumnWidth(),
        },
        children: [
          TableRow(children: [left, const SizedBox.shrink(), right]),
        ],
      );
    },
  );
}

class DashboardSection extends StatelessWidget {
  const DashboardSection({super.key, required this.title, required this.child});
  final Widget title, child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title,
        const SizedBox(height: 16),
        if (box.hasBoundedHeight) Expanded(child: child) else child,
      ],
    ),
  );
}

class DashboardMetric {
  const DashboardMetric(this.label, this.value, this.icon, {this.note});
  final String label, value;
  final IconData icon;
  final String? note;
}

class DashboardCurrentLayout extends StatelessWidget {
  const DashboardCurrentLayout({
    super.key,
    required this.conditions,
    required this.metrics,
  });
  final Widget conditions, metrics;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      if (box.maxWidth / scale >= 850) {
        return Row(
          children: [
            SizedBox(width: 320, child: conditions),
            const SizedBox(width: 24),
            const SizedBox(
              height: 92,
              child: VerticalDivider(width: 1, color: Color(0xFFE5EBF2)),
            ),
            const SizedBox(width: 24),
            Expanded(child: metrics),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          conditions,
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(height: 1, color: Color(0xFFE5EBF2)),
          ),
          metrics,
        ],
      );
    },
  );
}

/// Aligned data cells without a second layer of individual floating cards.
class DashboardMetricStrip extends StatelessWidget {
  const DashboardMetricStrip({super.key, required this.metrics});
  final List<DashboardMetric> metrics;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final logicalWidth =
          box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
      final columns = logicalWidth >= 620
          ? 4
          : logicalWidth >= 250
          ? 2
          : 1;
      final width = (box.maxWidth - 16 * (columns - 1)) / columns;
      return Wrap(
        spacing: 16,
        runSpacing: 18,
        children: [
          for (final item in metrics)
            SizedBox(
              width: width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(item.icon, size: 16, color: const Color(0xFF52719C)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.label,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF52657D),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.value,
                    style: const TextStyle(
                      fontSize: 19,
                      height: 1.15,
                      color: Color(0xFF152A46),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (item.note != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.note!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF52657D),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      );
    },
  );
}
