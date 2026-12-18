// Small marks, measured off the pixels. A resting load has no point at its
// centre that reads apart from the load round it. An error notch's ring
// stands in the plastic ahead of the notch, clear of the cut's outline and
// of the words. A focused field's face is faint: focus reads as the lit edge
// band, never as a fill. A focused item inside a part (an accordion's
// heading) has no edge of its own: its box keeps a tint that shows.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

// The pane a field's text shows through (the package keeps the class to
// itself).
final Finder _fieldWindow = find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == 'FieldWindow',
);

// The room a field keeps at its start for an error notch.
const double _notchRoom = 14;

// What this file pins is the press, the hover and the marks on their own, as
// they were tuned: the bands every piece holds at rest are off.
final _day = PolariscopeThemeData.day(effects: _noBands);
final _night = PolariscopeThemeData.night(effects: _noBands);
const _noBands = PolariscopeEffects(bands: PolariscopeBands.none);

final _root = GlobalKey();
const _dpr = 2.0;

class _Shot {
  _Shot(this.origin, this.w, this.h, this.rgba);
  final Offset origin;
  final int w;
  final int h;
  final Uint8List rgba;

  int _i(Offset p) {
    final x = ((p.dx - origin.dx) * _dpr).floor().clamp(0, w - 1);
    final y = ((p.dy - origin.dy) * _dpr).floor().clamp(0, h - 1);
    return (y * w + x) * 4;
  }

  /// Relative luminance at [p] (logical).
  double l(Offset p) {
    final i = _i(p);
    double lin(int c) => math.pow(c / 255, 2.2).toDouble();
    return 0.2126 * lin(rgba[i]) +
        0.7152 * lin(rgba[i + 1]) +
        0.0722 * lin(rgba[i + 2]);
  }

  /// The spread of the sRGB channels at [p], 0 to 255.
  int chroma(Offset p) {
    final i = _i(p);
    final c = [rgba[i], rgba[i + 1], rgba[i + 2]];
    return c.reduce(math.max) - c.reduce(math.min);
  }

  /// The sRGB channels at [p].
  List<int> rgb(Offset p) {
    final i = _i(p);
    return [rgba[i], rgba[i + 1], rgba[i + 2]];
  }
}

Future<_Shot> _grab(WidgetTester tester, Rect r) async {
  final layer =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(_root)).debugLayer!
          as OffsetLayer;
  final image = (await tester.runAsync(
    () => layer.toImage(r, pixelRatio: _dpr),
  ))!;
  final data = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final out = _Shot(
    r.topLeft,
    image.width,
    image.height,
    data.buffer.asUint8List(),
  );
  image.dispose();
  return out;
}

