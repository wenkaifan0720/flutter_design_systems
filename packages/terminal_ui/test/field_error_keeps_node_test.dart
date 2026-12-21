import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() {
  // On the web a screen reader's input is the field's semantics node: a new
  // node is a new input, which drops the focus and the keys typed meanwhile.
  // So the node stays the same while the line under the field comes and goes.
  int fieldNode() => find.semantics
      .byPredicate(
        (node) => node.getSemanticsData().flagsCollection.isTextField,
      )
      .evaluate()
      .single
      .id;

  Future<List<int>> typeInto(
    WidgetTester tester, {
    required double width,
    required String error,
    String? suffixText,
  }) async {
    final controller = TextEditingController(text: '160');
    addTearDown(controller.dispose);
    String? shown;
    await tester.pumpWidget(
      TermApp(
        home: StatefulBuilder(
          builder: (context, setState) => Center(
            child: SizedBox(
              width: width,
              child: TermTextField(
                controller: controller,
                labelText: 'Budget',
                suffixText: suffixText,
                errorText: shown,
                onChanged: (text) => setState(
                  () => shown = int.tryParse(text) == null ? error : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    final nodes = [fieldNode()];
    for (final text in ['x', '1']) {
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        ),
      );
      await tester.pumpAndSettle();
      nodes.add(fieldNode());
    }
    return nodes;
  }

  testWidgets('an error in the frame keeps the field\'s node', (tester) async {
    final semantics = tester.ensureSemantics();
    final nodes = await typeInto(
      tester,
      width: 400,
      error: 'Enter a number.',
      suffixText: 'h',
    );
    expect(nodes.toSet(), hasLength(1));
    semantics.dispose();
  });

  testWidgets('an error under the frame keeps the field\'s node', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final nodes = await typeInto(
      tester,
      width: 240,
      error: 'Enter the budget in whole hours, as a number.',
    );
    expect(nodes.toSet(), hasLength(1));
    semantics.dispose();
  });
}
