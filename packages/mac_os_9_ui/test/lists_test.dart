// Lists, tables, trees, tabs and scroll bars with a mouse, a finger and the
// keyboard.

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:ui_core/ui_core.dart' show RawTabGroupTab;

import 'app.dart';

const List<String> _names = [
  'Ada',
  'Ben',
  'Cleo',
  'Dora',
  'Emil',
  'Faye',
  'Gus',
  'Hana',
  'Ivo',
  'June',
];

Color _inkOf(WidgetTester tester, String words) =>
    DefaultTextStyle.of(tester.element(find.text(words))).style.color!;

const Color _black = Color(0xFF000000), _white = Color(0xFFFFFFFF);

double _offsetOf(WidgetTester tester, Type list) => tester
    .stateList<ScrollableState>(
      find.descendant(of: find.byType(list), matching: find.byType(Scrollable)),
    )
    .firstWhere((state) => state.position.axis == Axis.vertical)
    .position
    .pixels;

void main() {
  useWholePixels();

  Widget box({bool multiple = false, ValueChanged<String>? onActivate}) =>
      Kept<Set<String>>(
        const {'Ben'},
        (value, change) => SizedBox(
          height: 90,
          child: MacOs9ListBox<String>(
            items: _names,
            labelOf: (name) => name,
            selected: value,
            onSelected: change,
            multiple: multiple,
            onActivate: onActivate,
          ),
        ),
      );

  group('a list box', () {
    testWidgets('is chosen from as the mouse is pressed, and along with it', (
      tester,
    ) async {
      await tester.pumpWidget(app(box()));
      final mouse = await tester.startGesture(
        tester.getCenter(find.text('Cleo')),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'Cleo'});
      await mouse.moveTo(tester.getCenter(find.text('Ada')));
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'Ada'});
      await mouse.up();
    }, variant: desktop);

    testWidgets('goes on with the arrow keys and with letters', (tester) async {
      await tester.pumpWidget(app(box()));
      await tester.tap(find.text('Ben'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'Cleo'});
      await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'Emil'});
      await tester.pump(const Duration(seconds: 2));
    }, variant: desktop);

    testWidgets('scrolls a page with its key and keeps what is chosen', (
      tester,
    ) async {
      await tester.pumpWidget(app(box()));
      await tester.tap(find.text('Ben'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pump();
      expect(_offsetOf(tester, MacOs9ListBox<String>), 86 - 18);
      expect(valueOf<Set<String>>(tester), {'Ben'});
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(_offsetOf(tester, MacOs9ListBox<String>), 180 - 86);
      expect(valueOf<Set<String>>(tester), {'Ben'});
    }, variant: desktop);

    testWidgets('has several with Command and with Shift', (tester) async {
      await tester.pumpWidget(app(box(multiple: true)));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.tap(find.text('Dora'), kind: PointerDeviceKind.mouse);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'Ben', 'Dora'});
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.tap(find.text('Ada'), kind: PointerDeviceKind.mouse);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'Ada', 'Ben', 'Cleo', 'Dora'});
    }, variant: desktop);

    testWidgets('calls for a double click and for Enter', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(app(box(onActivate: log.add)));
      await tester.tap(find.text('Ada'), kind: PointerDeviceKind.mouse);
      await tester.pump(const Duration(milliseconds: 80));
      await tester.tap(find.text('Ada'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(log, ['Ada']);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(log, ['Ada', 'Ada']);
      await tester.pump(const Duration(seconds: 1));
    }, variant: desktop);

    testWidgets('has rows for a finger, no bars, and scrolls by a drag', (
      tester,
    ) async {
      await tester.pumpWidget(app(box()));
      expect(find.byType(MacOs9Scrollbar), findsNothing);
      await tester.drag(find.text('Ben'), const Offset(0, -60));
      await tester.pumpAndSettle();
      expect(valueOf<Set<String>>(tester), {'Ben'});
      expect(_offsetOf(tester, MacOs9ListBox<String>), greaterThan(0));
      final rows = [
        for (final name in ['Cleo', 'Dora'])
          tester.getCenter(find.text(name)).dy,
      ];
      expect(rows[1] - rows[0], greaterThanOrEqualTo(40));
      await tester.tap(find.text('Cleo'));
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'Cleo'});
    }, variant: phone);

    testWidgets('without a height is as high as its lines', (tester) async {
      await tester.pumpWidget(
        app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MacOs9ListBox<String>(
                items: const ['Ada', 'Ben', 'Cleo'],
                labelOf: (name) => name,
                selected: const {},
                onSelected: (_) {},
              ),
            ],
          ),
        ),
      );
      expect(tester.getSize(find.byType(MacOs9ListBox<String>)).height, 58);
    }, variant: desktop);
  });

  group('a table', () {
    testWidgets('without a height shows all its rows over its sideways bar', (
      tester,
    ) async {
      Future<Size> sizeIn(double width) async {
        await tester.pumpWidget(
          app(
            Align(
              child: SizedBox(
                width: width,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MacOs9Table<String>(
                      columns: [
                        MacOs9TableColumn(
                          label: 'Name',
                          textOf: (name) => name,
                          width: 200,
                        ),
                      ],
                      rows: const ['Ada', 'Ben', 'Cleo'],
                      selected: const {},
                      onSelected: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        return tester.getSize(find.byType(MacOs9Table<String>));
      }

      final whole = await sizeIn(240);
      expect(find.byType(MacOs9Scrollbar), findsOneWidget);
      final narrow = await sizeIn(160);
      expect(find.byType(MacOs9Scrollbar), findsNWidgets(2));
      final position = tester
          .stateList<ScrollableState>(find.byType(Scrollable))
          .firstWhere((state) => state.position.axis == Axis.vertical)
          .position;
      expect(position.maxScrollExtent, 0);
      expect(narrow.height, greaterThan(whole.height));
    }, variant: desktop);

    Widget table({
      required List<(int, bool)> sorts,
      bool checks = false,
      int? sorted = 0,
    }) => Kept<Set<String>>(
      const {},
      width: 300,
      (value, change) => SizedBox(
        height: 120,
        child: MacOs9Table<String>(
          columns: [
            MacOs9TableColumn(
              label: 'Name',
              textOf: (name) => name,
              width: 120,
            ),
            MacOs9TableColumn(
              label: 'Letters',
              textOf: (name) => '${name.length}',
              numeric: true,
            ),
          ],
          rows: _names,
          selected: value,
          onSelected: change,
          sortColumnIndex: sorted,
          onSort: (column, ascending) => sorts.add((column, ascending)),
          isChecked: checks ? (name) => value.contains('+$name') : null,
          onChecked: checks
              ? (name, checked) => change({...value, if (checked) '+$name'})
              : null,
        ),
      ),
    );

    testWidgets('is sorted by its head, and turned round beside it', (
      tester,
    ) async {
      final sorts = <(int, bool)>[];
      await tester.pumpWidget(app(table(sorts: sorts)));
      await tester.tap(find.text('Letters'), kind: PointerDeviceKind.mouse);
      // The column that it is sorted by already stays as it is.
      await tester.tap(find.text('Name'), kind: PointerDeviceKind.mouse);
      await tester.tapAt(const Offset(290, 12), kind: PointerDeviceKind.mouse);
      expect(sorts, [(1, true), (0, false)]);
    }, variant: desktop);

    testWidgets('is turned round with a finger on the same name', (
      tester,
    ) async {
      final sorts = <(int, bool)>[];
      await tester.pumpWidget(app(table(sorts: sorts)));
      await tester.tap(find.text('Name'));
      expect(sorts, [(0, false)]);
      expect(
        tester
            .getSize(
              find.ancestor(
                of: find.text('Name'),
                matching: find.byType(RawButton),
              ),
            )
            .height,
        greaterThanOrEqualTo(40),
      );
    }, variant: phone);

    testWidgets('has white words for what is chosen', (tester) async {
      await tester.pumpWidget(app(table(sorts: [])));
      expect(_inkOf(tester, 'Ada'), _black);
      await tester.tap(find.text('Ada'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'Ada'});
      expect(_inkOf(tester, 'Ada'), _white);
      expect(_inkOf(tester, 'Ben'), _black);
    }, variant: desktop);

    testWidgets('has checkboxes that choose nothing', (tester) async {
      await tester.pumpWidget(app(table(sorts: [], checks: true)));
      final row = tester.getCenter(find.text('Ben'));
      await tester.tapAt(Offset(12, row.dy), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'+Ben'});
    }, variant: desktop);

    testWidgets('has the row chosen that the right button is pressed on, and '
        'looks the same while the menu is open', (tester) async {
      final picture = GlobalKey();
      await tester.pumpWidget(
        app(
          Kept<Set<String>>(
            const {},
            width: 200,
            (value, change) => RepaintBoundary(
              key: picture,
              child: SizedBox(
                height: 120,
                child: MacOs9ContextMenu(
                  entries: [MacOs9MenuEntry(label: 'Rename', onPressed: () {})],
                  child: MacOs9Table<String>(
                    columns: [
                      MacOs9TableColumn(label: 'Name', textOf: (name) => name),
                    ],
                    rows: _names,
                    selected: value,
                    onSelected: change,
                    multiple: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      Future<List<int>> pixels() async => (await tester.runAsync(() async {
        final image =
            await (picture.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final bytes = await image.toByteData();
        image.dispose();
        return bytes!.buffer.asUint8List();
      }))!;
      Future<void> menuAt(String name) async {
        await tester.tap(
          find.text(name),
          buttons: kSecondaryButton,
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(find.text('Rename'), findsOneWidget);
      }

      await menuAt('Ben');
      expect(valueOf<Set<String>>(tester), {'Ben'});
      final open = await pixels();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Rename'), findsNothing);
      expect(await pixels(), open);
      // The keys go on from there.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'Ben', 'Cleo'});
      await menuAt('Cleo');
      expect(valueOf<Set<String>>(tester), {'Ben', 'Cleo'});
    }, variant: desktop);

    testWidgets('has columns that are dragged wider', (tester) async {
      await tester.pumpWidget(app(table(sorts: [])));
      final before = tester.getTopRight(find.text('Letters')).dx;
      final mouse = await tester.startGesture(
        const Offset(122, 12),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveBy(const Offset(30, 0));
      await tester.pump();
      await mouse.up();
      await tester.pump();
      expect(tester.getTopRight(find.text('Letters')).dx, before + 30);
    }, variant: desktop);
  });

  group('a tree', () {
    Future<MacOs9TreeController<String>> pump(
      WidgetTester tester, {
      List<String>? log,
      ValueChanged<String>? onSelected,
      TextDirection direction = TextDirection.ltr,
    }) async {
      final controller = MacOs9TreeController<String>(
        roots: const ['Workshop', 'Garden'],
        childrenOf: (item) => switch (item) {
          'Workshop' => const ['Signs', 'Prints'],
          _ => const [],
        },
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(
          Directionality(
            textDirection: direction,
            child: SizedBox(
              width: 160,
              height: 120,
              child: MacOs9Tree<String>(
                controller: controller,
                labelOf: (item) => item,
                onSelected: onSelected,
                onActivate: log?.add,
              ),
            ),
          ),
        ),
      );
      return controller;
    }

    testWidgets('tells of an item that is pressed once more', (tester) async {
      final chosen = <String>[];
      await pump(tester, onSelected: chosen.add);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text('Workshop'), kind: PointerDeviceKind.mouse);
        await tester.pump(const Duration(seconds: 1));
      }
      expect(chosen, ['Workshop', 'Workshop']);
    }, variant: desktop);

    testWidgets('opens and closes with its triangle', (tester) async {
      final tree = await pump(tester);
      final row = tester.getCenter(find.text('Workshop'));
      await tester.tapAt(Offset(14, row.dy), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(find.text('Signs'), findsOneWidget);
      expect(tree.selected, isEmpty);
      expect(
        tester.getTopLeft(find.text('Signs')).dx,
        tester.getTopLeft(find.text('Workshop')).dx + 16,
      );
      await tester.tapAt(Offset(14, row.dy), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(find.text('Signs'), findsNothing);
    }, variant: desktop);

    testWidgets('opens, goes in and out with the arrow keys', (tester) async {
      final log = <String>[];
      final tree = await pump(tester, log: log);
      await tester.tap(find.text('Workshop'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(tree.isExpanded('Workshop'), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(tree.selected, {'Signs'});
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(log, ['Signs']);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(tree.selected, {'Workshop'});
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(tree.isExpanded('Workshop'), isFalse);
    }, variant: desktop);

    testWidgets('opens to the left from right to left', (tester) async {
      final tree = await pump(tester, direction: TextDirection.rtl);
      final row = tester.getCenter(find.text('Workshop'));
      await tester.tapAt(Offset(146, row.dy), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(tree.isExpanded('Workshop'), isTrue);
    }, variant: desktop);

    testWidgets('opens with a finger near the triangle', (tester) async {
      final tree = await pump(tester);
      final row = tester.getCenter(find.text('Workshop'));
      await tester.tapAt(Offset(4, row.dy + 14));
      await tester.pump();
      expect(tree.isExpanded('Workshop'), isTrue);
    }, variant: phone);
  });

  group('tabs', () {
    Widget tabs({double width = 300, List<String>? names}) => Kept<int>(
      0,
      width: width,
      (value, change) => MacOs9Tabs(
        tabs: [
          for (final name in names ?? const ['General', 'Sound', 'Notes'])
            MacOs9Tab(label: name),
        ],
        selectedIndex: value,
        onChanged: change,
        child: SizedBox(height: 60, child: Text('page $value')),
      ),
    );

    testWidgets('change as the mouse is let go on them', (tester) async {
      await tester.pumpWidget(app(tabs()));
      final mouse = await tester.startGesture(
        tester.getCenter(find.text('Sound')),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      expect(_inkOf(tester, 'Sound'), _white);
      expect(valueOf<int>(tester), 0);
      await mouse.up();
      await tester.pump();
      expect(find.text('page 1'), findsOneWidget);
      expect(_inkOf(tester, 'Sound'), _black);
    }, variant: desktop);

    testWidgets('change with the arrow keys', (tester) async {
      await tester.pumpWidget(app(tabs()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(valueOf<int>(tester), 1);
    }, variant: desktop);

    testWidgets('become a pop-up button where they do not fit', (tester) async {
      await tester.pumpWidget(app(tabs(width: 130)));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(MacOs9Select<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Notes').last);
      await tester.pumpAndSettle();
      expect(find.text('page 2'), findsOneWidget);
    }, variant: both);

    testWidgets('are high enough for a finger', (tester) async {
      await tester.pumpWidget(app(tabs()));
      expect(
        tester.getSize(find.byType(RawTabGroupTab<int>).first).height,
        greaterThanOrEqualTo(40),
      );
    }, variant: phone);

    testWidgets('tell a dialog how wide they are', (tester) async {
      await tester.pumpWidget(app(IntrinsicWidth(child: tabs(width: 300))));
      await tester.pumpWidget(
        app(
          IntrinsicWidth(
            child: MacOs9Tabs(
              tabs: const [
                MacOs9Tab(label: 'General'),
                MacOs9Tab(label: 'Sound'),
              ],
              selectedIndex: 0,
              onChanged: (_) {},
              child: const SizedBox(height: 20),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(RawTabGroupTab<int>), findsNWidgets(2));
    }, variant: desktop);
  });

  group('a scroll bar', () {
    Future<ScrollController> pump(
      WidgetTester tester, {
      double length = 600,
    }) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 116,
            height: 200,
            child: MacOs9ScrollArea(
              controller: controller,
              child: SingleChildScrollView(
                controller: controller,
                child: SizedBox(height: length),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      return controller;
    }

    testWidgets('has a step at once, a pause, and then goes on', (
      tester,
    ) async {
      final scroll = await pump(tester);
      final mouse = await tester.startGesture(
        const Offset(108, 192),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      expect(scroll.offset, 16);
      await tester.pump(const Duration(milliseconds: 240));
      expect(scroll.offset, 16);
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump(const Duration(milliseconds: 100));
      final later = scroll.offset;
      expect(later, greaterThan(32));
      await mouse.moveTo(const Offset(50, 100));
      await tester.pump(const Duration(milliseconds: 200));
      expect(scroll.offset, later);
      await mouse.up();
    }, variant: desktop);

    testWidgets('has its arrows at the end, and a page before the thumb', (
      tester,
    ) async {
      final scroll = await pump(tester);
      await tester.tapAt(const Offset(108, 192), kind: PointerDeviceKind.mouse);
      await tester.tapAt(const Offset(108, 176), kind: PointerDeviceKind.mouse);
      expect(scroll.offset, 0);
      await tester.tapAt(const Offset(108, 150), kind: PointerDeviceKind.mouse);
      expect(scroll.offset, 200 - 16);
    }, variant: desktop);

    testWidgets('is dragged by its thumb, and lets go far beside it', (
      tester,
    ) async {
      final scroll = await pump(tester);
      final mouse = await tester.startGesture(
        const Offset(108, 20),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveBy(const Offset(0, 60));
      await tester.pump();
      final there = scroll.offset;
      // The thumb is 56 pixels long on a way of 170.
      expect(there, closeTo(60 * 400 / 114, 1));
      await mouse.moveBy(const Offset(-150, 0));
      await tester.pump();
      expect(scroll.offset, 0);
      await mouse.moveBy(const Offset(150, 0));
      await tester.pump();
      expect(scroll.offset, there);
      await mouse.up();
    }, variant: desktop);

    testWidgets('stays, empty, with nothing to scroll', (tester) async {
      final scroll = await pump(tester, length: 100);
      expect(find.byType(MacOs9Scrollbar), findsOneWidget);
      await tester.tapAt(const Offset(108, 192), kind: PointerDeviceKind.mouse);
      expect(scroll.offset, 0);
    }, variant: desktop);
  });
}
