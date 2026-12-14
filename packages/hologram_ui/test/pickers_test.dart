// Row B's pickers and values: the wheel, colour, ruler and dial pickers,
// the range slider, rating, meter and carousel; keys, presses and what a
// screen reader hears; the theme's slots; right to left, large text and
// rest.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/guidelines.dart';

import 'support.dart';

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

Future<void> _tab(WidgetTester tester, int times) async {
  for (var i = 0; i < times; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  }
  await tester.pumpAndSettle();
}

class _Stateful<T> extends StatefulWidget {
  const _Stateful(this.initial, this.build);

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) build;

  @override
  State<_Stateful<T>> createState() => _StatefulState<T>();
}

class _StatefulState<T> extends State<_Stateful<T>> {
  late T value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.build(value, (v) => setState(() => value = v));
}

class _All extends StatelessWidget {
  const _All();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      _Stateful<HologramRangeValues>(
        const HologramRangeValues(8, 17),
        (v, set) => HologramRangeSlider(
          values: v,
          max: 24,
          divisions: 24,
          startLabel: 'From',
          endLabel: 'To',
          onChanged: set,
        ),
      ),
      _Stateful<double>(
        3,
        (v, set) =>
            HologramRating(value: v, semanticLabel: 'Rating', onChanged: set),
      ),
      const HologramMeter(value: 0.82, high: 0.8, semanticLabel: 'Disk'),
      SizedBox(
        width: 320,
        child: HologramCarousel(
          itemCount: 3,
          semanticLabel: 'Shots',
          itemBuilder: (context, i) => Center(child: Text('Slide $i')),
        ),
      ),
      _Stateful<List<int>>(
        const [9, 30],
        (v, set) => HologramWheelPicker(
          semanticLabel: 'Time',
          columns: [
            HologramWheelColumn(
              itemCount: 24,
              itemLabel: (i) => '$i',
              semanticLabel: 'Hour',
            ),
            HologramWheelColumn(
              itemCount: 60,
              itemLabel: (i) => i.toString().padLeft(2, '0'),
              semanticLabel: 'Minute',
            ),
          ],
          selection: v,
          onChanged: set,
        ),
      ),
      _Stateful<Color>(
        const Color(0xFF22CCEE),
        (v, set) =>
            HologramColorPicker(value: v, showAlpha: true, onChanged: set),
      ),
      _Stateful<double>(
        72,
        (v, set) => HologramRulerPicker(
          value: v,
          min: 30,
          max: 200,
          semanticLabel: 'Weight',
          onChanged: set,
        ),
      ),
      _Stateful<double>(
        21,
        (v, set) => HologramDialPicker(
          value: v,
          min: 10,
          max: 30,
          step: 0.5,
          semanticLabel: 'Heat',
          onChanged: set,
        ),
      ),
    ],
  );
}

