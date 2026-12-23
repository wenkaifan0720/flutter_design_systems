import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'solid.dart';

// The numbers are Apple's, measured on its context menu on the iOS 27.2 simulator, an iPhone 17 Pro Max.
void main() {
  late List<String> ran;
  setUp(() => ran = []);

  GlassMenuItem act(String label, {bool destructive = false, bool on = true}) =>
      GlassMenuItem(
        label: label,
        icon: const SizedBox.square(dimension: 18),
        destructive: destructive,
        onSelected: on ? () => ran.add(label) : null,
      );
  List<GlassMenuItem> four() => [
    act('Copy'),
    act('Share'),
    act('Favorite'),
    act('Delete', destructive: true),
  ];

  // 62 points over the page, 34 under it; an orange tile of [size] with its middle at [at].
  Future<void> show(
    WidgetTester t, {
    Offset at = const Offset(220, 420),
    Size size = const Size.square(180),
    List<GlassMenuItem>? entries,
    Widget? preview,
    TextDirection way = TextDirection.ltr,
    double text = 1,
    bool calm = false,
    Widget child = const ColoredBox(key: Key('tile'), color: Color(0xFFFF9F0A)),
  }) async {
    t.view
      ..physicalSize = const Size(440, 956)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => RawMotionScope(
          mode: calm ? RawMotionMode.reduced : RawMotionMode.full,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(top: 62, bottom: 34),
              textScaler: TextScaler.linear(text),
            ),
            child: Directionality(
              textDirection: way,
              child: GlassScope(child: child!),
            ),
          ),
        ),
        home: Stack(
          children: [
            Positioned(
              left: at.dx - size.width / 2,
              top: at.dy - size.height / 2,
              width: size.width,
              height: size.height,
              child: GlassContextMenu(
                items: entries ?? four(),
                preview: preview,
                semanticLabel: 'Photo',
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // A finger rests on the tile until it lifts (.78 s), and goes.
  Future<void> hold(WidgetTester t) async {
    final g = await t.startGesture(t.getCenter(find.byKey(const Key('tile'))));
    await t.pump(const Duration(milliseconds: 800));
    await g.up();
    await t.pumpAndSettle();
  }

  Finder liftedOne() => find.descendant(
    of: find.byType(CustomMultiChildLayout),
    matching: find.byKey(const Key('tile')),
  );
  Rect lifted(WidgetTester t) => t.getRect(liftedOne());
  Rect menu(WidgetTester t) => t.getRect(find.byType(Glass).first);
  Rect row(WidgetTester t, String label) => t.getRect(
    find.ancestor(of: find.text(label), matching: find.byType(GlassRow)).first,
  );

  testWidgets('a tap anywhere on the menu stays in it, between its rows too', (
    t,
  ) async {
    await show(t);
    await hold(t);
    expectSolid(t, find.byType(Glass).first);
  });

  group('lifted', () {
    testWidgets(
      'grows to 1.144 in its place, the menu 20 under it, 250 wide in the middle, rows 42 high from 10 in',
      (t) async {
        await show(t);
        await hold(t);
        expect(
          lifted(t),
          rectMoreOrLessEquals(
            const Rect.fromLTRB(117, 317, 323, 523),
            epsilon: .01,
          ),
        );
        // Apple's: menu 95..345, 543..731; rows 553, 595, 637, 679.
        expect(
          menu(t),
          rectMoreOrLessEquals(
            const Rect.fromLTRB(95, 543, 345, 731),
            epsilon: .01,
          ),
        );
        expect(row(t, 'Copy').top, moreOrLessEquals(553, epsilon: .01));
        expect(row(t, 'Share').top, moreOrLessEquals(595, epsilon: .01));
        expect(row(t, 'Delete').bottom, moreOrLessEquals(721, epsilon: .01));
        expect(row(t, 'Copy').height, moreOrLessEquals(42, epsilon: .01));
      },
    );

    testWidgets('grows a little under the finger before it opens', (t) async {
      await show(t);
      final g = await t.startGesture(
        t.getCenter(find.byKey(const Key('tile'))),
      );
      await t.pump();
      // Apple's: 181 at 183 ms, 185 at 316, 189 at 450, 193 at 650; nothing open yet.
      var at = 0;
      for (final (ms, side) in [
        (183, 181.0),
        (316, 185.0),
        (450, 189.0),
        (650, 193.5),
      ]) {
        await t.pump(Duration(milliseconds: ms - at));
        at = ms;
        expect(
          t.getRect(find.byKey(const Key('tile'))).width,
          moreOrLessEquals(side, epsilon: .8),
          reason: '$ms ms',
        );
      }
      expect(find.text('Copy'), findsNothing);
      await t.pump(const Duration(milliseconds: 150));
      await t.pump();
      expect(find.text('Copy'), findsOneWidget);
      await g.up();
      await t.pumpAndSettle();
      // Let go off the rows, the menu stays.
      expect(find.text('Copy'), findsOneWidget);
    });

    testWidgets(
      'grows back when the finger goes before it opens, and nothing opens',
      (t) async {
        await show(t);
        final g = await t.startGesture(
          t.getCenter(find.byKey(const Key('tile'))),
        );
        await t.pump(const Duration(milliseconds: 300));
        await g.up();
        await t.pumpAndSettle();
        expect(t.getRect(find.byKey(const Key('tile'))).width, 180);
        expect(find.text('Copy'), findsNothing);
      },
    );

    testWidgets(
      'going, shrinks all the way to its own size, a point short and back',
      (t) async {
        await show(t);
        await hold(t);
        await t.tapAt(const Offset(20, 900));
        var last = lifted(t).width;
        for (var ms = 16; ms <= 400; ms += 16) {
          await t.pump(const Duration(milliseconds: 16));
          final now = liftedOne().evaluate().isEmpty
              ? t.getRect(find.byKey(const Key('tile'))).width
              : lifted(t).width;
          // No jump from frame to frame, and at its own size (with the point short) by .2 s.
          expect((now - last).abs(), lessThan(6), reason: '$ms ms');
          if (ms >= 200) {
            expect(now, moreOrLessEquals(180, epsilon: 1.2), reason: '$ms ms');
          }
          last = now;
        }
        await t.pumpAndSettle();
        expect(t.getRect(find.byKey(const Key('tile'))).width, 180);
      },
    );

    testWidgets('stays put calm, under Reduce Motion', (t) async {
      await show(t, calm: true);
      final g = await t.startGesture(
        t.getCenter(find.byKey(const Key('tile'))),
      );
      await t.pump(const Duration(milliseconds: 400));
      expect(t.getRect(find.byKey(const Key('tile'))).width, 180);
      await g.up();
    });

    testWidgets('near the foot of the screen, the menu stands over it', (
      t,
    ) async {
      await show(t, at: const Offset(220, 800));
      await hold(t);
      // Apple's: the tile 696..902, rows from 498.
      expect(lifted(t).top, moreOrLessEquals(696, epsilon: .01));
      expect(row(t, 'Copy').top, moreOrLessEquals(498, epsilon: .01));
      expect(menu(t).bottom, moreOrLessEquals(676, epsilon: .01));
    });

    testWidgets('near the top, it comes down to 20 under the notch', (t) async {
      await show(t, at: const Offset(220, 150));
      await hold(t);
      expect(lifted(t).top, moreOrLessEquals(82, epsilon: .01));
      expect(row(t, 'Copy').top, moreOrLessEquals(318, epsilon: .01));
    });

    List<GlassMenuItem> long(int rows) => [
      for (var i = 0; i < rows - 1; i++) act('Row $i'),
      act('Delete', destructive: true),
    ];

    testWidgets('a long menu moves it up, and stops growing at 519.7', (
      t,
    ) async {
      await show(t, entries: long(12));
      await hold(t);
      // Apple 156..362, the menu 382..902 and rows to 896, its foot cut off.
      expect(lifted(t).top, moreOrLessEquals(156, epsilon: .4));
      expect(
        menu(t),
        rectMoreOrLessEquals(
          const Rect.fromLTRB(95, 382, 345, 902),
          epsilon: .4,
        ),
      );
      expect(row(t, 'Delete').bottom, moreOrLessEquals(896, epsilon: .4));
    });

    testWidgets(
      'ten rows fit whole, the tile moved up as far as they need (Apple: 236, 462..902)',
      (t) async {
        await show(t, entries: long(10));
        await hold(t);
        expect(lifted(t).top, moreOrLessEquals(236, epsilon: .4));
        expect(menu(t).top, moreOrLessEquals(462, epsilon: .4));
      },
    );

    testWidgets('twenty rows stop where twelve do, and scroll', (t) async {
      await show(t, entries: long(20));
      await hold(t);
      expect(menu(t).height, moreOrLessEquals(520, epsilon: .01));
      expect(find.text('Delete'), findsOneWidget);
      expect(t.getRect(find.text('Delete')).top, greaterThan(902));
    });

    testWidgets(
      'a long menu of a tile low on the screen stands over it, the tile moved down (Apple: 82..602, 622)',
      (t) async {
        await show(t, at: const Offset(220, 650), entries: long(12));
        await hold(t);
        expect(menu(t).top, moreOrLessEquals(82, epsilon: .4));
        expect(lifted(t).top, moreOrLessEquals(622, epsilon: .4));
      },
    );

    testWidgets(
      'a long menu of a tile high on the screen leaves it where it is (Apple: 147, menu to 893)',
      (t) async {
        await show(t, at: const Offset(220, 250), entries: long(12));
        await hold(t);
        expect(lifted(t).top, moreOrLessEquals(147, epsilon: .4));
        expect(menu(t).bottom, moreOrLessEquals(892.7, epsilon: .4));
      },
    );

    testWidgets('beside the middle, the menu stands under its trailing side', (
      t,
    ) async {
      await show(t, at: const Offset(300, 420), size: const Size(133, 38));
      await hold(t);
      expect(menu(t).right, moreOrLessEquals(lifted(t).right, epsilon: .01));
    });

    testWidgets('lifts a preview of its own at its size, in its middle', (
      t,
    ) async {
      await show(
        t,
        at: const Offset(220, 600),
        size: const Size.square(100),
        entries: [act('Open'), act('Share'), act('Delete', destructive: true)],
        preview: const SizedBox(
          key: Key('preview'),
          width: 320,
          height: 220,
          child: ColoredBox(color: Color(0xFF34C759)),
        ),
      );
      await hold(t);
      expect(
        t.getRect(find.byKey(const Key('preview'))),
        rectMoreOrLessEquals(
          const Rect.fromLTRB(60, 490, 380, 710),
          epsilon: .01,
        ),
      );
      expect(row(t, 'Open').top, moreOrLessEquals(740, epsilon: .01));
    });

    testWidgets('sets groups 21 apart', (t) async {
      await show(
        t,
        entries: [
          act('Copy'),
          act('Share'),
          const GlassMenuItem.divider(),
          act('Favorite'),
          act('Hide'),
          const GlassMenuItem.divider(),
          act('Delete'),
        ],
      );
      await hold(t);
      expect(row(t, 'Favorite').top, moreOrLessEquals(658, epsilon: .01));
      expect(row(t, 'Delete').top, moreOrLessEquals(763, epsilon: .01));
    });

    testWidgets(
      'at the largest sizes it is as wide as the screen allows, without icons, rows 80 high',
      (t) async {
        await show(t, text: 33 / 17);
        await hold(t);
        expect(menu(t).left, moreOrLessEquals(20, epsilon: .01));
        expect(menu(t).width, moreOrLessEquals(400, epsilon: .01));
        expect(row(t, 'Copy').top, moreOrLessEquals(553, epsilon: .01));
        expect(row(t, 'Copy').height, moreOrLessEquals(80, epsilon: .5));
        expect(
          find.byWidgetPredicate(
            (w) => w is SizedBox && w.width == 18 && w.height == 18,
          ),
          findsNothing,
        );
      },
    );
  });

  group('choosing', () {
    testWidgets(
      'the finger that opened it goes on into the rows and chooses by letting go',
      (t) async {
        await show(t);
        final g = await t.startGesture(
          t.getCenter(find.byKey(const Key('tile'))),
        );
        await t.pump(const Duration(milliseconds: 800));
        await t.pumpAndSettle();
        await g.moveTo(row(t, 'Share').center);
        await t.pump();
        await g.up();
        await t.pumpAndSettle();
        expect(ran, ['Share']);
        expect(find.text('Share'), findsNothing);
      },
    );

    testWidgets(
      'going on into the rows of a menu that scrolls, it chooses nothing and leaves the menu open',
      (t) async {
        await show(t, entries: [for (var i = 0; i < 20; i++) act('Row $i')]);
        final g = await t.startGesture(
          t.getCenter(find.byKey(const Key('tile'))),
        );
        await t.pump(const Duration(milliseconds: 800));
        await t.pumpAndSettle();
        await g.moveTo(row(t, 'Row 3').center);
        await t.pump();
        await g.up();
        await t.pumpAndSettle();
        expect(ran, isEmpty);
        await t.tap(find.text('Row 3'));
        await t.pumpAndSettle();
        expect(ran, ['Row 3']);
      },
    );

    testWidgets(
      'a tap on a row chooses it and puts the menu away, the tile back in its place',
      (t) async {
        await show(t);
        await hold(t);
        await t.tap(find.text('Favorite'));
        await t.pumpAndSettle();
        expect(ran, ['Favorite']);
        expect(find.byKey(const Key('tile')), findsOneWidget);
        final shown = t.widget<Opacity>(
          find
              .ancestor(
                of: find.byKey(const Key('tile')),
                matching: find.byType(Opacity),
              )
              .first,
        );
        expect(shown.opacity, 1);
      },
    );

    testWidgets(
      'letting go where it opened chooses nothing, though a row has come under the finger',
      (t) async {
        await show(
          t,
          entries: [
            for (var i = 0; i < 11; i++) act('Row $i'),
            act('Delete', destructive: true),
          ],
        );
        await hold(t);
        expect(row(t, 'Row 0').contains(const Offset(220, 420)), isTrue);
        expect(ran, isEmpty);
        expect(find.text('Row 0'), findsOneWidget);
      },
    );

    testWidgets('a grey row does nothing', (t) async {
      await show(t, entries: [act('Copy', on: false), act('Share')]);
      await hold(t);
      await t.tap(find.text('Copy'));
      await t.pumpAndSettle();
      expect(ran, isEmpty);
      expect(find.text('Copy'), findsOneWidget);
    });

    testWidgets('a tap beside it puts it away, and so does Escape', (t) async {
      await show(t);
      await hold(t);
      await t.tapAt(const Offset(30, 900));
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsNothing);
      await hold(t);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsNothing);
      expect(ran, isEmpty);
    });

    testWidgets('hides the tile while it is lifted', (t) async {
      await show(t);
      await hold(t);
      final anchor = find
          .byWidgetPredicate(
            (w) => w is ColoredBox && w.key == const Key('tile'),
          )
          .evaluate()
          .firstWhere(
            (e) => find
                .descendant(
                  of: find.byType(CustomMultiChildLayout),
                  matching: find.byKey(const Key('tile')),
                )
                .evaluate()
                .every((l) => l != e),
          );
      final hidden = t.widget<Opacity>(
        find
            .ancestor(
              of: find.byElementPredicate((e) => e == anchor),
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(hidden.opacity, 0);
    });
  });

  group('submenu', () {
    List<GlassMenuItem> moving() => [
      act('Copy'),
      act('Share'),
      GlassMenuItem.submenu(
        label: 'Move to',
        icon: const SizedBox.square(dimension: 18),
        items: [act('Holidays'), act('Family'), act('Work')],
      ),
      act('Delete', destructive: true),
    ];

    testWidgets('lays its rows over the menu, its heading 4.8 over the row', (
      t,
    ) async {
      await show(t, entries: moving());
      await hold(t);
      await t.tap(find.text('Move to'));
      await t.pumpAndSettle();
      // Apple's: the heading 632.2, the line 21 under it, Holidays from 694.2 (ours 695.2).
      expect(row(t, 'Move to').top, moreOrLessEquals(637, epsilon: .01));
      final heading = t.getRect(
        find
            .ancestor(
              of: find.text('Move to').last,
              matching: find.byType(GlassRow),
            )
            .first,
      );
      expect(heading.top, moreOrLessEquals(632.2, epsilon: .01));
      expect(row(t, 'Holidays').top, moreOrLessEquals(695.2, epsilon: .01));
      await t.tap(find.text('Family'));
      await t.pumpAndSettle();
      expect(ran, ['Family']);
    });

    testWidgets('its heading takes it back', (t) async {
      await show(t, entries: moving());
      await hold(t);
      await t.tap(find.text('Move to'));
      await t.pumpAndSettle();
      await t.tap(find.text('Move to').last);
      await t.pumpAndSettle();
      expect(find.text('Holidays'), findsNothing);
      expect(find.text('Copy'), findsOneWidget);
    });
  });

  group('without a finger', () {
    testWidgets(
      'a right click shows the menu alone at the pointer, the page as it is',
      (t) async {
        await show(t);
        final g = await t.startGesture(
          const Offset(150, 400),
          kind: PointerDeviceKind.mouse,
          buttons: kSecondaryButton,
        );
        await g.up();
        await t.pumpAndSettle();
        expect(menu(t).topLeft, const Offset(150, 400));
        expect(find.byKey(const Key('tile')), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is ColoredBox &&
                w.color.a > 0 &&
                w.color.r == 0 &&
                w.color.g == 0,
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'a blank part of what is held opens it too, by a hold and by a right click',
      (t) async {
        await show(
          t,
          child: const Center(
            child: SizedBox.square(
              dimension: 20,
              child: ColoredBox(key: Key('tile'), color: Color(0xFFFF9F0A)),
            ),
          ),
        );
        const blank = Offset(150, 350);
        final held = await t.startGesture(blank);
        await t.pump(const Duration(milliseconds: 800));
        await held.up();
        await t.pumpAndSettle();
        expect(find.text('Copy'), findsOneWidget);
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(find.text('Copy'), findsNothing);
        final right = await t.startGesture(
          blank,
          kind: PointerDeviceKind.mouse,
          buttons: kSecondaryButton,
        );
        await right.up();
        await t.pumpAndSettle();
        expect(menu(t).topLeft, blank);
      },
    );

    testWidgets("a screen reader's Show menu lifts it", (t) async {
      final h = t.ensureSemantics();
      await show(t);
      expect(
        find.semantics.byAction(SemanticsAction.customAction),
        findsAtLeast(1),
      );
      t.semantics.longPress(
        find.semantics.byAction(SemanticsAction.longPress).first,
      );
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
      h.dispose();
    });

    testWidgets('Shift+F10 lifts it from inside', (t) async {
      t.view
        ..physicalSize = const Size(440, 956)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF0088FF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          builder: (context, child) => GlassScope(child: child!),
          home: Center(
            child: GlassContextMenu(
              items: four(),
              child: const Focus(
                debugLabel: 'tile',
                child: SizedBox.square(dimension: 100),
              ),
            ),
          ),
        ),
      );
      Focus.of(t.element(find.byType(SizedBox).last)).requestFocus();
      await t.pump();
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'tile');
      await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.f10);
      await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
      // The keys are on the first row, not on the lifted picture of what was held, and go back to it when the menu goes.
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<GlassRow>(),
        isNotNull,
      );
      expect(
        find.ancestor(of: find.text('Copy'), matching: find.byType(GlassRow)),
        findsOneWidget,
      );
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsNothing);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'tile');
    });

    testWidgets(
      'a screen reader hears what is held in its own words, with a long press and Show menu that lift it',
      (t) async {
        final semantics = t.ensureSemantics();
        t.view
          ..physicalSize = const Size(440, 956)
          ..devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF0088FF),
            pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (context, _, _) => builder(context),
            ),
            builder: (context, child) => GlassScope(child: child!),
            home: Center(
              child: GlassContextMenu(
                items: four(),
                child: const SizedBox(
                  width: 160,
                  height: 100,
                  child: Text('Harbour at dusk'),
                ),
              ),
            ),
          ),
        );
        final held = t.getSemantics(find.text('Harbour at dusk'));
        expect(
          held,
          isSemantics(label: 'Harbour at dusk', hasLongPressAction: true),
        );
        expect([
          for (final id
              in held.getSemanticsData().customSemanticsActionIds ?? <int>[])
            CustomSemanticsAction.getAction(id)?.label,
        ], contains('Show menu'));
        // No other node carries the actions without the words.
        final owner = t.binding.renderViews.first.owner!.semanticsOwner!;
        var bare = 0;
        void walk(SemanticsNode n) {
          final d = n.getSemanticsData();
          if (!n.isMergedIntoParent &&
              d.label.isEmpty &&
              (d.hasAction(SemanticsAction.longPress) ||
                  d.hasAction(SemanticsAction.customAction))) {
            bare++;
          }
          n.visitChildren((c) {
            walk(c);
            return true;
          });
        }

        walk(owner.rootSemanticsNode!);
        expect(bare, 0);
        owner.performAction(held.id, SemanticsAction.longPress);
        await t.pumpAndSettle();
        expect(find.text('Copy'), findsOneWidget);
        semantics.dispose();
      },
    );
  });
}
