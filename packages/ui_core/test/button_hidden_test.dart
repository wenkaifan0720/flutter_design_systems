import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// Every node in the tree that carries [label], merged-in nodes too, and
// whether each is hidden.
List<bool> _hidden(WidgetTester tester, String label) {
  final found = <bool>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.label == label) found.add(data.flagsCollection.isHidden);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final owner = tester.renderObject(find.byType(ListView)).owner!;
  visit(owner.semanticsOwner!.rootSemanticsNode!);
  return found;
}

// A 300 high list of 60 high rows: rows 0 to 4 in sight, 5 to 9 in its cache
// extent.
Widget _list(Widget Function(int i) row) => harness(
  Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 300,
      height: 300,
      child: ListView(children: [for (var i = 0; i < 20; i++) row(i)]),
    ),
  ),
);

Future<void> _expectRows(WidgetTester tester) async {
  expect(_hidden(tester, 'Row 1'), [false]);
  expect(_hidden(tester, 'Row 6'), [true]);
  await tester.drag(find.byType(ListView), const Offset(0, -300));
  await tester.pump();
  expect(_hidden(tester, 'Row 6'), [false]);
  expect(_hidden(tester, 'Row 1'), [true]);
}

void main() {
  for (final (name, merge, exclude) in [
    ('merging what it holds', true, false),
    ('its own label, what it holds left out', true, true),
    ('not merging', false, true),
  ]) {
    testWidgets('a button row out of sight is one node, hidden: $name', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _list(
          (i) => RawButton(
            onPressed: () {},
            semanticLabel: exclude ? 'Row $i' : null,
            excludeSemantics: exclude,
            mergeSemantics: merge,
            minimumSize: const Size(300, 60),
            builder: (context, states, _) => Text('Row $i'),
          ),
        ),
      );
      await _expectRows(tester);
      semantics.dispose();
    });
  }

  testWidgets('a context menu row out of sight is one node, hidden', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _list(
        (i) => RawContextMenu(
          menuChildren: const [],
          mergeSemantics: true,
          itemBuilder: (context, entry, level, states) => const SizedBox(),
          surfaceBuilder: (context, info, items) => const SizedBox(),
          child: SizedBox(height: 60, child: Text('Row $i')),
        ),
      ),
    );
    await _expectRows(tester);
    semantics.dispose();
  });
}
