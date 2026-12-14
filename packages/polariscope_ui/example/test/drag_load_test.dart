// Every part a pointer drags carries the press's load with the pointer:
// taken where the part is grabbed (a slider's knob, a range's pin, a dial's
// figures, a wheel's drum over its lens, a ruler's strip, a carousel's
// slide, a split view's handle, a colour area's thumb) and kept on the
// pointer, frame by frame. A drag that leaves the part keeps its load on
// the plastic nearest the pointer.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

/// The pressing loads (risen past a hover's) now, in global coordinates.
List<Offset> _presses(WidgetTester tester) => [
  for (final r in tester.allRenderObjects)
    if (r is RenderBox &&
        r.attached &&
        r.hasSize &&
        r.runtimeType.toString() == 'RenderPolariscopeSurface')
      for (final p in r.toDiagnosticsNode().getProperties())
        if (p.name == 'loads')
          for (final l
              in (p.value as Iterable<PolariscopeLoad>?) ??
                  const <PolariscopeLoad>[])
            if (l.force >= 1) r.localToGlobal(l.position),
];

double _nearest(WidgetTester tester, Offset p) =>
    _presses(tester)
        .map((l) => (l - p).distance)
        .fold(double.infinity, (a, b) => a < b ? a : b);

Future<void> _host(WidgetTester tester, Widget child) async {
  expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
  tester.view
    ..physicalSize = const Size(900, 700)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    PolariscopeApp(
      home: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(width: 420, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Grabs [part] at [grab] (from its box's top left) and drags it by [step]
/// six times: from the third step on, the press is on the pointer.
Future<void> _drag(
  WidgetTester tester,
  String part,
  Widget child,
  Finder find,
  Offset Function(Rect box) grab, {
  Offset step = const Offset(10, 0),
}) async {
  await _host(tester, child);
  final box = tester.getRect(find.first);
  var p = grab(box);
  final m = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await m.addPointer(location: p);
  await tester.pump();
  await m.down(p);
  await tester.pump(const Duration(milliseconds: 50));
  for (var k = 0; k < 6; k++) {
    p += step;
    await m.moveTo(p);
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    if (k >= 2) {
      expect(
        _nearest(tester, p),
        lessThan(1.5),
        reason: '$part, step $k: the press at the pointer $p',
      );
    }
  }
  await m.up();
  await m.removePointer();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a slider by its knob', (tester) async {
    var v = 0.3;
    await _drag(
      tester,
      'slider',
      StatefulBuilder(
        builder: (context, set) =>
            PolariscopeSlider(value: v, onChanged: (x) => set(() => v = x)),
      ),
      find.byType(PolariscopeSlider),
      (b) => Offset(b.left + 16 + (b.width - 32) * 0.3, b.center.dy),
    );
  });

  for (final (pin, at) in [('start', 0.2), ('end', 0.7)]) {
    testWidgets('a range slider by its $pin pin', (tester) async {
      var r = const PolariscopeRangeValues(0.2, 0.7);
      await _drag(
        tester,
        'range $pin',
        StatefulBuilder(
          builder: (context, set) => PolariscopeRangeSlider(
            values: r,
            onChanged: (x) => set(() => r = x),
          ),
        ),
        find.byType(PolariscopeRangeSlider),
        (b) => Offset(b.left + 16 + (b.width - 32) * at, b.center.dy),
        step: Offset(pin == 'start' ? -8 : 8, 0),
      );
    });
  }

  for (final (where, at) in [
    ('value', const Offset(0.5, 0.5)),
    ('bezel', const Offset(0.5, 0.07)),
  ]) {
    testWidgets('a dial by its $where', (tester) async {
      var d = 40.0;
      await _drag(
        tester,
        'dial $where',
        Center(
          child: StatefulBuilder(
            builder: (context, set) => PolariscopeDialPicker(
              value: d,
              onChanged: (x) => set(() => d = x),
            ),
          ),
        ),
        find.byType(PolariscopeDialPicker),
        (b) => b.topLeft + Offset(b.width * at.dx, b.height * at.dy),
        step: const Offset(6, 6),
      );
    });
  }

  testWidgets('a wheel by its drum over the lens', (tester) async {
    var sel = const [1, 30];
    await _drag(
      tester,
      'wheel',
      StatefulBuilder(
        builder: (context, set) => PolariscopeWheelPicker(
          selection: sel,
          onChanged: (x) => set(() => sel = x),
          columns: [
            PolariscopeWheelColumn(itemCount: 24, itemLabel: (i) => '$i h'),
            PolariscopeWheelColumn(itemCount: 60, itemLabel: (i) => '$i min'),
          ],
        ),
      ),
      find.byType(PolariscopeWheelPicker),
      (b) => Offset(b.left + b.width / 4, b.center.dy),
      step: const Offset(0, 3),
    );
  });

  testWidgets('a ruler by its strip', (tester) async {
    var w = 70.0;
    await _drag(
      tester,
      'ruler',
      StatefulBuilder(
        builder: (context, set) => PolariscopeRulerPicker(
          value: w,
          min: 30,
          max: 160,
          step: 0.5,
          majorEvery: 10,
          onChanged: (x) => set(() => w = x),
        ),
      ),
      find.byType(PolariscopeRulerPicker),
      (b) => b.center,
    );
  });

  testWidgets('a carousel by its slide', (tester) async {
    await _drag(
      tester,
      'carousel',
      SizedBox(
        height: 200,
        child: PolariscopeCarousel(
          itemCount: 3,
          itemBuilder: (context, i) => Center(child: Text('Slide $i')),
        ),
      ),
      find.byType(PolariscopeCarousel),
      (b) => b.center,
      step: const Offset(-12, 0),
    );
  });

  testWidgets('a split view by its handle', (tester) async {
    var f = 0.5;
    await _drag(
      tester,
      'split',
      SizedBox(
        height: 200,
        child: StatefulBuilder(
          builder: (context, set) => PolariscopeSplitView(
            fraction: f,
            onChanged: (x) => set(() => f = x),
            first: const Text('Folders'),
            second: const Text('Contents'),
          ),
        ),
      ),
      find.byType(PolariscopeSplitView),
      (b) => b.center,
    );
  });

  testWidgets('a colour area by its thumb', (tester) async {
    var c = const Color(0xFF3366AA);
    await _drag(
      tester,
      'colour',
      StatefulBuilder(
        builder: (context, set) => PolariscopeColorPicker(
          value: c,
          onChanged: (x) => set(() => c = x),
        ),
      ),
      find.byType(PolariscopeColorPicker),
      (b) => b.center,
    );
  });

  testWidgets('a drag off a slider keeps its load on the track', (
    tester,
  ) async {
    var v = 0.3;
    await _host(
      tester,
      StatefulBuilder(
        builder: (context, set) =>
            PolariscopeSlider(value: v, onChanged: (x) => set(() => v = x)),
      ),
    );
    final box = tester.getRect(find.byType(PolariscopeSlider));
    var p = Offset(box.left + 16 + (box.width - 32) * v, box.center.dy);
    final m = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await m.addPointer(location: p);
    await m.down(p);
    for (var k = 0; k < 6; k++) {
      p += const Offset(10, -8);
      await m.moveTo(p);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 16));
    }
    // 32 px above the track's middle, 16 above its top edge.
    final kept = Offset(p.dx, box.top);
    expect(
      _nearest(tester, kept),
      lessThan(1.5),
      reason: 'the load on the track\'s edge under the pointer $p',
    );
    await m.up();
    await m.removePointer();
    await tester.pumpAndSettle();
  });
}
