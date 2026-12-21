import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

void main() {
  // The label drawn over an input group names its entry, as a text field's
  // names its own: a screen reader on the entry hears what it is for.
  testWidgets('an input group\'s entry is named by its label', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = TextEditingController(text: '160');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      CyberdeckApp(
        home: Center(
          child: SizedBox(
            width: 300,
            child: CyberdeckInputGroup(
              controller: controller,
              labelText: 'Budget',
              suffix: const Text('h'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final fields = <String>[];
    final named = <String>[];
    void walk(SemanticsNode node) {
      final data = node.getSemanticsData();
      if (data.flagsCollection.isTextField) fields.add(node.label);
      if (node.label.contains('Budget')) named.add(node.label);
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
    expect(fields, ['Budget']);
    // Said once, by the entry.
    expect(named, ['Budget']);
    semantics.dispose();
  });
}
