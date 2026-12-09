import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/painted.dart';

// The state audit's findings on Terminal: the pointer's mark (words or
// brackets in the accent) was drawn on buttons and checks and missing on
// rows, toggles, days, windows and pages; a link, the accent's already,
// could show none; a day and a table's boxes showed no press; and a tab's
// inverse video rose over its words instead of switching.

const _frame = ValueKey('frame');
const _away = Offset(799, 599);

// The whole screen is the frame, so a part is measured where it stands.
Widget _app(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) => RepaintBoundary(
  key: _frame,
  child: TermApp(
    brightness: brightness,
    debugShowCheckedModeBanner: false,
    home: Directionality(
      textDirection: direction,
      child: Builder(
        builder: (context) => ColoredBox(
          color: TermTheme.of(context).background,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [child],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

void _oneToOne(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(800, 600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: _away);
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<Uint8List> _shot(WidgetTester tester) =>
    paintedPixels(tester, find.byKey(_frame));

/// How many pixels of [box] moved more than 8 levels between two shots of the
/// screen, and the most any moved.
({int moved, int most}) _moved(Uint8List rest, Uint8List now, Rect box) {
  var moved = 0;
  var most = 0;
  for (var y = box.top.floor(); y < box.bottom.ceil(); y++) {
    if (y < 0 || y >= 600) continue;
    for (var x = box.left.floor(); x < box.right.ceil(); x++) {
      if (x < 0 || x >= 800) continue;
      final i = 4 * (y * 800 + x);
      var move = 0;
      for (var k = 0; k < 3; k++) {
        final d = (rest[i + k] - now[i + k]).abs();
        if (d > move) move = d;
      }
      if (move > 8) moved++;
      if (move > most) most = move;
    }
  }
  return (moved: moved, most: most);
}

const _places = [
  TermNavigationDestination(label: Text('Home'), glyph: Text('#')),
  TermNavigationDestination(label: Text('Search'), glyph: Text('?')),
];

/// A part the pointer marks: what builds it, where the pointer goes, and how
/// far round that the mark may be drawn (a part's brackets, a frame's line).
typedef _Part = ({
  String name,
  Widget Function() build,
  Finder Function() at,
  EdgeInsets reach,
});

// Each part's controller lives as long as its test.
Widget _table() {
  final stock = RawDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4)],
    rowKey: (item) => item.$1,
    columns: [RawDataColumn(id: 'item', label: 'Item', sortKey: (i) => i.$1)],
  );
  addTearDown(stock.dispose);
  return TermDataTable<(String, int)>(
    controller: stock,
    selectable: true,
    widths: const {'item': 9},
    cellBuilder: (context, item, column) => Text(item.$1),
  );
}

Widget _calendar() {
  final days = RawCalendarController(
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    currentDate: DateTime(2026, 11, 12),
    selectedDate: DateTime(2026, 11, 12),
  );
  addTearDown(days.dispose);
  return TermCalendar(controller: days);
}

Widget _folders() {
  final tree = RawTreeController<String>(
    roots: const ['Files'],
    childrenOf: (folder) => folder == 'Files' ? const ['Notes'] : const [],
  );
  addTearDown(tree.dispose);
  return TermTree<String>(
    semanticLabel: 'Folders',
    controller: tree,
    labelOf: (folder) => folder,
  );
}

final _marked = <_Part>[
  (
    name: 'a toggle not chosen',
    build: () => TermToggleGroup<String>(
      semanticLabel: 'Layout',
      options: const ['List', 'Grid'],
      labelOf: (layout) => layout,
      selected: const {'List'},
      onSelectionChanged: (_) {},
    ),
    at: () => find.text('Grid'),
    reach: EdgeInsets.zero,
  ),
  (
    name: 'a page',
    build: () => TermPagination(pageCount: 3, page: 1, onChanged: (_) {}),
    at: () => find.text('2'),
    reach: EdgeInsets.zero,
  ),
  (
    name: "a bar's window",
    build: () => TermNavigationBar(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
    ),
    at: () => find.textContaining('Search'),
    reach: EdgeInsets.zero,
  ),
  (
    name: 'a page dot',
    build: () => TermPageDots(count: 3, index: 0, onChanged: (_) {}),
    at: () => find.byType(RawButton).at(1),
    reach: EdgeInsets.zero,
  ),
  (
    name: "a disclosure's title",
    build: () => const TermDisclosure(
      title: Text('Pickup'),
      child: Text('At the front desk.'),
    ),
    at: () => find.text('Pickup'),
    reach: EdgeInsets.zero,
  ),
  (
    name: 'a row that takes a press',
    build: () => TermListTile(title: const Text('Route change'), onTap: () {}),
    at: () => find.text('Route change'),
    reach: EdgeInsets.zero,
  ),
  (
    name: "a tree's row",
    build: _folders,
    at: () => find.text('Files'),
    reach: EdgeInsets.zero,
  ),
  (
    name: "a menu's name",
    build: () => TermMenuBar(
      menus: [
        RawMenuEntry(
          label: 'Edit',
          children: [RawMenuEntry(label: 'Mark', onPressed: () {})],
        ),
      ],
    ),
    at: () => find.text('Edit'),
    reach: EdgeInsets.zero,
  ),
  (
    name: 'a link',
    build: () => TermLink(label: const Text('Guide'), onPressed: () {}),
    at: () => find.text('Guide'),
    reach: EdgeInsets.zero,
  ),
  (
    name: 'a crumb',
    build: () => TermBreadcrumb(
      crumbs: [
        (label: 'Files', onPressed: () {}),
        (label: 'Drafts', onPressed: null),
      ],
    ),
    at: () => find.text('Files'),
    reach: EdgeInsets.zero,
  ),
  (
    name: "a split button's brackets",
    build: () => TermSplitButton(
      label: const Text('Save'),
      onPressed: () {},
      menuLabel: 'Save options',
      actions: [RawSplitAction(label: 'Save a copy', onPressed: () {})],
    ),
    at: () => find.text('Save'),
    reach: const EdgeInsets.symmetric(horizontal: 30),
  ),
  (
    name: "a select's frame",
    build: () => TermSelect<String>(
      labelText: 'Paper size',
      value: 'A4',
      items: const [
        TermSelectItem(value: 'A4', label: 'A4'),
        TermSelectItem(value: 'A5', label: 'A5'),
      ],
      onChanged: (_) {},
    ),
    at: () => find.text('A4'),
    reach: const EdgeInsets.symmetric(horizontal: 400, vertical: 30),
  ),
  (
    name: "a table's heading that sorts",
    build: _table,
    at: () => find.text('Item'),
    reach: EdgeInsets.zero,
  ),
  (
    name: "a table's page box",
    build: _table,
    at: () => find.text('[ ]').first,
    reach: EdgeInsets.zero,
  ),
  (
    name: "a table row's box",
    build: _table,
    at: () => find.text('[ ]').at(1),
    reach: EdgeInsets.zero,
  ),
  (
    name: "a calendar's day",
    build: _calendar,
    at: () => find.text('20'),
    reach: EdgeInsets.zero,
  ),
];

void main() {
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      final mode = '${brightness.name}, ${direction.name}';
      for (final part in _marked) {
        testWidgets('the pointer marks ${part.name} ($mode)', (tester) async {
          _oneToOne(tester);
          await tester.pumpWidget(
            _app(part.build(), brightness: brightness, direction: direction),
          );
          await tester.pumpAndSettle();
          final at = tester.getRect(part.at());
          final box = part.reach.inflateRect(at).inflate(2);
          final rest = await _shot(tester);
          final mouse = await _mouse(tester);
          await mouse.moveTo(at.center);
          await tester.pumpAndSettle();
          final hover = _moved(rest, await _shot(tester), box);
          expect(hover.moved, greaterThan(5), reason: '$hover');
          expect(hover.most, greaterThan(40), reason: '$hover');
          await mouse.moveTo(_away);
          await tester.pumpAndSettle();
          expect(_moved(rest, await _shot(tester), box).moved, 0);
        });
      }
    }

    testWidgets('a held day is in inverse video (${brightness.name})', (
      tester,
    ) async {
      _oneToOne(tester);
      await tester.pumpWidget(_app(_calendar(), brightness: brightness));
      await tester.pumpAndSettle();
      final box = tester.getRect(find.text('20')).inflate(4);
      final rest = await _shot(tester);
      final held = await tester.startGesture(box.center);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      final press = _moved(rest, await _shot(tester), box);
      await held.moveTo(_away);
      await held.up();
      await tester.pumpAndSettle();
      expect(press.moved, greaterThan(150), reason: '$press');
      expect(press.most, greaterThan(150), reason: '$press');
    });

    for (final (name, at) in [
      ("a table's page box", () => find.text('[ ]').first),
      ("a table row's box", () => find.text('[ ]').at(1)),
    ]) {
      testWidgets('$name is in inverse video while held '
          '(${brightness.name})', (tester) async {
        _oneToOne(tester);
        await tester.pumpWidget(_app(_table(), brightness: brightness));
        await tester.pumpAndSettle();
        final box = tester.getRect(at());
        final rest = await _shot(tester);
        final held = await tester.startGesture(box.center);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpAndSettle();
        final press = _moved(rest, await _shot(tester), box);
        await held.moveTo(_away);
        await held.up();
        await tester.pumpAndSettle();
        expect(press.moved, greaterThan(100), reason: '$press');
        expect(press.most, greaterThan(150), reason: '$press');
      });
    }

    testWidgets("a tab's inverse video switches whole, never rising over its "
        'words (${brightness.name})', (tester) async {
      _oneToOne(tester);
      var tab = 0;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => TermTabBar(
              tabs: const [Text('Overview'), Text('Activity')],
              selectedIndex: tab,
              onTap: (index) => setState(() => tab = index),
            ),
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      final words = tester.getRect(find.text('Activity'));
      final rest = await _shot(tester);
      // A column of the tab's cell clear of its words, a cell's padding
      // before them.
      final x = words.left.floor() - 3;
      int level(Uint8List shot, int y) => shot[4 * (y * 800 + x)];
      await tester.tap(find.text('Activity'));
      for (var frame = 0; frame < 24; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        final shot = await _shot(tester);
        final top = level(shot, words.top.ceil() + 1);
        final foot = level(shot, words.bottom.floor() - 2);
        expect(
          (top - foot).abs(),
          lessThan(9),
          reason:
              'frame $frame: the cell is $top at its top, $foot at its '
              'foot',
        );
      }
      await tester.pumpAndSettle();
      expect(tab, 1);
      final y = words.center.dy.round();
      expect(
        (level(await _shot(tester), y) - level(rest, y)).abs(),
        greaterThan(100),
        reason: 'the chosen tab is in inverse video',
      );
    });
  }
}
