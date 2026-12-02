// A SketchField follows the focus of whatever stands in it: with the focus
// from a key in a control that takes no focus node (a segmented button),
// the zigzag stands under the field's label; a pointer's focus draws none.
// Sketch's own fields (a text field, a select), whose box is drawn twice
// after a key, draw none under their label, as before, round them or in a
// SketchField of the app's. focused: true still draws it at any time. The
// app had no way to feed focused: for a control that takes no focus node.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'support/host.dart';

bool _zigzag(WidgetTester tester, String label) => tester
    .widget<SketchScribble>(
      find
          .ancestor(of: find.text(label), matching: find.byType(SketchScribble))
          .first,
    )
    .shown;

Widget _form({bool forced = false}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    const SketchTextField(labelText: 'Title'),
    const SizedBox(height: SketchSpacing.large),
    SketchField(
      labelText: 'Status',
      focused: forced,
      child: SketchSegmentedButton<String>(
        semanticLabel: 'Status',
        segments: const [
          SketchSegment(value: 'to read', label: 'To read'),
          SketchSegment(value: 'reading', label: 'Reading'),
        ],
        selected: const {'to read'},
        onSelectionChanged: (_) {},
      ),
    ),
    const SizedBox(height: SketchSpacing.large),
    SketchField(
      labelText: 'Shelf',
      child: SketchSelect<String>(
        items: const [
          SketchSelectItem(value: 'home', label: 'Home'),
          SketchSelectItem(value: 'work', label: 'Work'),
        ],
        value: 'home',
        onChanged: (_) {},
      ),
    ),
  ],
);

Future<void> _tab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets("the focus from a key in a segmented button draws the field's "
      'zigzag', (tester) async {
    await pumpSketch(tester, _form());
    expect(_zigzag(tester, 'Status'), isFalse);
    await _tab(tester); // the text field
    expect(_zigzag(tester, 'Title'), isFalse, reason: 'its box is drawn twice');
    expect(_zigzag(tester, 'Status'), isFalse);
    await _tab(tester); // the segmented button
    expect(_zigzag(tester, 'Status'), isTrue);
    expect(_zigzag(tester, 'Title'), isFalse);
    await _tab(tester); // the select
    expect(_zigzag(tester, 'Status'), isFalse);
    expect(_zigzag(tester, 'Shelf'), isFalse, reason: 'its box is drawn twice');
  });

  testWidgets("a pointer's focus draws no zigzag", (tester) async {
    await pumpSketch(tester, _form());
    await tester.tap(find.text('Reading'));
    await tester.pumpAndSettle();
    expect(_zigzag(tester, 'Status'), isFalse);
  });

  testWidgets('focused: true draws it at any time', (tester) async {
    await pumpSketch(tester, _form(forced: true));
    expect(_zigzag(tester, 'Status'), isTrue);
  });
}
