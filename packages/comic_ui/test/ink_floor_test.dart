// The family's floor for words, as a reader meets them (contrast, not a style rule). A bare Text under ComicApp, with
// no page round it, reads in the theme's ink on the app's ground, by day and by night and after the theme changes, as
// CupertinoApp gives WidgetsApp its text style. And a row the pointer is over, the keys are on or that is chosen (a
// list's, a tree's, a table's, a menu's, a select's option, a segment) keeps its words at 4.5:1 on its fill, left to
// right and right to left. The words are read against the pixels drawn round them: a ground the app leaves unpainted,
// or a state's fill that lets it through, fails.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ink_floor.dart';

Future<void> _app(
  WidgetTester tester,
  Widget home, {
  required Brightness brightness,
  ComicThemeData? theme,
  ComicThemeData? darkTheme,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(900, 1200);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    inkFramed(
      ComicApp(
        brightness: brightness,
        theme: theme,
        darkTheme: darkTheme,
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// Words as Comic letters them: a button's in capitals.
Finder _words(String text) => find.byWidgetPredicate(
  (w) =>
      w is RichText &&
      w.text.toPlainText().trim().toLowerCase() == text.toLowerCase(),
);

Future<void> _hover(WidgetTester tester, Finder target) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(tester.getCenter(target.first));
  await tester.pumpAndSettle();
}

Future<void> _focus(WidgetTester tester, Finder target) async {
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
  Focus.of(tester.element(target.first)).requestFocus();
  await tester.pumpAndSettle();
}

const _key = ValueKey('part');

Widget _page(Widget part) => ComicScaffold(
  body: Align(
    alignment: AlignmentDirectional.topStart,
    child: SizedBox(
      width: 420,
      child: KeyedSubtree(key: _key, child: part),
    ),
  ),
);

void main() {
  setUpAll(comicLoadFonts);

  testWidgets('a bare Text under ComicApp reads in the ink on the ground, '
      'by day, by night and after a change', (tester) async {
    const words = Text('Kettle on');
    for (final b in [Brightness.light, Brightness.dark, Brightness.light]) {
      await _app(tester, words, brightness: b);
      await expectWordsStand(
        tester,
        find.byKey(inkFrame),
        state: 'bare Text, ${b.name}',
      );
    }
    // An app's own colours, changed in place.
    final own = ComicThemeData.from(
      primary: const Color(0xFF1F6FA8),
      brightness: Brightness.dark,
    );
    await _app(tester, words, brightness: Brightness.dark, darkTheme: own);
    await expectWordsStand(
      tester,
      find.byKey(inkFrame),
      state: "bare Text, an app's own night",
    );
  });

  for (final b in Brightness.values) {
    for (final dir in TextDirection.values) {
      group('rows keep their words at 4.5:1 (${b.name}, ${dir.name})', () {
        final at = '${b.name} ${dir.name}';

        testWidgets('a list', (tester) async {
          await _app(
            tester,
            _page(
              ComicListSection(
                children: [
                  ComicListTile(title: 'Kettle', onPressed: () {}),
                  ComicListTile(
                    title: 'Toaster',
                    subtitle: 'Two slots',
                    selected: true,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            brightness: b,
            direction: dir,
          );
          final part = find.byKey(_key);
          await expectWordsStand(tester, part, state: '$at, list, chosen row');
          await _hover(tester, _words('Kettle'));
          await expectWordsStand(tester, part, state: '$at, list, hovered row');
          await _focus(tester, _words('Kettle'));
          await expectWordsStand(tester, part, state: '$at, list, focused row');
        });

        testWidgets('a tree', (tester) async {
          final tree = RawTreeController<String>(
            roots: const ['Kitchen', 'Hall'],
            childrenOf: (node) => const [],
          )..select('Hall');
          addTearDown(tree.dispose);
          await _app(
            tester,
            _page(ComicTreeView<String>(controller: tree, labelOf: (n) => n)),
            brightness: b,
            direction: dir,
          );
          final part = find.byKey(_key);
          await expectWordsStand(tester, part, state: '$at, tree, chosen row');
          await _hover(tester, _words('Kitchen'));
          await expectWordsStand(tester, part, state: '$at, tree, hovered row');
          await _focus(tester, _words('Kitchen'));
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          await expectWordsStand(tester, part, state: '$at, tree, focused row');
        });

        testWidgets('a table', (tester) async {
          final table = RawDataTableController<String>(
            rows: const ['Kettle', 'Toaster'],
            columns: const [RawDataColumn<String>(id: 'name', label: 'Name')],
          )..toggle('Toaster');
          addTearDown(table.dispose);
          await _app(
            tester,
            _page(
              ComicDataTable<String>(
                controller: table,
                cellBuilder: (context, row, column) => Text(row),
              ),
            ),
            brightness: b,
            direction: dir,
          );
          final part = find.byKey(_key);
          await expectWordsStand(tester, part, state: '$at, table, chosen row');
          await _hover(tester, _words('Kettle'));
          await expectWordsStand(
            tester,
            part,
            state: '$at, table, hovered row',
          );
          await _focus(tester, _words('Kettle'));
          await expectWordsStand(
            tester,
            part,
            state: '$at, table, focused row',
          );
        });

        testWidgets("a menu's rows", (tester) async {
          await _app(
            tester,
            _page(
              ComicMenuAnchor<String>(
                items: const [
                  ComicMenuItem('rename', 'Rename'),
                  ComicMenuItem('duplicate', 'Duplicate'),
                ],
                builder: (context, open) =>
                    ComicButton.filled('More', onPressed: open),
              ),
            ),
            brightness: b,
            direction: dir,
          );
          await tester.tap(_words('More').first);
          await tester.pumpAndSettle();
          final menu = find.byKey(inkFrame);
          await _hover(tester, _words('Rename'));
          await expectWordsStand(tester, menu, state: '$at, menu, hovered row');
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          await expectWordsStand(tester, menu, state: '$at, menu, keyed row');
        });

        testWidgets("a select's options", (tester) async {
          await _app(
            tester,
            _page(
              ComicSelect<String>(
                labelText: 'Sort by',
                value: 'new',
                options: const [
                  ComicSelectOption('new', 'Newest'),
                  ComicSelectOption('low', 'Price, low to high'),
                ],
                onChanged: (_) {},
              ),
            ),
            brightness: b,
            direction: dir,
          );
          await tester.tap(_words('Newest').first);
          await tester.pumpAndSettle();
          final list = find.byKey(inkFrame);
          await expectWordsStand(
            tester,
            list,
            state: '$at, select, chosen option',
          );
          await _hover(tester, _words('Price, low to high'));
          await expectWordsStand(
            tester,
            list,
            state: '$at, select, hovered option',
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
          await tester.pumpAndSettle();
          await expectWordsStand(
            tester,
            list,
            state: '$at, select, keyed option',
          );
        });

        testWidgets('segments', (tester) async {
          await _app(
            tester,
            _page(
              ComicSegmentedButton<String>(
                semanticLabel: 'View',
                segments: const [
                  ComicButtonSegment('day', 'Day'),
                  ComicButtonSegment('week', 'Week'),
                  ComicButtonSegment('month', 'Month'),
                ],
                value: 'week',
                onChanged: (_) {},
              ),
            ),
            brightness: b,
            direction: dir,
          );
          final part = find.byKey(_key);
          await expectWordsStand(tester, part, state: '$at, segments, chosen');
          await _hover(tester, _words('Day'));
          await expectWordsStand(tester, part, state: '$at, segments, hovered');
          await _focus(tester, _words('Month'));
          await expectWordsStand(tester, part, state: '$at, segments, focused');
        });
      });
    }
  }
}
