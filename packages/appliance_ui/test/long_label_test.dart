// Long labels at 200% text, left to right and right to left, under
// ApplianceApp on its ground: a tree's, a list's, a menu's, a select option's and a
// tab's label ends in Appliance's ellipsis or its row grows with the words, and
// the whole label stays in semantics (long_label.dart).
import 'package:appliance_ui/appliance_ui.dart';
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
    ApplianceApp(
      builder: (context, child) =>
          Directionality(textDirection: direction, child: child!),
      home: ApplianceScreen(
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
  setUpAll(applianceLoadFonts);

  for (final direction in TextDirection.values) {
    final label = direction == TextDirection.rtl ? longLabelRtl : longLabelLtr;
    final way = direction.name;
    group('a long label at 200% ($way)', () {
      testWidgets('a list row', (tester) async {
        final semantics = tester.ensureSemantics();
        await _app(
          tester,
          ApplianceListGroup(
            children: [ApplianceListTile(title: Text(label), onTap: () {})],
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
          ApplianceTree<String>(controller: tree, labelOf: (n) => n),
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
          ApplianceMenu(
            entries: [
              RawMenuEntry(label: label, onPressed: () {}),
              RawMenuEntry(label: 'Rename', onPressed: () {}),
            ],
            builder: (context, anchor) => ApplianceButton.filled(
              onPressed: anchor.toggle,
              child: const Text('More'),
            ),
          ),
          direction: direction,
        );
        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();
        expectLabelWhole(
          tester,
          find.byType(ApplianceApp),
          label,
          state: 'menu row, $way',
        );
        semantics.dispose();
      });

      testWidgets("a select's option", (tester) async {
        final semantics = tester.ensureSemantics();
        await _app(
          tester,
          ApplianceSelect<String>(
            labelText: 'Sort by',
            value: 'new',
            items: [
              const ApplianceSelectItem(value: 'new', label: Text('Newest')),
              ApplianceSelectItem(value: 'long', label: Text(label)),
            ],
            onChanged: (_) {},
          ),
          direction: direction,
        );
        await tester.tap(find.text('Newest'));
        await tester.pumpAndSettle();
        expectLabelWhole(
          tester,
          find.byType(ApplianceApp),
          label,
          state: 'select option, $way',
        );
        semantics.dispose();
      });

      testWidgets('a tab', (tester) async {
        final semantics = tester.ensureSemantics();
        await _app(
          tester,
          ApplianceTabBar<String>(
            tabs: [
              const ApplianceSegment(value: 'open', label: Text('Open')),
              ApplianceSegment(value: 'long', label: Text(label)),
            ],
            value: 'open',
            onChanged: (_) {},
          ),
          direction: direction,
        );
        expectLabelWhole(tester, find.byKey(_key), label, state: 'tab, $way');
        semantics.dispose();
      });
    });
  }
}
