import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

Widget _entry(
  RawContentsDetails contents,
  RawContentsEntry entry,
  Set<WidgetState> states,
) => SizedBox(
  height: 30,
  child: Text(
    '${'  ' * contents.depthOf(entry)}'
    '${states.contains(WidgetState.selected) ? '>' : ''}'
    '#${entry.label}',
  ),
);

Widget _contents({
  required Widget child,
  RawContentsController? controller,
  ValueChanged<RawContentsEntry>? onChanged,
  Size size = const Size(1000, 600),
  TextDirection textDirection = TextDirection.ltr,
  bool reduceMotion = false,
  bool hasMark = false,
  double maxPageWidth = double.infinity,
}) => harness(
  MediaQuery(
    data: MediaQueryData(size: size, disableAnimations: reduceMotion),
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox.fromSize(
        size: size,
        child: RawContents(
          controller: controller,
          onChanged: onChanged,
          maxPageWidth: maxPageWidth,
          sideBuilder: (context, contents) => RawContentsList(
            contents: contents,
            markBuilder: hasMark
                ? (context) => const SizedBox(key: ValueKey('mark'))
                : null,
            entryBuilder: (context, entry, states) =>
                _entry(contents, entry, states),
          ),
          topBuilder: (context, contents) => SizedBox(
            key: const ValueKey('top'),
            height: 40,
            child: Text('at ${contents.current.label}'),
          ),
          child: child,
        ),
      ),
    ),
  ),
  textDirection: textDirection,
);

// A section: a heading of 20, a button and the rest.
List<Widget> _section(String name, double height, {int level = 1}) => [
  SizedBox(
    height: 20,
    child: RawContentsHeading(label: name, level: level, child: Text(name)),
  ),
  SizedBox(
    height: 30,
    child: RawButton(
      onPressed: () {},
      builder: (context, states, _) => Text(
        'in $name${states.contains(WidgetState.focused) ? ' focused' : ''}',
      ),
    ),
  ),
  SizedBox(height: height - 50),
];

Widget _page(List<(String, double)> sections) => SingleChildScrollView(
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (name, height) in sections) ..._section(name, height),
    ],
  ),
);

const _five = [
  ('A', 800.0),
  ('B', 800.0),
  ('C', 800.0),
  ('D', 120.0),
  ('E', 120.0),
];

Future<void> _pump(WidgetTester tester, Widget page) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(1000, 600);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(page);
  await tester.pump();
}

// The entry that is marked.
String _marked() {
  final marked = find.textContaining('>#').evaluate();
  return marked.isEmpty
      ? 'none'
      : ((marked.single.widget as Text).data!).split('#').last;
}

