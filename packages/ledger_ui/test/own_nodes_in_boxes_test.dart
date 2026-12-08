// A text field and a button inside ledger_ui's boxes keep their own screen-reader nodes. A box that is a node of
// its own (a container, or a box with a label or a role) keeps what it holds as nodes of their own, as a Material
// dialog's content and app bar do: a screen reader reaches the field as a text field named by its own words, not by
// the box's title and every line round it, and the button as a button.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

const _words = 'Words in the box';
const _title = 'Box title';

Widget _content([Widget field = const LedgerTextField(labelText: 'Name')]) =>
    SizedBox(
      width: 320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(_words),
          field,
          LedgerButton(const Text('Press'), onPressed: () {}),
        ],
      ),
    );

final _boxes = <String, Widget Function()>{
  'a top bar': () => LedgerTopBar(
    title: const Text(_title),
    actions: [
      const SizedBox(width: 160, child: LedgerTextField(hintText: 'Name')),
      LedgerButton(const Text('Press'), onPressed: () {}),
    ],
  ),
  'an action bar': () => LedgerActionBar(
    label: const Text(_title),
    summaryContent: const SizedBox(
      width: 160,
      child: LedgerTextField(labelText: 'Name'),
    ),
    action: LedgerButton(const Text('Press'), onPressed: () {}),
  ),
  'a banner': () => LedgerBanner(title: const Text(_title), text: _content()),
  'a dialog': () =>
      LedgerDialog(title: const Text(_title), children: [_content()]),
  'a labelled box of the app': () =>
      Semantics(container: true, label: _title, child: _content()),
  'a search field in a labelled box of the app': () => Semantics(
    container: true,
    label: _title,
    child: _content(const LedgerSearchField(semanticLabel: 'Name')),
  ),
  'a multi-select in a labelled box of the app': () => Semantics(
    container: true,
    label: _title,
    child: _content(
      LedgerMultiSelect<String>(
        values: const [],
        onChanged: (_) {},
        labelText: 'Name',
      ),
    ),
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
          LedgerApp(
            currency: 'USD',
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
