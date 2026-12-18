// A press is the resting mouse's load risen: measured off the pixels of a
// list row under the mouse, by night and by day. Along a ray out from the
// pointer the light must rise and fall (bands of interference colour), reach
// at least as far as the resting load's glow, and fall away softly past the
// last band: no steep end that would draw a disc round the pointer. (The
// resting load itself: hover_pixels_test.dart.)
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

// What this file pins is the press, the hover and the marks on their own, as
// they were tuned: the bands every piece holds at rest are off.
final _day = PolariscopeThemeData.day(effects: _noBands);
final _night = PolariscopeThemeData.night(effects: _noBands);
const _noBands = PolariscopeEffects(bands: PolariscopeBands.none);

final _root = GlobalKey();
const _dpr = 2.0;

class _Image {
  _Image(this.origin, this.w, this.h, this.l);
  final Offset origin;
  final int w;
  final int h;
  final Float64List l;

  double _px(int x, int y) => l[y.clamp(0, h - 1) * w + x.clamp(0, w - 1)];

  /// The luminance at [p] (logical, in the screen), between pixel centres.
  double at(Offset p) {
    final x = (p.dx - origin.dx) * _dpr - 0.5;
    final y = (p.dy - origin.dy) * _dpr - 0.5;
    final x0 = x.floor();
    final y0 = y.floor();
    final fx = x - x0;
    final fy = y - y0;
    final a = _px(x0, y0) * (1 - fx) + _px(x0 + 1, y0) * fx;
    final b = _px(x0, y0 + 1) * (1 - fx) + _px(x0 + 1, y0 + 1) * fx;
    return a * (1 - fy) + b * fy;
  }
}

/// The pixels in [r], each read as its light or, with [hue], as its place
/// between magenta and green (0 for a grey): a dark print's bands by day
/// differ in hue far more than in light.
Future<_Image> _grab(WidgetTester tester, Rect r, {bool hue = false}) async {
  final layer =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(_root)).debugLayer!
          as OffsetLayer;
  final image = (await tester.runAsync(
    () => layer.toImage(r, pixelRatio: _dpr),
  ))!;
  final data = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final px = data.buffer.asUint8List();
  double lin(int c) => math.pow(c / 255, 2.2).toDouble();
  final l = Float64List(px.length ~/ 4);
  for (var i = 0; i < l.length; i++) {
    final (r, g, b) = (px[i * 4], px[i * 4 + 1], px[i * 4 + 2]);
    l[i] = hue
        ? (g - (r + b) / 2) / 255
        : 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b);
  }
  final out = _Image(r.topLeft, image.width, image.height, l);
  image.dispose();
  return out;
}

/// The light along a ray from [from] to the right, every quarter pixel out
/// to [reach]: how often it turns (rises then falls, or the reverse, by more
/// than [step]), how far out it still differs from [ground] by more than
/// [step], and that less where it last turned: the first order's tail, a
/// thin rim on a fingertip, a glow when it is wide.
(int turns, double extent, double tail) _profile(
  _Image img,
  Offset from,
  double reach,
  double ground, {
  double step = 0.03,
}) {
  var turns = 0;
  var dir = 0;
  var pivot = img.at(from);
  var pivotAt = 0.0;
  var lastTurn = 0.0;
  var extent = 0.0;
  for (var s = 0.25; s <= reach; s += 0.25) {
    final v = img.at(from + Offset(s, 0));
    if ((v - ground).abs() > step) extent = s;
    if (dir >= 0 && v < pivot - step) {
      if (dir > 0) {
        turns++;
        lastTurn = pivotAt;
      }
      dir = -1;
      pivot = v;
      pivotAt = s;
    } else if (dir <= 0 && v > pivot + step) {
      if (dir < 0) {
        turns++;
        lastTurn = pivotAt;
      }
      dir = 1;
      pivot = v;
      pivotAt = s;
    } else if ((dir > 0 && v > pivot) || (dir < 0 && v < pivot)) {
      pivot = v;
      pivotAt = s;
    }
  }
  return (turns, extent, extent - lastTurn);
}

void main() {
  for (final brightness in Brightness.values) {
    final field = brightness == Brightness.dark ? 'night' : 'day';
    testWidgets('a row shows fringes under a press, by $field', (tester) async {
      expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
      tester.view
        ..physicalSize = const Size(900, 500)
        ..devicePixelRatio = _dpr;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _root,
          child: PolariscopeApp(
            theme: _day,
            darkTheme: _night,
            brightness: brightness,
            home: Center(
              child: SizedBox(
                width: 400,
                child: PolariscopeListGroup(
                  children: [
                    PolariscopeListTile(
                      title: const Text('Inbox'),
                      onTap: () {},
                    ),
                    PolariscopeListTile(
                      title: const Text('Later'),
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final row = tester.getRect(find.byType(PolariscopeListTile).last);
      final at = Offset(row.right - 150, row.center.dy);
      final region = Rect.fromLTWH(at.dx - 10, at.dy - 20, 150, 40);
      final rest = await _grab(tester, region);
      final ground = rest.at(at + const Offset(40, 0));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(at);
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      final hover = _profile(await _grab(tester, region), at, 120, ground);
      await mouse.down(at);
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      final img = await _grab(tester, region);
      final press = _profile(img, at, 120, ground);
      expect(
        press.$1,
        greaterThanOrEqualTo(2),
        reason: '$field press: the light turns ${press.$1} times: a smudge',
      );
      expect(
        press.$2,
        greaterThanOrEqualTo(hover.$2),
        reason: '$field press reach ${press.$2}, resting ${hover.$2}',
      );
      expect(
        press.$3,
        greaterThan(10),
        reason:
            '$field press: the light ends ${press.$3} px past its last '
            'band: a disc',
      );
      // The steepest change, per half a pixel, from the last band out.
      var steep = 0.0;
      for (var s = press.$2 - press.$3; s <= press.$2 + 2; s += 0.5) {
        final d = (img.at(at + Offset(s + 0.5, 0)) - img.at(at + Offset(s, 0)))
            .abs();
        steep = math.max(steep, d);
      }
      expect(steep, lessThan(0.1), reason: '$field press: a steep end');
      await mouse.up();
      await tester.pumpAndSettle();
    });

    testWidgets("a press's fringes show over a chosen segment's print, by "
        '$field', (tester) async {
      expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
      tester.view
        ..physicalSize = const Size(1800, 1000)
        ..devicePixelRatio = _dpr;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _root,
          child: PolariscopeApp(
            theme: _day,
            darkTheme: _night,
            brightness: brightness,
            home: Center(
              child: SizedBox(
                width: 840,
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
              ),
            ),
          ),
        ),
      );
      // The chosen segment's print past its words (blocks without the
      // fonts), well short of its rim.
      final words = tester.getRect(find.text('Daily'));
      final at = Offset(words.right + 16, words.center.dy);
      final region = Rect.fromLTWH(at.dx - 10, at.dy - 20, 80, 40);
      final rest = await _grab(tester, region);
      final print = rest.at(at);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(at);
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await mouse.down(at);
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      // By night the bands turn the light; by day, on the dark ink, their
      // hue: counted from 2.5 px out, past the load's centre.
      final day = brightness == Brightness.light;
      final press = _profile(
        await _grab(tester, region, hue: day),
        at + const Offset(2.5, 0),
        37.5,
        day ? 0 : print,
      );
      expect(
        press.$1,
        greaterThanOrEqualTo(4),
        reason: '$field: the bands turn ${press.$1} times under the press',
      );
      await mouse.up();
      await tester.pumpAndSettle();
    });
  }
}