ScrollPosition _position(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byType(CustomMultiChildLayout),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

// Scrolls with a wheel.
Future<void> _scroll(
  WidgetTester tester,
  double by, {
  Offset at = const Offset(300, 300),
}) async {
  await tester.sendEventToBinding(
    PointerScrollEvent(position: at, scrollDelta: Offset(0, by)),
  );
  await tester.pumpAndSettle();
}

Future<void> _go(WidgetTester tester, String name) async {
  await tester.tap(
    find.textContaining('#$name'),
    kind: PointerDeviceKind.mouse,
  );
  await tester.pumpAndSettle();
}

class _Bar extends SliverPersistentHeaderDelegate {
  const _Bar();

  @override
  double get minExtent => 56;

  @override
  double get maxExtent => 56;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      const SizedBox.expand();

  @override
  bool shouldRebuild(_Bar old) => false;
}

void main() {
  group('the list', () {
    testWidgets('is at the side from the first frame on', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(1000, 600);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_contents(child: _page(_five)));
      expect(find.textContaining('#'), findsNWidgets(5));
      expect(
        tester.getSize(find.byType(SingleChildScrollView).first).width,
        780,
      );
      expect(tester.getTopLeft(find.text('>#A')), const Offset(780, 0));
      expect(_marked(), 'A');
    });

    testWidgets('is at the left in Arabic', (tester) async {
      await _pump(
        tester,
        _contents(child: _page(_five), textDirection: TextDirection.rtl),
      );
      expect(tester.getTopRight(find.text('>#A')).dx, 220);
    });

    testWidgets('gives way to what stands above a narrow page', (tester) async {
      await _pump(
        tester,
        _contents(child: _page(_five), size: const Size(899, 600)),
      );
      expect(find.textContaining('#'), findsNothing);
      expect(find.text('at A'), findsOne);
      expect(tester.getTopLeft(find.byType(SingleChildScrollView)).dy, 40);
      await _scroll(tester, 850);
      expect(find.text('at B'), findsOne);
    });

    testWidgets('is not there for one heading', (tester) async {
      await _pump(tester, _contents(child: _page(const [('A', 800)])));
      expect(find.textContaining('#'), findsNothing);
      expect(tester.getSize(find.byType(SingleChildScrollView)).width, 1000);
    });

    testWidgets('has the two upper levels, and marks what is above a third', (
      tester,
    ) async {
      await _pump(
        tester,
        _contents(
          child: SingleChildScrollView(
            child: Column(
              children: [
                ..._section('A', 800, level: 2),
                ..._section('B', 800, level: 3),
                ..._section('C', 800, level: 4),
                ..._section('D', 800, level: 2),
              ],
            ),
          ),
        ),
      );
      expect(find.text('>#A'), findsOne);
      expect(find.text('  #B'), findsOne);
      expect(find.textContaining('#C'), findsNothing);
      await _scroll(tester, 1700);
      expect(_marked(), 'B');
    });

    testWidgets('follows headings that come, go and change', (tester) async {
      await _pump(tester, _contents(child: _page(_five)));
      await tester.pumpWidget(
        _contents(child: _page(const [('A', 800), ('B2', 800), ('F', 900)])),
      );
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('#'), findsNWidgets(3));
      expect(find.text('#B2'), findsOne);
      expect(find.text('#F'), findsOne);
    });

    testWidgets('leaves out what is beside the page or not shown', (
      tester,
    ) async {
      await _pump(
        tester,
        _contents(
          child: SingleChildScrollView(
            child: Column(
              children: [
                ..._section('A', 400),
                SizedBox(
                  height: 100,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: const [
                      RawContentsHeading(label: 'X', child: Text('X')),
                    ],
                  ),
                ),
                Offstage(child: Column(children: _section('Y', 100))),
                ..._section('B', 900),
              ],
            ),
          ),
        ),
      );
      expect(find.textContaining('#'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('scrolls to the entry that is read', (tester) async {
      await _pump(
        tester,
        _contents(child: _page([for (var i = 0; i < 40; i++) ('S$i', 300)])),
      );
      expect(find.text('#S39').hitTestable(), findsNothing);
      _position(tester).jumpTo(_position(tester).maxScrollExtent);
      await tester.pumpAndSettle();
      expect(_marked(), 'S39');
      expect(find.text('>#S39').hitTestable(), findsOne);
      _position(tester).jumpTo(0);
      await tester.pumpAndSettle();
      expect(find.text('>#S0').hitTestable(), findsOne);
    });

    testWidgets('has a mark that slides', (tester) async {
      await _pump(tester, _contents(child: _page(_five), hasMark: true));
      final mark = find.byKey(const ValueKey('mark'));
      expect(tester.getRect(mark), const Rect.fromLTWH(780, 0, 220, 30));
      await tester.tap(find.text('#C'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.getRect(mark).top, inExclusiveRange(0, 60));
      await tester.pumpAndSettle();
      expect(tester.getRect(mark), const Rect.fromLTWH(780, 60, 220, 30));
    });
  });

  group('the page', () {
    testWidgets('marks the heading that is read', (tester) async {
      await _pump(tester, _contents(child: _page(_five)));
      _position(tester).jumpTo(780);
      await tester.pumpAndSettle();
      expect(_marked(), 'A');
      _position(tester).jumpTo(790);
      await tester.pumpAndSettle();
      expect(_marked(), 'B');
    });

    testWidgets('gives short sections at the end their turn', (tester) async {
      await _pump(tester, _contents(child: _page(_five)));
      final position = _position(tester), seen = <String>{};
      for (var at = 0.0; at < position.maxScrollExtent; at += 10) {
        position.jumpTo(at);
        await tester.pump();
        await tester.pump();
        seen.add(_marked());
      }
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      seen.add(_marked());
      expect(seen.toList(), ['A', 'B', 'C', 'D', 'E']);
    });

    testWidgets('goes to a heading, with air above it', (tester) async {
      await _pump(tester, _contents(child: _page(_five)));
      await tester.tap(find.text('#B'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(_position(tester).pixels, inExclusiveRange(0, 784));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('B')).dy, 16);
      expect(_marked(), 'B');
    });

    testWidgets('jumps close to one far away', (tester) async {
      await _pump(
        tester,
        _contents(child: _page([for (var i = 0; i < 12; i++) ('S$i', 800)])),
      );
      await tester.tap(find.text('#S9'));
      await tester.pump();
      expect(_position(tester).pixels, 9 * 800 - 16 - 600);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('S9')).dy, 16);
    });

    testWidgets('is there at once with Reduce Motion', (tester) async {
      await _pump(tester, _contents(child: _page(_five), reduceMotion: true));
      await tester.tap(find.text('#B'));
      await tester.pump();
      expect(tester.getTopLeft(find.text('B')).dy, 16);
      await tester.pumpAndSettle();
    });

    testWidgets('keeps the one that was pressed until people scroll', (
      tester,
    ) async {
      await _pump(tester, _contents(child: _page(_five)));
      await _go(tester, 'D');
      expect(_position(tester).pixels, _position(tester).maxScrollExtent);
      expect(_marked(), 'D');
      await _scroll(tester, -10);
      expect(_marked(), isNot('A'));
      _position(tester).jumpTo(_position(tester).maxScrollExtent);
      await tester.pumpAndSettle();
      expect(_marked(), 'E');
    });

    testWidgets('lets go when it is taken on the way', (tester) async {
      await _pump(tester, _contents(child: _page(_five)));
      await tester.tap(find.text('#B'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await _scroll(tester, -50);
      expect(_position(tester).pixels, lessThan(780));
      expect(_marked(), 'A');
    });

    testWidgets('that fits marks what was pressed', (tester) async {
      await _pump(
        tester,
        _contents(child: _page(const [('A', 100), ('B', 100), ('C', 100)])),
      );
      expect(_marked(), 'A');
      await _go(tester, 'C');
      expect(_marked(), 'C');
    });

    testWidgets('tells where people rest', (tester) async {
      final told = <String>[];
      await _pump(
        tester,
        _contents(
          child: _page(_five),
          onChanged: (entry) => told.add(entry.id),
        ),
      );
      await tester.pumpAndSettle();
      expect(told, isEmpty);
      await _go(tester, 'C');
      expect(told, ['C']);
      await _scroll(tester, -100);
      expect(told, ['C', 'B']);
      await _scroll(tester, -10);
      expect(told, ['C', 'B']);
    });

    testWidgets('tells nothing when only its headings change', (tester) async {
      final told = <String>[];
      for (final first in ['A', 'Z']) {
        await _pump(
          tester,
          _contents(
            child: _page([(first, 800), ('B', 900)]),
            onChanged: (entry) => told.add(entry.id),
          ),
        );
        await tester.pumpAndSettle();
        expect(_marked(), first);
      }
      expect(told, isEmpty);
    });

    testWidgets('puts a heading under the bars', (tester) async {
      await _pump(
        tester,
        _contents(
          child: RawScrollPadding(
            padding: const EdgeInsets.only(top: 50),
            child: _page(_five),
          ),
        ),
      );
      await _go(tester, 'B');
      expect(tester.getTopLeft(find.text('B')).dy, 66);
      await _scroll(tester, 1);
      expect(_marked(), 'B');
    });

    testWidgets('puts a heading under a bar that is a sliver', (tester) async {
      await _pump(
        tester,
        _contents(
          child: CustomScrollView(
            slivers: [
              const SliverPersistentHeader(pinned: true, delegate: _Bar()),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    for (final (name, height) in _five)
                      ..._section(name, height),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      await _go(tester, 'B');
      expect(tester.getTopLeft(find.text('B')).dy, 56 + 16);
      await _scroll(tester, 1);
      expect(_marked(), 'B');
    });
  });

  group('beside the page', () {
    testWidgets('a wide window has room at both sides', (tester) async {
      await _pump(tester, _contents(child: _page(_five), maxPageWidth: 720));
      expect(
        tester.getRect(find.byType(SingleChildScrollView).first),
        const Rect.fromLTWH(30, 0, 720, 600),
      );
      expect(tester.getTopLeft(find.text('>#A')).dx, 750);
      await tester.pumpWidget(
        _contents(
          child: _page(_five),
          maxPageWidth: 720,
          textDirection: TextDirection.rtl,
        ),
      );
      await tester.pump();
      expect(tester.getTopRight(find.text('>#A')).dx, 250);
    });

    testWidgets('a narrow one has it below what stands above', (tester) async {
      await _pump(
        tester,
        _contents(
          child: _page(_five),
          maxPageWidth: 720,
          size: const Size(800, 600),
        ),
      );
      expect(
        tester.getRect(find.byKey(const ValueKey('top'))),
        const Rect.fromLTWH(0, 0, 800, 40),
      );
      expect(
        tester.getRect(find.byType(SingleChildScrollView)),
        const Rect.fromLTWH(40, 40, 720, 560),
      );
    });

    testWidgets('a wheel scrolls the page', (tester) async {
      await _pump(tester, _contents(child: _page(_five), maxPageWidth: 720));
      await _scroll(tester, 100, at: const Offset(10, 300));
      expect(_position(tester).pixels, 100);
      await _scroll(tester, 100, at: const Offset(800, 20));
      expect(_position(tester).pixels, 200);
      await _scroll(tester, 100);
      expect(_position(tester).pixels, 300);
      await _scroll(tester, 99999, at: const Offset(10, 300));
      expect(_position(tester).pixels, _position(tester).maxScrollExtent);
    });

    testWidgets('a finger and a trackpad scroll the page', (tester) async {
      await _pump(tester, _contents(child: _page(_five), maxPageWidth: 720));
      await tester.dragFrom(const Offset(10, 300), const Offset(0, -100));
      await tester.pumpAndSettle();
      expect(_position(tester).pixels, inInclusiveRange(80, 100));
      final trackpad = TestPointer(2, PointerDeviceKind.trackpad);
      await tester.sendEventToBinding(
        trackpad.panZoomStart(const Offset(800, 300)),
      );
      for (var i = 1; i <= 10; i++) {
        await tester.sendEventToBinding(
          trackpad.panZoomUpdate(
            const Offset(800, 300),
            pan: Offset(0, -20.0 * i),
          ),
        );
        await tester.pump();
      }
      await tester.sendEventToBinding(trackpad.panZoomEnd());
      await tester.pumpAndSettle();
      expect(_position(tester).pixels, greaterThan(200));
    });

    testWidgets('a list that scrolls itself goes first', (tester) async {
      await _pump(
        tester,
        _contents(child: _page([for (var i = 0; i < 40; i++) ('S$i', 300)])),
      );
      final list = tester
          .state<ScrollableState>(
            find.ancestor(
              of: find.text('>#S0'),
              matching: find.byType(Scrollable),
            ),
          )
          .position;
      await _scroll(tester, 100, at: const Offset(900, 100));
      expect(list.pixels, 100);
      expect(_position(tester).pixels, 0);
      list.jumpTo(list.maxScrollExtent);
      await _scroll(tester, 100, at: const Offset(900, 100));
      expect(_position(tester).pixels, 100);
    });

    testWidgets('a page that fits stays', (tester) async {
      await _pump(
        tester,
        _contents(child: _page(const [('A', 100), ('B', 100)])),
      );
      await _scroll(tester, 100, at: const Offset(900, 300));
      await tester.dragFrom(const Offset(900, 300), const Offset(0, -100));
      await tester.pumpAndSettle();
      expect(_position(tester).pixels, 0);
    });
  });

  group('a long list', () {
    Widget list({Map<int, RawContentsEntry>? headings, double before = 0}) =>
        CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: SizedBox(height: before)),
            RawSliverList.builder(
              headings:
                  headings ??
                  {
                    for (var i = 0; i < 1000; i += 100)
                      i: RawContentsEntry('H$i', id: 'h$i'),
                  },
              itemCount: 1000,
              itemBuilder: (context, index) => SizedBox(
                key: ValueKey(index),
                height: 30 + index % 7 * 10,
                child: RawButton(
                  onPressed: () {},
                  builder: (context, states, _) => Text(
                    'row $index'
                    '${states.contains(WidgetState.focused) ? ' focused' : ''}',
                  ),
                ),
              ),
            ),
          ],
        );

    testWidgets('goes to any heading, and builds few rows', (tester) async {
      await _pump(tester, _contents(child: list()));
      expect(find.textContaining('#'), findsNWidgets(10));
      await _go(tester, 'H700');
      expect(tester.getTopLeft(find.text('row 700')).dy, 0);
      expect(_marked(), 'H700');
      await _scroll(tester, 1);
      expect(_marked(), 'H700');
      await _scroll(tester, -50);
      expect(_marked(), 'H600');
      await _go(tester, 'H200');
      expect(tester.getTopLeft(find.text('row 200')).dy, 0);
      await _go(tester, 'H0');
      expect(tester.getTopLeft(find.text('row 0')).dy, 0);
    });

    testWidgets('stands beside headings of its page', (tester) async {
      await _pump(
        tester,
        _contents(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: Column(children: _section('A', 300))),
              RawSliverList.builder(
                headings: const {
                  0: RawContentsEntry('B'),
                  50: RawContentsEntry('C', level: 2),
                },
                itemCount: 100,
                itemBuilder: (context, index) =>
                    SizedBox(height: 40, child: Text('row $index')),
              ),
              SliverToBoxAdapter(child: Column(children: _section('D', 900))),
            ],
          ),
        ),
      );
      final seen = <String>{}, position = _position(tester);
      for (var at = 0.0; at < position.maxScrollExtent; at += 50) {
        position.jumpTo(at);
        await tester.pump();
        await tester.pump();
        seen.add(_marked());
      }
      expect(seen.toList(), ['A', 'B', 'C', 'D']);
      await _go(tester, 'A');
      await _go(tester, 'D');
      expect(tester.getTopLeft(find.text('D')).dy, 16);
      await _go(tester, 'C');
      expect(tester.getTopLeft(find.text('row 50')).dy, 0);
    });

    testWidgets('keeps the place of its rows by their keys', (tester) async {
      await _pump(tester, _contents(child: list()));
      await _go(tester, 'H300');
      await tester.pumpWidget(
        _contents(child: list(headings: const {300: RawContentsEntry('Z')})),
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('row 300')).dy, 0);
    });

    testWidgets('of Flutter says what to use', (tester) async {
      await _pump(
        tester,
        _contents(
          child: ListView(
            children: [
              for (final (name, height) in _five)
                Column(children: _section(name, height)),
            ],
          ),
        ),
      );
      expect(
        tester.takeException().toString(),
        allOf(contains('RawSliverList'), contains('"A"')),
      );
    });
  });

  group('the controller', () {
    testWidgets('opens the page at a heading', (tester) async {
      final contents = RawContentsController();
      await contents.show('C');
      addTearDown(contents.dispose);
      await _pump(tester, _contents(child: _page(_five), controller: contents));
      await tester.pump();
      expect(tester.getTopLeft(find.text('C')).dy, 16);
      await tester.pumpAndSettle();
      expect(contents.current?.id, 'C');
      expect(_marked(), 'C');
    });

    testWidgets('waits for a heading that is still to come', (tester) async {
      final contents = RawContentsController();
      addTearDown(contents.dispose);
      await _pump(
        tester,
        _contents(
          child: _page(const [('A', 900), ('B', 900)]),
          controller: contents,
        ),
      );
      await contents.show('C');
      await tester.pump();
      await tester.pumpWidget(
        _contents(child: _page(_five), controller: contents),
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('C')).dy, 16);
    });

    testWidgets('tells of each heading on the way', (tester) async {
      final contents = RawContentsController(), told = <String?>[];
      addTearDown(contents.dispose);
      await _pump(tester, _contents(child: _page(_five), controller: contents));
      contents.addListener(() => told.add(contents.current?.id));
      expect(contents.current?.id, 'A');
      _position(tester).jumpTo(790);
      await tester.pumpAndSettle();
      _position(tester).jumpTo(0);
      await tester.pumpAndSettle();
      expect(told, ['B', 'A']);
    });
  });

  group('keys and a screen reader', () {
    testWidgets('come to the list first', (tester) async {
      await _pump(tester, _contents(child: _page(_five)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final first = FocusManager.instance.primaryFocus!;
      expect(first.rect.left, 780);
      for (var i = 0; i < 5; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.pump();
      expect(find.text('in A focused'), findsOne);
    });

    testWidgets('take the focus along with Enter, a mouse does not', (
      tester,
    ) async {
      await _pump(tester, _contents(child: _page(_five)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('B')).dy, 16);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.text('in B focused'), findsOne);

      final before = FocusManager.instance.primaryFocus;
      await _go(tester, 'C');
      expect(FocusManager.instance.primaryFocus, before);
    });

    testWidgets('take the focus to a row of a long list', (tester) async {
      await _pump(
        tester,
        _contents(
          child: CustomScrollView(
            slivers: [
              RawSliverList.builder(
                headings: const {
                  0: RawContentsEntry('A'),
                  400: RawContentsEntry('B'),
                },
                itemCount: 900,
                itemBuilder: (context, index) => SizedBox(
                  height: 40,
                  child: index == 400
                      ? const Text('B')
                      : RawButton(
                          onPressed: () {},
                          builder: (context, states, _) => Text(
                            'row $index'
                            '${states.contains(WidgetState.focused) ? ' focused' : ''}',
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.text('row 401 focused'), findsOne);
    });

    testWidgets('hear links, the one that is read and headings', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, _contents(child: _page(_five)));
      final list = tester.getSemantics(find.bySemanticsLabel('On this page'));
      expect(list.role, SemanticsRole.navigation);
      expect(
        tester.getSemantics(find.text('>#A')),
        isSemantics(isLink: true, isSelected: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.text('#B')),
        isSemantics(isLink: true, isSelected: false, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.text('A')),
        isSemantics(isHeader: true, label: 'A'),
      );

      tester.semantics.tap(find.semantics.byLabel('#B'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('B')).dy, 16);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.text('in B focused'), findsOne);
      semantics.dispose();
    });
  });

  group('the menu above a page', () {
    Future<void> open(
      WidgetTester tester,
      double width, {
      TextDirection textDirection = TextDirection.ltr,
      double height = 600,
    }) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, height);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        harness(
          RawContents(
            key: UniqueKey(),
            maxPageWidth: 700,
            topBuilder: (context, contents) => RawContentsMenu(
              contents: contents,
              pagePadding: 16,
              gap: 6,
              buttonBuilder: (context, anchor, margin) => GestureDetector(
                key: const ValueKey('button'),
                onTap: anchor.toggle,
                child: Container(
                  height: 40,
                  color: const Color(0xFFFFFFFF),
                  padding: EdgeInsets.symmetric(horizontal: margin),
                  child: const SizedBox.expand(key: ValueKey('inside')),
                ),
              ),
              overlayBuilder: (context, info) => KeyedSubtree(
                key: const ValueKey('list'),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (final entry in contents.entries)
                        GestureDetector(
                          onTap: () => contents.show(entry),
                          child: SizedBox(height: 30, child: Text(entry.label)),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (var i = 0; i < 40; i++) ..._section('Part $i', 80),
                ],
              ),
            ),
          ),
          textDirection: textDirection,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('button')));
      await tester.pumpAndSettle();
    }

    testWidgets('has the edges of the text', (tester) async {
      for (final (width, textDirection, left, right) in const [
        (400.0, TextDirection.ltr, 16.0, 384.0),
        (400.0, TextDirection.rtl, 16.0, 384.0),
        // In the middle, as the page, and 360 wide.
        (800.0, TextDirection.ltr, 66.0, 426.0),
        (800.0, TextDirection.rtl, 374.0, 734.0),
      ]) {
        await open(tester, width, textDirection: textDirection);
        final button = tester.getRect(find.byKey(const ValueKey('button')));
        expect((button.left, button.right), (0, width));
        final inside = tester.getRect(find.byKey(const ValueKey('inside')));
        final margin = width == 400 ? 16 : 66;
        expect((inside.left, width - inside.right), (margin, margin));
        final list = tester.getRect(find.byKey(const ValueKey('list')));
        expect((list.left, list.right), (left, right), reason: '$width');
        expect(list.top, 46);
        expect(list.bottom, 592);
      }
    });

    testWidgets('has the edges of a page in less room', (tester) async {
      for (final textDirection in TextDirection.values) {
        for (final (beside, inside, button, text) in const [
          // A scaffold left the space: the button goes over it.
          (16.0, 0.0, 0.0, 16.0),
          // A page on another one, and one without any space of its own.
          (16.0, 16.0, 16.0, 32.0),
          (40.0, 0.0, 40.0, 40.0),
          // More space than usual, less, and none.
          (0.0, 30.0, 0.0, 16.0),
          (0.0, 10.0, 0.0, 10.0),
          (0.0, 0.0, 0.0, 16.0),
        ]) {
          tester.view
            ..devicePixelRatio = 1
            ..physicalSize = const Size(400, 600);
          addTearDown(tester.view.reset);
          final sideways = ScrollController(initialScrollOffset: 20);
          addTearDown(sideways.dispose);
          await tester.pumpWidget(
            harness(
              Padding(
                padding: EdgeInsets.symmetric(horizontal: beside),
                child: RawContents(
                  key: UniqueKey(),
                  topBuilder: (context, contents) => RawContentsMenu(
                    contents: contents,
                    pagePadding: 16,
                    buttonBuilder: (context, anchor, margin) => GestureDetector(
                      key: const ValueKey('button'),
                      onTap: anchor.toggle,
                      child: Container(
                        height: 40,
                        color: const Color(0xFFFFFFFF),
                        padding: EdgeInsets.symmetric(horizontal: margin),
                        child: const SizedBox.expand(key: ValueKey('inside')),
                      ),
                    ),
                    overlayBuilder: (context, info) =>
                        const SizedBox(key: ValueKey('list'), height: 90),
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: inside),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final title in ['A', 'B']) ...[
                          // A title may begin further in than the text.
                          Padding(
                            padding: const EdgeInsetsDirectional.only(start: 9),
                            child: RawContentsHeading(
                              label: title,
                              child: Text(title),
                            ),
                          ),
                          const Text('Text'),
                          const SizedBox(height: 500),
                        ],
                        // A row that scrolls sideways has begun before.
                        SingleChildScrollView(
                          controller: sideways,
                          scrollDirection: Axis.horizontal,
                          child: const SizedBox(
                            width: 900,
                            child: Text('Sideways'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              textDirection: textDirection,
            ),
          );
          await tester.pumpAndSettle();
          final reason = '$beside beside and $inside inside, $textDirection';
          Rect rectOf(String key) => tester.getRect(find.byKey(ValueKey(key)));
          expect(
            (rectOf('button').left, rectOf('button').right),
            (button, 400 - button),
            reason: reason,
          );
          expect(
            (rectOf('inside').left, rectOf('inside').right),
            (text, 400 - text),
            reason: reason,
          );
          await tester.tap(find.byKey(const ValueKey('button')));
          await tester.pumpAndSettle();
          expect(
            (rectOf('list').left, rectOf('list').right),
            (text, 400 - text),
            reason: reason,
          );
        }
      }
    });

    testWidgets('has room for the name of the section', (tester) async {
      // Each letter is 14 wide, so "On this page" is 168.
      for (final (width, name, words, section) in const [
        (400.0, 'Loans', 168.0, 70.0),
        (250.0, 'Loans', 168.0, 70.0),
        (400.0, 'Notifications from people', 168.0, 224.0),
        (100.0, 'Notifications from people', 46.0, 46.0),
      ]) {
        await tester.pumpWidget(
          harness(
            Align(
              child: SizedBox(
                width: width,
                child: DefaultTextStyle(
                  style: const TextStyle(fontSize: 14),
                  child: RawContents(
                    key: UniqueKey(),
                    topBuilder: (context, contents) =>
                        RawContentsTitle(contents: contents),
                    child: _page([(name, 900), ('B', 900)]),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        Rect rectOf(String text) => tester.getRect(
          find.descendant(
            of: find.byType(RawContentsTitle),
            matching: find.text(text),
          ),
        );
        final first = rectOf('On this page'), second = rectOf(name);
        expect(first.width, lessThanOrEqualTo(words), reason: '$width $name');
        expect(second.left, first.right + 8);
        expect(second.width, lessThanOrEqualTo(section));
        if (width > 100) expect(first.width, words);
        if (name == 'Loans') expect(second.width, section);
      }
    });

    testWidgets(
      'has its words in the middle by their capitals, in a font whose '
      'capitals are known',
      (tester) async {
        Future<List<double>> tops(List<RawTypeface> typefaces) async {
          await tester.pumpWidget(
            harness(
              RawTypefaceScope(
                typefaces: typefaces,
                child: DefaultTextStyle(
                  style: const TextStyle(fontSize: 20, fontFamily: 'Mine'),
                  child: RawContents(
                    key: UniqueKey(),
                    topBuilder: (context, contents) =>
                        RawContentsTitle(contents: contents),
                    child: _page([('Loans', 900), ('B', 900)]),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          return [
            for (final text in ['On this page', 'Loans'])
              tester
                  .getTopLeft(
                    find.descendant(
                      of: find.byType(RawContentsTitle),
                      matching: find.text(text),
                    ),
                  )
                  .dy,
          ];
        }

        // The line has 15 above its baseline and 5 below it: capitals of 6 have
        // their middle 2 below the middle of the line.
        final plain = await tops(const []);
        final centred = await tops(const [
          RawTypeface(family: 'Mine', capHeight: .3),
        ]);
        expect(centred, [for (final top in plain) closeTo(top - 2, .01)]);
      },
    );

    testWidgets('has no room, and does not break', (tester) async {
      await open(tester, 200, height: 60);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('a heading alone is only a heading', (tester) async {
    await tester.pumpWidget(
      harness(const RawContentsHeading(label: 'A', child: Text('A'))),
    );
    expect(
      find.descendant(
        of: find.byType(RawContentsHeading),
        matching: find.byType(Focus),
      ),
      findsNothing,
    );
    expect(find.text('A'), findsOne);
  });
}
