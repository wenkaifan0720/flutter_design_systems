// The family's floor for words, as a reader meets them (contrast, not a
// style rule). A bare Text under ApplianceApp, with no screen round it,
// reads in the theme's ink on the app's ground, by day and by night and
// after the theme changes, as CupertinoApp gives WidgetsApp its text
// style. And a row the pointer is over, the keys are on or that is chosen
// (a list's, a tree's, a table's, a menu's, a select's option, a segment)
// keeps its words at 4.5:1 on its fill, left to right and right to left. The
// words are read against the pixels drawn round them: a ground the app
// leaves unpainted, or a state's fill that lets it through, fails.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ink_floor.dart';

Future<void> _app(
  WidgetTester tester,
  Widget home, {
  required Brightness brightness,
  ApplianceThemeData? theme,
  ApplianceThemeData? darkTheme,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(900, 1200);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    inkFramed(
      ApplianceApp(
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

Widget _page(Widget part) => ApplianceScreen(
  body: Align(
    alignment: AlignmentDirectional.topStart,
    child: SizedBox(
      width: 420,
      child: KeyedSubtree(key: _key, child: part),
    ),
  ),
);

void main() {
  setUpAll(applianceLoadFonts);

  testWidgets('a bare Text under ApplianceApp reads in the ink on the ground, '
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
    final own = ApplianceThemeData.from(
      signal: const Color(0xFF1F6FA8),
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
              ApplianceListGroup(
                children: [
                  ApplianceListTile(title: 'Kettle', onTap: () {}),
                  ApplianceListTile(
                    title: 'Toaster',
                    subtitle: 'Two slots',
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
          await _hover(tester, find.text('Kettle'));
          await expectWordsStand(tester, part, state: '$at, list, hovered row');
          await _focus(tester, find.text('Kettle'));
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
            _page(ApplianceTree<String>(controller: tree, labelOf: (n) => n)),
            brightness: b,
            direction: dir,
          );
          final part = find.byKey(_key);
          await expectWordsStand(tester, part, state: '$at, tree, chosen row');
          await _hover(tester, find.text('Kitchen'));
          await expectWordsStand(tester, part, state: '$at, tree, hovered row');
          await _focus(tester, find.text('Kitchen'));
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          await expectWordsStand(tester, part, state: '$at, tree, focused row');
        });

        testWidgets('a table', (tester) async {
          final table = RawDataTableController<String>(
            rows: const ['Kettle', 'Toaster'],
            columns: [
              RawDataColumn<String>(
                id: 'name',
                label: 'Name',
                sortKey: (r) => r,
              ),
            ],
          )..toggle('Toaster');
          addTearDown(table.dispose);
          await _app(
            tester,
            _page(
              ApplianceDataTable<String>(
                controller: table,
                cellText: (row, column) => row,
              ),
            ),
            brightness: b,
            direction: dir,
          );
          final part = find.byKey(_key);
          await expectWordsStand(tester, part, state: '$at, table, chosen row');
          await _hover(tester, find.text('Kettle'));
          await expectWordsStand(
            tester,
            part,
            state: '$at, table, hovered row',
          );
          await _focus(tester, find.text('Kettle'));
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
              ApplianceMenu(
                entries: [
                  RawMenuEntry(label: 'Rename', onPressed: () {}),
                  RawMenuEntry(label: 'Duplicate', onPressed: () {}),
                ],
                builder: (context, anchor) =>
                    ApplianceButton.filled('More', onPressed: anchor.toggle),
              ),
            ),
            brightness: b,
            direction: dir,
          );
          await tester.tap(find.text('More'));
          await tester.pumpAndSettle();
          final menu = find.ancestor(
            of: find.text('Rename'),
            matching: find.byType(ApplianceMenuPlate),
          );
          await _hover(tester, find.text('Rename'));
          await expectWordsStand(tester, menu, state: '$at, menu, hovered row');
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          await expectWordsStand(tester, menu, state: '$at, menu, keyed row');
        });

        testWidgets("a select's options", (tester) async {
          await _app(
            tester,
            _page(
              ApplianceSelect<String>(
                labelText: 'Sort by',
                value: 'new',
                items: const [
                  ApplianceSelectItem(value: 'new', label: 'Newest'),
                  ApplianceSelectItem(
                    value: 'low',
                    label: 'Price, low to high',
                  ),
                ],
                onChanged: (_) {},
              ),
            ),
            brightness: b,
            direction: dir,
          );
          await tester.tap(find.text('Newest'));
          await tester.pumpAndSettle();
          final list = find.ancestor(
            of: find.text('Price, low to high'),
            matching: find.byType(ApplianceMenuPlate),
          );
          await expectWordsStand(
            tester,
            list,
            state: '$at, select, chosen option',
          );
          await _hover(tester, find.text('Price, low to high'));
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
              ApplianceSegmentedButton<String>(
                segments: const [
                  ApplianceSegment(value: 'day', label: 'Day'),
                  ApplianceSegment(value: 'week', label: 'Week'),
                  ApplianceSegment(value: 'month', label: 'Month'),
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
