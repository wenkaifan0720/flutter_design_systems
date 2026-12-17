// A filled key lying in a piece is cut from it and takes the piece's flow at
// its own strength, so it keeps its colour even in the piece's quiet middle,
// where a clear part shows almost none (a large card's middle, past the reach
// of its bands). Measured over the key's flat ink (its
// face with no bands, words and margin left out): how far it strays from its
// own middle colour once the bands are on.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

final _root = GlobalKey();
const _dpr = 2.0;

/// The colours in [r] (logical, on screen), three levels of 255 a pixel.
Future<List<List<int>>> _pixels(WidgetTester tester, Rect r) async {
  final boundary =
      _root.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final px = <List<int>>[];
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _dpr);
    final data = (await image.toByteData())!;
    for (var y = (r.top * _dpr).round(); y < (r.bottom * _dpr).round(); y++) {
      for (var x = (r.left * _dpr).round(); x < (r.right * _dpr).round(); x++) {
        final i = (y * image.width + x) * 4;
        px.add([data.getUint8(i), data.getUint8(i + 1), data.getUint8(i + 2)]);
      }
    }
    image.dispose();
  });
  return px;
}

List<int> _median(List<List<int>> px) => [
  for (var k = 0; k < 3; k++)
    ([for (final p in px) p[k]]..sort())[px.length ~/ 2],
];

int _distance(List<int> a, List<int> b) =>
    [for (var k = 0; k < 3; k++) (a[k] - b[k]).abs()].reduce(math.max);

Future<List<List<int>>> _key(
  WidgetTester tester,
  Brightness brightness,
  PolariscopeEffects effects,
) async {
  await tester.pumpWidget(
    RepaintBoundary(
      key: _root,
      child: PolariscopeApp(
        brightness: brightness,
        theme: PolariscopeThemeData.day(effects: effects),
        darkTheme: PolariscopeThemeData.night(effects: effects),
        home: Center(
          child: SizedBox(
            width: 640,
            height: 420,
            child: PolariscopeCard(
              child: Center(
                child: PolariscopeButton.primary(
                  onPressed: () {},
                  child: const Text('Save'),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
  return _pixels(tester, tester.getRect(find.byType(PolariscopeButton)));
}

void main() {
  for (final brightness in Brightness.values) {
    final field = brightness == Brightness.dark ? 'night' : 'day';
    testWidgets('a filled key in a card\'s quiet middle keeps its colour, '
        'by $field', (tester) async {
      expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
      tester.view
        ..physicalSize = const Size(2000, 1400)
        ..devicePixelRatio = _dpr;
      addTearDown(tester.view.reset);
      final plain = await _key(
        tester,
        brightness,
        const PolariscopeEffects(bands: PolariscopeBands.none),
      );
      final banded = await _key(
        tester,
        brightness,
        PolariscopeEffects.standard,
      );
      // The flat ink: where the plain key shows its ink's own colour.
      final ink = _median(plain);
      final face = [
        for (var i = 0; i < plain.length; i++)
          if (_distance(plain[i], ink) <= 2) i,
      ];
      expect(face.length, greaterThan(plain.length ~/ 3), reason: field);
      final colours = [for (final i in face) banded[i]];
      final middle = _median(colours);
      final spread =
          colours.map((c) => _distance(c, middle)).reduce((a, b) => a + b) /
          colours.length;
      expect(
        spread,
        greaterThan(2),
        reason:
            '$field: the ink strays ${spread.toStringAsFixed(1)} levels from '
            'its middle colour',
      );
    });
  }
}
