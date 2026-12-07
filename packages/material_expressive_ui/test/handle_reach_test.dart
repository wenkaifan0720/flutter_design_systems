import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

// A selection handle takes a drag anywhere in the 48 by 48 box round its
// centre (Material's floor, kMinInteractiveDimension), however small the look
// draws it: a finger 20 px off the handle's centre still moves the selection.
void main() {
  const nudges = <String, Offset>{
    'above': Offset(0, -20),
    'below': Offset(0, 20),
    'before': Offset(-20, 0),
    'after': Offset(20, 0),
  };
  for (final end in <bool>[false, true]) {
    for (final MapEntry(key: side, value: nudge) in nudges.entries) {
      testWidgets(
        'a drag 20 px $side the ${end ? 'end' : 'start'} handle\'s centre '
        'moves the selection',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(320, 480);
          addTearDown(tester.view.reset);
          final controller = TextEditingController(text: 'ab cdefghij kl');
          addTearDown(controller.dispose);
          await tester.pumpWidget(
            ExpressiveApp(
              home: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ExpressiveTextField(
                    controller: controller,
                    labelText: 'Name',
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final state = tester.state<EditableTextState>(
            find.byType(EditableText).first,
          );
          final editable = state.renderEditable;
          final word = editable.localToGlobal(
            editable.getLocalRectForCaret(const TextPosition(offset: 7)).center,
          );
          await tester.tapAt(word);
          await tester.pump(const Duration(milliseconds: 60));
          await tester.tapAt(word);
          await tester.pumpAndSettle();
          expect(
            controller.selection,
            const TextSelection(baseOffset: 3, extentOffset: 11),
          );
          // Only the handle is under the finger: the menu goes, the handles stay.
          state.hideToolbar(false);
          await tester.pumpAndSettle();

          // Where the overlay stands the handle: its box of the controls'
          // size, its anchor on the selection's end.
          final controls = state.widget.selectionControls!;
          final selection = controller.selection;
          // The overlay sizes a handle for the glyph it stands by.
          final glyph = end
              ? TextRange(start: selection.end - 1, end: selection.end)
              : TextRange(start: selection.start, end: selection.start + 1);
          final lineHeight =
              editable.getRectForComposingRange(glyph)?.height ??
              editable.preferredLineHeight;
          final endpoints = editable.getEndpointsForSelection(
            controller.selection,
          );
          final point = (end ? endpoints.last : endpoints.first).point;
          final leader = editable.localToGlobal(
            Offset(
              point.dx.clamp(0, editable.size.width),
              point.dy.clamp(0, editable.size.height),
            ),
          );
          final type = end
              ? TextSelectionHandleType.right
              : TextSelectionHandleType.left;
          final handle =
              (leader - controls.getHandleAnchor(type, lineHeight)) &
              controls.getHandleSize(lineHeight);
          expect(handle.isEmpty, isFalse);
          // The overlay lays the handle out in that box.
          final boxes = find
              .descendant(
                of: find.byType(CompositedTransformFollower),
                matching: find.byType(Padding),
              )
              .evaluate()
              .map((padding) => (padding.renderObject! as RenderPadding).child!)
              .map((box) => box.localToGlobal(Offset.zero) & box.size);
          expect(boxes, contains(rectMoreOrLessEquals(handle, epsilon: 0.5)));

          final gesture = await tester.startGesture(handle.center + nudge);
          await tester.pump();
          for (var i = 0; i < 4; i++) {
            await gesture.moveBy(Offset(end ? 12 : -12, 0));
            await tester.pump();
          }
          await gesture.up();
          await tester.pumpAndSettle();
          if (end) {
            expect(controller.selection.end, greaterThan(11));
          } else {
            expect(controller.selection.start, lessThan(3));
          }
        },
        variant: const TargetPlatformVariant(<TargetPlatform>{
          TargetPlatform.android,
          TargetPlatform.iOS,
        }),
      );
    }
  }
}
