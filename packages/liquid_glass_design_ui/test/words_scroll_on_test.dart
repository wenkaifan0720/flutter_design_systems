import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A mouse that marks words in a field of several lines and rests past its foot: the field goes on, as far in a tenth of a second as the mouse is past
// it, and marks what comes, as a text view on a Mac.
void main() {
  for (final device in GlassDevice.values) {
    testWidgets('words marked past the foot of a field, ${device.name}', (
      t,
    ) async {
      await ready(t, size: const Size(900, 600));
      final words = TextEditingController(
        text: [for (var i = 0; i < 300; i++) 'line $i'].join('\n'),
      );
      addTearDown(words.dispose);
      await t.pumpWidget(
        GlassApp(
          device: device,
          home: Padding(
            padding: const EdgeInsets.all(100),
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 300,
                child: GlassTextField(controller: words, maxLines: 6),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final field = t.getRect(find.byType(EditableText)),
          scroll = t
              .state<ScrollableState>(
                find.descendant(
                  of: find.byType(EditableText),
                  matching: find.byType(Scrollable),
                ),
              )
              .position;
      final mouse = await t.startGesture(
        field.topLeft + const Offset(20, 10),
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 1; i <= 5; i++) {
        await mouse.moveTo(field.bottomLeft + Offset(20, 12.0 * i));
        await t.pump(const Duration(milliseconds: 16));
      }
      Future<void> rest(int times) async {
        for (var i = 0; i < times; i++) {
          await t.pump(const Duration(milliseconds: 10));
        }
      }

      await rest(20);
      final was = scroll.pixels, marked = words.selection.extentOffset;
      await rest(50);
      expect(scroll.pixels - was, moreOrLessEquals(300, epsilon: 40));
      expect(words.selection.extentOffset, greaterThan(marked));
      expect(words.selection.baseOffset, lessThan(8));
      await mouse.up();
      await t.pumpAndSettle();
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
