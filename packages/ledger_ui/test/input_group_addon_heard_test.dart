import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  // A unit after an entry is heard after the entry's name, not left unsaid.
  testWidgets('an input group says its name before its add-ons', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final controller = TextEditingController(text: '160');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      LedgerApp(
        currency: 'USD',
        home: Center(
          child: SizedBox(
            width: 300,
            child: LedgerInputGroup(
              controller: controller,
              labelText: 'Budget',
              after: const Text('h'),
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
