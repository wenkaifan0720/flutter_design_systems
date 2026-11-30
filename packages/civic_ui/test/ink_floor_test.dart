// The family's floor for words, as a reader meets them (contrast, not a
// style rule). A bare Text under CivicApp, with no screen round it,
// reads in the theme's ink on the app's ground, by day and by night and
// after the theme changes, as CupertinoApp gives WidgetsApp its text
// style. And a row the pointer is over, the keys are on or that is chosen
// (a list's, a tree's, a table's, a menu's, a select's option, a segment)
// keeps its words at 4.5:1 on its fill, left to right and right to left. The
// words are read against the pixels drawn round them: a ground the app
// leaves unpainted, or a state's fill that lets it through, fails.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ink_floor.dart';

Future<void> _app(
  WidgetTester tester,
  Widget home, {
  required Brightness brightness,
  CivicThemeData? theme,
  CivicThemeData? darkTheme,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(900, 1200);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    inkFramed(
      CivicApp(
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

Future<void> _hover(WidgetTester tester, Finder target) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(tester.getCenter(target));
  await tester.pumpAndSettle();
}

Future<void> _focus(WidgetTester tester, Finder target) async {
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
  Focus.of(tester.element(target)).requestFocus();
  await tester.pumpAndSettle();
}

const _key = ValueKey('part');

Widget _page(Widget part) => CivicScreen(
  body: Align(
    alignment: AlignmentDirectional.topStart,
    child: SizedBox(
      width: 420,
      child: KeyedSubtree(key: _key, child: part),
    ),
  ),
);

/// The floating list a menu or a select opens, found by its type's name (its
/// class is the look's own, not exported).
Finder _floating(String label, String type) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate(
    (widget) => widget.runtimeType.toString().startsWith(type),
  ),
);

void main() {
  setUpAll(civicLoadFonts);

  testWidgets('a bare Text under CivicApp reads in the ink on the ground, '
      'by day, by night and after a change', (tester) async {
    const words = Text('Permit renewed');
    for (final b in [Brightness.light, Brightness.dark, Brightness.light]) {
      await _app(tester, words, brightness: b);
      await expectWordsStand(
        tester,
        find.byKey(inkFrame),
        state: 'bare Text, ${b.name}',
      );
    }
    // An app's own colours, changed in place.
    final own = CivicThemeData.from(
      action: const Color(0xFF66C8DA),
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
              CivicListGroup(
                children: [
                  CivicListRow(title: const Text('Parking'), onTap: () {}),
                  CivicListRow(
                    title: const Text('Waste'),
                    subtitle: const Text('Two bins'),
                    selected: true,
                    onTap: () {},
                  ),
                ],
              ),
            ),
            brightness: b,
            direction: dir,
          );
          final part = find.byKey(_key);
          await expectWordsStand(tester, part, state: '$at, list, chosen row');
          await _hover(tester, find.text('Parking'));
          await expectWordsStand(tester, part, state: '$at, list, hovered row');
          await _focus(tester, find.text('Parking'));
          await expectWordsStand(tester, part, state: '$at, list, focused row');
        });

        testWidgets('a tree', (tester) async {
          final tree = RawTreeController<String>(
            roots: const ['Housing', 'Roads'],
            childrenOf: (node) => const [],
          )..select('Roads');
          addTearDown(tree.dispose);
          await _app(
            tester,
            _page(CivicTree<String>(controller: tree, labelOf: (n) => n)),
            brightness: b,
            direction: dir,
          );
          final part = find.byKey(_key);
          await expectWordsStand(tester, part, state: '$at, tree, chosen row');
          await _hover(tester, find.text('Housing'));
          await expectWordsStand(tester, part, state: '$at, tree, hovered row');
          await _focus(tester, find.text('Housing'));
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          await expectWordsStand(tester, part, state: '$at, tree, focused row');
        });

        testWidgets('a table', (tester) async {
          final table = RawDataTableController<String>(
            rows: const ['Parking', 'Waste'],
            columns: [
              RawDataColumn<String>(
                id: 'name',
                label: 'Service',
                sortKey: (r) => r,
              ),
            ],
          )..toggle('Waste');
          addTearDown(table.dispose);
          await _app(
            tester,
            _page(
              CivicTable<String>(
                controller: table,
                selectable: true,
                cellBuilder: (context, row, column) => Text(row),
              ),
            ),
            brightness: b,
            direction: dir,
          );
          final part = find.byKey(_key);
          await expectWordsStand(tester, part, state: '$at, table, chosen row');
          await _hover(tester, find.text('Parking'));
          await expectWordsStand(
            tester,
            part,
            state: '$at, table, hovered row',
          );
          await _focus(tester, find.text('Parking'));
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
              CivicMenu<String>(
                items: const [
                  CivicMenuItem(value: 'print', label: 'Print this page'),
                  CivicMenuItem(value: 'copy', label: 'Copy the link'),
                ],
                onSelected: (_) {},
                builder: (context, anchor) => CivicButton.secondary(
                  onPressed: anchor.toggle,
                  child: const Text('Actions'),
                ),
              ),
            ),
            brightness: b,
            direction: dir,
          );
          await tester.tap(find.text('Actions'));
          await tester.pumpAndSettle();
          final menu = _floating('Print this page', 'CivicMenuPanel');
          await _hover(tester, find.text('Print this page'));
          await expectWordsStand(tester, menu, state: '$at, menu, hovered row');
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          await expectWordsStand(tester, menu, state: '$at, menu, keyed row');
        });

        testWidgets("a select's options", (tester) async {
          await _app(
            tester,
            _page(
              CivicSelect<String>(
                labelText: 'Permit zone',
                value: 'a',
                items: const [
                  CivicSelectItem(value: 'a', label: 'Zone A: Old Town'),
                  CivicSelectItem(value: 'b', label: 'Zone B: Harbourside'),
                ],
                onChanged: (_) {},
              ),
            ),
            brightness: b,
            direction: dir,
          );
          await tester.tap(find.text('Zone A: Old Town'));
          await tester.pumpAndSettle();
          final list = _floating('Zone B: Harbourside', '_CivicSelectList');
          await expectWordsStand(
            tester,
            list,
            state: '$at, select, chosen option',
          );
          await _hover(tester, find.text('Zone B: Harbourside'));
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
              CivicSegmentedControl<String>(
                segments: const [
                  CivicSegment(value: 'day', label: 'Day'),
                  CivicSegment(value: 'week', label: 'Week'),
                  CivicSegment(value: 'month', label: 'Month'),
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
          await _hover(tester, find.text('Day'));
          await expectWordsStand(tester, part, state: '$at, segments, hovered');
          await _focus(tester, find.text('Month'));
          await expectWordsStand(tester, part, state: '$at, segments, focused');
        });
      });
    }
  }
}
