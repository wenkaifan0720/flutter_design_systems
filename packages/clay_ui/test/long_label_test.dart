// Long labels at 200% text, left to right and right to left, under
// ClayApp on its ground: a tree's, a list's, a menu's, a select option's and a
// tab's label ends in Clay's ellipsis or its row grows with the words, and
// the whole label stays in semantics (long_label.dart).
import 'package:clay_ui/clay_parts.dart';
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
    ClayApp(
      builder: (context, child) =>
          Directionality(textDirection: direction, child: child!),
      home: ClayScreen(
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
  setUpAll(clayLoadFonts);

  for (final direction in TextDirection.values) {
    final label = direction == TextDirection.rtl ? longLabelRtl : longLabelLtr;
    final way = direction.name;
    group('a long label at 200% ($way)', () {
      testWidgets('a list row', (tester) async {
        final semantics = tester.ensureSemantics();
        await _app(
          tester,
          ClayGroup(
            children: [ClayListTile(title: Text(label), onTap: () {})],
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
        final tree = ClayTreeController<String>(
          roots: ['Kitchen', label],
          childrenOf: (node) => const [],
        );
        addTearDown(tree.dispose);
        await _app(
          tester,
          ClayTree<String>(controller: tree, labelOf: (n) => n),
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
          ClayMenu(
            items: [
              ClayMenuItem(label: Text(label), onPressed: () {}),
              ClayMenuItem(label: const Text('Rename'), onPressed: () {}),
            ],
            builder: (context, toggle, open) =>
                ClayButton.filled(onPressed: toggle, child: const Text('More')),
          ),
          direction: direction,
        );
        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();
        expectLabelWhole(
          tester,
          find.byType(ClayApp),
          label,
          state: 'menu row, $way',
        );
        semantics.dispose();
      });

      testWidgets("a select's option", (tester) async {
        final semantics = tester.ensureSemantics();
        await _app(
          tester,
          ClaySelect<String>(
            labelText: 'Sort by',
            value: 'new',
            items: [
              const ClaySelectItem(value: 'new', label: Text('Newest')),
              ClaySelectItem(value: 'long', label: Text(label)),
            ],
            onChanged: (_) {},
          ),
          direction: direction,
        );
        await tester.tap(find.text('Newest'));
        await tester.pumpAndSettle();
        expectLabelWhole(
          tester,
          find.byType(ClayApp),
          label,
          state: 'select option, $way',
        );
        semantics.dispose();
      });

      testWidgets('a tab', (tester) async {
        final semantics = tester.ensureSemantics();
        await _app(
          tester,
          ClayTabBar(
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
