// A text field and a button inside appliance_ui's boxes keep their own screen-reader nodes. A box that is a node of
// its own (a container, or a box with a label or a role) keeps what it holds as nodes of their own, as a Material
// dialog's content and app bar do: a screen reader reaches the field as a text field named by its own words, not by
// the box's title and every line round it, and the button as a button.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appliance_ui/appliance_ui.dart';

const _words = 'Words in the box';
const _title = 'Box title';

Widget _content([Widget field = const ApplianceTextField(labelText: 'Name')]) =>
    SizedBox(
      width: 320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(_words),
          field,
          ApplianceButton(onPressed: () {}, child: const Text('Press')),
        ],
      ),
    );

final _boxes = <String, Widget Function()>{
  'a list tile': () => ApplianceListTile(
    title: const Text(_title),
    trailing: SizedBox(
      width: 280,
      child: Row(
        children: [
          const Expanded(child: ApplianceTextField(labelText: 'Name')),
          ApplianceButton(onPressed: () {}, child: const Text('Press')),
        ],
      ),
    ),
  ),
  'a status view': () => ApplianceStatusView(
    status: ApplianceStatus.values.last,
    title: const Text(_title),
    message: _content(),
  ),
  'a banner': () =>
      ApplianceBanner(title: const Text(_title), message: _content()),
  'a dialog': () =>
      ApplianceDialog(title: const Text(_title), content: _content()),
  'a sheet': () => ApplianceSheet(title: const Text(_title), child: _content()),
  'a labelled box of the app': () =>
      Semantics(container: true, label: _title, child: _content()),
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
          ApplianceApp(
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
