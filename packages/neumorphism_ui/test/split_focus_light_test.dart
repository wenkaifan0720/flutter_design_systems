// The keyboard's focus raises one half of a split button: its light falls on the page round it, never on the other half.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/src/neumorphism/controls.dart'
    show NeumorphicTapSurface;

import 'support.dart' show neumorphicApp;
import 'support/painted.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('no light on the first button, ${direction.name}', (
      tester,
    ) async {
      debugDisableShadows = false;
      final frame = GlobalKey();
      await tester.pumpWidget(
        neumorphicApp(
          Center(
            child: RepaintBoundary(
              key: frame,
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: NeumorphicSplitButton(
                  label: const Text('Save'),
                  onPressed: () {},
                  actions: [
                    NeumorphicSplitAction(
                      label: const Text('Save a copy'),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
          direction: direction,
        ),
      );
      await tester.pumpAndSettle();
      final faces = find.byType(NeumorphicTapSurface);
      expect(faces, findsNWidgets(2));
      final origin = tester.getTopLeft(find.byKey(frame));
      final main = tester.getRect(faces.first).shift(-origin);
      final width = tester.getSize(find.byKey(frame)).width.round();

      final rest = await paintedPixels(tester, find.byKey(frame));
      for (var i = 0; i < 2; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.pumpAndSettle();
      final focused = await paintedPixels(tester, find.byKey(frame));
      debugDisableShadows = true;

      expect(paintedChange(rest, focused), readsAtAGlance);
      var most = 0;
      for (var y = main.top.ceil() + 1; y < main.bottom.floor() - 1; y++) {
        for (var x = main.left.ceil() + 2; x < main.right.floor() - 2; x++) {
          final i = (y * width + x) * 4;
          for (var k = 0; k < 3; k++) {
            final move = (rest[i + k] - focused[i + k]).abs();
            if (move > most) most = move;
          }
        }
      }
      expect(most, lessThan(8));
    });
  }
}
