// With reduced motion the spinner on a phone stands still, and is seen as one.
import 'dart:ui' as ui;

import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  testWidgets('it is most of a circle with reduced motion', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(200, 200);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await show(
      tester,
      const AntSpin(size: AntSize.large),
      theme: AntThemeData.light(device: AntDevice.mobile),
    );
    // It stands: nothing is left to draw.
    expect(tester.binding.hasScheduledFrame, isFalse);
    final place = tester.getRect(
      find.descendant(
        of: find.byType(AntSpin),
        matching: find.byType(CustomPaint),
      ),
    );
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final bytes = (await tester.runAsync(() async {
      final image = await layer.toImage(place);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return bytes!;
    }))!;
    // How many of 36 places round the ring it is drawn at.
    final radius = place.width / 2 * 30 / 32;
    var drawn = 0;
    for (var i = 0; i < 36; i++) {
      final at =
          Offset(place.width / 2, place.height / 2) +
          Offset.fromDirection(i / 18 * 3.14159, radius);
      final byte = (at.dy.floor() * place.width.round() + at.dx.floor()) * 4;
      if (bytes.getUint8(byte) < 0xE8) drawn++;
    }
    expect(drawn, greaterThan(20));
  });
}
