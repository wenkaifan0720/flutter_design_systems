// Right to left, Carbon mirrors what has a direction: a slider's inked
// line runs from the start (the right) to its thumb, and a rule on a part's
// end side stands on the left, as both stand mirrored left to right.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

final _shot = GlobalKey();

Future<(ByteData, int, int)> _pixels(WidgetTester tester) async {
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  final image = (await tester.runAsync(() => box.toImage()))!;
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final out = (bytes, image.width, image.height);
  image.dispose();
  return out;
}

/// How many pixels in columns [from] to [to] are within [near] of [colour].
int _count(
  (ByteData, int, int) shot,
  Color colour,
  int from,
  int to, {
  int near = 40,
}) {
  final (bytes, width, height) = shot;
  final r = (colour.r * 255).round(),
      g = (colour.g * 255).round(),
      b = (colour.b * 255).round();
  var n = 0;
  for (var y = 0; y < height; y++) {
    for (var x = from; x < to; x++) {
      final i = (y * width + x) * 4;
      final d =
          (bytes.getUint8(i) - r).abs() +
          (bytes.getUint8(i + 1) - g).abs() +
          (bytes.getUint8(i + 2) - b).abs();
      if (d < near) n++;
    }
  }
  return n;
}

Future<CarbonColors> _pump(
  WidgetTester tester,
  TextDirection direction,
  Widget child,
) async {
  tester.view.physicalSize = const Size(400, 300);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final theme = CarbonThemeData.light();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CarbonTheme(
        data: theme,
        child: Directionality(
          textDirection: direction,
          child: ColoredBox(
            color: theme.colors.background,
            child: Center(
              child: RepaintBoundary(
                key: _shot,
                child: ColoredBox(color: theme.colors.background, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return theme.colors;
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('${direction.name}: a slider is inked from its start', (
      tester,
    ) async {
      final c = await _pump(
        tester,
        direction,
        SizedBox(
          width: 240,
          child: CarbonSlider(
            value: 0.2,
            onChanged: (_) {},
            semanticLabel: 'Goal',
            showRange: false,
            showInput: false,
          ),
        ),
      );
      final shot = await _pixels(tester);
      final w = shot.$2;
      // Carbon's filled track: `layer-selected-inverse`.
      final left = _count(shot, c.layerSelectedInverse, 0, w ~/ 6);
      final right = _count(shot, c.layerSelectedInverse, w - w ~/ 6, w);
      final (start, end) = direction == TextDirection.ltr
          ? (left, right)
          : (right, left);
      expect(start, greaterThan(20), reason: 'ink at the start');
      expect(end, lessThan(start ~/ 4), reason: 'none at the end');
    });

    testWidgets('${direction.name}: a rule on the end side stands at the end', (
      tester,
    ) async {
      final c = await _pump(
        tester,
        direction,
        const CarbonRule(
          color: Color(0xFFD0021B),
          side: CarbonSide.end,
          width: 2,
          child: SizedBox(width: 120, height: 60),
        ),
      );
      final shot = await _pixels(tester);
      final w = shot.$2;
      const red = Color(0xFFD0021B);
      final left = _count(shot, red, 0, 8);
      final right = _count(shot, red, w - 8, w);
      final (start, end) = direction == TextDirection.ltr
          ? (left, right)
          : (right, left);
      expect(end, greaterThan(30), reason: 'the rule at the end');
      expect(start, 0, reason: 'nothing at the start');
      expect(c.background, isNot(red));
    });
  }
}
