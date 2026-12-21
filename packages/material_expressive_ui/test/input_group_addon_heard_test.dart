import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() {
  // A unit after an entry is heard after the entry's name, not before it.
  testWidgets('an input group says its name before its add-ons', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final controller = TextEditingController(text: '160');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      ExpressiveApp(
        home: Center(
          child: SizedBox(
            width: 300,
            child: ExpressiveFormField(
              labelText: 'Budget',
              child: ExpressiveInputGroup(
                semanticLabel: 'Budget',
                controller: controller,
                trailing: [ExpressiveInputGroup.text('h')],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final heard = <String>[];
    void walk(SemanticsNode node) {
      if (node.label.split('\n').contains('h')) heard.add(node.label);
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
    expect(heard, isNotEmpty);
    expect(heard, everyElement('Budget\nh'));
    semantics.dispose();
  });
}
