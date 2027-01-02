import 'dart:ui' show CheckedState, Tristate;

import 'package:windows_xp_ui/windows_xp_ui.dart';
import 'package:windows_xp_ui/src/parts/unroll.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void _nothing() {}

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

  group('a menu bar', () {
    late List<String> done;
    setUp(() => done = []);
    Widget bar() => WinXpMenuBar(
      // In a browser they are off.
      usesAccessKeys: true,
      menus: [
        WinXpMenuEntry(
          label: '&File',
          children: [
            WinXpMenuEntry(label: '&New', onPressed: () => done.add('new')),
            const WinXpMenuEntry(label: '&Print'),
            WinXpMenuEntry(
              label: '&Send to',
              children: [
                WinXpMenuEntry(
                  label: '&Mail',
                  onPressed: () => done.add('mail'),
                ),
              ],
            ),
          ],
        ),
        WinXpMenuEntry(
          label: '&Edit',
          children: [
            WinXpMenuEntry(
              label: '&Undo',
              shortcut: 'Ctrl+Z',
              onPressed: () => done.add('undo'),
            ),
          ],
        ),
      ],
    );

    testWidgets('opens on a press, and letting go chooses', (tester) async {
      await tester.pumpWidget(app(bar()));
      final mouse = await press(tester, tester.getCenter(find.text('File')));
      await tester.pumpAndSettle();
      expect(find.text('New'), findsOneWidget);
      await mouse.moveTo(tester.getCenter(find.text('New')));
      await tester.pumpAndSettle();
      expect(done, isEmpty);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(done, ['new']);
      expect(find.text('New'), findsNothing);
    }, variant: desktop);

    testWidgets('has its menu right below the name', (tester) async {
      await tester.pumpWidget(app(bar()));
      final name = tester.getRect(find.text('Edit'));
      await click(tester, name.center);
      // The name has 8 beside it, the edge is 3 wide, the words begin 21 behind
      // it and 1 below.
      final first = tester.getRect(find.text('Undo'));
      expect(first.left, name.left - 8 + 3 + 21);
      final button = find.ancestor(
        of: find.text('Edit'),
        matching: find.byType(RawButton),
      );
      expect(first.top, tester.getRect(button).bottom + 4);
    }, variant: desktop);

    testWidgets('opens with Alt and a letter', (tester) async {
      await tester.pumpWidget(app(bar()));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsOneWidget);
      await keys(tester, [LogicalKeyboardKey.keyU]);
      expect(done, ['undo']);
    }, variant: desktop);

    testWidgets('keeps a command that is switched off open', (tester) async {
      await tester.pumpWidget(app(bar()));
      await click(tester, tester.getCenter(find.text('File')));
      await click(tester, tester.getCenter(find.text('Print')));
      expect(find.text('Print'), findsOneWidget);
      expect(done, isEmpty);
    }, variant: desktop);

    testWidgets('opens a submenu with its first row beside it', (tester) async {
      await tester.pumpWidget(app(bar()));
      final mouse = await press(tester, tester.getCenter(find.text('File')));
      await mouse.up();
      await mouse.moveTo(tester.getCenter(find.text('Send to')));
      await tester.pump(const Duration(milliseconds: 390));
      expect(find.text('Mail'), findsNothing);
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.text('Mail')).top,
        tester.getRect(find.text('Send to')).top,
      );
      // It lies six pixels over its menu.
      final menus = find.byType(WinXpFadeIn);
      expect(
        tester.getRect(menus.at(1)).left,
        tester.getRect(menus.at(0)).right - 6,
      );
      await click(tester, tester.getCenter(find.text('Mail')));
      expect(done, ['mail']);
    }, variant: desktop);

    testWidgets('names its menus without the &', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(app(bar()));
      expect(find.bySemanticsLabel('File'), findsOneWidget);
      semantics.dispose();
    }, variant: desktop);
  });

  group('the menu of a button', () {
    late List<String> done;
    setUp(() => done = []);
    const picture = Key('picture');
    Widget more({bool tool = false}) => app(
      WinXpMenu(
        entries: [
          WinXpMenuEntry(label: '&Rename', onPressed: () => done.add('rename')),
          const WinXpMenuEntry(label: '&Share'),
          const WinXpMenuEntry.divider(),
          WinXpMenuEntry(label: '&Delete', onPressed: () => done.add('delete')),
        ],
        builder: (context, anchor) => RepaintBoundary(
          key: picture,
          child: tool
              ? WinXpToolButton(
                  onPressed: anchor.toggle,
                  child: const Text('More'),
                )
              : WinXpButton(
                  onPressed: anchor.toggle,
                  child: const Text('More'),
                ),
        ),
      ),
    );
    Offset words(WidgetTester tester) => tester.getTopLeft(find.text('More'));
    Future<List<int>> drawn(WidgetTester tester, Finder button) async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.ancestor(of: button, matching: find.byKey(picture)),
      );
      return (await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes = await image.toByteData();
        image.dispose();
        return bytes!.buffer.asUint8List();
      }))!;
    }

    for (final tool in [false, true]) {
      testWidgets('keeps a ${tool ? 'tool' : 'push'} button pressed', (
        tester,
      ) async {
        await tester.pumpWidget(more(tool: tool));
        final button = find.byType(tool ? WinXpToolButton : WinXpButton);
        final rest = words(tester);
        // Held, as it shall look while the menu is open.
        final mouse = await press(tester, tester.getCenter(button));
        await tester.pump(const Duration(seconds: 1));
        final held = await drawn(tester, button);
        await mouse.cancel();
        await tester.pumpAndSettle();
        await click(tester, tester.getCenter(button));
        await tester.pumpAndSettle();
        // The words of a push button stay where they are.
        expect(words(tester), rest + (tool ? const Offset(1, 1) : Offset.zero));
        expect(await drawn(tester, button), held);
        final menu = tester.getRect(find.byType(WinXpFadeIn));
        expect(menu.topLeft, tester.getRect(button).bottomLeft);
        await click(tester, tester.getCenter(button));
        await tester.pumpAndSettle();
        expect(find.text('Rename'), findsNothing);
        expect(words(tester), rest);
        expect(await drawn(tester, button), isNot(held));
      }, variant: desktop);
    }

    testWidgets('chooses with the mouse, the arrows and a letter', (
      tester,
    ) async {
      await tester.pumpWidget(more());
      Future<void> open() async {
        await click(tester, tester.getCenter(find.text('More')));
        await tester.pumpAndSettle();
      }

      await open();
      await click(tester, tester.getCenter(find.text('Delete')));
      await tester.pumpAndSettle();
      expect(done, ['delete']);
      expect(find.text('Delete'), findsNothing);
      await open();
      await keys(tester, [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.enter,
      ]);
      await tester.pumpAndSettle();
      expect(done, ['delete', 'rename']);
      await open();
      await keys(tester, [LogicalKeyboardKey.keyS]);
      expect(find.text('Delete'), findsOneWidget);
      await keys(tester, [LogicalKeyboardKey.keyD]);
      await tester.pumpAndSettle();
      expect(done, ['delete', 'rename', 'delete']);
      expect(find.text('Delete'), findsNothing);
    }, variant: desktop);

    testWidgets('gives the focus back with Escape', (tester) async {
      await tester.pumpWidget(more());
      await keys(tester, [LogicalKeyboardKey.tab, LogicalKeyboardKey.enter]);
      await tester.pumpAndSettle();
      expect(find.text('Rename'), findsOneWidget);
      await keys(tester, [LogicalKeyboardKey.escape]);
      await tester.pumpAndSettle();
      expect(find.text('Rename'), findsNothing);
      await keys(tester, [LogicalKeyboardKey.enter]);
      await tester.pumpAndSettle();
      expect(find.text('Rename'), findsOneWidget);
    }, variant: desktop);
  });

  testWidgets('a context menu opens where the mouse is', (tester) async {
    var deleted = 0;
    await tester.pumpWidget(
      app(
        WinXpContextMenu(
          entries: [
            WinXpMenuEntry(label: '&Delete', onPressed: () => deleted++),
          ],
          child: const SizedBox(width: 200, height: 100),
        ),
      ),
    );
    await tester.tapAt(
      const Offset(50, 40),
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Delete')), const Offset(74, 44));
    await click(tester, tester.getCenter(find.text('Delete')));
    expect(deleted, 1);
  }, variant: desktop);

  group('a menu', () {
    Widget bar({bool reduceMotion = false}) => app(
      reduceMotion: reduceMotion,
      const WinXpMenuBar(
        menus: [
          WinXpMenuEntry(
            label: 'File',
            children: [
              WinXpMenuEntry(label: 'New'),
              WinXpMenuEntry(label: 'Open'),
            ],
          ),
        ],
      ),
    );
    // How much of the menu shows, from 0 to 1, [time] after the press.
    Future<double> shownAfter(WidgetTester tester, Duration time) async {
      await tester.startGesture(
        const Offset(10, 8),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(time);
      return tester
          .widget<WinXpFadeIn>(find.byType(WinXpFadeIn))
          .animation
          .value;
    }

    testWidgets('fades in', (tester) async {
      await tester.pumpWidget(bar());
      const half = Duration(milliseconds: 82);
      expect(await shownAfter(tester, half), closeTo(0.5, 0.1));
      await tester.pump(half);
      await tester.pump(const Duration(milliseconds: 2));
      expect(
        tester.widget<WinXpFadeIn>(find.byType(WinXpFadeIn)).animation.value,
        1,
      );
    }, variant: desktop);

    testWidgets('is there at once with Reduce Motion', (tester) async {
      await tester.pumpWidget(bar(reduceMotion: true));
      expect(await shownAfter(tester, Duration.zero), 1);
    }, variant: desktop);

    testWidgets('stays open as the row of its submenu is pressed', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const WinXpMenuBar(
            menus: [
              WinXpMenuEntry(
                label: 'File',
                children: [
                  WinXpMenuEntry(
                    label: 'Send',
                    children: [WinXpMenuEntry(label: 'Mail')],
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await click(tester, const Offset(10, 8));
      await tester.pumpAndSettle();
      for (var presses = 0; presses < 2; presses++) {
        await click(tester, tester.getCenter(find.text('Send')));
        await tester.pumpAndSettle();
        expect(find.text('Mail'), findsOneWidget);
      }
    }, variant: desktop);
  });

  testWidgets('a list takes the focus on what is chosen', (tester) async {
    final numbers = [for (var i = 0; i < 50; i++) 'Number $i'];
    Widget list({required bool autofocus}) => app(
      SizedBox(
        width: 120,
        height: 80,
        child: WinXpTable<String>(
          key: ValueKey(autofocus),
          columns: [WinXpTableColumn(label: 'Number', textOf: (it) => it)],
          rows: numbers,
          selected: const {'Number 30'},
          onSelected: (_) {},
          autofocus: autofocus,
        ),
      ),
    );
    await tester.pumpWidget(list(autofocus: false));
    await tester.pumpAndSettle();
    expect(find.text('Number 30'), findsNothing);
    await tester.pumpWidget(list(autofocus: true));
    await tester.pumpAndSettle();
    final row = tester.element(find.text('Number 30'));
    expect(Focus.of(row).hasPrimaryFocus, isTrue);
  }, variant: desktop);

  group('a scroll area', () {
    late ScrollController scroll;
    setUp(() => scroll = ScrollController());
    tearDown(() => scroll.dispose());
    Widget area(int rows) => SizedBox(
      width: 120,
      height: 132,
      child: WinXpScrollArea(
        controller: scroll,
        child: ListView(
          controller: scroll,
          children: [for (var i = 0; i < rows; i++) const SizedBox(height: 10)],
        ),
      ),
    );

    testWidgets('has a bar only when there is more to see', (tester) async {
      await tester.pumpWidget(app(area(10)));
      expect(tester.getSize(find.byType(ListView)).width, 120);
      await tester.pumpWidget(app(area(100)));
      await tester.pump();
      expect(tester.getSize(find.byType(ListView)).width, 103);
    }, variant: desktop);

    testWidgets('loses both bars when there is room again', (tester) async {
      Widget files(double width) => app(
        SizedBox(
          width: width,
          height: 78,
          child: WinXpTable<int>(
            columns: [
              WinXpTableColumn(label: 'Name', width: 60, textOf: (i) => '$i'),
              WinXpTableColumn(label: 'Size', width: 40, textOf: (i) => '$i'),
            ],
            rows: const [1, 2, 3],
            selected: const {},
            onSelected: (_) {},
          ),
        ),
      );
      Size rows() => tester.getSize(find.byType(ListView));
      await tester.pumpWidget(files(104));
      final before = rows();
      expect(before.width, 100);
      await tester.pumpWidget(files(70));
      expect(rows().height, before.height - 17);
      await tester.pumpWidget(files(104));
      expect(rows(), before);
    }, variant: desktop);

    testWidgets('scrolls on while a button is held', (tester) async {
      await tester.pumpWidget(app(area(100)));
      final mouse = await press(tester, const Offset(112, 124));
      expect(scroll.offset, 16);
      await tester.pump(const Duration(milliseconds: 399));
      expect(scroll.offset, 16);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      expect(scroll.offset, 48);
      await mouse.moveTo(const Offset(60, 60));
      await tester.pump(const Duration(milliseconds: 200));
      expect(scroll.offset, 48);
      await mouse.up();
    }, variant: desktop);

    testWidgets('scrolls by a page beside the thumb', (tester) async {
      await tester.pumpWidget(app(area(100)));
      await click(tester, const Offset(112, 100));
      expect(scroll.offset, 132 - 16);
    }, variant: desktop);

    testWidgets('follows the thumb, and lets it go far away', (tester) async {
      await tester.pumpWidget(app(area(100)));
      // The thumb is 13 long in a track of 100.
      final mouse = await press(tester, const Offset(112, 20));
      await mouse.moveTo(const Offset(112, 20 + 87));
      await tester.pump();
      expect(scroll.offset, scroll.position.maxScrollExtent);
      await mouse.moveTo(const Offset(112 - 32, 107));
      await tester.pump();
      expect(scroll.offset, scroll.position.maxScrollExtent);
      await mouse.moveTo(const Offset(112 - 62, 107));
      await tester.pump();
      expect(scroll.offset, 0);
      await mouse.moveTo(const Offset(112, 107));
      await tester.pump();
      expect(scroll.offset, scroll.position.maxScrollExtent);
      await mouse.up();
    }, variant: desktop);
  });

  group('a list', () {
    const names = ['None', 'Blue Rivets', 'Forest', 'Bubbles', 'Waves'];
    late List<String> opened;
    setUp(() => opened = []);
    Widget list({bool multiple = false, double height = 43}) =>
        Kept<Set<String>>(
          const {'None'},
          (chosen, change) => SizedBox(
            height: height,
            child: WinXpListBox<String>(
              items: names,
              labelOf: (name) => name,
              selected: chosen,
              multiple: multiple,
              onSelected: change,
              onActivate: opened.add,
            ),
          ),
        );

    testWidgets('chooses as the mouse is pressed', (tester) async {
      await tester.pumpWidget(app(list()));
      final mouse = await press(tester, tester.getCenter(find.text('Forest')));
      expect(valueOf<Set<String>>(tester), {'Forest'});
      await mouse.up();
      await tester.pumpAndSettle();
      expect(valueOf<Set<String>>(tester), {'Forest'});
    }, variant: desktop);

    testWidgets('goes along with the mouse while it is held', (tester) async {
      await tester.pumpWidget(app(list()));
      final box = tester.getRect(find.byType(WinXpListBox<String>));
      final mouse = await press(tester, box.topLeft + const Offset(20, 8));
      await mouse.moveTo(box.topLeft + const Offset(20, 21));
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'Blue Rivets'});
      await mouse.moveTo(box.bottomLeft + const Offset(20, 30));
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'Bubbles'});
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      expect(valueOf<Set<String>>(tester), {'Waves'});
      expect(tester.getRect(find.text('Waves')).bottom, box.bottom - 2);
      await mouse.moveTo(box.topLeft + const Offset(20, -9));
      for (var turn = 0; turn < 6; turn++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(valueOf<Set<String>>(tester), {'None'});
      await mouse.up();
      await tester.pumpAndSettle();
      expect(valueOf<Set<String>>(tester), {'None'});
      await keys(tester, [LogicalKeyboardKey.arrowDown]);
      expect(valueOf<Set<String>>(tester), {'Blue Rivets'});
    }, variant: desktop);

    testWidgets('chooses all from where the mouse began', (tester) async {
      await tester.pumpWidget(app(list(multiple: true, height: 80)));
      final mouse = await press(tester, tester.getCenter(find.text('Forest')));
      await mouse.moveTo(tester.getCenter(find.text('None')));
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'None', 'Blue Rivets', 'Forest'});
      await mouse.moveTo(tester.getCenter(find.text('Bubbles')));
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'Forest', 'Bubbles'});
      await mouse.up();
      await tester.pumpAndSettle();
      expect(valueOf<Set<String>>(tester), {'Forest', 'Bubbles'});
    }, variant: desktop);

    testWidgets('chooses when a finger is let go', (tester) async {
      await tester.pumpWidget(app(list(height: 204)));
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Forest')),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(valueOf<Set<String>>(tester), {'None'});
      await finger.up();
      await tester.pumpAndSettle();
      expect(valueOf<Set<String>>(tester), {'Forest'});
    }, variant: phone);

    testWidgets('goes on with the keys and brings the row into view', (
      tester,
    ) async {
      await tester.pumpWidget(app(list()));
      await click(tester, tester.getCenter(find.text('None')));
      await keys(tester, [LogicalKeyboardKey.arrowDown]);
      expect(valueOf<Set<String>>(tester), {'Blue Rivets'});
      await keys(tester, [LogicalKeyboardKey.end]);
      expect(valueOf<Set<String>>(tester), {'Waves'});
      final box = tester.getRect(find.byType(WinXpListBox<String>));
      expect(tester.getRect(find.text('Waves')).bottom, box.bottom - 2);
      await keys(tester, [LogicalKeyboardKey.home]);
      expect(valueOf<Set<String>>(tester), {'None'});
      await keys(tester, [LogicalKeyboardKey.pageDown]);
      expect(valueOf<Set<String>>(tester), {'Forest'});
      await keys(tester, [LogicalKeyboardKey.pageUp]);
      expect(valueOf<Set<String>>(tester), {'None'});
    }, variant: desktop);

    testWidgets('chooses several with Ctrl', (tester) async {
      await tester.pumpWidget(app(list(multiple: true)));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await click(tester, tester.getCenter(find.text('Forest')));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      expect(valueOf<Set<String>>(tester), {'None', 'Forest'});
    }, variant: desktop);

    testWidgets('opens with a double click and Enter', (tester) async {
      await tester.pumpWidget(app(list()));
      final at = tester.getCenter(find.text('Forest'));
      await (await press(tester, at)).up();
      await tester.pump(const Duration(milliseconds: 80));
      await click(tester, at);
      expect(opened, ['Forest']);
      await keys(tester, [LogicalKeyboardKey.enter]);
      expect(opened, ['Forest', 'Forest']);
    }, variant: desktop);
  });

  group('a table with checkboxes', () {
    late Set<String> chosen;
    setUp(() => chosen = {'Edit the route'});
    Widget table() => Kept<Set<String>>(
      const {'Print sheets'},
      (done, change) => StatefulBuilder(
        builder: (context, setState) => SizedBox(
          height: 90,
          child: WinXpTable<String>(
            columns: [WinXpTableColumn(label: 'Task', textOf: (task) => task)],
            rows: const ['Proof the map', 'Edit the route', 'Print sheets'],
            selected: chosen,
            onSelected: (tasks) => setState(() => chosen = tasks),
            isChecked: done.contains,
            onChecked: (task, checked) =>
                change(checked ? {...done, task} : done.difference({task})),
          ),
        ),
      ),
      width: 300,
    );

    testWidgets('a press on the box checks it and chooses nothing', (
      tester,
    ) async {
      await tester.pumpWidget(app(table()));
      final row = tester.getCenter(find.text('Proof the map'));
      await click(tester, Offset(12, row.dy));
      expect(valueOf<Set<String>>(tester), {'Proof the map', 'Print sheets'});
      expect(chosen, {'Edit the route'});
      await click(tester, Offset(12, row.dy));
      expect(valueOf<Set<String>>(tester), {'Print sheets'});
      await click(tester, row);
      expect(chosen, {'Proof the map'});
      expect(valueOf<Set<String>>(tester), {'Print sheets'});
    }, variant: desktop);

    testWidgets('Space checks the chosen row', (tester) async {
      await tester.pumpWidget(app(table()));
      await click(tester, tester.getCenter(find.text('Edit the route')));
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'Edit the route', 'Print sheets'});
    }, variant: desktop);

    testWidgets('a finger checks it a little beside the box too', (
      tester,
    ) async {
      await tester.pumpWidget(app(table()));
      final row = tester.getCenter(find.text('Proof the map'));
      await tester.tapAt(Offset(30, row.dy));
      await tester.pump();
      expect(valueOf<Set<String>>(tester), {'Proof the map', 'Print sheets'});
      expect(chosen, {'Edit the route'});
    }, variant: phone);

    testWidgets('a screen reader has the box by itself', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(table()));
      final box = find.semantics.byPredicate(
        (node) =>
            node.label == 'Print sheets' &&
            node.flagsCollection.isChecked == CheckedState.isTrue,
      );
      expect(box, findsOne);
      tester.semantics.tap(box);
      await tester.pump();
      expect(valueOf<Set<String>>(tester), isEmpty);
      expect(chosen, {'Edit the route'});
      handle.dispose();
    }, variant: desktop);
  });

  group('a table', () {
    late List<(int, bool)> sorted;
    setUp(() => sorted = []);
    Widget table() => Kept<Set<String>>(
      const {},
      (chosen, change) => SizedBox(
        height: 90,
        child: WinXpTable<String>(
          columns: [
            WinXpTableColumn(label: 'Name', textOf: (file) => file),
            WinXpTableColumn(
              label: 'Size',
              textOf: (file) => '${file.length}KB',
              width: 60,
              numeric: true,
            ),
          ],
          rows: const ['Autoexec', 'Bootlog'],
          selected: chosen,
          onSelected: change,
          sortColumnIndex: sorted.lastOrNull?.$1,
          sortAscending: sorted.lastOrNull?.$2 ?? true,
          onSort: (column, ascending) {
            sorted.add((column, ascending));
            change({...chosen});
          },
        ),
      ),
      width: 300,
    );

    testWidgets('chooses a row in any column', (tester) async {
      await tester.pumpWidget(app(table()));
      await click(tester, tester.getCenter(find.text('7KB')));
      expect(valueOf<Set<String>>(tester), {'Bootlog'});
    }, variant: desktop);

    testWidgets('sorts by the name that is pressed, and the other way round '
        'with the next press', (tester) async {
      await tester.pumpWidget(app(table()));
      await click(tester, tester.getCenter(find.text('Size')));
      await click(tester, tester.getCenter(find.text('Size')));
      await click(tester, tester.getCenter(find.text('Name')));
      expect(sorted, [(1, true), (1, false), (0, true)]);
    }, variant: desktop);

    testWidgets('a screen reader hears by which column it is sorted', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(app(table()));
      await click(tester, tester.getCenter(find.text('Size')));
      FinderBase<SemanticsNode> head(String value) => find.semantics
          .byPredicate((node) => node.label == 'Size' && node.value == value);
      expect(head('sorted ascending'), findsOne);
      await click(tester, tester.getCenter(find.text('Size')));
      expect(head('sorted descending'), findsOne);
      semantics.dispose();
    }, variant: desktop);

    testWidgets('has wider columns with larger text', (tester) async {
      await tester.pumpWidget(app(table()));
      final once = tester.getTopRight(find.text('7KB')).dx;
      await tester.pumpWidget(app(table(), textScale: 2));
      await tester.pumpAndSettle();
      // The edge of the field and the gap behind the number stay.
      const gap = 7;
      expect(
        tester.getTopRight(find.text('7KB')).dx,
        2 * (once - 2 + gap) + 2 - gap,
      );
    }, variant: desktop);

    testWidgets('has columns that can be dragged wider', (tester) async {
      await tester.pumpWidget(app(table()));
      final before = tester.getTopRight(find.text('7KB'));
      final mouse = await press(tester, const Offset(102, 10));
      await mouse.moveBy(const Offset(30, 0));
      await tester.pump();
      await mouse.up();
      await tester.pumpAndSettle();
      expect(
        tester.getTopRight(find.text('7KB')) - before,
        const Offset(30, 0),
      );
      expect(sorted, isEmpty);
    }, variant: desktop);
  });

  group('a tree', () {
    late WinXpTreeController<String> folders;
    late List<String> chosen;
    setUp(() {
      chosen = [];
      folders = WinXpTreeController<String>(
        roots: const ['Mail', 'Notes'],
        childrenOf: (folder) =>
            folder == 'Mail' ? const ['Inbox', 'Sent'] : const [],
      );
    });
    tearDown(() => folders.dispose());
    Widget tree() => SizedBox(
      width: 200,
      height: 100,
      child: WinXpTree<String>(
        controller: folders,
        labelOf: (folder) => folder,
        onSelected: chosen.add,
      ),
    );

    testWidgets('a press on a box leaves the keyboard at what is chosen', (
      tester,
    ) async {
      await tester.pumpWidget(app(tree()));
      await click(tester, tester.getCenter(find.text('Notes')));
      final mail = tester.getRect(find.text('Mail'));
      await click(tester, Offset(10, mail.center.dy));
      await tester.pumpAndSettle();
      expect(find.text('Sent'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(chosen.last, 'Sent');
    }, variant: desktop);

    testWidgets('opens with the box and keeps what is chosen', (tester) async {
      await tester.pumpWidget(app(tree()));
      await click(tester, const Offset(10, 10));
      expect(find.text('Inbox'), findsOneWidget);
      expect(chosen, isEmpty);
      await click(tester, const Offset(10, 10));
      expect(find.text('Inbox'), findsNothing);
    }, variant: desktop);

    testWidgets('opens and closes with the arrows', (tester) async {
      await tester.pumpWidget(app(tree()));
      await click(tester, tester.getCenter(find.text('Mail')));
      expect(chosen, ['Mail']);
      await keys(tester, [LogicalKeyboardKey.arrowRight]);
      expect(find.text('Inbox'), findsOneWidget);
      await keys(tester, [LogicalKeyboardKey.arrowRight]);
      expect(folders.selected, {'Inbox'});
      await keys(tester, [LogicalKeyboardKey.arrowDown]);
      expect(folders.selected, {'Sent'});
      await keys(tester, [LogicalKeyboardKey.arrowLeft]);
      expect(folders.selected, {'Mail'});
      await keys(tester, [LogicalKeyboardKey.arrowLeft]);
      expect(find.text('Inbox'), findsNothing);
    }, variant: desktop);

    testWidgets('opens with a double click', (tester) async {
      await tester.pumpWidget(app(tree()));
      final at = tester.getCenter(find.text('Mail'));
      await (await press(tester, at)).up();
      await tester.pump(const Duration(milliseconds: 80));
      await click(tester, at);
      expect(find.text('Inbox'), findsOneWidget);
      expect(folders.selected, {'Mail'});
    }, variant: desktop);

    testWidgets('stays at the start when the focus comes', (tester) async {
      const name = 'A folder with a name that is too long for the tree';
      final long = WinXpTreeController<String>(
        roots: const ['Mail', name],
        childrenOf: (folder) => const [],
      )..select('Mail');
      addTearDown(long.dispose);
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 120,
            height: 100,
            child: WinXpTree<String>(
              controller: long,
              labelOf: (folder) => folder,
            ),
          ),
        ),
      );
      final before = tester.getTopLeft(find.text('Mail'));
      await keys(tester, [
        LogicalKeyboardKey.tab,
        LogicalKeyboardKey.arrowDown,
      ]);
      expect(long.selected, {name});
      expect(tester.getTopLeft(find.text('Mail')), before);
    }, variant: desktop);

    testWidgets('opens for a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(app(tree()));
      final node = tester.getSemantics(find.text('Mail'));
      expect(node.flagsCollection.isExpanded, Tristate.isFalse);
      tester.semantics.tap(find.semantics.byLabel('Mail'));
      await tester.pumpAndSettle();
      expect(find.text('Inbox'), findsOneWidget);
      expect(folders.selected, {'Mail'});
      semantics.dispose();
    }, variant: desktop);
  });

  group('a list under a menu', () {
    const name = Key('picture');
    late Set<String> chosen;
    setUp(() => chosen = {'Map'});
    Widget files({bool multiple = false}) => StatefulBuilder(
      builder: (context, setState) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const WinXpMenuBar(
            menus: [
              WinXpMenuEntry(
                label: 'File',
                children: [WinXpMenuEntry(label: 'Close', onPressed: _nothing)],
              ),
            ],
          ),
          WinXpContextMenu(
            entries: const [
              WinXpMenuEntry(label: 'Delete', onPressed: _nothing),
            ],
            child: RepaintBoundary(
              key: name,
              child: SizedBox(
                width: 300,
                height: 100,
                child: WinXpTable<String>(
                  columns: [
                    WinXpTableColumn(label: 'Name', textOf: (name) => name),
                  ],
                  rows: const ['Index', 'Map', 'Cover'],
                  selected: chosen,
                  multiple: multiple,
                  onSelected: (names) => setState(() => chosen = names),
                ),
              ),
            ),
          ),
          const WinXpTextField(),
        ],
      ),
    );

    // Whether what is chosen is blue.
    Future<bool> isLit(WidgetTester tester) async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(name),
      );
      final pixels = (await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes = await image.toByteData();
        image.dispose();
        return bytes!.buffer.asUint32List();
      }))!;
      // As it lies in the memory, from red to alpha.
      return pixels.contains(0xFFC56A31);
    }

    testWidgets('keeps the blue of what is chosen', (tester) async {
      await tester.pumpWidget(app(files()));
      expect(await isLit(tester), isFalse);
      await click(tester, tester.getCenter(find.text('Map')));
      expect(await isLit(tester), isTrue);
      await click(tester, tester.getCenter(find.text('File')));
      expect(find.text('Close'), findsOneWidget);
      expect(await isLit(tester), isTrue);
      await keys(tester, [LogicalKeyboardKey.arrowDown]);
      expect(await isLit(tester), isTrue);
      await keys(tester, [LogicalKeyboardKey.escape]);
      expect(await isLit(tester), isTrue);
      await click(tester, tester.getCenter(find.byType(WinXpTextField)));
      expect(await isLit(tester), isFalse);
    }, variant: desktop);

    testWidgets('has the row chosen that the right button is pressed on', (
      tester,
    ) async {
      await tester.pumpWidget(app(files(multiple: true)));
      Future<void> menuAt(String row) async {
        await tester.tap(
          find.text(row),
          buttons: kSecondaryButton,
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(find.text('Delete'), findsOneWidget);
      }

      await menuAt('Cover');
      expect(chosen, {'Cover'});
      expect(await isLit(tester), isTrue);
      await keys(tester, [LogicalKeyboardKey.escape]);
      // The keys go on from there.
      await keys(tester, [LogicalKeyboardKey.arrowUp]);
      expect(chosen, {'Map'});
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await click(tester, tester.getCenter(find.text('Index')));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await menuAt('Map');
      expect(chosen, {'Index', 'Map'});
    }, variant: desktop);
  });

  final rows = <String, (Widget, String)>{
    'a name in a menu bar': (
      WinXpMenuBar(
        menus: [
          WinXpMenuEntry(
            label: 'File',
            children: [WinXpMenuEntry(label: 'New', onPressed: () {})],
          ),
        ],
      ),
      'File',
    ),
    'a head that sorts': (
      SizedBox(
        height: 200,
        child: WinXpTable<String>(
          columns: [WinXpTableColumn(label: 'Name', textOf: (name) => name)],
          rows: const ['Map'],
          selected: const {},
          onSelected: (_) {},
          onSort: (_, _) {},
        ),
      ),
      'Name',
    ),
    'a tool': (
      WinXpToolbar(
        children: [WinXpToolButton(onPressed: () {}, child: const Text('New'))],
      ),
      'New',
    ),
    'a row of a list': (
      SizedBox(
        height: 120,
        child: WinXpListBox<String>(
          items: const ['None'],
          labelOf: (name) => name,
          selected: const {},
          onSelected: (_) {},
        ),
      ),
      'None',
    ),
  };
  for (final MapEntry(key: name, value: (part, word)) in rows.entries) {
    testWidgets('$name has room for a finger', (tester) async {
      await tester.pumpWidget(app(SizedBox(width: 200, child: part)));
      final button = find
          .ancestor(of: find.text(word), matching: find.byType(RawButton))
          .first;
      expect(tester.getSize(button).height, greaterThanOrEqualTo(40));
    }, variant: phone);
  }
}
