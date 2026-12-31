// Tab goes through a scroll view to its end before it goes on: to the footer
// under a long form or over its end, and to the second of two lists. A bar over
// the start of a page comes before it. Shift+Tab goes the same way back.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  late Map<String, FocusNode> nodes;

  setUp(() => nodes = {});
  tearDown(() {
    for (final node in nodes.values) {
      node.dispose();
    }
  });

  Widget stop(String name, {double height = 60, double width = 100}) => Focus(
    focusNode: nodes[name] ??= FocusNode(debugLabel: name),
    child: SizedBox(width: width, height: height, child: Text(name)),
  );

  List<Widget> lines(String name, [int count = 14]) => [
    for (var i = 0; i < count; i++) ...[
      stop('$name$i'),
      SizedBox(height: i == 5 ? 900 : 20),
    ],
  ];

  List<String> names(String name, [int count = 14]) => [
    for (var i = 0; i < count; i++) '$name$i',
  ];

  Future<void> show(
    WidgetTester tester,
    Widget page, {
    TextDirection direction = TextDirection.ltr,
  }) => tester.pumpWidget(
    harness(
      Directionality(
        textDirection: direction,
        child: FocusTraversalGroup(
          policy: RawReadingOrderTraversalPolicy(),
          child: SizedBox(width: 400, height: 500, child: page),
        ),
      ),
    ),
  );

  Future<void> expectWay(WidgetTester tester, List<String> way) async {
    String? here() => nodes.entries
        .where((entry) => entry.value.hasPrimaryFocus)
        .firstOrNull
        ?.key;
    nodes[way.first]!.requestFocus();
    await tester.pumpAndSettle();
    final gone = [here()];
    for (var i = 1; i < way.length; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      gone.add(here());
    }
    expect(gone, way);
    final back = [here()];
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    for (var i = 1; i < way.length; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      back.add(here());
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(back, way.reversed);
    expect(tester.takeException(), isNull);
  }

  testWidgets('a bar, a long page and a footer below each other', (
    tester,
  ) async {
    await show(
      tester,
      Column(
        children: [
          stop('bar'),
          Expanded(
            child: SingleChildScrollView(child: Column(children: lines('a'))),
          ),
          Row(children: [stop('cancel'), stop('save')]),
        ],
      ),
    );
    await expectWay(tester, ['bar', ...names('a'), 'cancel', 'save']);
  });

  for (final direction in TextDirection.values) {
    testWidgets('a bar and a footer over the page (${direction.name})', (
      tester,
    ) async {
      await show(
        tester,
        direction: direction,
        Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 80),
                child: Column(children: lines('a')),
              ),
            ),
            PositionedDirectional(top: 0, start: 0, child: stop('back')),
            PositionedDirectional(top: 0, end: 0, child: stop('more')),
            PositionedDirectional(bottom: 0, end: 0, child: stop('save')),
          ],
        ),
      );
      await expectWay(tester, ['back', 'more', ...names('a'), 'save']);
    });
  }

  testWidgets('two lists beside each other, with a button over the second', (
    tester,
  ) async {
    await show(
      tester,
      Row(
        children: [
          Expanded(
            child: SingleChildScrollView(child: Column(children: lines('a'))),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: SingleChildScrollView(
                    child: Column(children: lines('b')),
                  ),
                ),
                Positioned(right: 0, bottom: 0, child: stop('add')),
              ],
            ),
          ),
        ],
      ),
    );
    await expectWay(tester, [...names('a'), ...names('b'), 'add']);
  });

  testWidgets('a row that scrolls sideways, in a page that scrolls', (
    tester,
  ) async {
    await show(
      tester,
      Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  stop('title'),
                  SizedBox(
                    height: 100,
                    child: Stack(
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final name in names('c', 8))
                                stop(name, height: 100, width: 150),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 0,
                          top: 20,
                          child: stop('previous', width: 40),
                        ),
                        Positioned(
                          right: 0,
                          top: 20,
                          child: stop('next', width: 40),
                        ),
                      ],
                    ),
                  ),
                  ...lines('a'),
                ],
              ),
            ),
          ),
          stop('footer'),
        ],
      ),
    );
    await expectWay(tester, [
      'title',
      'previous',
      ...names('c', 8),
      'next',
      ...names('a'),
      'footer',
    ]);
  });

  testWidgets('a bar and a footer over a page that is a group of its own', (
    tester,
  ) async {
    await show(
      tester,
      Stack(
        children: [
          Positioned.fill(
            child: FocusTraversalGroup(
              policy: RawReadingOrderTraversalPolicy(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 80),
                child: Column(children: lines('a')),
              ),
            ),
          ),
          Positioned(top: 0, right: 0, child: stop('more')),
          Positioned(bottom: 0, left: 0, child: stop('save')),
        ],
      ),
    );
    await expectWay(tester, ['more', ...names('a'), 'save']);
  });

  testWidgets('a long list and a button below it in a popover', (tester) async {
    await show(
      tester,
      RawPopover(
        anchorBuilder: (context, anchor) =>
            GestureDetector(onTap: anchor.toggle, child: const Text('Filter')),
        overlayBuilder: (context, info) => SizedBox(
          width: 200,
          height: 300,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(children: lines('a')),
                ),
              ),
              stop('done', height: 40),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await expectWay(tester, [...names('a'), 'done']);
  });

  testWidgets('without a scroll view it is the reading order', (tester) async {
    await show(
      tester,
      Column(
        children: [
          Row(children: [stop('a'), stop('b')]),
          Row(children: [stop('c'), stop('d')]),
        ],
      ),
    );
    await expectWay(tester, ['a', 'b', 'c', 'd']);
  });

  testWidgets('a group of its own in the page keeps its place and its order', (
    tester,
  ) async {
    await show(
      tester,
      Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ...lines('a', 7),
                  FocusTraversalGroup(
                    policy: WidgetOrderTraversalPolicy(),
                    child: Column(
                      verticalDirection: VerticalDirection.up,
                      children: [stop('one'), stop('two')],
                    ),
                  ),
                  stop('last'),
                ],
              ),
            ),
          ),
          stop('footer'),
        ],
      ),
    );
    await expectWay(tester, [...names('a', 7), 'one', 'two', 'last', 'footer']);
  });
}
