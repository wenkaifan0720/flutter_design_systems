// A finger or a button held down on a star sinks that star, and only that one; letting go lifts it.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/src/neumorphism/controls.dart'
    show NeumorphicTapSurface;

import 'support.dart';

void main() {
  setUpAll(loadNeumorphicFonts);

  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    for (final direction in TextDirection.values) {
      testWidgets(
        'a star held down sinks, alone (${kind.name}, ${direction.name})',
        (tester) async {
          await tester.pumpWidget(
            neumorphicApp(
              Center(
                child: NeumorphicRating(
                  semanticLabel: 'Your rating',
                  value: 4,
                  onChanged: (_) {},
                ),
              ),
              direction: direction,
            ),
          );
          await tester.pumpAndSettle();
          final faces = find.byType(NeumorphicTapSurface);
          Iterable<bool> pressed() => tester
              .widgetList<NeumorphicTapSurface>(faces)
              .map((f) => f.states.contains(WidgetState.pressed));
          for (final star in [1, 3]) {
            final held = await tester.startGesture(
              tester.getCenter(faces.at(star)),
              kind: kind,
            );
            await tester.pump(const Duration(milliseconds: 50));
            expect(pressed(), [for (var i = 0; i < 5; i++) i == star]);
            await held.up();
            await tester.pumpAndSettle();
            expect(pressed(), everyElement(isFalse));
          }
        },
      );
    }
  }
}
