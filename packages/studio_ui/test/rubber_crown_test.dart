// A rubber pad's crown catches the light as far as its face is light: the dark graphite main key by day keeps an even
// face under its crisp top edge, with no white sheen across its upper half.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

final _key = GlobalKey();

Future<(Uint8List, int, int)> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_key));
  return (await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      return (data!.buffer.asUint8List(), image.width, image.height);
    } finally {
      image.dispose();
    }
  }))!;
}

double _luminance(Uint8List p, int i) {
  double c(int v) {
    final x = v / 255;
    return x <= 0.04045 ? x / 12.92 : math.pow((x + 0.055) / 1.055, 2.4) * 1.0;
  }

  return 0.2126 * c(p[i]) + 0.7152 * c(p[i + 1]) + 0.0722 * c(p[i + 2]);
}

void main() {
  setUpAll(studioLoadFonts);

  for (final b in Brightness.values) {
    testWidgets('a rubber main key by ${b.name} has no sheen on its crown', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(390 * 2, 300 * 2);
      addTearDown(tester.view.reset);
      final theme = StudioThemeData.anodised(b)
          .copyWith(key: StudioKeyForm.rubberPad);
      await tester.pumpWidget(
        StudioApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          darkTheme: theme,
          brightness: b,
          home: StudioScreen(
            body: Center(
              child: RepaintBoundary(
                key: _key,
                child: StudioButton.lit(
                  const SizedBox(width: 120, height: 24),
                  onPressed: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final (p, w, h) = await _pixels(tester);
      double at(double x, double y) =>
          _luminance(p, ((y * h).round() * w + (x * w).round()) * 4);
      // The face away from the crown and the rim: its own tone.
      final face = at(.5, .62);
      var crown = 0.0;
      for (var x = .3; x <= .7; x += .05) {
        crown = math.max(crown, at(x, .3));
      }
      expect(crown - face, lessThan(.04), reason: 'crown $crown, face $face');
    });
  }
}
