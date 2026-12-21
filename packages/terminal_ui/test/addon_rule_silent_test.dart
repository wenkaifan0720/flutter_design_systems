import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() {
  // The rule between a field's words and its add-ons is drawn, not said.
  testWidgets('an add-on\'s rule is not heard', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = TextEditingController(text: '160');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      TermApp(
        home: Center(
          child: SizedBox(
            width: 300,
            child: TermTextField(
              controller: controller,
              labelText: 'Budget',
              prefixText: '~',
              suffixText: 'h',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final heard = <String>[];
    void walk(SemanticsNode node) {
      if (node.label.isNotEmpty) heard.add(node.label);
      node.visitChildren((child) {
        walk(child);
        return true;
      });
    }

    walk(
      tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
    );
    expect(heard, contains('h'));
    expect(heard.where((label) => label.contains('│')), isEmpty);
    semantics.dispose();
  });
}
