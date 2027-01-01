// A thumb is light on a dark page, and stays so under the mouse and held.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

final _picture = GlobalKey();

/// How many pixels of the picture's part [inside] are light.
Future<int> _light(WidgetTester tester, Rect inside) async {
  final whole = _picture.currentContext!.findRenderObject()!;
  return (await tester.runAsync(() async {
    final image = await (whole as RenderRepaintBoundary).toImage();
    final data = (await image.toByteData())!;
    var light = 0;
    for (var y = inside.top.round(); y < inside.bottom.round(); y++) {
      for (var x = inside.left.round(); x < inside.right.round(); x++) {
        final at = data.getUint32((y * image.width + x) * 4);
        final color = Color(at >> 8 | 0xFF000000);
        if (color.computeLuminance() > .5) light++;
      }
    }
    image.dispose();
    return light;
  }))!;
}

void main() {
  testWidgets('the switch', (tester) async {
    Future<int> at(Set<WidgetState> states) async {
      await tester.pumpWidget(
        host(
          night: true,
          RepaintBoundary(
            key: _picture,
            child: PixelSwitchFace(frame: 0, states: states),
          ),
        ),
      );
      return _light(tester, Offset.zero & tester.getSize(find.byKey(_picture)));
    }

    final rest = await at({});
    expect(rest, greaterThan(0));
    expect(await at({WidgetState.pressed}), greaterThan(rest * .9));
  });

  for (final (name, slider) in [
    (
      'the slider',
      PixelSlider(value: .5, onChanged: (_) {}, semanticLabel: 'Volume'),
    ),
    (
      'the range slider',
      PixelRangeSlider(
        values: const PixelRangeValues(.5, 1),
        onChanged: (_) {},
        startLabel: 'From',
        endLabel: 'To',
      ),
    ),
  ]) {
    testWidgets(name, (tester) async {
      await tester.pumpWidget(
        host(
          night: true,
          RepaintBoundary(
            key: _picture,
            child: SizedBox(width: 240, child: slider),
          ),
        ),
      );
      final thumb = tester
          .getRect(
            find
                .byWidgetPredicate((w) => w is PixelPaint && w.size == (10, 14))
                .first,
          )
          .shift(-tester.getTopLeft(find.byKey(_picture)));
      final rest = await _light(tester, thumb);
      expect(rest, greaterThan(0));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(
        thumb.center + tester.getTopLeft(find.byKey(_picture)),
      );
      await tester.pump();
      expect(await _light(tester, thumb), greaterThan(rest * .9));
      await mouse.down(thumb.center + tester.getTopLeft(find.byKey(_picture)));
      await tester.pump(const Duration(milliseconds: 200));
      expect(await _light(tester, thumb), greaterThan(rest * .85));
      await mouse.up();
      await tester.pumpAndSettle();
      await mouse.removePointer();
    });
  }
}
