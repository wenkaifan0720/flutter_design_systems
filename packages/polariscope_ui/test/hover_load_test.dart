// A resting mouse loads the plastic softly: 0.15 of a full press at the
// pointer, its core a little narrower than a press's, and the load follows
// the pointer. Only the innermost part under it takes it (a key, a
// segment's track, a menu's row, a calendar's day), never the plate behind
// it; a press is the same load, risen. Today's mark is a dot under the number,
// never a ring round the day.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/surface.dart';

import 'support.dart';

List<RenderPolariscopeSurface> _surfaces(WidgetTester tester) => tester
    .renderObjectList<RenderPolariscopeSurface>(find.byType(PolariscopeSurface))
    .toList();

Rect _rectOf(RenderPolariscopeSurface s) =>
    s.localToGlobal(Offset.zero) & s.size;

List<PolariscopeLoad> _loads(RenderPolariscopeSurface s) =>
    s.stress?.loads ?? const <PolariscopeLoad>[];

Future<TestGesture> _rest(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(at);
  await _frames(tester);
  return mouse;
}

Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

/// The one surface a resting mouse loads, and its load.
(RenderPolariscopeSurface, PolariscopeLoad) _loaded(WidgetTester tester) {
  final held = [
    for (final s in _surfaces(tester))
      if (_loads(s).isNotEmpty) s,
  ];
  expect(held, hasLength(1), reason: 'one part takes the resting mouse');
  expect(_loads(held.single), hasLength(1));
  return (held.single, _loads(held.single).single);
}

/// A key's press core: from its shorter side, wider on a big key.
double _keyCore(Size s) {
  final c = math.max(9.0, math.min(20.0, s.shortestSide * 0.42));
  return s.width * s.height > 60000 ? c * 1.25 : c;
}

/// A plate's (and an item's) press core: a key's, at most a fingertip's.
double _plateCore(Size s) => math.min(_keyCore(s), 14);

/// The resting load on [s]: light, where the mouse is, no fingertip.
void _expectResting(
  RenderPolariscopeSurface s,
  PolariscopeLoad l,
  Offset at,
  double pressCore,
) {
  expect(l.tip, isFalse, reason: 'a resting load is no fingertip');
  expect(l.force, closeTo(0.15, 0.002), reason: 'its strength');
  expect(l.core, closeTo(0.85 * pressCore, 0.01), reason: 'its core');
  expect((l.position - s.globalToLocal(at)).distance, lessThan(0.5));
}

Widget _segmented() => SizedBox(
  width: 360,
  child: PolariscopeSegmentedButton<String>(
    expanded: true,
    options: const [
      PolariscopeToggleOption(value: 'a', label: 'Daily'),
      PolariscopeToggleOption(value: 'b', label: 'Weekdays'),
      PolariscopeToggleOption(value: 'c', label: 'Custom'),
    ],
    value: 'a',
    onChanged: (_) {},
  ),
);

Widget _keyOnCard() => PolariscopeCard(
  child: SizedBox(
    width: 400,
    height: 220,
    child: Center(
      child: PolariscopeButton(onPressed: () {}, child: const Text('Save')),
    ),
  ),
);

