import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_x_ui/mac_os_x_ui.dart';
import 'package:mac_os_x_ui/src/parts/row_cells.dart';

import 'app.dart';

void main() {
  useWholePixels();

  Future<TestGesture> press(WidgetTester tester, Offset at) async {
    final mouse = await tester.startGesture(at, kind: PointerDeviceKind.mouse);
    await tester.pump();
    await tester.pump();
    return mouse;
  }

  Future<void> click(WidgetTester tester, Offset at) async {
    await (await press(tester, at)).up();
    await tester.pumpAndSettle();
  }

  Future<void> keys(WidgetTester tester, List<LogicalKeyboardKey> keys) async {
    for (final key in keys) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }
  }

  group('a scroll area', () {
    late ScrollController scroll;
    setUp(() => scroll = ScrollController());
    tearDown(() => scroll.dispose());
    // A bar of 200, with its thumb in the 162 from 6 to 168.
    Widget area(int rows, {bool alwaysShown = false}) => SizedBox(
      width: 120,
      height: 200,
      child: MacOsXScrollArea(
        controller: scroll,
        alwaysShown: alwaysShown,
        child: ListView(
          controller: scroll,
          children: [for (var i = 0; i < rows; i++) const SizedBox(height: 10)],
        ),
      ),
    );

    for (final direction in TextDirection.values) {
      testWidgets(
        'has its bar above the corner of a window, ${direction.name}',
        (tester) async {
          var place = const Rect.fromLTWH(0, 0, 300, 222);
          await tester.pumpWidget(
            app(
              Directionality(
                textDirection: direction,
                child: StatefulBuilder(
                  builder: (context, setState) => SizedBox.fromSize(
                    size: place.size,
                    child: MacOsXWindow(
                      title: const Text('Notes'),
                      place: place,
                      onPlaceChanged: (now) => setState(() => place = now),
                      child: MacOsXScrollArea(
                        controller: scroll,
                        child: ListView(
                          controller: scroll,
                          children: [
                            for (var i = 0; i < 100; i++)
                              const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          final origin = tester.getTopLeft(find.byType(MacOsXWindow));
          double x(double fromEnd) =>
              origin.dx +
              (direction == TextDirection.ltr ? 300 - fromEnd : fromEnd);
          // The lower arrow stands over the grip.
          await click(tester, Offset(x(8), origin.dy + 222 - 20));
          expect(scroll.offset, 16);
          // The thumb comes to the end of its trough all the same.
          final mouse = await press(tester, Offset(x(8), origin.dy + 40));
          await mouse.moveBy(const Offset(0, 400));
          await mouse.up();
          await tester.pump();
          expect(scroll.offset, scroll.position.maxScrollExtent);
          await tester.dragFrom(
            Offset(x(6), origin.dy + 222 - 6),
            const Offset(0, 30),
            kind: PointerDeviceKind.mouse,
          );
          expect(place.height, 252);
        },
        variant: desktop,
      );
    }

    testWidgets('has a bar only when there is more to see', (tester) async {
      double width() => tester.getSize(find.byType(ListView)).width;
      await tester.pumpWidget(app(area(10)));
      expect(width(), 120);
      await tester.pumpWidget(app(area(100)));
      await tester.pump();
      expect(width(), 105);
      await tester.pumpWidget(app(area(10)));
      await tester.pump();
      expect(width(), 120);
      await tester.pumpWidget(app(area(10, alwaysShown: true)));
      await tester.pump();
      expect(width(), 105);
    }, variant: desktop);

    testWidgets('scrolls on while an arrow is held', (tester) async {
      await tester.pumpWidget(app(area(100)));
      final mouse = await press(tester, const Offset(112, 192));
      expect(scroll.offset, 16);
      await tester.pump(const Duration(milliseconds: 499));
      expect(scroll.offset, 16);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(scroll.offset, 64);
      await mouse.moveTo(const Offset(60, 60));
      await tester.pump(const Duration(milliseconds: 300));
      expect(scroll.offset, 64);
      await mouse.up();
      // The other arrow is right above it.
      await click(tester, const Offset(112, 176));
      expect(scroll.offset, 48);
    }, variant: desktop);

    testWidgets('scrolls by a page beside the thumb, as far as the mouse', (
      tester,
    ) async {
      await tester.pumpWidget(app(area(100)));
      await click(tester, const Offset(112, 100));
      expect(scroll.offset, 200 - 16);
      final mouse = await press(tester, const Offset(112, 110));
      await tester.pump(const Duration(milliseconds: 500));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      // It stops as the thumb comes to the mouse.
      expect(scroll.offset, lessThan(800));
      await mouse.up();
    }, variant: desktop);

    testWidgets('follows the thumb, also beside the bar', (tester) async {
      await tester.pumpWidget(app(area(100)));
      final mouse = await press(tester, const Offset(112, 20));
      await mouse.moveTo(const Offset(112, 85));
      await tester.pump();
      expect(scroll.offset, closeTo(400, 8));
      await mouse.moveTo(const Offset(0, 199));
      await tester.pump();
      expect(scroll.offset, scroll.position.maxScrollExtent);
      await mouse.up();
    }, variant: desktop);

    testWidgets('has its bar at the left from right to left', (tester) async {
      await tester.pumpWidget(app(area(100), locale: const Locale('ar')));
      await tester.pump();
      final area_ = tester.getRect(find.byType(MacOsXScrollArea));
      expect(tester.getRect(find.byType(MacOsXScrollbar)).left, area_.left);
    }, variant: desktop);

    testWidgets('leaves the focus where it is', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        app(
          Column(
            children: [
              SizedBox(width: 120, child: MacOsXTextField(focusNode: focus)),
              area(100),
            ],
          ),
        ),
      );
      focus.requestFocus();
      await tester.pump();
      final bar = tester.getRect(find.byType(MacOsXScrollbar));
      await (await press(tester, bar.center)).up();
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      expect(scroll.offset, greaterThan(0));
    }, variant: desktop);
  });

  group('a list', () {
    const names = ['Basso', 'Blow', 'Bottle', 'Frog', 'Funk'];
    late List<String> opened;
    setUp(() => opened = []);
    // Three rows are in view.
    Widget list({bool multiple = false, double height = 56}) =>
        Kept<Set<String>>(
          const {'Basso'},
          (chosen, change) => SizedBox(
            height: height,
            child: MacOsXList<String>(
              items: names,
              labelOf: (name) => name,
              selected: chosen,
              multiple: multiple,
              onSelected: change,
              onActivate: opened.add,
            ),
          ),
        );
    final box = find.byType(MacOsXList<String>);

    testWidgets('chooses as the mouse is pressed', (tester) async {
      await tester.pumpWidget(app(list()));
      final mouse = await press(tester, tester.getCenter(find.text('Blow')));
      expect(valueOf<Set<String>>(tester), {'Blow'});
      await mouse.up();
      await tester.pumpAndSettle();
      expect(valueOf<Set<String>>(tester), {'Blow'});
    }, variant: desktop);

    testWidgets('goes along with the mouse while it is held, and scrolls', (
      tester,
    ) async {
      await tester.pumpWidget(app(list()));
      final at = tester.getRect(box);
      final mouse = await press(tester, at.topLeft + const Offset(20, 10));
      await mouse.moveTo(at.topLeft + const Offset(20, 28));
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'Blow'});
      await mouse.moveTo(at.bottomLeft + const Offset(20, 30));
      for (var turn = 0; turn < 6; turn++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(valueOf<Set<String>>(tester), {'Funk'});
      await mouse.moveTo(at.topLeft + const Offset(20, -9));
      for (var turn = 0; turn < 8; turn++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(valueOf<Set<String>>(tester), {'Basso'});
      await mouse.up();
      await tester.pumpAndSettle();
      await keys(tester, [LogicalKeyboardKey.arrowDown]);
      expect(valueOf<Set<String>>(tester), {'Blow'});
    }, variant: desktop);

    testWidgets('chooses several', (tester) async {
      await tester.pumpWidget(app(list(multiple: true, height: 100)));
      final mouse = await press(tester, tester.getCenter(find.text('Bottle')));
      await mouse.moveTo(tester.getCenter(find.text('Basso')));
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'Basso', 'Blow', 'Bottle'});
      await mouse.up();
      await tester.pumpAndSettle();
      await click(tester, tester.getCenter(find.text('Basso')));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await click(tester, tester.getCenter(find.text('Frog')));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      expect(valueOf<Set<String>>(tester), {'Basso', 'Frog'});
    }, variant: desktop);

    testWidgets('chooses when a finger is let go, in rows for a finger', (
      tester,
    ) async {
      await tester.pumpWidget(app(list(height: 240)));
      final row = find
          .ancestor(of: find.text('Frog'), matching: find.byType(RawButton))
          .first;
      expect(tester.getSize(row).height, greaterThanOrEqualTo(40));
      final finger = await tester.startGesture(tester.getCenter(row));
      await tester.pump(const Duration(milliseconds: 200));
      expect(valueOf<Set<String>>(tester), {'Basso'});
      await finger.up();
      await tester.pumpAndSettle();
      expect(valueOf<Set<String>>(tester), {'Frog'});
    }, variant: phone);

    testWidgets('goes on with the keys and brings the row into view', (
      tester,
    ) async {
      await tester.pumpWidget(app(list()));
      await click(tester, tester.getCenter(find.text('Basso')));
      await keys(tester, [LogicalKeyboardKey.end]);
      expect(valueOf<Set<String>>(tester), {'Funk'});
      expect(
        tester.getRect(find.text('Funk')).bottom,
        lessThanOrEqualTo(tester.getRect(box).bottom),
      );
      await keys(tester, [LogicalKeyboardKey.home]);
      expect(valueOf<Set<String>>(tester), {'Basso'});
      await keys(tester, [LogicalKeyboardKey.pageDown]);
      expect(valueOf<Set<String>>(tester), {'Bottle'});
      await keys(tester, [LogicalKeyboardKey.pageUp]);
      expect(valueOf<Set<String>>(tester), {'Basso'});
    }, variant: const TargetPlatformVariant({TargetPlatform.windows}));

    testWidgets('only scrolls with these keys on a Mac', (tester) async {
      double scrolled() => tester
          .state<ScrollableState>(
            find.descendant(of: box, matching: find.byType(Scrollable)).last,
          )
          .position
          .pixels;
      await tester.pumpWidget(app(list()));
      await click(tester, tester.getCenter(find.text('Basso')));
      for (final (key, back) in [
        (LogicalKeyboardKey.end, LogicalKeyboardKey.home),
        (LogicalKeyboardKey.pageDown, LogicalKeyboardKey.pageUp),
      ]) {
        await keys(tester, [key]);
        expect(scrolled(), 36);
        await keys(tester, [back]);
        expect(scrolled(), 0);
      }
      expect(valueOf<Set<String>>(tester), {'Basso'});
    }, variant: desktop);

    testWidgets('shows its focus after a key, not after a click', (
      tester,
    ) async {
      int rings() => tester
          .widgetList<MacOsXPaint>(
            find.descendant(of: box, matching: find.byType(MacOsXPaint)),
          )
          .where((paint) => paint.foregroundPainter != null)
          .length;
      await tester.pumpWidget(app(list()));
      await click(tester, tester.getCenter(find.text('Blow')));
      expect(rings(), 0);
      await keys(tester, [LogicalKeyboardKey.arrowDown]);
      expect(rings(), 1);
    }, variant: desktop);

    testWidgets('opens with a double click and Return', (tester) async {
      await tester.pumpWidget(app(list()));
      final at = tester.getCenter(find.text('Blow'));
      await (await press(tester, at)).up();
      await tester.pump(const Duration(milliseconds: 80));
      await click(tester, at);
      expect(opened, ['Blow']);
      await keys(tester, [LogicalKeyboardKey.enter]);
      expect(opened, ['Blow', 'Blow']);
    }, variant: desktop);

    testWidgets('takes the focus on what is chosen', (tester) async {
      final numbers = [for (var i = 0; i < 50; i++) 'Number $i'];
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 140,
            height: 80,
            child: MacOsXList<String>(
              items: numbers,
              labelOf: (it) => it,
              selected: const {'Number 30'},
              onSelected: (_) {},
              autofocus: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final row = tester.element(find.text('Number 30'));
      expect(Focus.of(row).hasPrimaryFocus, isTrue);
    }, variant: desktop);
  });

  group('a table', () {
    late List<(int, bool)> sorted;
    setUp(() => sorted = []);
    Widget table({int? sortColumn, double width = 300}) => Kept<Set<String>>(
      const {},
      (chosen, change) => SizedBox(
        height: 110,
        child: MacOsXTable<String>(
          columns: [
            MacOsXTableColumn(label: 'Name', textOf: (file) => file),
            MacOsXTableColumn(
              label: 'Size',
              textOf: (file) => '${file.length} KB',
              width: 60,
              numeric: true,
            ),
            MacOsXTableColumn(label: 'Kind', textOf: (_) => 'Sound'),
          ],
          rows: const ['Basso', 'Submarine'],
          selected: chosen,
          onSelected: change,
          sortColumn: sortColumn,
          onSort: (column, isAscending) => sorted.add((column, isAscending)),
        ),
      ),
      width: width,
    );

    testWidgets('chooses a row in any column', (tester) async {
      await tester.pumpWidget(app(table()));
      await click(tester, tester.getCenter(find.text('9 KB')));
      expect(valueOf<Set<String>>(tester), {'Submarine'});
    }, variant: desktop);

    testWidgets('sorts by the pressed name, and turns round the second time', (
      tester,
    ) async {
      await tester.pumpWidget(app(table()));
      await click(tester, tester.getCenter(find.text('Size')));
      await tester.pumpWidget(app(table(sortColumn: 1)));
      await click(tester, tester.getCenter(find.text('Size')));
      await click(tester, tester.getCenter(find.text('Kind')));
      expect(sorted, [(1, true), (1, false), (2, true)]);
    }, variant: both);

    testWidgets('says by which column it is sorted', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(app(table(sortColumn: 0)));
      final name = tester.getSemantics(find.text('Name'));
      expect(name.label, 'Name');
      expect(name.hint, 'sorted ascending');
      expect(name.flagsCollection.isButton, isTrue);
      semantics.dispose();
    }, variant: desktop);

    testWidgets('has columns that can be dragged wider', (tester) async {
      await tester.pumpWidget(app(table()));
      final before = tester.getTopRight(find.text('5 KB'));
      final mouse = await press(tester, const Offset(101, 10));
      await mouse.moveBy(const Offset(30, 0));
      await tester.pump();
      await mouse.up();
      await tester.pumpAndSettle();
      expect(
        tester.getTopRight(find.text('5 KB')) - before,
        const Offset(30, 0),
      );
      expect(sorted, isEmpty);
    }, variant: desktop);

    testWidgets('has its names over its columns as it scrolls sideways', (
      tester,
    ) async {
      await tester.pumpWidget(app(table(width: 150)));
      await tester.pump();
      double apart() =>
          tester.getTopLeft(find.text('Kind')).dx -
          tester.getTopLeft(find.text('Sound').first).dx;
      final rest = tester.getTopLeft(find.text('Kind')).dx;
      final before = apart();
      final bar = tester.getRect(find.byType(MacOsXScrollbar).last);
      await click(tester, bar.centerRight - const Offset(6, 0));
      expect(tester.getTopLeft(find.text('Kind')).dx, lessThan(rest));
      expect(apart(), before);
    }, variant: desktop);

    for (final scale in [1.0, 2.0]) {
      testWidgets('fits at ${(scale * 100).round()} %', (tester) async {
        await tester.pumpWidget(
          app(
            table(sortColumn: 0),
            textScale: scale,
            locale: const Locale('ar'),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('Basso'), findsOneWidget);
      }, variant: both);
    }
  });

  group('rows under a menu', () {
    late Set<String> chosen;
    setUp(() => chosen = {'Map'});
    Widget files() => StatefulBuilder(
      builder: (context, setState) => MacOsXContextMenu(
        entries: [MacOsXMenuEntry(label: 'Delete', onPressed: () {})],
        child: SizedBox(
          width: 200,
          height: 100,
          child: MacOsXList<String>(
            items: const ['Index', 'Map', 'Cover'],
            labelOf: (name) => name,
            selected: chosen,
            multiple: true,
            onSelected: (names) => setState(() => chosen = names),
          ),
        ),
      ),
    );
    // The rows that are blue.
    List<String> lit(WidgetTester tester) => [
      for (final row in tester.widgetList<MacOsXRowCells>(
        find.byType(MacOsXRowCells),
      ))
        if (row.isLit) row.cells.first.text,
    ];

    for (final (name, control) in [('right', false), ('Control', true)]) {
      testWidgets('are chosen by the $name click that opens it', (
        tester,
      ) async {
        await tester.pumpWidget(app(files()));
        Future<void> menuAt(String row) async {
          if (control) {
            await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
          }
          await tester.tap(
            find.text(row),
            buttons: control ? kPrimaryButton : kSecondaryButton,
            kind: PointerDeviceKind.mouse,
          );
          if (control) {
            await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
          }
          await tester.pumpAndSettle();
          expect(find.text('Delete'), findsOneWidget);
        }

        await menuAt('Cover');
        expect(chosen, {'Cover'});
        // What is chosen stays blue while the menu is open.
        expect(lit(tester), ['Cover']);
        await keys(tester, [LogicalKeyboardKey.escape]);
        // The keys go on from there.
        await keys(tester, [LogicalKeyboardKey.arrowUp]);
        expect(chosen, {'Map'});
        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await click(tester, tester.getCenter(find.text('Index')));
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await menuAt('Map');
        expect(chosen, {'Index', 'Map'});
      }, variant: desktop);
    }
  });

  testWidgets('a progress bar stands still with Reduce Motion', (tester) async {
    await tester.pumpWidget(
      app(
        const SizedBox(width: 200, child: MacOsXProgressBar()),
        reduceMotion: true,
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.hasScheduledFrame, isFalse);
  }, variant: desktop);
}
