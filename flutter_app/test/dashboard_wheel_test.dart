import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app_flutter/widgets/web_dashboard.dart';

void main() {
  Future<ScrollController> openPage(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: WebDashboardLayout(
          header: SizedBox(height: 80),
          search: SizedBox(height: 5000),
          content: SizedBox(),
          footer: SizedBox(),
          showWeather: false,
        ),
      ),
    );
    return tester
        .widget<SingleChildScrollView>(
          find.byKey(const ValueKey('web-dashboard-scroll')),
        )
        .controller!;
  }

  Future<void> send(
    WidgetTester tester,
    double distance, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  }) => tester.sendEventToBinding(
    PointerScrollEvent(
      kind: kind,
      position: const Offset(400, 300),
      scrollDelta: Offset(0, distance),
    ),
  );

  testWidgets(
    'il touchpad segue anche gesti ampi e cancella la coda della rotella',
    (tester) async {
      final controller = await openPage(tester);
      await send(tester, 100);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 45));
      final start = controller.offset;
      for (final delta in [28.0, 42.5, 16.0, -31.0, -4.5]) {
        final before = controller.offset;
        await send(tester, delta, kind: PointerDeviceKind.trackpad);
        expect(controller.offset, closeTo(before + delta, .01));
        await tester.pump(const Duration(milliseconds: 8));
      }
      await tester.pump(const Duration(milliseconds: 300));
      expect(controller.offset, closeTo(start + 51, .01));
    },
  );

  for (final hz in [60, 120]) {
    testWidgets('rotella irregolare a $hz Hz senza blocchi o picchi', (
      tester,
    ) async {
      final controller = await openPage(tester);
      final frame = Duration(microseconds: (1000000 / hz).round());
      final cycle = hz ~/ 5;
      final samples = <double>[];
      for (int i = 0; i < 10 * cycle; i++) {
        final before = controller.offset;
        if (i % cycle == 0 || i % cycle == cycle ~/ 3) {
          await send(tester, 100);
        }
        await tester.pump(frame);
        final distance = controller.offset - before;
        if (i >= cycle * 3) samples.add(distance);
      }
      final mean = 200 / cycle;
      final ordered = samples.toList()..sort();
      debugPrint(
        'Rotella a $hz Hz, pixel per frame a regime: '
        '${ordered.first.toStringAsFixed(2)}–${ordered.last.toStringAsFixed(2)}',
      );
      expect(samples, everyElement(inInclusiveRange(mean * .7, mean * 1.3)));
      await tester.pump(const Duration(milliseconds: 320));
      expect(controller.offset, closeTo(2000, .01));
    });
  }

  testWidgets(
    'la rotella parte al primo fotogramma e segue una sequenza rapida',
    (tester) async {
      final controller = await openPage(tester);
      const frame = Duration(microseconds: 16667);
      for (int i = 0; i < 18; i++) {
        await send(tester, 48);
        await tester.pump(frame);
        if (i == 0) expect(controller.offset, inExclusiveRange(0, 48));
      }
      expect(18 * 48 - controller.offset, lessThan(145));
      // Six frames at 60 Hz. A single pump of 100 ms simulates a stall.
      for (int i = 0; i < 6; i++) {
        await tester.pump(frame);
      }
      expect(controller.offset, closeTo(18 * 48, .01));
    },
  );

  testWidgets('un frame in ritardo non concentra il movimento in un salto', (
    tester,
  ) async {
    final controller = await openPage(tester);
    const frame = Duration(microseconds: 16667);
    for (int i = 0; i < 24; i++) {
      if (i % 4 == 0) await send(tester, 83);
      await tester.pump(frame);
    }
    final before = controller.offset;
    await tester.pump(const Duration(milliseconds: 84));
    debugPrint('Spostamento dopo 84 ms: ${controller.offset - before}');
    expect(controller.offset - before, inExclusiveRange(0, 35));
    await tester.pumpAndSettle(frame);
    expect(controller.offset, closeTo(6 * 83, .01));
  });

  testWidgets('più impulsi nello stesso frame e inversione immediata', (
    tester,
  ) async {
    final controller = await openPage(tester);
    const frame = Duration(microseconds: 16667);
    await send(tester, 120);
    await send(tester, 60);
    await send(tester, 120);
    await tester.pumpAndSettle(frame);
    expect(controller.offset, closeTo(300, .01));
    await send(tester, 100);
    await tester.pump(frame);
    await tester.pump(frame);
    final before = controller.offset;
    await send(tester, -120);
    await tester.pump(frame);
    expect(controller.offset, lessThan(before));
    await tester.pumpAndSettle(frame);
    expect(controller.offset, closeTo(before - 120, .01));
  });

  testWidgets('il trascinamento touch interrompe la rotella e segue il dito', (
    tester,
  ) async {
    final controller = await openPage(tester);
    await send(tester, 120);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    final gesture = await tester.startGesture(const Offset(380, 420));
    await gesture.moveBy(const Offset(0, -50));
    await tester.pump();
    final before = controller.offset;
    await gesture.moveBy(const Offset(0, -30));
    await tester.pump(const Duration(milliseconds: 16));
    expect(controller.offset - before, closeTo(30, .01));
    await gesture.up();
    await tester.pumpAndSettle();
  });

  for (final (amount, interval) in [
    (120.0, 100),
    (24.0, 50),
    (100.0, 150),
    (100.0, 200),
  ]) {
    testWidgets('rotella continua: $amount pixel ogni $interval ms', (
      tester,
    ) async {
      final controller = await openPage(tester);
      const frame = Duration(microseconds: 16667);
      final input = interval * 6 ~/ 100;
      final samples = <double>[];
      for (var i = 0; i < 10 * input; i++) {
        final before = controller.offset;
        if (i % input == 0) {
          await send(tester, amount);
        }
        await tester.pump(frame);
        final movement = controller.offset - before;
        expect(movement, greaterThanOrEqualTo(0));
        if (i >= input * 4) samples.add(movement);
      }
      final average = amount / input;
      final low = samples.reduce((a, b) => a < b ? a : b);
      final high = samples.reduce((a, b) => a > b ? a : b);
      await tester.pump(const Duration(milliseconds: 320));
      expect(controller.offset, closeTo(10 * amount, .01));
      expect(low, greaterThan(average * .6));
      expect(high, lessThan(average * 1.4));
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
  for (final reduced in [false, true]) {
    testWidgets('rotella dashboard, movimento ridotto $reduced', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: const WebDashboardLayout(
              header: SizedBox(key: ValueKey('brand'), height: 80),
              search: SizedBox(height: 3000),
              content: SizedBox(),
              footer: SizedBox(),
              showWeather: false,
            ),
          ),
        ),
      );
      final page = tester.widget<SingleChildScrollView>(
        find.byKey(const ValueKey('web-dashboard-scroll')),
      );
      final scroll = page.controller!;
      void checkHeaderGap() {
        final header = tester.getRect(find.byKey(const ValueKey('brand')));
        final viewport = tester.getRect(
          find.byKey(const ValueKey('web-dashboard-scroll')),
        );
        expect(viewport.top - header.bottom, 16);
      }

      checkHeaderGap();
      Future<void> wheel(double delta) async {
        await send(tester, delta);
        await tester.pump();
      }

      await wheel(120);
      await tester.pump(const Duration(milliseconds: 40));
      expect(scroll.offset, reduced ? equals(120) : inExclusiveRange(0, 120));
      final before = scroll.offset;
      await wheel(120);
      if (!reduced) {
        expect(scroll.offset, before);
        await tester.pump(const Duration(milliseconds: 16));
        expect(scroll.offset, inExclusiveRange(before, 120));
      }
      await wheel(120);
      await tester.pump(const Duration(milliseconds: 300));
      expect(scroll.offset, closeTo(360, 0.01));
      checkHeaderGap();
      await wheel(8);
      expect(scroll.offset, closeTo(368, 0.01));
      await wheel(120);
      await tester.pump(const Duration(milliseconds: 40));
      final mid = scroll.offset;
      await wheel(-100);
      await tester.pump(const Duration(milliseconds: 300));
      expect(scroll.offset, closeTo(mid - 100, 0.01));
      await wheel(9000);
      await tester.pump(const Duration(milliseconds: 300));
      expect(scroll.offset, scroll.position.maxScrollExtent);
      checkHeaderGap();
      await wheel(-140);
      scroll.jumpTo(0);
      await tester.pump(const Duration(milliseconds: 250));
      expect(scroll.offset, 0);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });
  }
}
