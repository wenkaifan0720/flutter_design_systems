// Long labels at 200% text, left to right and right to left, under
// ComicApp on its ground: a tree's, a list's, a menu's, a select option's and a
// tab's label ends in Comic's ellipsis or its row grows with the words, and
// the whole label stays in semantics (long_label.dart).
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'long_label.dart';

const _key = ValueKey('part');

Finder _words(String text) => find.byWidgetPredicate(
  (w) =>
      w is RichText &&
      w.text.toPlainText().trim().toLowerCase() == text.toLowerCase(),
);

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
    ComicApp(
      builder: (context, child) =>
          Directionality(textDirection: direction, child: child!),
      home: ComicScaffold(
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
  setUpAll(comicLoadFonts);

  for (final direction in TextDirection.values) {
    final label = direction == TextDirection.rtl ? longLabelRtl : longLabelLtr;
    final way = direction.name;
    group('a long label at 200% ($way)', () {
      testWidgets('a list row', (tester) async {
        final semantics = tester.ensureSemantics();
        await _app(
          tester,
          ComicListSection(
            children: [ComicListTile(title: Text(label), onPressed: () {})],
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
          ComicTreeView<String>(controller: tree, labelOf: (n) => n),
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
          ComicMenuAnchor<String>(
            items: [
              ComicMenuItem('long', label),
              const ComicMenuItem('rename', 'Rename'),
            ],
            builder: (context, open) =>
                ComicButton.filled(onPressed: open, child: const Text('More')),
          ),
          direction: direction,
        );
        await tester.tap(_words('More').first);
        await tester.pumpAndSettle();
        expectLabelWhole(
          tester,
          find.byType(ComicApp),
          label,
          state: 'menu row, $way',
        );
        semantics.dispose();
      });

      testWidgets("a select's option", (tester) async {
        final semantics = tester.ensureSemantics();
        await _app(
          tester,
          ComicSelect<String>(
            labelText: 'Sort by',
            value: 'new',
            options: [
              const ComicSelectOption('new', 'Newest'),
              ComicSelectOption('long', label),
            ],
            onChanged: (_) {},
          ),
          direction: direction,
        );
        await tester.tap(_words('Newest').first);
        await tester.pumpAndSettle();
        expectLabelWhole(
          tester,
          find.byType(ComicApp),
          label,
          state: 'select option, $way',
        );
        semantics.dispose();
      });

      testWidgets('a tab', (tester) async {
        final semantics = tester.ensureSemantics();
        await _app(
          tester,
          ComicTabBar(tabs: ['Open', label], onTap: (_) {}),
          direction: direction,
        );
        expectLabelWhole(tester, find.byKey(_key), label, state: 'tab, $way');
        semantics.dispose();
      });
    });
  }
}
