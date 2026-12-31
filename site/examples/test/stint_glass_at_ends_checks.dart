// Glass shows the page behind it, also while a finger holds a list past its end
// on Android. A layer that is drawn as a picture of its own, as Flutter's own
// stretch and every fade is, has no page behind it: glass in it goes grey, or
// clear.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'looks.dart';

/// The layers of their own in which panes of glass lie.
Set<String> _blind(WidgetTester tester) {
  final found = <String>{};
  for (final glass in tester.layers.whereType<BackdropFilterLayer>()) {
    for (Layer? above = glass.parent; above != null; above = above.parent) {
      final own = switch (above) {
        OpacityLayer(:final alpha) => alpha! > 0 && alpha < 255,
        ImageFilterLayer() || ColorFilterLayer() || ShaderMaskLayer() => true,
        _ => false,
      };
      if (own) found.add('glass in ${above.runtimeType}');
    }
  }
  return found;
}

void main() {
  for (final look in looks) {
    testWidgets('$look: glass sees the page behind it at a list\'s ends', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(402, 874)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final app = await tester.runAsync(
        () => studies.openStudy(look, const StintLaunch()),
      );
      await tester.pumpWidget(app!);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(_blind(tester), isEmpty, reason: 'at rest');

      // Down past the head of the page; then up to its end, and past it.
      for (final (name, by, pulls) in [('head', 30.0, 1), ('end', -30.0, 8)]) {
        for (var pull = 1; pull <= pulls; pull++) {
          final finger = await tester.startGesture(
            Offset(201, by > 0 ? 300 : 640),
          );
          for (var i = 0; i < 14; i++) {
            await finger.moveBy(Offset(0, by));
            await tester.pump(const Duration(milliseconds: 16));
          }
          if (pull == pulls) {
            expect(_blind(tester), isEmpty, reason: 'past the $name');
          }
          await finger.up();
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 200));
          }
        }
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }
}
