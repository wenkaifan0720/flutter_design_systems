// A tag input's field carries its label: a screen reader on the field
// hears what it is for, not only its placeholder, and the drawn label is
// silent so the name is heard once.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets("a tag input's field is named by its label", (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      CyberdeckApp(
        builder: (context, app) => CyberdeckHost(child: app!),
        home: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 360,
            child: CyberdeckTagInput<String>(
              values: const ['sci-fi'],
              onChanged: (_) {},
              options: const ['sci-fi', 'essays'],
              labelText: 'Tags',
              hintText: 'Add a tag',
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    final field = tester
        .getSemantics(find.byType(EditableText))
        .getSemanticsData();
    expect(field.label, contains('Tags'));
    expect(
      find.bySemanticsLabel('Tags'),
      findsOneWidget,
      reason: 'the drawn label is silent',
    );
    semantics.dispose();
  });
}
