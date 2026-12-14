// The hover cue: a resting mouse shows the hovered piece's fine rim and
// never loads the plastic. A piece of a one-piece part (a segment, a tab, a
// bar's place) shows it on its own box, laid over the part and drawn only
// where it differs from it, so a press there still loads the part and shows
// through. Today's mark is a dot under the number, so a ring round a day is
// only ever the pointer's cue.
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

Future<TestGesture> _rest(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(at);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
  return mouse;
}

Widget _segmented() => SizedBox(
  width: 360,
  child: PolariscopeSegmented<String>(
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

void main() {
  testWidgets('a segment shows the cue on its own box, laid over the track', (
    tester,
  ) async {
    await tester.pumpWidget(host(_segmented()));
    final track = _surfaces(tester).first;
    final segment = Rect.fromLTWH(
      _rectOf(track).left + 240,
      _rectOf(track).top,
      120,
      _rectOf(track).height,
    );
    await _rest(tester, tester.getCenter(find.text('Custom')));
    final cued = _surfaces(tester).where((s) => s.cue > 0).toList();
    expect(cued, hasLength(1));
    final cue = cued.single;
    expect(cue.mould.overlay, isTrue);
    expect(cue.cue, 1);
    // Its own box (the segment's, its rim kept inside it), not the track's.
    expect(_rectOf(cue), rectMoreOrLessEquals(segment.deflate(3)));
    // A part over another's plastic: shape -1 in the program.
    expect(cue.debugUniforms[3], -1);
    // A resting mouse loads nothing, the track included.
    for (final s in _surfaces(tester)) {
      expect(s.stress?.loads ?? const <PolariscopeLoad>[], isEmpty);
    }
  });

  testWidgets('a press under the cue loads the track, never the cue', (
    tester,
  ) async {
    await tester.pumpWidget(host(_segmented()));
    final track = _surfaces(tester).first;
    final at = tester.getCenter(find.text('Custom')) + const Offset(30, 0);
    final mouse = await _rest(tester, at);
    await mouse.down(at);
    await tester.pump(const Duration(milliseconds: 100));
    expect(track.stress!.loads, isNotEmpty);
    final cue = _surfaces(tester)
        .singleWhere((s) => s.mould.overlay && _rectOf(s).contains(at));
    expect(cue.cue, 1);
    expect(cue.stress!.loads, isEmpty);
    await mouse.up();
  });

  testWidgets('a labelled control shows the cue on its key from its label', (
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
    final key = _surfaces(tester).single;
    expect(key.cue, 0);
    await _rest(tester, tester.getCenter(find.text('Billable')));
    expect(key.cue, 1);
    expect(key.stress!.loads, isEmpty);
  });

  testWidgets('a piece that cannot be worked shows no cue', (tester) async {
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
    expect(_surfaces(tester).where((s) => s.cue > 0), isEmpty);
    await mouse.moveTo(tester.getCenter(find.text('17')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_surfaces(tester).where((s) => s.cue > 0), hasLength(1));
  });

  testWidgets('under reduced motion the cue shows at once', (tester) async {
    await tester.pumpWidget(host(_segmented(), reduce: true));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Custom')));
    await tester.pump();
    expect(_surfaces(tester).where((s) => s.cue == 1), hasLength(1));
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

    testWidgets('no ring: the ring is the cue alone', (tester) async {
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
