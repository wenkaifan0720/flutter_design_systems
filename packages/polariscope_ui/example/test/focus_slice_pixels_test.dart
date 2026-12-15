// A focused key in a group of keys takes the tint over its slice of the
// piece: out to the piece's own outline at its end, square at the groove,
// measured off the pixels.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

final _root = GlobalKey();
const _dpr = 2.0;

Future<List<int> Function(Offset)> _grab(WidgetTester tester, Rect r) async {
  final layer =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(_root)).debugLayer!
          as OffsetLayer;
  final image = (await tester.runAsync(
    () => layer.toImage(r, pixelRatio: _dpr),
  ))!;
  final data = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final w = image.width;
  final h = image.height;
  final rgba = Uint8List.fromList(data.buffer.asUint8List());
  image.dispose();
  // The sRGB channels at a logical point.
  return (p) {
    final x = ((p.dx - r.left) * _dpr).floor().clamp(0, w - 1);
    final y = ((p.dy - r.top) * _dpr).floor().clamp(0, h - 1);
    final i = (y * w + x) * 4;
    return [rgba[i], rgba[i + 1], rgba[i + 2]];
  };
}

/// The largest change of a channel between [a] and [b], 0 to 255: the face's
/// share of the tint is faint, a shift of hue more than of light.
int _change(List<int> a, List<int> b) =>
    [for (var i = 0; i < 3; i++) (a[i] - b[i]).abs()].reduce(math.max);

void main() {
  for (final brightness in Brightness.values) {
    final field = brightness == Brightness.dark ? 'night' : 'day';
    testWidgets('a focused key tints its slice up to the groove by $field', (
      tester,
    ) async {
      expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
      tester.view
        ..physicalSize = const Size(600, 300)
        ..devicePixelRatio = _dpr;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _root,
          child: PolariscopeApp(
            brightness: brightness,
            home: Center(
              child: PolariscopeButtonGroup(
                items: [
                  PolariscopeButtonGroupItem(label: 'Copy', onPressed: () {}),
                  PolariscopeButtonGroupItem(label: 'Paste', onPressed: () {}),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final g = tester.getRect(find.byType(PolariscopeButtonGroup));
      final area = g.inflate(4);
      final rest = await _grab(tester, area);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final lit = await _grab(tester, area);
      // Beside the groove between the two keys: at the middle, and up in the
      // corner the groove makes with the piece's top edge.
      final groove = g.left + g.width / 2;
      // A key's corner of 14 would leave that corner clear.
      final middle = Offset(groove - 2, g.center.dy);
      final corner = Offset(groove - 2, g.top + 4);
      final tint = _change(lit(middle), rest(middle));
      expect(tint, greaterThan(4), reason: '$field: the key takes the tint');
      expect(
        _change(lit(corner), rest(corner)),
        greaterThan(tint / 2),
        reason: '$field: the tint reaches the groove\'s corner',
      );
    });
  }
}