Future<void> _host(WidgetTester tester, Brightness b, Widget child) async {
  expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
  tester.view
    ..physicalSize = const Size(800, 400)
    ..devicePixelRatio = _dpr;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _root,
      child: PolariscopeApp(
        theme: _day,
        darkTheme: _night,
        brightness: b,
        home: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(width: 300, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _frames(WidgetTester tester, [int n = 30]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

// The middle of the device pixel nearest [v], logical.
double _centred(double v) => (v * _dpr).floor() / _dpr + 0.5 / _dpr;

void main() {
  for (final brightness in Brightness.values) {
    final field = brightness == Brightness.dark ? 'night' : 'day';

    testWidgets('a resting load has no point at its centre by $field', (
      tester,
    ) async {
      await _host(
        tester,
        brightness,
        Align(
          alignment: AlignmentDirectional.centerStart,
          // Plastic with no words on it, and no moulding stress.
          child: PolariscopeButton.text(
            onPressed: () {},
            child: const SizedBox(width: 120, height: 24),
          ),
        ),
      );
      final key = tester.getRect(find.byType(PolariscopeButton));
      final at = Offset(_centred(key.center.dx), _centred(key.center.dy));
      final calm = await _grab(tester, Rect.fromCircle(center: at, radius: 6));
      final m = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await m.addPointer(location: Offset.zero);
      await m.moveTo(at);
      await _frames(tester);
      final s = await _grab(tester, Rect.fromCircle(center: at, radius: 6));
      await m.removePointer();
      // Round the centre, 1.5 px out: the load's own light.
      final round = [
        for (var a = 0; a < 8; a++)
          s.l(at + Offset.fromDirection(a * math.pi / 4, 1.5)),
      ];
      final mean = round.reduce((a, b) => a + b) / round.length;
      expect(
        (mean - calm.l(at)).abs(),
        greaterThan(0.05),
        reason: '$field: the load shows',
      );
      // No device pixel round the centre stands apart from its four
      // neighbours: the load runs smoothly through it.
      double lap(Offset c) =>
          s.l(c) -
          (s.l(c + const Offset(0.5, 0)) +
                  s.l(c - const Offset(0.5, 0)) +
                  s.l(c + const Offset(0, 0.5)) +
                  s.l(c - const Offset(0, 0.5))) /
              4;
      for (var dx = -0.5; dx <= 0.5; dx += 0.5) {
        for (var dy = -0.5; dy <= 0.5; dy += 0.5) {
          expect(
            lap(at + Offset(dx, dy)).abs(),
            lessThan(0.03),
            reason: '$field: at the centre ($dx, $dy) against round it',
          );
        }
      }
    });

    testWidgets('an error notch\'s ring clears its outline and the words '
        'by $field', (tester) async {
      await _host(
        tester,
        brightness,
        const PolariscopePasswordField(
          label: 'Confirm',
          hintText: 'Type it again',
          errorText: 'The passwords differ.',
        ),
      );
      final rect = tester.getRect(_fieldWindow);
      final s = await _grab(tester, rect);
      // The notch's root: 1.2 sizes into the edge, its size 0.3 of the
      // field's height, 3.5 to 4.
      final root = 1.2 * (rect.height * 0.3).clamp(3.5, 4.0);
      final ring = <double>[];
      for (var dy = -4.0; dy <= 4; dy += 0.5) {
        // Past the straight edge's own band, up to where the words begin.
        for (var x = 3.0; x < _notchRoom + 4; x += 0.5) {
          final p = Offset(rect.left + x, rect.center.dy + dy);
          if (s.chroma(p) > 60) ring.add(x);
        }
      }
      expect(ring, isNotEmpty, reason: '$field: the notch\'s ring');
      expect(
        ring.reduce(math.min),
        greaterThanOrEqualTo(root + 1),
        reason: '$field: clear of the cut\'s outline (root $root px in)',
      );
      expect(
        ring.reduce(math.max),
        lessThanOrEqualTo(_notchRoom - 2),
        reason: '$field: clear of the words',
      );
    });

    testWidgets('a focused item\'s box shows by $field', (tester) async {
      await _host(
        tester,
        brightness,
        const PolariscopeAccordion<String>(
          children: [
            PolariscopeDisclosure(
              value: 'a',
              title: Text('Tracking'),
              child: Text('Start and stop the timer.'),
            ),
            PolariscopeDisclosure(
              value: 'b',
              title: Text('Reports'),
              child: Text('Weekly totals per client.'),
            ),
          ],
        ),
      );
      final heading = tester.getRect(find.text('Tracking'));
      final whole = tester.getRect(find.byType(PolariscopeAccordion<String>));
      // Past the heading's words, short of its chevron.
      final at = Offset(whole.left + whole.width * 0.6, heading.center.dy);
      final rest = (await _grab(tester, whole)).rgb(at);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _frames(tester);
      final focused = (await _grab(tester, whole)).rgb(at);
      final delta = [for (var i = 0; i < 3; i++) (focused[i] - rest[i]).abs()]
          .reduce(math.max);
      // An item's share of the tint: by night about 100 levels, by day 25;
      // a face's would leave about 50 and 7.
      expect(
        delta,
        greaterThanOrEqualTo(brightness == Brightness.dark ? 80 : 16),
        reason: '$field: the heading $rest focused $focused',
      );
    });

    testWidgets('a focused field\'s face stays faint by $field', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await _host(tester, brightness, PolariscopeTextField(focusNode: node));
      final rect = tester.getRect(_fieldWindow);
      final at = Offset(rect.right - 40, rect.center.dy);
      final rest = (await _grab(tester, rect)).rgb(at);
      node.requestFocus();
      await _frames(tester);
      final s = await _grab(tester, rect);
      final focused = s.rgb(at);
      final delta = [for (var i = 0; i < 3; i++) (focused[i] - rest[i]).abs()]
          .reduce(math.max);
      // A quarter of the old share: by night (5, 6, 7) goes to about
      // (5, 33, 59), by day (235, 234, 229) to about (228, 229, 227).
      expect(
        delta,
        lessThanOrEqualTo(brightness == Brightness.dark ? 64 : 16),
        reason: '$field: the face $rest focused $focused',
      );
      // The edge band takes the tint in full.
      final band = [
        for (var x = 0.5; x < 4; x += 0.5)
          s.chroma(Offset(rect.left + rect.width / 2, rect.top + x)),
      ].reduce(math.max);
      expect(band, greaterThan(delta), reason: '$field: the edge band');
    });
  }
}
