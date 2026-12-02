// Long labels at 200% text, left to right and right to left, under
// CivicApp on its ground: a tree's, a list's, a menu's, a select option's and a
// tab's label ends in Civic's ellipsis or its row grows with the words, and
// the whole label stays in semantics (long_label.dart).
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'long_label.dart';

const _key = ValueKey('part');

Future<void> _app(
  WidgetTester tester,
  Widget part, {
  required TextDirection direction,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  largeText(tester);
  await tester.pumpWidget(
    CivicApp(
      builder: (context, child) =>
          Directionality(textDirection: direction, child: child!),
      home: CivicScreen(
        body: Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(
            width: double.infinity,
            child: KeyedSubtree(key: _key, child: part),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(civicLoadFonts);

  for (final direction in TextDirection.values) {
    final label = direction == TextDirection.rtl ? longLabelRtl : longLabelLtr;
    final way = direction.name;
    group('a long label at 200% ($way)', () {
      testWidgets('a list row', (tester) async {
        final semantics = tester.ensureSemantics();
        await _app(
          tester,
          CivicListGroup(
            children: [CivicListRow(title: Text(label), onTap: () {})],
          ),
          direction: direction,
        );
        expectLabelWhole(
          tester,
          find.byKey(_key),
          label,
          state: 'list row, $way',
        );
        semantics.dispose();
      });

      testWidgets('a tree row', (tester) async {
        final semantics = tester.ensureSemantics();
        final tree = RawTreeController<String>(
          roots: ['Kitchen', label],
          childrenOf: (node) => const [],
        );
        addTearDown(tree.dispose);
        await _app(
          tester,
          CivicTree<String>(controller: tree, labelOf: (n) => n),
          direction: direction,
        );
        expectLabelWhole(
          tester,
          find.byKey(_key),
          label,
          state: 'tree row, $way',
        );
        semantics.dispose();
      });

      testWidgets("a menu's row", (tester) async {
        final semantics = tester.ensureSemantics();
        await _app(
          tester,
          CivicMenu<String>(
            items: [
              CivicMenuItem(value: 'long', label: label),
              const CivicMenuItem(value: 'copy', label: 'Copy the link'),
            ],
            onSelected: (_) {},
            builder: (context, anchor) => CivicButton.secondary(
              onPressed: anchor.toggle,
              child: const Text('Actions'),
            ),
          ),
          direction: direction,
        );
        await tester.tap(find.text('Actions'));
        await tester.pumpAndSettle();
        expectLabelWhole(
          tester,
          find.byType(CivicApp),
          label,
          state: 'menu row, $way',
        );
        semantics.dispose();
      });

      testWidgets("a select's option", (tester) async {
        final semantics = tester.ensureSemantics();
        await _app(
          tester,
          CivicSelect<String>(
            labelText: 'Permit zone',
            value: 'a',
            items: [
              const CivicSelectItem(value: 'a', label: 'Zone A'),
              CivicSelectItem(value: 'long', label: label),
            ],
            onChanged: (_) {},
          ),
          direction: direction,
        );
        await tester.tap(find.text('Zone A'));
        await tester.pumpAndSettle();
        expectLabelWhole(
          tester,
          find.byType(CivicApp),
          label,
          state: 'select option, $way',
        );
        semantics.dispose();
      });

      testWidgets('a tab', (tester) async {
        final semantics = tester.ensureSemantics();
        await _app(
          tester,
          CivicTabBar(
            tabs: [
              const CivicTab(label: Text('Open')),
              CivicTab(label: Text(label)),
            ],
            selectedIndex: 0,
            onTap: (_) {},
          ),
          direction: direction,
        );
        expectLabelWhole(tester, find.byKey(_key), label, state: 'tab, $way');
        semantics.dispose();
      });
    });
  }
}
