import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app_flutter/widgets/web_dashboard.dart';

void main() {
  for (final size in [
    const Size(1440, 820),
    const Size(390, 844),
    const Size(820, 390),
  ]) {
    testWidgets('il browser è l’unico gestore dello scorrimento a $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final weather in [false, true, false]) {
        await tester.pumpWidget(
          MaterialApp(
            home: WebDashboardLayout(
              browserScroll: true,
              showWeather: weather,
              locationId: weather ? 'roma' : null,
              header: const SizedBox(height: 80),
              search: const SizedBox.expand(key: ValueKey('search')),
              content: const SizedBox.expand(key: ValueKey('weather')),
              footer: const SizedBox.shrink(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final body = find.byKey(ValueKey(weather ? 'weather' : 'search'));
        expect(body, findsOneWidget);
        expect(
          find.ancestor(of: body, matching: find.byType(Scrollable)),
          findsNothing,
        );
        expect(tester.getSize(body), Size(size.width, size.height - 112));
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('il primo fotogramma contiene logo e panorama già decodificati', (
    tester,
  ) async {
    await tester.runAsync(prepareDashboardImages);
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: DashboardBrandHeader(
            logo: DashboardLogo(),
            settings: SizedBox.shrink(),
          ),
        ),
      ),
    );
    final images = tester.widgetList<RawImage>(
      find.descendant(
        of: find.byType(DashboardBrandHeader),
        matching: find.byType(RawImage),
      ),
    );
    expect(images, hasLength(2));
    for (final image in images) {
      expect(image.image, isNotNull);
    }
    expect(find.byType(AnimatedSwitcher), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('il logo mantiene lo spazio e il nome anche durante un ritardo', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Center(child: DashboardLogo())),
    );
    final mark = find.byType(DashboardLogo);
    expect(tester.getSize(mark).width, 244);
    expect(tester.getSize(mark).height, closeTo(244 / 3, 0.01));
    final logo = tester.widget<Image>(
      find.descendant(of: mark, matching: find.byType(Image)),
    );
    final context = tester.element(mark);
    final waiting = logo.frameBuilder!(context, const SizedBox(), null, false);
    final failed = logo.errorBuilder!(context, Exception(), null);
    final ready = logo.frameBuilder!(context, const SizedBox(), 0, true);
    expect(ready, isA<SizedBox>());
    for (final fallback in [waiting, failed]) {
      await tester.pumpWidget(MaterialApp(home: Center(child: fallback)));
      expect(find.text('WeatherApp'), findsOneWidget);
    }
  });

  testWidgets('un panorama in ritardo riempie il banner fino ai bordi', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: DashboardBrandHeader(
            logo: SizedBox.shrink(),
            settings: SizedBox.shrink(),
          ),
        ),
      ),
    );
    final image = tester.widget<Image>(find.byType(Image));
    const sample = SizedBox(width: 470, height: 101);
    final lateFrame = image.frameBuilder!(
      tester.element(find.byType(Image)),
      sample,
      0,
      false,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(width: 796, height: 101, child: lateFrame),
        ),
      ),
    );
    expect(tester.getSize(find.byWidget(sample)), const Size(796, 101));
    expect(tester.takeException(), isNull);
  });

  testWidgets('la prima immagine del meteo parte in alto dopo lo scorrimento', (
    tester,
  ) async {
    late StateSetter update;
    var pending = false;
    var ready = false;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return WebDashboardLayout(
              header: const SizedBox(height: 80),
              search: const SizedBox(height: 2500),
              content: const SizedBox(height: 2800),
              footer: const SizedBox(),
              loading: pending,
              showWeather: ready,
              locationId: ready ? 'roma' : null,
            );
          },
        ),
      ),
    );
    final scroll = tester
        .widget<SingleChildScrollView>(
          find.byKey(const ValueKey('web-dashboard-scroll')),
        )
        .controller!;
    scroll.jumpTo(720);
    await tester.pump();
    update(() => pending = true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(scroll.offset, 720);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      tester
          .widget<FadeTransition>(
            find.byKey(const ValueKey('dashboard-page-fade')),
          )
          .opacity
          .value,
      1,
    );
    update(() {
      ready = true;
      pending = false;
    });
    await tester.pump();
    expect(scroll.offset, 0);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('web-weather-main'))).dy,
      greaterThan(0),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('la transizione non ricalcola il layout a ogni fotogramma', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var weatherVisible = false;
    var layouts = 0;
    late StateSetter update;
    final weather = _LayoutProbe(
      onLayout: () => layouts++,
      child: const SizedBox(height: 1800),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return WebDashboardLayout(
              showWeather: weatherVisible,
              header: const Text('WeatherApp'),
              search: const SizedBox(height: 400),
              content: weather,
              footer: const Text('Privacy'),
            );
          },
        ),
      ),
    );
    update(() => weatherVisible = true);
    await tester.pump();
    final initialLayouts = layouts;
    final initialWidth = tester.getSize(find.byWidget(weather)).width;
    expect(initialWidth, 1120);
    final region = tester.getRect(
      find.byKey(const ValueKey('dashboard-page-fade')),
    );
    expect(region.width, 1440);
    expect(region.top - tester.getRect(find.text('WeatherApp')).bottom, 16);
    expect(region.bottom, 900);
    for (var frame = 0; frame < 32; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final repeatedLayouts = layouts - initialLayouts;
    debugPrint('Layout ripetuti durante la transizione: $repeatedLayouts');
    expect(repeatedLayouts, lessThanOrEqualTo(1));
    expect(tester.getSize(find.byWidget(weather)).width, initialWidth);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  for (final reduceMotion in [false, true]) {
    testWidgets(
      'transizione pagina fluida, reversibile, reduceMotion=$reduceMotion',
      (tester) async {
        var weatherVisible = false;
        var pageId = 'roma';
        late StateSetter update;
        final sharedKey = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduceMotion),
              child: StatefulBuilder(
                builder: (context, setState) {
                  update = setState;
                  return DashboardPageTransition(
                    showWeather: weatherVisible,
                    pageId: pageId,
                    child: SizedBox(
                      key: sharedKey,
                      width: 400,
                      height: weatherVisible ? 700 : 400,
                      child: Text(weatherVisible ? 'Meteo' : 'Ricerca'),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        update(() => weatherVisible = true);
        await tester.pump();
        double opacity() => tester
            .widget<FadeTransition>(
              find.byKey(const ValueKey('dashboard-page-fade')),
            )
            .opacity
            .value;
        expect(opacity(), reduceMotion ? 1 : lessThan(1));
        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 150));
        if (!reduceMotion)
          expect(opacity(), allOf(greaterThan(0), lessThan(1)));
        final translation = tester.widget<Transform>(
          find.byKey(const ValueKey('dashboard-page-translation')),
        );
        expect(translation.transform.storage[13], inInclusiveRange(0, 12));
        await tester.pump(const Duration(milliseconds: 400));
        update(() => pageId = 'helsinki');
        await tester.pump();
        expect(opacity(), reduceMotion ? 1 : lessThan(1));
        update(() => weatherVisible = false);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 600));
        expect(opacity(), 1);
        expect(find.text('Ricerca'), findsOneWidget);
        expect(find.text('Meteo'), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  for (final width in [320.0, 900.0, 1440.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'città lunga centrata e controlli separati: $width, testo $scale',
        (tester) async {
          tester.view.physicalSize = Size(width, 1200);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.pumpWidget(
            MaterialApp(
              home: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: DashboardLocationHeader(
                      caption: 'Località',
                      city: 'Helsinki, Uusimaa, Finlandia',
                      changeLocation: OutlinedButton.icon(
                        key: const ValueKey('change-place'),
                        onPressed: () {},
                        icon: const Icon(Icons.search),
                        label: const Text('Cambia località'),
                      ),
                      actions: [
                        IconButton(
                          key: const ValueKey('save-place'),
                          onPressed: () {},
                          icon: const Icon(Icons.star_outline),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          final title = tester.getRect(
            find.byKey(const ValueKey('weather-location-label')),
          );
          expect(title.center.dx, closeTo(width / 2, .5));
          for (final button in ['change-place', 'save-place']) {
            expect(
              title.overlaps(tester.getRect(find.byKey(ValueKey(button)))),
              isFalse,
            );
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  for (final reduceMotion in [false, true]) {
    testWidgets(
      'lo sfondo del browser non attiva frame Flutter, reduceMotion=$reduceMotion',
      (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reduceMotion),
            child: const Directionality(
              textDirection: TextDirection.ltr,
              child: BrandSkyBackground(child: SizedBox.expand()),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.binding.hasScheduledFrame, isFalse);
        await tester.pumpWidget(const SizedBox.shrink());
        expect(tester.takeException(), isNull);
      },
    );
  }
}

class _LayoutProbe extends SingleChildRenderObjectWidget {
  const _LayoutProbe({required this.onLayout, required super.child});
  final VoidCallback onLayout;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _LayoutCounter(onLayout);
}

class _LayoutCounter extends RenderProxyBox {
  _LayoutCounter(this.onLayout);
  final VoidCallback onLayout;

  @override
  void performLayout() {
    onLayout();
    super.performLayout();
  }
}
