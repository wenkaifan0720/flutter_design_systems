// The first tap into a filled field places the caret where the tap lands, as
// Material's TextField does. A tap on the field's frame (its label, the room
// round its text) asked for focus, and focus with no tap behind it selected
// all the text on the web and on a desktop, or put the caret at the end on a
// phone.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

const _field = ValueKey('field');

void main() {
  final fields = <String, Widget Function(TextEditingController c)>{
    'field': (c) => ExpressiveTextField(labelText: 'Title', controller: c),
    'text area': (c) => ExpressiveTextArea(labelText: 'Note', controller: c),
  };
  for (final MapEntry(key: name, value: build) in fields.entries) {
    testWidgets(
      'the first tap on a filled $name places the caret where it '
      'lands',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final controller = TextEditingController(text: 'Hello brave new world');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          ExpressiveApp(
            home: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: KeyedSubtree(key: _field, child: build(controller)),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final box = tester.getRect(find.byKey(_field));
        final text = tester.getRect(find.byType(EditableText));
        final node = tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode;
        final kind = defaultTargetPlatform == TargetPlatform.android
            ? PointerDeviceKind.touch
            : PointerDeviceKind.mouse;
        // In the room before the text, level with it: the caret goes to the
        // start, where the tap is nearest.
        await tester.tapAt(Offset(box.left + 4, text.top + 8), kind: kind);
        await tester.pump(const Duration(milliseconds: 400));
        expect(node.hasFocus, isTrue);
        expect(controller.selection, const TextSelection.collapsed(offset: 0));
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.macOS,
      }),
    );
  }
}
