// A context menu's region as a screen reader finds it: named, or one node
// with the one thing it holds, "Show menu" among that node's actions.
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _showMenu = CustomSemanticsAction(label: 'Show menu');

Widget _menu({
  required Widget child,
  String? regionLabel,
  bool mergeSemantics = false,
}) => Align(
  alignment: Alignment.topLeft,
  child: RawContextMenu(
    menuChildren: [RawMenuEntry(label: 'Copy', onPressed: () {})],
    regionLabel: regionLabel,
    mergeSemantics: mergeSemantics,
    itemBuilder: (context, entry, level, states) =>
        SizedBox(width: 120, height: 40, child: Text(entry.label)),
    surfaceBuilder: (context, info, items) =>
        Column(mainAxisSize: MainAxisSize.min, children: items),
    child: SizedBox(width: 400, height: 80, child: child),
  ),
);

// A message: a node of its own, named, as RawChatMessage's.
final _message = Semantics(
  container: true,
  label: 'Ana, Hello, 9:30 AM',
  child: const ExcludeSemantics(child: Text('Hello')),
);

SemanticsNode _withShowMenu(WidgetTester tester) {
  final id = CustomSemanticsAction.getIdentifier(_showMenu);
  return find.semantics
      .byPredicate(
        // The node a screen reader lands on: not one merged into another.
        (node) =>
            !node.isMergedIntoParent &&
            (node.getSemanticsData().customSemanticsActionIds?.contains(id) ??
                false),
      )
      .evaluate()
      .single;
}

void main() {
  testWidgets('mergeSemantics: the message is the node with "Show menu" and '
      'the long press; it opens the menu', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(_menu(child: _message, mergeSemantics: true)),
    );
    final node = _withShowMenu(tester);
    expect(node.getSemanticsData().label, 'Ana, Hello, 9:30 AM');
    expect(
      node.getSemanticsData().hasAction(SemanticsAction.longPress),
      isTrue,
    );
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    node.owner!.performAction(
      node.id,
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(_showMenu),
    );
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('regionLabel names the region; the controls in it stay apart', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        _menu(
          regionLabel: 'Files',
          child: Row(
            children: [
              RawButton(
                onPressed: () {},
                semanticLabel: 'Report.pdf',
                builder: (context, states, _) => const Text('Report.pdf'),
              ),
              RawButton(
                onPressed: () {},
                semanticLabel: 'Notes.txt',
                builder: (context, states, _) => const Text('Notes.txt'),
              ),
            ],
          ),
        ),
      ),
    );
    final node = _withShowMenu(tester);
    expect(node.getSemanticsData().label, 'Files');
    expect(find.semantics.byLabel('Report.pdf'), findsOne);
    expect(find.semantics.byLabel('Notes.txt'), findsOne);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('without either, plain text merges into the region and names '
      'it, as before', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(harness(_menu(child: const Text('Report.pdf'))));
    expect(_withShowMenu(tester).getSemanticsData().label, 'Report.pdf');
    semantics.dispose();
  });

  testWidgets('a given regionLabel gives way to mergeSemantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        _menu(child: _message, regionLabel: 'Messages', mergeSemantics: true),
      ),
    );
    expect(
      _withShowMenu(tester).getSemanticsData().label,
      'Ana, Hello, 9:30 AM',
    );
    semantics.dispose();
  });

  test('debugFillProperties names both', () {
    final builder = DiagnosticPropertiesBuilder();
    RawContextMenu(
      menuChildren: const [],
      regionLabel: 'Files',
      mergeSemantics: true,
      itemBuilder: (context, entry, level, states) => const SizedBox(),
      surfaceBuilder: (context, info, items) => const SizedBox(),
      child: const SizedBox(),
    ).debugFillProperties(builder);
    final shown = builder.properties
        .where((p) => {'regionLabel', 'mergeSemantics'}.contains(p.name))
        .map((p) => p.toString());
    expect(shown, ['regionLabel: "Files"', 'one node with its child']);
  });
}
