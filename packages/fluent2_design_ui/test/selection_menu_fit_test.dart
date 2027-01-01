// The selection menu stays inside the view. In a short view at twice the text
// size, the menu stood below a field with no room under it and ran past the
// bottom of the screen; now it takes the side with more room and moves in as
// far as it must, as Material's toolbar stays inside its overlay.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

const _words = {
  'cut',
  'copy',
  'paste',
  'select all',
  'share',
  'look up',
  'search web',
};

void main() {
  const view = Size(390, 255);
  const phones = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
  });

  for (final (name, where) in [
    ('top', Alignment.topCenter),
    ('middle', Alignment.center),
    ('bottom', Alignment.bottomCenter),
  ]) {
    testWidgets('the selection menu of a field at the $name of a short view '
        'stays inside it at 200% text', (tester) async {
      tester.view.physicalSize = view;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final c = TextEditingController(text: 'Hello brave new world');
      addTearDown(c.dispose);
      await tester.pumpWidget(
        Fluent2App(
          home: Align(
            alignment: where,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: 358,
                child: Fluent2FormField(
                  labelText: 'Draft title',
                  child: Fluent2TextField(
                    hintText: 'Title',
                    controller: c,
                    onChanged: (_) {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final at =
          tester.getRect(find.byType(EditableText)).centerLeft +
          const Offset(20, 0);
      await tester.longPressAt(at);
      // An iPhone's menu comes at a tap on the caret that the hold put there.
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await tester.pump(const Duration(seconds: 1));
        await tester.tapAt(at);
      }
      await tester.pumpAndSettle();
      // A label of the menu's: the first page of a paged bar shows some.
      final label = find.byWidgetPredicate(
        (w) =>
            w is RichText &&
            _words.contains(w.text.toPlainText().toLowerCase()),
      );
      expect(label, findsWidgets);
      final placement = tester.renderObject<RenderShiftedBox>(
        find
            .ancestor(
              of: label.first,
              matching: find.byType(CustomSingleChildLayout),
            )
            .first,
      );
      final menu = placement.child!;
      final rect = menu.localToGlobal(Offset.zero) & menu.size;
      expect(rect.top, greaterThanOrEqualTo(0), reason: 'menu at $rect');
      expect(
        rect.bottom,
        lessThanOrEqualTo(view.height),
        reason: 'menu at $rect',
      );
      expect(rect.left, greaterThanOrEqualTo(0), reason: 'menu at $rect');
      expect(
        rect.right,
        lessThanOrEqualTo(view.width),
        reason: 'menu at $rect',
      );
    }, variant: phones);
  }
}
