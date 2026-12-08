// A text field and a button inside fluent2_design_ui's boxes keep their own screen-reader nodes. A box that is a node of
// its own (a container, or a box with a label or a role) keeps what it holds as nodes of their own, as a Material
// dialog's content and app bar do: a screen reader reaches the field as a text field named by its own words, not by
// the box's title and every line round it, and the button as a button.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

const _words = 'Words in the box';
const _title = 'Box title';

Widget _content([Widget field = const Fluent2TextField(hintText: 'Name')]) =>
    SizedBox(
      width: 320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(_words),
          field,
          Fluent2Button(onPressed: () {}, child: const Text('Press')),
        ],
      ),
    );

final _boxes = <String, Widget Function()>{
  'a card': () => Fluent2Card(children: [_content()]),
  'a list item': () => Fluent2ListItem(
    title: const Text(_title),
    trailing: SizedBox(
      width: 280,
      child: Row(
        children: [
          const Expanded(child: Fluent2TextField(hintText: 'Name')),
          Fluent2Button(onPressed: () {}, child: const Text('Press')),
        ],
      ),
    ),
  ),
  'a pane beside': () =>
      Fluent2Beside(pane: _content(), child: const Text(_title)),
  'a message bar': () =>
      Fluent2MessageBar(title: const Text(_title), body: _content()),
  'a dialog': () =>
      Fluent2Dialog(title: const Text(_title), content: _content()),
  'a sheet': () => Fluent2Sheet(title: const Text(_title), child: _content()),
  'a labelled box of the app': () =>
      Semantics(container: true, label: _title, child: _content()),
  'an input group in a labelled box of the app': () => Semantics(
    container: true,
    label: _title,
    child: _content(const Fluent2InputGroup(semanticLabel: 'Name')),
  ),
};

/// Every node a screen reader reaches: what a merged node holds is in its data.
List<SemanticsData> _reached(WidgetTester tester) {
  final reached = <SemanticsData>[];
  bool visit(SemanticsNode node) {
    if (!node.isMergedIntoParent) reached.add(node.getSemanticsData());
    if (!node.mergeAllDescendantsIntoThisNode) node.visitChildren(visit);
    return true;
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root);
  }
  return reached;
}

void main() {
  for (final MapEntry(key: name, value: box) in _boxes.entries) {
    testWidgets('$name: a field and a button inside keep their own nodes', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          Fluent2App(
            home: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 720,
                  maxHeight: 640,
                ),
                child: box(),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        final reached = _reached(tester);
        final fields = [
          for (final n in reached)
            if (n.flagsCollection.isTextField) n,
        ];
        final buttons = [
          for (final n in reached)
            if (n.flagsCollection.isButton &&
                n.label.toLowerCase().contains('press'))
              n,
        ];
        expect(fields, hasLength(1));
        final field = fields.single.label.toLowerCase();
        expect(field, isNot(contains(_words.toLowerCase())), reason: field);
        expect(field, isNot(contains(_title.toLowerCase())), reason: field);
        expect(buttons, hasLength(1));
        expect(buttons.single.label.toLowerCase(), 'press');
      } finally {
        semantics.dispose();
      }
    });
  }
}
