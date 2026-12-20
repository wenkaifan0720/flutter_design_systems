// A number field's text says whether it takes typing, as a text field's
// does. On the web a text node that says nothing of it is a disabled input,
// which the browser's focus passed by while Tab stopped in the field.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support.dart';

/// The node a screen reader has for [focus]: its own, or the one it is merged
/// into, which is the one the browser's focus goes to on the web.
SemanticsNode heardNode(FocusNode focus) {
  RenderObject? box = focus.context!.findRenderObject();
  while (box!.debugSemantics == null) {
    box = box.parent;
  }
  var node = box.debugSemantics!;
  while (node.isMergedIntoParent) {
    node = node.parent!;
  }
  return node;
}

Future<SemanticsNode> tab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pump();
  return heardNode(FocusManager.instance.primaryFocus!);
}

void main() {
  setUpAll(loadRetroDesktopFonts);

  for (final live in [true, false]) {
    testWidgets('the entry says it is ${live ? '' : 'not '}enabled', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        retroDesktopApp(
          RetroDesktopNumberField(
            labelText: 'Seats',
            value: 4,
            min: 1,
            max: 9,
            onChanged: live ? (_) {} : null,
          ),
        ),
      );
      final entry = tester.getSemantics(find.byType(EditableText));
      final flags = entry.getSemanticsData().flagsCollection;
      expect(flags.isTextField, isTrue);
      expect(flags.isEnabled, live ? Tristate.isTrue : Tristate.isFalse);
      if (live) {
        final focused = await tab(tester);
        expect(focused, same(entry));
        expect(
          focused.getSemanticsData().flagsCollection.isFocused,
          Tristate.isTrue,
        );
      }
      semantics.dispose();
    });
  }
}
