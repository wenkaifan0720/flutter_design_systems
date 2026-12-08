// A text field and a button inside cyberdeck_ui's boxes keep their own screen-reader nodes. A box that is a node of
// its own (a container, or a box with a label or a role) keeps what it holds as nodes of their own, as a Material
// dialog's content and app bar do: a screen reader reaches the field as a text field named by its own words, not by
// the box's title and every line round it, and the button as a button.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

const _words = 'Words in the box';
const _title = 'Box title';

Widget _content([Widget field = const CyberdeckTextField(labelText: 'Name')]) =>
    SizedBox(
      width: 320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(_words),
          field,
          CyberdeckButton(onPressed: () {}, child: const Text('Press')),
        ],
      ),
    );

final _boxes = <String, Widget Function()>{
  'an app bar': () => CyberdeckAppBar(
    title: const Text(_title),
    actions: [
      const SizedBox(width: 160, child: CyberdeckTextField(labelText: 'Name')),
      CyberdeckButton(onPressed: () {}, child: const Text('Press')),
    ],
  ),
  'a banner': () =>
      CyberdeckBanner(title: const Text(_title), message: _content()),
  'a dialog': () =>
      CyberdeckDialog(title: const Text(_title), content: _content()),
  'a sheet': () => CyberdeckSheet(title: const Text(_title), child: _content()),
  'a labelled box of the app': () =>
      Semantics(container: true, label: _title, child: _content()),
  'an input group in a labelled box of the app': () => Semantics(
    container: true,
    label: _title,
    child: _content(const CyberdeckInputGroup(labelText: 'Name')),
  ),
  'a number field in a labelled box of the app': () => Semantics(
    container: true,
    label: _title,
    child: _content(
      CyberdeckNumberField(value: 3, labelText: 'Name', onChanged: (_) {}),
    ),
  ),
  'a search field in a labelled box of the app': () => Semantics(
    container: true,
    label: _title,
    child: _content(const CyberdeckSearchField(labelText: 'Name')),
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
          CyberdeckApp(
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
