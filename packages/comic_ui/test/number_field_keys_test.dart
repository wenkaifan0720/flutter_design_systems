// A number field in a form field keeps its less and more keys apart: each
// is a node of its own, so Tab, a screen reader and, on the web, the
// browser's focus go to each. Merged into the field's node, Tab stopped on
// both while a screen reader stayed on the field.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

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
  setUpAll(loadComicFonts);

  testWidgets('less and more are two nodes', (tester) async {
    final semantics = tester.ensureSemantics();
    var seats = 4;
    await tester.pumpWidget(
      comicApp(
        SizedBox(
          width: 320,
          child: ComicFormField(
            const Text('Seats'),
            child: ComicNumberField(
              value: seats,
              min: 1,
              max: 9,
              lessLabel: 'Fewer seats',
              moreLabel: 'More seats',
              onChanged: (v) => seats = v,
            ),
          ),
        ),
      ),
    );
    final less = await tab(tester);
    final more = await tab(tester);
    expect(more, isNot(same(less)));
    expect(less.getSemanticsData().label, 'Fewer seats');
    expect(more.getSemanticsData().label, 'More seats');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(seats, 5);
    semantics.dispose();
  });
}
