// A text area's label stands as far above its box as a text field's.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() {
  testWidgets('a text area and a field keep one label gap', (tester) async {
    final title = TextEditingController(), notes = TextEditingController();
    addTearDown(title.dispose);
    addTearDown(notes.dispose);
    await tester.pumpWidget(
      MinimalApp(
        home: Column(
          children: [
            MinimalTextField(labelText: 'Title', controller: title),
            MinimalTextArea(labelText: 'Notes', controller: notes),
          ],
        ),
      ),
    );
    double gap(String label, int field) {
      final box = find
          .ancestor(
            of: find.byType(EditableText).at(field),
            matching: find.byType(DecoratedBox),
          )
          .first;
      return tester.getRect(box).top - tester.getRect(find.text(label)).bottom;
    }

    expect(gap('Notes', 1), gap('Title', 0));
  });
}
