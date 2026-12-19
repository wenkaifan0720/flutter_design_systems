// An idle page dot stands at 3:1 at least on the ground, by day and by night.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

double _luminance(int r, int g, int b) {
  double lin(int v) {
    final c = v / 255;
    return c <= .04045 ? c / 12.92 : math.pow((c + .055) / 1.055, 2.4) * 1.0;
  }

  return .2126 * lin(r) + .7152 * lin(g) + .0722 * lin(b);
}

double _contrast(double a, double b) =>
    (math.max(a, b) + .05) / (math.min(a, b) + .05);

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('an idle dot reads at 3:1 (${brightness.name})', (
      tester,
    ) async {
      const stage = ValueKey('stage');
      tester.view
        ..devicePixelRatio = 3
        ..physicalSize = const Size(900, 600);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        NeumorphicApp(
          brightness: brightness,
          home: Center(
            child: RepaintBoundary(
              key: stage,
              child: NeumorphicPageDots(
                count: 3,
                selectedIndex: 0,
                semanticLabel: 'Pages',
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final ground = NeumorphicTheme.of(tester.element(find.byKey(stage)))
          .colors
          .background;
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(stage),
      );
      final origin = tester.getTopLeft(find.byKey(stage));
      final idle = tester.getCenter(find.byType(NeumorphicTap).at(1)) - origin;
      final shot = (await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 3);
        final bytes = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        final width = image.width;
        image.dispose();
        return (bytes.buffer.asUint8List(), width);
      }))!;
      final (Uint8List pixels, int width) = shot;
      final x = (idle.dx * 3).round(), y = (idle.dy * 3).round();
      final at = (y * width + x) * 4;
      final dot = _luminance(pixels[at], pixels[at + 1], pixels[at + 2]);
      final floor = _luminance(
        (ground.r * 255).round(),
        (ground.g * 255).round(),
        (ground.b * 255).round(),
      );
      expect(_contrast(dot, floor), greaterThanOrEqualTo(3));
    });
  }
}