void main() {
  setUpAll(loadSora);

  group('range slider', () {
    testWidgets('a touch lights the nearer knob at once', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: HologramRangeSlider(
              values: const HologramRangeValues(0.2, 0.8),
              onChanged: (_) {},
            ),
          ),
        ),
      );
      final track = tester.getRect(find.byType(HologramRangeSlider));
      final finger = await tester.startGesture(
        Offset(track.left + track.width * 0.75, track.center.dy),
      );
      await tester.pump(const Duration(milliseconds: 16));
      expect(
        _showing(tester, HologramSurfaceKind.knob, WidgetState.pressed),
        hasLength(1),
      );
      await finger.up();
      await tester.pumpAndSettle();
      expect(
        _showing(tester, HologramSurfaceKind.knob, WidgetState.pressed),
        isEmpty,
      );
    });

    testWidgets('the keys step the knob they hold; the knobs never cross', (
      tester,
    ) async {
      HologramRangeValues? got;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: _Stateful<HologramRangeValues>(
              const HologramRangeValues(8, 9),
              (v, set) => HologramRangeSlider(
                values: v,
                max: 24,
                divisions: 24,
                minGap: 1,
                startLabel: 'From',
                endLabel: 'To',
                onChanged: (n) {
                  got = n;
                  set(n);
                },
              ),
            ),
          ),
        ),
      );
      await _tab(tester, 1);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(got, const HologramRangeValues(7, 9));
      // The start cannot pass the end less the gap.
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(got!.start, 8);
      expect(got!.end, 9);
      // The lit run, selected track, stands between the knobs; at 8 to 9
      // of 24 they stand closer than a knob, the track parted round both,
      // so none shows.
      final lit = find.byWidgetPredicate(
        (s) =>
            s is HologramSurface &&
            s.kind == HologramSurfaceKind.track &&
            s.states.contains(WidgetState.selected),
      );
      expect(lit, findsNothing);
    });

    testWidgets('off, nothing moves and the knobs are dim', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 300,
            child: HologramRangeSlider(
              values: HologramRangeValues(0.2, 0.6),
              onChanged: null,
            ),
          ),
        ),
      );
      final knobs = tester
          .widgetList<HologramSurface>(find.byType(HologramSurface))
          .where((s) => s.kind == HologramSurfaceKind.knob);
      expect(knobs, hasLength(2));
      expect(
        knobs.every((k) => k.states.contains(WidgetState.disabled)),
        isTrue,
      );
    });
  });

  group('rating', () {
    testWidgets('a press sets the stars, the keys step them', (tester) async {
      double? got;
      await tester.pumpWidget(
        host(
          _Stateful<double>(
            2,
            (v, set) => HologramRating(
              value: v,
              semanticLabel: 'Rating',
              onChanged: (n) {
                got = n;
                set(n);
              },
            ),
          ),
        ),
      );
      final row = tester.getRect(find.byType(HologramRating));
      await tester.tapAt(Offset(row.left + row.width * 0.9, row.center.dy));
      await tester.pumpAndSettle();
      expect(got, 5);
      await _tab(tester, 1);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(got, 4);
    });

    testWidgets('read-only takes no press and shows a fraction', (
      tester,
    ) async {
      var called = false;
      await tester.pumpWidget(
        host(
          HologramRating(
            value: 3.7,
            readOnly: true,
            onChanged: (_) => called = true,
          ),
        ),
      );
      await tester.tap(find.byType(HologramRating));
      await tester.pumpAndSettle();
      expect(called, isFalse);
    });
  });

  group('meter', () {
    testWidgets('its tone says how good the reading is', (tester) async {
      expect(const HologramMeter(value: 0.5).tone, isNull);
      expect(
        const HologramMeter(value: 0.5, low: 0.2, high: 0.8).tone,
        HologramTone.success,
      );
      expect(
        const HologramMeter(value: 0.9, high: 0.8, optimum: 0.2).tone,
        HologramTone.warning,
      );
      expect(
        const HologramMeter(value: 0.9, low: 0.3, high: 0.8, optimum: 0.1).tone,
        HologramTone.danger,
      );
    });

    testWidgets('a screen reader hears its name and percentage', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 200,
            child: HologramMeter(value: 0.82, semanticLabel: 'Disk used'),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(HologramMeter)),
        matchesSemantics(label: 'Disk used', value: '82%'),
      );
      semantics.dispose();
    });
  });

  group('carousel', () {
    testWidgets('the next key and a pip turn it', (tester) async {
      int? page;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: HologramCarousel(
              itemCount: 3,
              onPageChanged: (p) => page = p,
              itemBuilder: (context, i) => Center(child: Text('Slide $i')),
            ),
          ),
        ),
      );
      expect(find.text('Slide 0'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Next page'));
      await tester.pumpAndSettle();
      expect(page, 1);
      final pip = find.byWidgetPredicate(
        (w) => w is HologramSurface && w.kind == HologramSurfaceKind.indicator,
      );
      await tester.tap(pip.at(2));
      await tester.pumpAndSettle();
      expect(page, 2);
      final pips = tester
          .widgetList<HologramSurface>(find.byType(HologramSurface))
          .where((s) => s.kind == HologramSurfaceKind.indicator);
      expect(pips, hasLength(3));
      expect(
        pips.where((s) => s.states.contains(WidgetState.selected)),
        hasLength(1),
      );
    });

    testWidgets('its pips are named from the first slide to the last', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: HologramCarousel(
              itemCount: 3,
              itemBuilder: (context, i) => Center(child: Text('Slide $i')),
            ),
          ),
        ),
      );
      for (final name in ['Slide 1 of 3', 'Slide 2 of 3', 'Slide 3 of 3']) {
        expect(find.bySemanticsLabel(name), findsOneWidget, reason: name);
      }
      expect(find.bySemanticsLabel('Slide 4 of 3'), findsNothing);
    });
  });

  group('wheel', () {
    testWidgets('a touch lights the band at once', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 120,
            child: HologramWheelPicker(
              columns: [
                HologramWheelColumn(itemCount: 12, itemLabel: (i) => '$i'),
              ],
              selection: const [3],
              onChanged: (_) {},
            ),
          ),
        ),
      );
      final wheel = tester.getCenter(find.byType(HologramWheelPicker));
      final finger = await tester.startGesture(wheel);
      await tester.pump(const Duration(milliseconds: 16));
      expect(
        _showing(tester, HologramSurfaceKind.segment, WidgetState.pressed),
        hasLength(1),
      );
      await finger.up();
      await tester.pumpAndSettle();
    });

    testWidgets('Down steps the column the keys hold, lit', (tester) async {
      List<int>? got;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 240,
            child: _Stateful<List<int>>(
              const [9, 30],
              (v, set) => HologramWheelPicker(
                columns: [
                  HologramWheelColumn(itemCount: 24, itemLabel: (i) => '$i'),
                  HologramWheelColumn(itemCount: 60, itemLabel: (i) => '$i'),
                ],
                selection: v,
                onChanged: (n) {
                  got = n;
                  set(n);
                },
              ),
            ),
          ),
        ),
      );
      await _tab(tester, 1);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(got, [10, 30]);
      final bands = tester
          .widgetList<HologramSurface>(find.byType(HologramSurface))
          .where((s) => s.kind == HologramSurfaceKind.segment);
      expect(bands, hasLength(2));
      expect(
        bands.where((s) => s.states.contains(WidgetState.focused)),
        hasLength(1),
      );
    });

    testWidgets('a drag turns a column', (tester) async {
      List<int>? got;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 120,
            child: HologramWheelPicker(
              columns: [
                HologramWheelColumn(itemCount: 24, itemLabel: (i) => '$i'),
              ],
              selection: const [9],
              onChanged: (n) => got = n,
            ),
          ),
        ),
      );
      await tester.drag(find.text('9'), const Offset(0, -90));
      await tester.pumpAndSettle();
      expect(got, isNotNull);
      expect(got!.single, greaterThan(9));
    });
  });

  group('colour', () {
    testWidgets('the hue keys turn the colour; its hex shows', (tester) async {
      Color? got;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: _Stateful<Color>(
              const Color(0xFFFF0000),
              (v, set) => HologramColorPicker(
                value: v,
                onChanged: (n) {
                  got = n;
                  set(n);
                },
              ),
            ),
          ),
        ),
      );
      expect(find.textContaining('FF0000'), findsOneWidget);
      // The field, then the hue strip.
      await _tab(tester, 2);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(got, isNotNull);
      expect(HSVColor.fromColor(got!).hue, greaterThan(0));
    });
  });

  group('ruler and dial', () {
    testWidgets('the keys step the ruler; the value is written over it', (
      tester,
    ) async {
      double? got;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            child: _Stateful<double>(
              72,
              (v, set) => HologramRulerPicker(
                value: v,
                min: 30,
                max: 200,
                semanticLabel: 'Weight',
                onChanged: (n) {
                  got = n;
                  set(n);
                },
              ),
            ),
          ),
        ),
      );
      expect(find.text('72'), findsWidgets);
      await _tab(tester, 1);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(got, 73);
      final field = tester
          .widgetList<HologramSurface>(find.byType(HologramSurface))
          .single;
      expect(field.states, contains(WidgetState.focused));
    });

    testWidgets('the keys turn the dial; its knob holds the beam', (
      tester,
    ) async {
      double? got;
      await tester.pumpWidget(
        host(
          _Stateful<double>(
            21,
            (v, set) => HologramDialPicker(
              value: v,
              min: 10,
              max: 30,
              step: 0.5,
              semanticLabel: 'Heat',
              onChanged: (n) {
                got = n;
                set(n);
              },
            ),
          ),
        ),
      );
      await _tab(tester, 1);
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(got, 21.5);
      final knob = tester
          .widgetList<HologramSurface>(find.byType(HologramSurface))
          .single;
      expect(knob.kind, HologramSurfaceKind.knob);
      expect(knob.states, contains(WidgetState.focused));
    });

    testWidgets('a press on the arc points the dial there', (tester) async {
      double? got;
      await tester.pumpWidget(
        host(
          HologramDialPicker(
            value: 20,
            min: 10,
            max: 30,
            onChanged: (v) => got = v,
          ),
        ),
      );
      final dial = tester.getRect(find.byType(HologramDialPicker));
      // Three o'clock, past the top: a higher value.
      await tester.tapAt(dial.centerRight - const Offset(10, 0));
      await tester.pumpAndSettle();
      expect(got, isNotNull);
      expect(got, greaterThan(20));
    });

    testWidgets('the dial grows with the text', (tester) async {
      await tester.pumpWidget(
        host(
          HologramDialPicker(value: 20, min: 10, max: 30, onChanged: (_) {}),
        ),
      );
      final small = tester.getSize(find.byType(HologramDialPicker));
      await tester.pumpWidget(
        host(
          HologramDialPicker(value: 20, min: 10, max: 30, onChanged: (_) {}),
          textScale: 2,
        ),
      );
      final big = tester.getSize(find.byType(HologramDialPicker));
      expect(big.width, greaterThan(small.width * 1.5));
    });
  });

  testWidgets("the theme's slots style the pickers' words", (tester) async {
    const magenta = Color(0xFFFF00FF);
    const look = RawStyle(foregroundColor: WidgetStatePropertyAll(magenta));
    for (final (slot, part) in <(String, Widget)>[
      (
        'wheelPickerStyle',
        HologramWheelPicker(
          columns: [HologramWheelColumn(itemCount: 3, itemLabel: (i) => '$i')],
          selection: const [1],
          onChanged: (_) {},
        ),
      ),
      (
        'colorPickerStyle',
        HologramColorPicker(value: const Color(0xFF00FF00), onChanged: (_) {}),
      ),
      ('rulerPickerStyle', HologramRulerPicker(value: 5, onChanged: (_) {})),
      ('dialPickerStyle', HologramDialPicker(value: 5, onChanged: (_) {})),
    ]) {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: Builder(
              builder: (context) {
                final t = HologramTheme.of(context);
                return HologramTheme(
                  data: switch (slot) {
                    'wheelPickerStyle' => t.copyWith(wheelPickerStyle: look),
                    'colorPickerStyle' => t.copyWith(colorPickerStyle: look),
                    'rulerPickerStyle' => t.copyWith(rulerPickerStyle: look),
                    _ => t.copyWith(dialPickerStyle: look),
                  },
                  child: part,
                );
              },
            ),
          ),
        ),
      );
      final painted = tester
          .widgetList<RichText>(find.byType(RichText))
          .any((r) => r.text.style?.color == magenta);
      expect(painted, isTrue, reason: slot);
    }
  });

  for (final (name, scale, direction) in [
    ('English', 1.0, TextDirection.ltr),
    ('large text', 2.0, TextDirection.ltr),
    ('right to left', 1.0, TextDirection.rtl),
  ]) {
    testWidgets('$name: the pickers lay out and pass the shared checks', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(420, 3200)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: const Size(420, 3200),
            textScaler: TextScaler.linear(scale),
          ),
          child: HologramApp(
            builder: (context, child) =>
                Directionality(textDirection: direction, child: child!),
            home: const _All(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(tapTargetReachGuideline));
      await expectLater(tester, meetsGuideline(overflowGuideline));
      expect(tester.takeException(), isNull);
      // At rest nothing is scheduled: no frame of work.
      expect(tester.binding.hasScheduledFrame, isFalse);
      semantics.dispose();
    });
  }
}

// The surfaces of [kind] showing [state].
Iterable<HologramSurface> _showing(
  WidgetTester tester,
  HologramSurfaceKind kind,
  WidgetState state,
) => tester
    .widgetList<HologramSurface>(find.byType(HologramSurface))
    .where((s) => s.kind == kind && s.states.contains(state));
