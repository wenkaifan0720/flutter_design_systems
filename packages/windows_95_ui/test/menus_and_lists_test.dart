import 'dart:ui' show CheckedState, Tristate;

import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:windows_95_ui/src/parts/unroll.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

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

  group('a menu bar', () {
    late List<String> done;
    setUp(() => done = []);
    Widget bar() => Win95MenuBar(
      // In a browser they are off.
      usesAccessKeys: true,
      menus: [
        Win95MenuEntry(
          label: '&File',
          children: [
            Win95MenuEntry(label: '&New', onPressed: () => done.add('new')),
            const Win95MenuEntry(label: '&Print'),
            Win95MenuEntry(
              label: '&Send to',
              children: [
                Win95MenuEntry(
                  label: '&Mail',
                  onPressed: () => done.add('mail'),
                ),
              ],
            ),
          ],
        ),
        Win95MenuEntry(
          label: '&Edit',
          children: [
            Win95MenuEntry(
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
      // The edge is 3 wide, the words begin 21 behind it and 1 below.
      final first = tester.getRect(find.text('Undo'));
      expect(first.left, name.left - 6 + 3 + 21);
      expect(first.top, tester.getRect(find.byType(Win95MenuBar)).bottom + 4);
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
      final menus = find.byType(Win95Unroll);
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
    Widget more({bool tool = false}) => app(
      Win95Menu(
        entries: [
          Win95MenuEntry(label: '&Rename', onPressed: () => done.add('rename')),
          const Win95MenuEntry(label: '&Share'),
          const Win95MenuEntry.divider(),
          Win95MenuEntry(label: '&Delete', onPressed: () => done.add('delete')),
        ],
        builder: (context, anchor) => tool
            ? Win95ToolButton(
                onPressed: anchor.toggle,
                child: const Text('More'),
              )
            : Win95Button(onPressed: anchor.toggle, child: const Text('More')),
      ),
    );
    Offset words(WidgetTester tester) => tester.getTopLeft(find.text('More'));

    for (final tool in [false, true]) {
      testWidgets('keeps a ${tool ? 'tool' : 'push'} button pressed', (
        tester,
      ) async {
        await tester.pumpWidget(more(tool: tool));
        final button = find.byType(tool ? Win95ToolButton : Win95Button);
        final rest = words(tester);
        await click(tester, tester.getCenter(button));
        await tester.pumpAndSettle();
        expect(words(tester), rest + const Offset(1, 1));
        final menu = tester.getRect(find.byType(Win95Unroll));
        expect(menu.topLeft, tester.getRect(button).bottomLeft);
        await click(tester, tester.getCenter(button));
        await tester.pumpAndSettle();
        expect(find.text('Rename'), findsNothing);
        expect(words(tester), rest);
      }, variant: desktop);
    }

    testWidgets(
      'opens as the mouse is pressed, and chooses where it is let go',
      (tester) async {
        await tester.pumpWidget(more());
        Offset at(String row) => tester.getCenter(find.text(row));
        // Goes on to [row] with the button held, and lets it go there.
        Future<void> drag(Offset Function() to) async {
          final mouse = await press(tester, at('More'));
          await tester.pumpAndSettle();
          expect(find.text('Rename'), findsOneWidget);
          await mouse.moveTo(to());
          await tester.pump();
          await mouse.up();
          await tester.pumpAndSettle();
        }

        await drag(() => at('Delete'));
        expect(done, ['delete']);
        expect(find.text('Rename'), findsNothing);
        // One that is switched off leaves it open.
        await drag(() => at('Share'));
        expect(find.text('Rename'), findsOneWidget);
        await click(tester, at('More'));
        expect(find.text('Rename'), findsNothing);
        await drag(() => const Offset(500, 400));
        expect(find.text('Rename'), findsNothing);
        // Let go on its button, it stays.
        await drag(() => at('More') + const Offset(12, 0));
        expect(find.text('Rename'), findsOneWidget);
        expect(done, ['delete']);
      },
      variant: desktop,
    );

    testWidgets('opens when a finger is let go', (tester) async {
      await tester.pumpWidget(more());
      final finger = await tester.startGesture(
        tester.getCenter(find.text('More')),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Rename'), findsNothing);
      await finger.up();
      await tester.pumpAndSettle();
      expect(find.text('Rename'), findsOneWidget);
    }, variant: desktop);

    testWidgets('does not open from a button that is switched off', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Win95Menu(
            entries: [Win95MenuEntry(label: 'Rename', onPressed: () {})],
            builder: (context, anchor) =>
                const Win95Button(onPressed: null, child: Text('More')),
          ),
        ),
      );
      await click(tester, tester.getCenter(find.text('More')));
      expect(find.text('Rename'), findsNothing);
    }, variant: desktop);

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

  group('rows under a menu', () {
    const name = Key('picture');
    late Set<String> chosen;
    setUp(() => chosen = {'Map'});
    Widget page(Widget Function(ValueChanged<Set<String>> choose) rows) =>
        StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Win95MenuBar(
                menus: [
                  Win95MenuEntry(
                    label: 'File',
                    children: [
                      Win95MenuEntry(label: 'Close', onPressed: () {}),
                    ],
                  ),
                ],
              ),
              Win95ContextMenu(
                entries: [Win95MenuEntry(label: 'Delete', onPressed: () {})],
                child: RepaintBoundary(
                  key: name,
                  child: SizedBox(
                    width: 300,
                    height: 100,
                    child: rows((names) => setState(() => chosen = names)),
                  ),
                ),
              ),
              const SizedBox(width: 100, child: Win95TextField()),
            ],
          ),
        );
    Widget table({bool multiple = false}) => page(
      (choose) => Win95Table<String>(
        columns: [Win95TableColumn(label: 'Name', textOf: (name) => name)],
        rows: const ['Index', 'Map', 'Cover'],
        selected: chosen,
        multiple: multiple,
        onSelected: choose,
      ),
    );
    Widget list() => page(
      (choose) => Win95ListBox<String>(
        items: const ['Index', 'Map', 'Cover'],
        labelOf: (name) => name,
        selected: chosen,
        onSelected: choose,
      ),
    );

    // Whether what is chosen is blue, or has the color [lit].
    Future<bool> isLit(WidgetTester tester, [int lit = 0xFF800000]) async {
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
      return pixels.contains(lit);
    }

    Future<void> menuAt(WidgetTester tester, String row) async {
      await tester.tap(
        find.text(row),
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsOneWidget);
    }

    testWidgets('keep the blue of what is chosen', (tester) async {
      await tester.pumpWidget(app(table()));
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
      await click(tester, tester.getCenter(find.byType(Win95TextField)));
      expect(await isLit(tester), isFalse);
    }, variant: desktop);

    testWidgets('keep what is chosen in gray, when asked to', (tester) async {
      const gray = 0xFFC0C0C0;
      final folders = Win95TreeController<String>(
        roots: const ['Index', 'Map', 'Cover'],
        childrenOf: (_) => const [],
        selected: const {'Map'},
      );
      addTearDown(folders.dispose);
      Widget tree({required bool alwaysShows}) => app(
        page(
          (_) => Win95Tree<String>(
            controller: folders,
            labelOf: (name) => name,
            alwaysShowsSelection: alwaysShows,
          ),
        ),
      );
      await tester.pumpWidget(tree(alwaysShows: true));
      expect(await isLit(tester, gray), isTrue);
      await click(tester, tester.getCenter(find.text('Cover')));
      expect(await isLit(tester), isTrue);
      expect(await isLit(tester, gray), isFalse);
      await click(tester, tester.getCenter(find.byType(Win95TextField)));
      expect(await isLit(tester), isFalse);
      expect(await isLit(tester, gray), isTrue);
      await tester.pumpWidget(tree(alwaysShows: false));
      expect(await isLit(tester, gray), isFalse);
    }, variant: desktop);

    testWidgets(
      'a tree tells of each press on an item, also on the chosen one',
      (tester) async {
        final chosen = <String>[];
        final folders = Win95TreeController<String>(
          roots: const ['Cover', 'Pages'],
          childrenOf: (_) => const [],
        );
        addTearDown(folders.dispose);
        await tester.pumpWidget(
          app(
            page(
              (_) => Win95Tree<String>(
                controller: folders,
                labelOf: (name) => name,
                onSelected: chosen.add,
              ),
            ),
          ),
        );
        for (var i = 0; i < 2; i++) {
          await click(tester, tester.getCenter(find.text('Cover')));
          await tester.pump(const Duration(seconds: 1));
        }
        expect(chosen, ['Cover', 'Cover']);
      },
      variant: desktop,
    );

    testWidgets('have the one chosen that the right button is pressed on', (
      tester,
    ) async {
      await tester.pumpWidget(app(table(multiple: true)));
      await menuAt(tester, 'Cover');
      expect(chosen, {'Cover'});
      expect(await isLit(tester), isTrue);
      await keys(tester, [LogicalKeyboardKey.escape]);
      // The keys go on from there.
      await keys(tester, [LogicalKeyboardKey.arrowUp]);
      expect(chosen, {'Map'});
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await click(tester, tester.getCenter(find.text('Index')));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await menuAt(tester, 'Map');
      expect(chosen, {'Index', 'Map'});
    }, variant: desktop);

    testWidgets('are not chosen with the right button in a plain list', (
      tester,
    ) async {
      await tester.pumpWidget(app(list()));
      await menuAt(tester, 'Cover');
      expect(chosen, {'Map'});
    }, variant: desktop);

    testWidgets('of a tree are chosen with the right button', (tester) async {
      final folders = Win95TreeController<String>(
        roots: const ['Index', 'Map', 'Cover'],
        childrenOf: (_) => const [],
      );
      addTearDown(folders.dispose);
      await tester.pumpWidget(
        app(
          page(
            (_) =>
                Win95Tree<String>(controller: folders, labelOf: (name) => name),
          ),
        ),
      );
      await menuAt(tester, 'Cover');
      expect(folders.selected, {'Cover'});
      expect(await isLit(tester), isTrue);
    }, variant: desktop);
  });

  testWidgets('a context menu opens where the mouse is', (tester) async {
    var deleted = 0;
    await tester.pumpWidget(
      app(
        Win95ContextMenu(
          entries: [
            Win95MenuEntry(label: '&Delete', onPressed: () => deleted++),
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
    Widget bar({Win95Year year = Win95Year.y1998, bool reduceMotion = false}) =>
        app(
          year: year,
          reduceMotion: reduceMotion,
          const Win95MenuBar(
            menus: [
              Win95MenuEntry(
                label: 'File',
                children: [
                  Win95MenuEntry(label: 'New'),
                  Win95MenuEntry(label: 'Open'),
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
          .widget<Win95Unroll>(find.byType(Win95Unroll))
          .animation
          .value;
    }

    testWidgets('slides open', (tester) async {
      await tester.pumpWidget(bar());
      const half = Duration(milliseconds: 82);
      expect(await shownAfter(tester, half), closeTo(0.5, 0.1));
      await tester.pump(half);
      await tester.pump(const Duration(milliseconds: 2));
      expect(
        tester.widget<Win95Unroll>(find.byType(Win95Unroll)).animation.value,
        1,
      );
    }, variant: desktop);

    testWidgets('is there at once in 1995', (tester) async {
      await tester.pumpWidget(bar(year: Win95Year.y1995));
      expect(await shownAfter(tester, Duration.zero), 1);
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
          const Win95MenuBar(
            menus: [
              Win95MenuEntry(
                label: 'File',
                children: [
                  Win95MenuEntry(
                    label: 'Send',
                    children: [Win95MenuEntry(label: 'Mail')],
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
        child: Win95Table<String>(
          key: ValueKey(autofocus),
          columns: [Win95TableColumn(label: 'Number', textOf: (it) => it)],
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

  group('tabs', () {
    const names = ['General', 'Sound', 'Display', 'Keyboard', 'Mouse'];
    Widget tabs(double width) => Kept<int>(
      0,
      (page, change) => Win95Tabs(
        tabs: [for (final name in names) Win95Tab(label: name)],
        selectedIndex: page,
        onChanged: change,
        child: SizedBox(height: 60, child: Text('Page $page')),
      ),
      width: width,
    );

    testWidgets('show the page of the pressed one', (tester) async {
      await tester.pumpWidget(app(tabs(400)));
      await click(tester, tester.getCenter(find.text('Display')));
      expect(find.text('Page 2'), findsOneWidget);
      // Once more, and the keys go on from there.
      await click(tester, tester.getCenter(find.text('Display')));
      await keys(tester, [LogicalKeyboardKey.arrowRight]);
      expect(find.text('Page 3'), findsOneWidget);
    }, variant: desktop);

    testWidgets('go on with Ctrl and Tab', (tester) async {
      await tester.pumpWidget(app(tabs(400)));
      await click(tester, tester.getCenter(find.text('General')));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await keys(tester, [LogicalKeyboardKey.tab]);
      expect(find.text('Page 1'), findsOneWidget);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await keys(tester, [LogicalKeyboardKey.tab, LogicalKeyboardKey.tab]);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      expect(find.text('Page 4'), findsOneWidget);
    }, variant: desktop);

    testWidgets('take the focus that goes with a page', (tester) async {
      await tester.pumpWidget(
        app(
          Kept<int>(
            0,
            (page, change) => Win95Tabs(
              tabs: const [
                Win95Tab(label: 'One'),
                Win95Tab(label: 'Two'),
              ],
              selectedIndex: page,
              onChanged: change,
              child: Win95Button(
                key: ValueKey(page),
                autofocus: page == 0,
                onPressed: () {},
                child: Text('Page $page'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await keys(tester, [LogicalKeyboardKey.tab, LogicalKeyboardKey.tab]);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      expect(find.text('Page 0'), findsOneWidget);
      await keys(tester, [LogicalKeyboardKey.arrowRight]);
      expect(find.text('Page 1'), findsOneWidget);
    }, variant: desktop);

    testWidgets('stand in rows when they need to, the chosen one lowest', (
      tester,
    ) async {
      await tester.pumpWidget(app(tabs(150)));
      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      expect(top('General'), greaterThan(top('Mouse')));
      await click(tester, tester.getCenter(find.text('Mouse')));
      expect(find.text('Page 4'), findsOneWidget);
      expect(top('Mouse'), greaterThan(top('General')));
    }, variant: desktop);
  });

  group('a scroll area', () {
    late ScrollController scroll;
    setUp(() => scroll = ScrollController());
    tearDown(() => scroll.dispose());
    Widget area(int rows) => SizedBox(
      width: 120,
      height: 132,
      child: Win95ScrollArea(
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
      expect(tester.getSize(find.byType(ListView)).width, 104);
    }, variant: desktop);

    testWidgets('loses both bars when there is room again', (tester) async {
      Widget files(double width) => app(
        SizedBox(
          width: width,
          height: 78,
          child: Win95Table<int>(
            columns: [
              Win95TableColumn(label: 'Name', width: 60, textOf: (i) => '$i'),
              Win95TableColumn(label: 'Size', width: 40, textOf: (i) => '$i'),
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
      expect(rows().height, before.height - 16);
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
      await mouse.moveTo(const Offset(112 - 58, 107));
      await tester.pump();
      expect(scroll.offset, 0);
      await mouse.moveTo(const Offset(112, 107));
      await tester.pump();
      expect(scroll.offset, scroll.position.maxScrollExtent);
      await mouse.up();
    }, variant: desktop);
  });

  testWidgets('a combobox opens as its arrow is pressed', (tester) async {
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 160,
          child: Win95Combobox<String>(
            options: const ['Oak', 'Elm', 'Ash'],
            value: null,
            onSelected: (_) {},
            displayStringForOption: (name) => name,
          ),
        ),
      ),
    );
    final field = tester.getRect(find.byType(Win95Combobox<String>));
    final mouse = await press(tester, field.centerRight - const Offset(9, 0));
    await tester.pumpAndSettle();
    expect(find.text('Elm'), findsOneWidget);
    await mouse.up();
    await tester.pumpAndSettle();
    expect(find.text('Elm'), findsOneWidget);
  }, variant: desktop);

  testWidgets('a select opens at its value', (tester) async {
    await tester.pumpWidget(
      app(
        Kept<String>(
          'Forest',
          (value, change) => Win95Select<String>(
            items: [
              for (final name in ['None', 'Blue Rivets', 'Forest', 'Waves'])
                Win95SelectItem(value: name, label: name),
            ],
            value: value,
            onChanged: change,
          ),
        ),
      ),
    );
    await click(tester, const Offset(20, 8));
    await tester.pumpAndSettle();
    await keys(tester, [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.enter,
    ]);
    expect(valueOf<String>(tester), 'Waves');
  }, variant: desktop);

  group('a list', () {
    const names = ['None', 'Blue Rivets', 'Forest', 'Bubbles', 'Waves'];
    late List<String> opened;
    setUp(() => opened = []);
    Widget list({bool multiple = false, double height = 43}) =>
        Kept<Set<String>>(
          const {'None'},
          (chosen, change) => SizedBox(
            height: height,
            child: Win95ListBox<String>(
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
      final box = tester.getRect(find.byType(Win95ListBox<String>));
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
      final box = tester.getRect(find.byType(Win95ListBox<String>));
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
          child: Win95Table<String>(
            columns: [Win95TableColumn(label: 'Task', textOf: (task) => task)],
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
    late List<int> sorted;
    setUp(() => sorted = []);
    Widget table() => Kept<Set<String>>(
      const {},
      (chosen, change) => SizedBox(
        height: 90,
        child: Win95Table<String>(
          columns: [
            Win95TableColumn(label: 'Name', textOf: (file) => file),
            Win95TableColumn(
              label: 'Size',
              textOf: (file) => '${file.length}KB',
              width: 60,
              numeric: true,
            ),
          ],
          rows: const ['Autoexec', 'Bootlog'],
          selected: chosen,
          onSelected: change,
          onSort: sorted.add,
        ),
      ),
      width: 300,
    );

    testWidgets('chooses a row in any column', (tester) async {
      await tester.pumpWidget(app(table()));
      await click(tester, tester.getCenter(find.text('7KB')));
      expect(valueOf<Set<String>>(tester), {'Bootlog'});
    }, variant: desktop);

    testWidgets('tells which name is pressed', (tester) async {
      await tester.pumpWidget(app(table()));
      await click(tester, tester.getCenter(find.text('Size')));
      expect(sorted, [1]);
    }, variant: desktop);

    testWidgets('has wider columns with larger text', (tester) async {
      await tester.pumpWidget(app(table()));
      final once = tester.getTopRight(find.text('7KB')).dx;
      await tester.pumpWidget(app(table(), textScale: 2));
      await tester.pumpAndSettle();
      // The edge of the field and the gap before the number stay.
      expect(
        tester.getTopRight(find.text('7KB')).dx,
        2 * (once - 2 + 6) + 2 - 6,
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

    Widget inOrder({required bool up}) => SizedBox(
      width: 300,
      height: 90,
      child: Win95Table<String>(
        columns: [
          Win95TableColumn(label: 'Name', textOf: (file) => file),
          Win95TableColumn(label: 'Size', textOf: (file) => '${file.length}KB'),
        ],
        rows: const ['Autoexec', 'Bootlog'],
        selected: const {},
        onSelected: (_) {},
        sortColumnIndex: 1,
        sortAscending: up,
        onSort: sorted.add,
      ),
    );

    for (final up in [true, false]) {
      testWidgets('tells a screen reader that it goes ${up ? 'up' : 'down'}, '
          'and its names can be pressed', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(app(inOrder(up: up)));
        final words = RawWidgetsLocalizations.of(
          tester.element(find.text('Size')),
        );
        expect(
          tester.semantics.find(find.text('Size')),
          isSemantics(
            hint: words.dataTableSortedHint(
              up ? RawSortDirection.ascending : RawSortDirection.descending,
            ),
          ),
        );
        await click(tester, tester.getCenter(find.text('Size')));
        await click(tester, tester.getCenter(find.text('Name')));
        expect(sorted, [1, 0]);
        handle.dispose();
      }, variant: desktop);
    }
  });

  group('without a height', () {
    final folders = Win95TreeController<String>(
      roots: const ['Mail', 'Notes'],
      childrenOf: (folder) =>
          folder == 'Mail' ? const ['Inbox', 'Sent'] : const [],
    );
    tearDownAll(folders.dispose);
    final parts = <String, Widget>{
      'a list': Win95ListBox<String>(
        items: const ['Mail', 'Notes'],
        labelOf: (name) => name,
        selected: const {},
        onSelected: (_) {},
      ),
      'a table': Win95Table<String>(
        columns: [
          Win95TableColumn(label: 'Name', textOf: (name) => name),
          Win95TableColumn(label: 'Size', textOf: (name) => '4KB'),
        ],
        rows: const ['Mail', 'Notes'],
        selected: const {},
        onSelected: (_) {},
      ),
      'a tree': Win95Tree<String>(
        controller: folders,
        labelOf: (folder) => folder,
        onSelected: (_) {},
      ),
    };
    for (final MapEntry(key: name, value: part) in parts.entries) {
      for (final width in [300.0, 90.0]) {
        testWidgets('$name ${width.round()} wide is as high as its rows', (
          tester,
        ) async {
          await tester.pumpWidget(
            app(
              SizedBox(
                width: width,
                height: 200,
                child: SingleChildScrollView(child: part),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final rows = find.descendant(
            of: find.byWidget(part),
            matching: find.byType(ListView),
          );
          final position = tester
              .state<ScrollableState>(
                find.descendant(of: rows, matching: find.byType(Scrollable)),
              )
              .position;
          expect(position.maxScrollExtent, 0);
          expect(
            tester.getBottomLeft(rows),
            tester.getBottomLeft(
              find.descendant(of: rows, matching: find.byType(RawButton)).last,
            ),
          );
        }, variant: both);
      }
    }
  });

  group('a table with rows in rows', () {
    late Win95TreeController<String> folders;
    setUp(
      () => folders = Win95TreeController<String>(
        roots: const ['Mail', 'Notes'],
        childrenOf: (folder) =>
            folder == 'Mail' ? const ['Inbox', 'Sent'] : const [],
      ),
    );
    tearDown(() => folders.dispose());
    Widget table() => SizedBox(
      width: 300,
      height: 160,
      child: Win95Table<String>.tree(
        controller: folders,
        columns: [
          Win95TableColumn(label: 'Name', textOf: (name) => name),
          Win95TableColumn(
            label: 'Letters',
            textOf: (name) => '${name.length} letters',
          ),
        ],
      ),
    );

    testWidgets('opens one with its box, and with a double click', (
      tester,
    ) async {
      await tester.pumpWidget(app(table()));
      expect(find.text('Inbox'), findsNothing);
      final row = tester.getCenter(find.text('Mail'));
      final start = tester.getTopLeft(find.byType(Win95Table<String>)).dx;
      await click(tester, Offset(start + 9, row.dy));
      expect(find.text('Inbox'), findsOne);
      expect(find.text('5 letters'), findsNWidgets(2));
      expect(folders.selected, isEmpty);
      await click(tester, row);
      await click(tester, row);
      expect(find.text('Inbox'), findsNothing);
      expect(folders.selected, {'Mail'});
    }, variant: desktop);

    testWidgets('opens, closes and goes in with the arrow keys', (
      tester,
    ) async {
      await tester.pumpWidget(app(table()));
      await click(tester, tester.getCenter(find.text('Mail')));
      await keys(tester, [
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowRight,
      ]);
      expect(folders.selected, {'Inbox'});
      await keys(tester, [
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowLeft,
      ]);
      expect(folders.selected, {'Mail'});
      expect(find.text('Inbox'), findsNothing);
    }, variant: desktop);

    testWidgets('a finger opens one beside its box too', (tester) async {
      await tester.pumpWidget(app(table()));
      final row = tester.getCenter(find.text('Mail'));
      final start = tester.getTopLeft(find.byType(Win95Table<String>)).dx;
      await tester.tapAt(Offset(start + 18, row.dy));
      await tester.pumpAndSettle();
      expect(find.text('Inbox'), findsOne);
    }, variant: phone);

    testWidgets(
      'a screen reader hears how deep a row is and whether it is open',
      (tester) async {
        final handle = tester.ensureSemantics();
        folders.toggle('Mail');
        await tester.pumpWidget(app(table()));
        final words = RawWidgetsLocalizations.of(
          tester.element(find.text('Inbox')),
        );
        expect(
          tester.semantics.find(find.text('Mail')),
          isSemantics(
            isExpanded: true,
            hasExpandedState: true,
            hint: words.treeLevelHint(1, 1, 2),
          ),
        );
        expect(
          tester.semantics.find(find.text('Sent')),
          isSemantics(hint: words.treeLevelHint(2, 2, 2)),
        );
        handle.dispose();
      },
      variant: desktop,
    );
  });

  group('a tree', () {
    late Win95TreeController<String> folders;
    late List<String> chosen;
    setUp(() {
      chosen = [];
      folders = Win95TreeController<String>(
        roots: const ['Mail', 'Notes'],
        childrenOf: (folder) =>
            folder == 'Mail' ? const ['Inbox', 'Sent'] : const [],
      );
    });
    tearDown(() => folders.dispose());
    Widget tree() => SizedBox(
      width: 200,
      height: 100,
      child: Win95Tree<String>(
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

    testWidgets('opens the folder with the focus when nothing is chosen', (
      tester,
    ) async {
      await tester.pumpWidget(app(tree()));
      await keys(tester, [
        LogicalKeyboardKey.tab,
        LogicalKeyboardKey.arrowRight,
      ]);
      expect(find.text('Inbox'), findsOneWidget);
      expect(chosen, isEmpty);
      await keys(tester, [LogicalKeyboardKey.arrowLeft]);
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
      final long = Win95TreeController<String>(
        roots: const ['Mail', name],
        childrenOf: (folder) => const [],
      )..select('Mail');
      addTearDown(long.dispose);
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 120,
            height: 100,
            child: Win95Tree<String>(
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

  final rows = <String, (Widget, String)>{
    'a name in a menu bar': (
      Win95MenuBar(
        menus: [
          Win95MenuEntry(
            label: 'File',
            children: [Win95MenuEntry(label: 'New', onPressed: () {})],
          ),
        ],
      ),
      'File',
    ),
    'a tab': (
      Win95Tabs(
        tabs: const [Win95Tab(label: 'General')],
        selectedIndex: 0,
        onChanged: (_) {},
      ),
      'General',
    ),
    'a row of a list': (
      SizedBox(
        height: 120,
        child: Win95ListBox<String>(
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
