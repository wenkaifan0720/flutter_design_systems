// Long labels at 200% text, left to right and right to left, under
// BrutalApp on its ground: a tree's, a list's, a menu's, a select option's and a
// tab's label ends in Brutal's ellipsis or its row grows with the words, and
// the whole label stays in semantics (long_label.dart).
import 'package:brutal_ui/brutal_ui.dart';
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
    BrutalApp(
      builder: (context, child) =>
          Directionality(textDirection: direction, child: child!),
      home: BrutalScreen(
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
  setUpAll(brutalLoadFonts);

  for (final direction in TextDirection.values) {
    final label = direction == TextDirection.rtl ? longLabelRtl : longLabelLtr;
    final way = direction.name;
    group('a long label at 200% ($way)', () {
      testWidgets('a list row', (tester) async {
        final semantics = tester.ensureSemantics();
        await _app(
          tester,
          BrutalListGroup(
            children: [BrutalListTile(title: Text(label), onTap: () {})],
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
        final tree = BrutalTreeController<String>(
          roots: ['Kitchen', label],
          childrenOf: (node) => const [],
        );
        addTearDown(tree.dispose);
        await _app(
          tester,
          BrutalTree<String>(controller: tree, labelOf: (n) => n),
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
          BrutalMenu(
            items: [
              BrutalMenuItem(label: Text(label), onPressed: () {}),
              BrutalMenuItem(label: const Text('Rename'), onPressed: () {}),
            ],
            builder: (context, toggle, open) => BrutalButton.filled(
              onPressed: toggle,
              child: const Text('More'),
            ),
          ),
          direction: direction,
        );
        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();
        expectLabelWhole(
          tester,
          find.byType(BrutalApp),
          label,
          state: 'menu row, $way',
        );
        semantics.dispose();
      });

      testWidgets("a select's option", (tester) async {
        final semantics = tester.ensureSemantics();
        await _app(
          tester,
          BrutalSelect<String>(
            labelText: 'Sort by',
            value: 'new',
            items: [
              const BrutalSelectItem(value: 'new', label: Text('Newest')),
              BrutalSelectItem(value: 'long', label: Text(label)),
            ],
            onChanged: (_) {},
          ),
          direction: direction,
        );
        await tester.tap(find.text('Newest'));
        await tester.pumpAndSettle();
        expectLabelWhole(
          tester,
          find.byType(BrutalApp),
          label,
          state: 'select option, $way',
        );
        semantics.dispose();
      });

      testWidgets('a tab', (tester) async {
        final semantics = tester.ensureSemantics();
        await _app(
          tester,
          BrutalTabBar(
            tabs: [const Text('Open'), Text(label)],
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
