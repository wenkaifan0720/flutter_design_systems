import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A card on a board with a menu of its own: held, it opens the menu, and as the finger goes on it goes along, as a row of a list does.
void main() {
  late Map<String, List<String>> lists;
  late List<String> told;
  late StateSetter again;
  setUp(() {
    lists = {
      'To do': ['Paper', 'Ink'],
      'Doing': ['Type'],
      'Done': [],
    };
    told = [];
  });

  Future<void> pump(
    WidgetTester t, {
    bool menu = true,
    Size size = const Size(834, 1194),
    bool nested = false,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final page = Padding(
      padding: const EdgeInsets.all(40),
      child: StatefulBuilder(
        builder: (context, setState) {
          again = setState;
          return GlassBoard<String>(
            columns: [
              for (final MapEntry(:key, :value) in lists.entries)
                RawBoardColumn(id: key, label: key, items: [...value]),
            ],
            labelOf: (item) => item,
            itemBuilder: (context, item) =>
                SizedBox(height: 60, child: Text(item)),
            onActivate: (item) => told.add('open $item'),
            onMove: (move) => setState(() {
              lists[move.from.column]!.removeAt(move.from.index);
              lists[move.to.column]!.insert(move.to.index, move.item);
            }),
            menuOf: menu
                ? (item) => [
                    if (item != 'Type') ...[
                      GlassMenuItem(
                        label: 'Rename',
                        onPressed: () => told.add('rename $item'),
                      ),
                      GlassMenuItem.submenu(
                        label: 'Label',
                        items: [
                          GlassMenuItem(
                            label: 'Red',
                            onPressed: () => told.add('red $item'),
                          ),
                        ],
                      ),
                      const GlassMenuItem.divider(),
                      const GlassMenuItem(label: 'Send', onPressed: null),
                      GlassMenuItem(
                        label: 'Delete',
                        onPressed: () => setState(() {
                          for (final list in lists.values) {
                            list.remove(item);
                          }
                        }),
                      ),
                    ],
                  ]
                : null,
          );
        },
      ),
    );
    await t.pumpWidget(
      GlassApp(
        home: nested
            ? Navigator(
                onGenerateRoute: (_) =>
                    PageRouteBuilder(pageBuilder: (_, _, _) => page),
              )
            : page,
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> wait(WidgetTester t, int ms) async {
    for (var i = 0; i < ms ~/ 50; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> go(WidgetTester t, TestGesture finger, Offset way) async {
    for (var i = 0; i < 20; i++) {
      await finger.moveBy(way / 20);
      await t.pump(const Duration(milliseconds: 16));
    }
  }

  // What was painted last lies on top: words, and what is left of a menu whose card has gone to another column.
  List<String> drawn(WidgetTester t) {
    final order = <String>[];
    void visit(RenderObject o) {
      if (o is RenderParagraph) order.add(o.text.toPlainText());
      if (o is RenderCustomPaint && '${o.painter}'.contains('Afterimage')) {
        order.add('left');
      }
      o.visitChildren(visit);
    }

    t.binding.renderViews.first.visitChildren(visit);
    return order;
  }

  Offset at(WidgetTester t, String words) => t.getCenter(find.text(words));

  for (final size in const [Size(834, 1194), Size(402, 874)]) {
    testWidgets('a held card opens its menu, ${size.width}', (t) async {
      await pump(t, size: size);
      final finger = await t.startGesture(at(t, 'Paper'));
      await wait(t, 1000);
      expect(find.text('Rename'), findsOneWidget);
      await finger.up();
      await wait(t, 500);
      expect(lists['To do'], ['Paper', 'Ink']);
      await t.tap(find.text('Rename'));
      await t.pumpAndSettle();
      expect(told, ['rename Paper']);
    });
  }

  testWidgets('as the finger goes on the menu closes, and the card goes to '
      'another column', (t) async {
    await pump(t);
    final way = at(t, 'Type') - at(t, 'Paper');
    final finger = await t.startGesture(at(t, 'Paper'));
    await wait(t, 1000);
    // Slowly: the menu is gone before the card is in the next column.
    await go(t, finger, const Offset(30, 0));
    await wait(t, 700);
    expect(find.text('Rename'), findsNothing);
    await go(t, finger, way - const Offset(30, 0));
    await wait(t, 300);
    expect(lists['Doing'], ['Type']);
    await finger.up();
    await t.pumpAndSettle();
    expect(lists['To do'], ['Ink']);
    expect(lists['Doing'], contains('Paper'));
    expect(find.text('Paper'), findsOneWidget);
    expect(told, isEmpty);
    // And again, from where it is now.
    final again = await t.startGesture(at(t, 'Paper'));
    await wait(t, 1000);
    expect(find.text('Rename'), findsOneWidget);
    await go(t, again, way * -1);
    await again.up();
    await t.pumpAndSettle();
    expect(lists['To do'], contains('Paper'));
  });

  testWidgets('the card is over the menu that closes, not under its dim', (
    t,
  ) async {
    await pump(t, nested: true);
    final finger = await t.startGesture(at(t, 'Paper'));
    await wait(t, 1000);
    for (var i = 0; i < 5; i++) {
      await finger.moveBy(const Offset(8, 0));
      await t.pump(const Duration(milliseconds: 16));
    }
    final order = drawn(t);
    expect(order, contains('Rename'));
    expect(order.lastIndexOf('Paper'), greaterThan(order.indexOf('Rename')));
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets('quickly too, while the menu still closes', (t) async {
    await pump(t);
    final finger = await t.startGesture(at(t, 'Paper'));
    await wait(t, 1000);
    final way = at(t, 'Type') - t.getCenter(find.text('Paper').first);
    for (var i = 0; i < 4; i++) {
      await finger.moveBy(way / 4);
      await t.pump(const Duration(milliseconds: 16));
    }
    // The rest of its menu fades under the card.
    final order = drawn(t);
    expect(order, contains('left'));
    expect(order.lastIndexOf('Paper'), greaterThan(order.lastIndexOf('left')));
    await wait(t, 300);
    expect(drawn(t), isNot(contains('left')));
    await finger.up();
    await t.pumpAndSettle();
    expect(lists['Doing'], contains('Paper'));
    expect(find.text('Paper'), findsOneWidget);
    expect(find.text('Rename'), findsNothing);
  });

  testWidgets('a quick finger scrolls, a tap opens the card', (t) async {
    await pump(t);
    await t.tap(find.text('Paper'));
    await t.pumpAndSettle();
    expect(told, ['open Paper']);
    final finger = await t.startGesture(at(t, 'Paper'));
    await go(t, finger, const Offset(0, 120));
    await finger.up();
    await t.pumpAndSettle();
    expect(lists['To do'], ['Paper', 'Ink']);
  });

  testWidgets('a card without rows is picked up by a hold', (t) async {
    await pump(t);
    final way = at(t, 'Ink') - at(t, 'Type');
    final finger = await t.startGesture(at(t, 'Type'));
    await wait(t, 700);
    await go(t, finger, way);
    await finger.up();
    await t.pumpAndSettle();
    expect(lists['To do'], contains('Type'));
  });

  testWidgets(
    'a mouse drags a card at once, and a right click opens the menu',
    (t) async {
      await pump(t);
      final way = at(t, 'Type') - at(t, 'Paper');
      final mouse = await t.startGesture(
        at(t, 'Paper'),
        kind: PointerDeviceKind.mouse,
      );
      await go(t, mouse, way);
      await mouse.up();
      await t.pumpAndSettle();
      expect(lists['Doing'], contains('Paper'));
      await t.tap(
        find.text('Ink'),
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      await t.pumpAndSettle();
      expect(find.text('Rename'), findsOneWidget);
    },
  );

  testWidgets('Shift+F10 opens the menu of the card with the keyboard', (
    t,
  ) async {
    await pump(t);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.f10);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await t.pumpAndSettle();
    expect(find.text('Rename'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(told, ['rename Paper']);
  });

  testWidgets(
    'a screen reader hears the card as one, with the rows of its menu '
    'and the moves',
    (t) async {
      final semantics = t.ensureSemantics();
      await pump(t);
      final node = t.getSemantics(find.text('Paper'));
      expect(node.label, 'Paper');
      final actions = {
        for (final id in node.getSemanticsData().customSemanticsActionIds!)
          CustomSemanticsAction.getAction(id)!.label: id,
      };
      expect(actions.keys, [
        'Move to Doing',
        'Move to Done',
        'Rename',
        'Label, Red',
        'Delete',
      ]);
      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        actions['Label, Red'],
      );
      expect(told, ['red Paper']);
      semantics.dispose();
    },
  );

  // What the card and its menu had over the page goes with them.
  for (final (way, close) in [
    ('chosen in its menu', (WidgetTester t) => t.tap(find.text('Delete'))),
    (
      'as it goes home from a menu closed by a press',
      (WidgetTester t) async {
        await t.tapAt(const Offset(800, 1100));
        await t.pump(const Duration(milliseconds: 80));
        again(() => lists['To do']!.remove('Paper'));
      },
    ),
    (
      'as it goes home after the window changed',
      (WidgetTester t) async {
        t.view.physicalSize = const Size(834, 1100);
        await t.pump(const Duration(milliseconds: 80));
        again(() => lists['To do']!.remove('Paper'));
      },
    ),
  ]) {
    testWidgets('a card deleted, $way, leaves nothing', (t) async {
      await pump(t);
      final finger = await t.startGesture(at(t, 'Paper'));
      await wait(t, 1000);
      await finger.up();
      await wait(t, 500);
      expect(find.text('Rename'), findsOneWidget);
      await close(t);
      await t.pumpAndSettle();
      expect(lists['To do'], ['Ink']);
      expect(drawn(t), isNot(contains('Paper')));
      expect(drawn(t), isNot(contains('left')));
      expect(drawn(t), isNot(contains('Rename')));
      // The page is as it was: the next card opens its menu.
      final next = await t.startGesture(at(t, 'Ink'));
      await wait(t, 1000);
      await next.up();
      await wait(t, 500);
      expect(find.text('Rename'), findsOneWidget);
    });
  }

  testWidgets('without menuOf a hold picks it up, as before', (t) async {
    await pump(t, menu: false);
    final way = at(t, 'Type') - at(t, 'Paper');
    final finger = await t.startGesture(at(t, 'Paper'));
    await wait(t, 300);
    await go(t, finger, way);
    await finger.up();
    await t.pumpAndSettle();
    expect(lists['Doing'], contains('Paper'));
  });
}