void main() {
  testWidgets('a key takes a light load where the mouse rests, and it '
      'follows the mouse; the card behind takes none', (tester) async {
    await tester.pumpWidget(host(_keyOnCard()));
    final at = tester.getCenter(find.text('Save')) + const Offset(9, 3);
    final mouse = await _rest(tester, at);
    final (s, l) = _loaded(tester);
    expect(s.mould.residual, greaterThan(0), reason: 'the key, not the card');
    _expectResting(s, l, at, _keyCore(s.size));
    await mouse.moveBy(const Offset(-14, 2));
    await tester.pump(const Duration(milliseconds: 50));
    final (s2, l2) = _loaded(tester);
    expect(identical(s2, s), isTrue);
    _expectResting(s, l2, at + const Offset(-14, 2), _keyCore(s.size));
  });

  testWidgets('a plate takes it at no more than a fingertip\'s core', (
    tester,
  ) async {
    await tester.pumpWidget(host(_keyOnCard()));
    final card = tester.getTopLeft(find.byType(PolariscopeCard));
    final at = card + const Offset(40, 40);
    await _rest(tester, at);
    final (s, l) = _loaded(tester);
    _expectResting(s, l, at, _plateCore(s.size));
  });

  testWidgets('a press is the resting load risen: it rises from it, and a '
      'release eases back to it while the mouse stays', (tester) async {
    await tester.pumpWidget(host(_keyOnCard()));
    final at = tester.getCenter(find.text('Save'));
    final mouse = await _rest(tester, at);
    final (key, resting) = _loaded(tester);
    void same(String what, double low, double high) {
      final loads = _loads(key);
      expect(loads, hasLength(1), reason: '$what: $loads');
      final l = loads.single;
      expect(l.tip, isFalse, reason: '$what: a fingertip');
      expect(l.core, closeTo(resting.core, 0.01), reason: '$what: core');
      expect(l.position, resting.position, reason: '$what: where');
      expect(l.force, inInclusiveRange(low, high), reason: '$what: force');
    }

    // Frame by frame: up from the resting load, never a jump, to a press's;
    // then back down to the resting load, the field the same throughout.
    Future<List<double>> forces(String what) async {
      final out = <double>[];
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        same(what, 0.15, 1.25);
        out.add(_loads(key).single.force);
      }
      return out;
    }

    await mouse.down(at);
    final up = await forces('pressing');
    final rising = up.where((f) => f > 0.16).toList();
    expect(rising.first, lessThan(1.0), reason: 'a jump to the press');
    for (var i = 1; i < up.length; i++) {
      expect(up[i], greaterThanOrEqualTo(up[i - 1] - 1e-9));
    }
    expect(up.last, closeTo(1.25, 0.01));
    await mouse.up();
    final down = await forces('easing back');
    expect(down.first, greaterThan(0.5), reason: 'a drop to the rest');
    for (var i = 1; i < down.length; i++) {
      expect(down[i], lessThanOrEqualTo(down[i - 1] + 1e-9));
    }
    expect(down.last, closeTo(0.15, 0.005));
    await mouse.moveTo(const Offset(1, 1));
    await tester.pumpAndSettle();
    for (final s in _surfaces(tester)) {
      expect(_loads(s), isEmpty);
    }
  });

  testWidgets('a press that chooses a day eases back to the resting load', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        PolariscopeCalendar(
          firstDate: DateTime(2026, 12, 1),
          lastDate: DateTime(2027, 12, 31),
          currentDate: DateTime(2026, 12, 13),
          onDateChanged: (_) {},
        ),
      ),
    );
    final at = tester.getCenter(find.text('17')) + const Offset(0, 6);
    final mouse = await _rest(tester, at);
    await mouse.down(at);
    await _frames(tester);
    await mouse.up();
    await tester.pump(const Duration(milliseconds: 16));
    // Chosen: the same plastic, the press still easing.
    final (_, easing) = _loaded(tester);
    expect(easing.force, greaterThan(0.5));
    await _frames(tester);
    final (_, l) = _loaded(tester);
    expect(l.force, closeTo(0.15, 0.005));
  });

  testWidgets('a touch, with no resting load, rises from none and relaxes to '
      'none', (tester) async {
    await tester.pumpWidget(host(_keyOnCard()));
    final at = tester.getCenter(find.text('Save'));
    final touch = await tester.startGesture(at);
    final seen = <double>[];
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      final held = [
        for (final s in _surfaces(tester))
          if (_loads(s).isNotEmpty) _loads(s).single,
      ];
      expect(held.length, lessThanOrEqualTo(1));
      if (held.isNotEmpty) {
        expect(held.single.tip, isFalse);
        seen.add(held.single.force);
      }
    }
    expect(seen.first, lessThan(1.0), reason: 'a jump to the press');
    expect(seen.last, closeTo(1.25, 0.01));
    await touch.up();
    await tester.pumpAndSettle();
    for (final s in _surfaces(tester)) {
      expect(_loads(s), isEmpty);
    }
  });

  testWidgets('a segment\'s track takes it where the mouse is', (tester) async {
    await tester.pumpWidget(host(_segmented()));
    final track = _surfaces(tester).first;
    final at = tester.getCenter(find.text('Custom')) + const Offset(20, 0);
    await _rest(tester, at);
    final (s, l) = _loaded(tester);
    expect(identical(s, track), isTrue);
    _expectResting(s, l, at, _plateCore(s.size));
  });

  testWidgets('a calendar\'s day takes it on its own plastic; a day that '
      'cannot be chosen takes none', (tester) async {
    await tester.pumpWidget(
      host(
        PolariscopeCalendar(
          firstDate: DateTime(2026, 12, 10),
          lastDate: DateTime(2027, 12, 31),
          currentDate: DateTime(2026, 12, 13),
          onDateChanged: (_) {},
        ),
      ),
    );
    final mouse = await _rest(tester, tester.getCenter(find.text('5')));
    for (final s in _surfaces(tester)) {
      expect(_loads(s), isEmpty, reason: 'a day out of range');
    }
    final at = tester.getCenter(find.text('17')) + const Offset(3, 2);
    await mouse.moveTo(at);
    await _frames(tester);
    final (s, l) = _loaded(tester);
    expect(s.mould.clear, isTrue, reason: "the day's own plastic");
    expect(s.mould.radius, greaterThanOrEqualTo(1e3), reason: 'round');
    _expectResting(s, l, at, _plateCore(s.size));
  });

  testWidgets('a chosen row takes it on its own plastic, under its print', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 320,
          child: PolariscopeListTile(
            selected: true,
            onTap: () {},
            title: const Text('Email'),
          ),
        ),
      ),
    );
    final at = tester.getCenter(find.text('Email'));
    await _rest(tester, at);
    final (s, l) = _loaded(tester);
    expect(s.mould.clear, isTrue);
    _expectResting(s, l, at, _plateCore(s.size));
  });

  testWidgets('a checkbox\'s label brings the mouse to its key: the resting '
      'load at the key\'s centre, at the pointer once over the key', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        PolariscopeCheckbox(
          value: false,
          onChanged: (_) {},
          label: const Text('Billable'),
        ),
      ),
    );
    final mouse = await _rest(tester, tester.getCenter(find.text('Billable')));
    final (key, l) = _loaded(tester);
    expect(l.force, closeTo(0.15, 0.002));
    expect(l.tip, isFalse);
    expect((l.position - key.size.center(Offset.zero)).distance, lessThan(0.5));
    final on = _rectOf(key).center + const Offset(3, 2);
    await mouse.moveTo(on);
    await _frames(tester);
    final (key2, l2) = _loaded(tester);
    expect(identical(key2, key), isTrue);
    expect((l2.position - key.globalToLocal(on)).distance, lessThan(0.5));
    // Back on the label, and off it.
    await mouse.moveTo(tester.getCenter(find.text('Billable')));
    await _frames(tester);
    expect(
      (_loaded(tester).$2.position - key.size.center(Offset.zero)).distance,
      lessThan(0.5),
    );
    await mouse.moveTo(const Offset(1, 1));
    await tester.pumpAndSettle();
    expect(_loads(key), isEmpty);
  });

  testWidgets('a range slider\'s thumb lies over its track: the mouse on it '
      'loads the track at its pin', (tester) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 320,
          child: PolariscopeRangeSlider(
            values: const PolariscopeRangeValues(0.2, 0.8),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    final track = _surfaces(tester).single;
    // The thumbs' centres: the track reaches half a thumb (16) past each end.
    final w = track.size.width;
    final pins = [
      for (final f in [0.2, 0.8]) Offset(16 + (w - 32) * f, 16),
    ];
    for (final (i, pin) in pins.indexed) {
      final mouse = await _rest(tester, track.localToGlobal(pin));
      final (s, l) = _loaded(tester);
      expect(identical(s, track), isTrue, reason: 'thumb $i');
      expect(l.force, closeTo(0.15, 0.002), reason: 'thumb $i');
      expect((l.position - pin).distance, lessThan(0.5), reason: 'thumb $i');
      await mouse.removePointer();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('under reduced motion it shows at once', (tester) async {
    await tester.pumpWidget(host(_segmented(), reduce: true));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Custom')));
    await tester.pump();
    expect(_loaded(tester).$2.force, closeTo(0.15, 0.002));
  });

  group('today is a dot under the number, clear of the rims', () {
    final today = DateTime(2026, 12, 13);

    // The dot: the one painting today's cell holds that is not a surface.
    Rect dotIn(WidgetTester tester) {
      final dot = tester
          .renderObjectList<RenderCustomPaint>(
            find.descendant(
              of: find.byType(PolariscopeCalendar),
              matching: find.byType(CustomPaint),
            ),
          )
          .where((r) {
            final c = r.localToGlobal(r.size.center(Offset.zero));
            return (c - tester.getCenter(find.text('13'))).distance < 20 &&
                r.size.width < 10;
          })
          .toList();
      expect(dot, hasLength(1), reason: "today's dot");
      return dot.single.localToGlobal(Offset.zero) & dot.single.size;
    }

    // The day's round piece: a dot inside it by 4 px or more is clear of
    // its rim, its print's rim and a range band's edges (the band is as
    // tall as the piece).
    void clearOfRims(WidgetTester tester, Rect dot) {
      final number = tester.getCenter(find.text('13'));
      final piece = _surfaces(tester)
          .where((s) => _rectOf(s).contains(number) && s.mould.radius >= 1e3)
          .map(_rectOf)
          .reduce((a, b) => a.width < b.width ? a : b);
      final r = piece.width / 2;
      final far = (dot.center - piece.center).distance + dot.width / 2;
      expect(far, lessThanOrEqualTo(r - 4), reason: 'dot against the rim');
      expect(dot.center.dy, greaterThan(number.dy + 6), reason: 'under it');
    }

    testWidgets('no ring round it', (tester) async {
      await tester.pumpWidget(
        host(
          PolariscopeCalendar(
            firstDate: DateTime(2026),
            lastDate: DateTime(2027, 12, 31),
            currentDate: today,
            selectedDate: DateTime(2026, 12, 20),
            onDateChanged: (_) {},
          ),
        ),
      );
      final number = tester.getCenter(find.text('13'));
      expect(
        _surfaces(tester).where(
          (s) =>
              s.mould.shape == MouldShape.ring && _rectOf(s).contains(number),
        ),
        isEmpty,
      );
      clearOfRims(tester, dotIn(tester));
    });

    testWidgets('chosen, on its print', (tester) async {
      await tester.pumpWidget(
        host(
          PolariscopeCalendar(
            firstDate: DateTime(2026),
            lastDate: DateTime(2027, 12, 31),
            currentDate: today,
            selectedDate: today,
            onDateChanged: (_) {},
          ),
        ),
      );
      clearOfRims(tester, dotIn(tester));
    });

    testWidgets('inside a range, on its band', (tester) async {
      await tester.pumpWidget(
        host(
          PolariscopeCalendar.range(
            firstDate: DateTime(2026),
            lastDate: DateTime(2027, 12, 31),
            currentDate: today,
            selectedRange: PolariscopeDateRange(
              start: DateTime(2026, 12, 10),
              end: DateTime(2026, 12, 16),
            ),
            onRangeChanged: (_) {},
          ),
        ),
      );
      clearOfRims(tester, dotIn(tester));
    });
  });
}
