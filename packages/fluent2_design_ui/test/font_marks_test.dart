// The marks of the bundled face are drawn whole: all three dots of an ellipsis,
// which ends every text cut short, and both marks of a low double quote.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

/// How many marks [sign] draws side by side at [weight].
Future<int> _marks(WidgetTester tester, String sign, int weight) async {
  const key = ValueKey('sign');
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Center(
          child: Text(
            sign,
            textDirection: TextDirection.ltr,
            style: Fluent2ThemeData.type(
              100,
              140,
              weight,
              const Color(0xFF000000),
            ),
          ),
        ),
      ),
    ),
  );
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    bool inked(int x) {
      for (var y = 0; y < image.height; y++) {
        if (bytes.getUint8((y * image.width + x) * 4) < 128) return true;
      }
      return false;
    }

    var marks = 0;
    for (var x = 1; x < image.width; x++) {
      if (inked(x) && !inked(x - 1)) marks++;
    }
    image.dispose();
    return marks;
  }))!;
}

void main() {
  testWidgets('an ellipsis has three dots, a low quote two marks', (
    tester,
  ) async {
    await tester.runAsync(fluent2LoadFonts);
    for (final weight in const [400, 600, 700]) {
      expect(await _marks(tester, '…', weight), 3, reason: 'at $weight');
      expect(await _marks(tester, '„', weight), 2, reason: 'at $weight');
    }
  });
}
