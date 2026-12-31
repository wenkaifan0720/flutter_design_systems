import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawButton;

import 'scene.dart';
import 'solid.dart';

// What a menu does for keys, pointers and screen readers; rows_test and unfold_test look at its motion.
void main() {
  SceneBinding.instance;
  late List<String> chosen;
  setUp(() => chosen = []);
  final button = find.byKey(const Key('button'));

  Widget menu({
    List<String> names = const ['Copy', 'Share', 'Delete'],
    String? off,
    GlassKind kind = GlassKind.regular,
    List<String>? live,
  }) => Overlay.wrap(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Align(
        alignment: AlignmentDirectional.topEnd,
        child: GlassMenu(
          semanticLabel: 'Options',
          kind: kind,
          items: [
            for (final name in live ?? names)
              GlassMenuItem(
                label: name,
                icon: const SizedBox.square(
                  dimension: 18,
                  child: ColoredBox(color: Color(0xFF606060)),
                ),
                isDestructiveAction: name == 'Delete',
                onPressed: name == off ? null : () => chosen.add(name),
              ),
          ],
          child: const SizedBox.square(key: Key('button'), dimension: 48),
        ),
      ),
    ),
  );
  Rect row(WidgetTester t, String name) => t.getRect(
    find.ancestor(of: find.text(name), matching: find.byType(GlassRow)),
  );
  bool focusedOn(WidgetTester t, String name) {
    final node = FocusManager.instance.primaryFocus;
    return node?.context != null &&
        find
            .descendant(
              of: find.ancestor(
                of: find.text(name),
                matching: find.byType(GlassRow),
              ),
              matching: find.byWidget(node!.context!.widget),
            )
            .evaluate()
            .isNotEmpty;
  }

  bool onButton() {
    final node = FocusManager.instance.primaryFocus;
    return node?.debugLabel == 'GlassUnfold';
  }

  testWidgets(
    'a tap anywhere on it stays in it, between its rows too, as on iPhone',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(menu()));
      await t.tap(button);
      await t.pumpAndSettle();
      expectSolid(
        t,
        find
            .ancestor(
              of: find.text('Copy'),
              matching: find.byWidgetPredicate(
                (w) => w.runtimeType.toString() == 'GlassPane',
              ),
            )
            .first,
      );
    },
  );

  testWidgets(
    'the keys open it on its first row, go through the rows, choose, and give the focus back',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(menu(off: 'Share')));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(onButton(), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 17));
      }
      await t.pumpAndSettle();
      expect(focusedOn(t, 'Copy'), isTrue);
      final seen = await see(t), copy = row(t, 'Copy'), share = row(t, 'Share');
      expect(
        seen.at(copy.centerLeft + const Offset(3, 0)),
        lessThan(seen.at(share.centerLeft + const Offset(3, 0)) - 8),
        reason: 'the first row is marked',
      );
      // Share is off: the arrows pass over it.
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(focusedOn(t, 'Delete'), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(focusedOn(t, 'Copy'), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.end);
      expect(focusedOn(t, 'Delete'), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.home);
      expect(focusedOn(t, 'Copy'), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      expect(focusedOn(t, 'Delete'), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      expect(onButton(), isTrue);
      await t.pumpAndSettle();
      expect(chosen, ['Delete']);
      expect(find.text('Copy'), findsNothing);
    },
  );

  testWidgets('Escape closes it and gives the focus back to the button', (
    t,
  ) async {
    await t.pumpWidget(stage(menu()));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.text('Copy'), findsNothing);
    expect(onButton(), isTrue);
    expect(chosen, isEmpty);
  });

  testWidgets('a tap opens it with no row lit; the arrows start from there', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(stage(menu(), color: const Color(0xFFD0D0D0)));
    await t.tap(button);
    await t.pumpAndSettle();
    final copy = row(t, 'Copy'),
        lit = (await see(t)).at(copy.centerLeft + const Offset(3, 0));
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pumpAndSettle();
    expect(focusedOn(t, 'Copy'), isTrue);
    expect(
      (await see(t)).at(copy.centerLeft + const Offset(3, 0)),
      lessThan(lit - 8),
      reason: 'the keyboard marks the row',
    );
    await t.tap(find.text('Share'));
    await t.pumpAndSettle();
    expect(chosen, ['Share']);
  });

  testWidgets(
    'a screen reader hears a menu with its name, its rows as items, and nothing of the page behind',
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(stage(menu()));
      final closed = t
          .getSemantics(find.bySemanticsLabel('Options'))
          .getSemanticsData();
      expect(
        (closed.flagsCollection.isButton, closed.flagsCollection.isExpanded),
        (true, Tristate.isFalse),
      );
      // Its own node, as large as the button.
      expect(closed.rect.size, const Size(48, 48));
      await t.tap(button);
      await t.pumpAndSettle();
      // The button lies behind with the page: only the menu has the name now.
      expect(
        [
          for (final node in find.semantics.byLabel('Options').evaluate())
            node.getSemanticsData().role,
        ],
        [SemanticsRole.menu],
      );
      for (final name in ['Copy', 'Share', 'Delete']) {
        expect(
          t.getSemantics(find.bySemanticsLabel(name)).getSemanticsData().role,
          SemanticsRole.menuItem,
          reason: name,
        );
      }
      t.semantics.tap(find.semantics.byLabel('Share'));
      await t.pumpAndSettle();
      expect(chosen, ['Share']);
      heard.dispose();
    },
  );

  testWidgets('what it offers stays as it was while it closes', (t) async {
    var names = ['Dark', 'Clear'];
    await t.pumpWidget(stage(menu(live: names)));
    await t.tap(button);
    await t.pumpAndSettle();
    await t.tap(find.text('Dark'));
    // The choice gives the app other rows.
    names = ['Light', 'Clear'];
    await t.pumpWidget(stage(menu(live: names)));
    await t.pump(const Duration(milliseconds: 50));
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Light'), findsNothing);
    await t.pumpAndSettle();
    await t.tap(button);
    await t.pumpAndSettle();
    expect(find.text('Light'), findsOneWidget);
  });

  testWidgets('a row off is grey and chooses nothing; Delete is red', (
    t,
  ) async {
    await t.pumpWidget(stage(menu(off: 'Share')));
    await t.tap(button);
    await t.pumpAndSettle();
    Color ink(String name) => t.widget<Text>(find.text(name)).style!.color!;
    expect(ink('Copy'), const Color(0xFF000000));
    expect(ink('Share').a, closeTo(.3, .01));
    // The system red's hue; the glass under it sets its shade (destructive_red_test.dart).
    expect(ink('Delete'), const Color(0xFFFF383C));
    await t.tap(find.text('Share'));
    await t.pumpAndSettle();
    expect(chosen, isEmpty);
    expect(find.text('Share'), findsOneWidget);
  });

  testWidgets(
    'a subtitle lies under its label in 13 points of grey, is heard after it, and grows its row by a line: 16 on an iPad, 18 on a phone',
    (t) async {
      Widget subtitled() => Overlay.wrap(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Align(
            alignment: AlignmentDirectional.topEnd,
            child: GlassMenu(
              semanticLabel: 'More',
              items: [
                GlassMenuItem(
                  label: 'Filters',
                  subtitle: '3 on',
                  onPressed: () {},
                ),
                GlassMenuItem(label: 'Select', onPressed: () {}),
              ],
              child: const SizedBox.square(key: Key('button'), dimension: 48),
            ),
          ),
        ),
      );
      for (final (size, plain, grown) in [
        (const Size(800, 600), 38.0, 16.0),
        (const Size(440, 480), 42.0, 18.0),
      ]) {
        await t.pumpWidget(stage(subtitled(), size: size));
        await t.tap(button);
        await t.pumpAndSettle();
        expect(row(t, 'Select').height, closeTo(plain, .5), reason: '$size');
        expect(
          row(t, 'Filters').height,
          closeTo(plain + grown, .5),
          reason: '$size',
        );
        final label = t.getRect(find.text('Filters')),
            under = t.getRect(find.text('3 on'));
        expect(under.top, greaterThanOrEqualTo(label.bottom));
        expect(under.left, label.left);
        final style = t.widget<Text>(find.text('3 on')).style!;
        expect(style.fontSize, 13);
        expect(
          style.foreground,
          isNotNull,
          reason: 'the secondary tone, a step from the glass',
        );
        expect(find.bySemanticsLabel('Filters, 3 on'), findsOneWidget);
        await t.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets('the keyboard shows a ring on the button, a finger none', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(stage(menu(), color: const Color(0xFFC0C0C0)));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    final box = t.getRect(button);
    expect((await see(t)).colour(box.topCenter + const Offset(0, .5)), [
      0,
      136,
      255,
    ]);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.tapAt(const Offset(30, 400));
    await t.pumpAndSettle();
    expect(
      (await see(t)).colour(box.topCenter + const Offset(0, .5))[0],
      greaterThan(100),
    );
  });

  testWidgets('after Escape the ring is back as soon as the button is', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(stage(menu(), color: const Color(0xFFC0C0C0)));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    final edge = t.getRect(button).topCenter + const Offset(0, .5);
    // All of it but for the last trace of its way.
    bool there(List<int> c) => c[0] < 3 && (c[1] - 136).abs() < 3 && c[2] > 252;
    var frames = 0;
    while (!there((await see(t)).colour(edge))) {
      expect(++frames, lessThan(30), reason: 'half a second');
    }
    await t.pumpAndSettle();
    expect((await see(t)).colour(edge), [0, 136, 255]);
  });

  testWidgets('a pointer marks nothing on the button before a press', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(stage(menu(), color: const Color(0xFFE0E0E0)));
    await t.pumpAndSettle();
    final rest = await see(t),
        mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(t.getCenter(button));
    await t.pumpAndSettle();
    expect(
      (await see(t)).changed(rest, by: 0),
      Rect.zero,
      reason: 'as on an iPad: only a desktop tints the button',
    );
    await mouse.moveTo(Offset.zero);
    await t.pumpAndSettle();
    expect((await see(t)).changed(rest, by: 0), Rect.zero);
  });

  testWidgets('larger text makes the rows higher, and no word is cut', (
    t,
  ) async {
    const long = [
      'Copy to the clipboard',
      'Share with everyone nearby',
      'Delete',
    ];
    await t.pumpWidget(stage(menu(names: long), text: 2));
    await t.tap(button);
    await t.pumpAndSettle();
    for (final name in long) {
      final words = t.renderObject<RenderParagraph>(find.text(name)),
          box = row(t, name);
      expect(words.didExceedMaxLines, isFalse, reason: name);
      expect(
        box.height,
        greaterThanOrEqualTo(t.getSize(find.text(name)).height),
        reason: name,
      );
    }
    expect(row(t, 'Share with everyone nearby').height, greaterThan(42 * 1.5));
  });

  testWidgets('right to left, the icon is on the right', (t) async {
    await t.pumpWidget(stage(menu(), way: TextDirection.rtl));
    await t.tap(button);
    await t.pumpAndSettle();
    expect(
      t.getRect(find.byType(ColoredBox).last).left,
      greaterThan(t.getRect(find.text('Delete')).right),
    );
  });

  testWidgets('without rows the button is off', (t) async {
    await t.pumpWidget(stage(menu(live: const [])));
    await t.tap(button, warnIfMissed: false);
    await t.pumpAndSettle();
    expect(find.byType(GlassRow), findsNothing);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    expect(onButton(), isFalse);
  });

  testWidgets(
    'with button off, buttons on the glass act on their own and one of them opens the menu, and gets the focus back',
    (t) async {
      await ready(t);
      var acted = 0;
      await t.pumpWidget(
        stage(
          Overlay.wrap(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: GlassMenu.internal(
                  semanticLabel: 'More',
                  button: false,
                  items: [
                    GlassMenuItem(
                      label: 'Copy',
                      onPressed: () => chosen.add('Copy'),
                    ),
                  ],
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RawButton(
                        key: const Key('act'),
                        semanticLabel: 'Reply',
                        onPressed: () => acted++,
                        builder: (context, states, child) => child!,
                        child: const SizedBox(width: 60, height: 48),
                      ),
                      Builder(
                        builder: (context) => RawButton(
                          key: const Key('arrow'),
                          semanticLabel: 'More options',
                          onPressed: () => GlassUnfold.ask(
                            context,
                            keys:
                                FocusManager.instance.highlightMode ==
                                FocusHighlightMode.traditional,
                          ),
                          builder: (context, states, child) => child!,
                          child: const SizedBox(width: 40, height: 48),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final act = find.byKey(const Key('act')),
          arrow = find.byKey(const Key('arrow'));
      bool focusIn(Finder f) {
        final node = FocusManager.instance.primaryFocus;
        return node?.context != null &&
            find
                .descendant(
                  of: f,
                  matching: find.byWidget(node!.context!.widget),
                )
                .evaluate()
                .isNotEmpty;
      }

      // A tap and a resting finger on the action run it, and open nothing.
      await t.tap(act);
      await t.pumpAndSettle();
      expect(acted, 1);
      expect(find.text('Copy'), findsNothing);
      final g = await t.startGesture(t.getCenter(act));
      await t.pump(const Duration(milliseconds: 400));
      await g.up();
      await t.pumpAndSettle();
      expect(acted, 2);
      expect(find.text('Copy'), findsNothing);
      // The glass is no Tab stop: the action is the first, the arrow the next.
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(onButton(), isFalse);
      expect(focusIn(act), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(focusIn(arrow), isTrue);
      // The arrow opens it from the keys on its first row; Escape closes it and gives the focus back to the arrow.
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(focusedOn(t, 'Copy'), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsNothing);
      expect(focusIn(arrow), isTrue);
      // A tap on the arrow opens it too, and a row chooses.
      await t.tap(arrow);
      await t.pumpAndSettle();
      await t.tap(find.text('Copy'));
      await t.pumpAndSettle();
      expect(chosen, ['Copy']);
      expect(acted, 2);
      // A screen reader hears two buttons, not one around them.
      final h = t.ensureSemantics();
      await t.pump();
      expect(find.bySemanticsLabel('Reply'), findsOneWidget);
      expect(find.bySemanticsLabel('More options'), findsOneWidget);
      expect(find.bySemanticsLabel('More'), findsNothing);
      h.dispose();
    },
  );

  // iPhone's menu button: a tap opens it as the finger lifts, however long the tap; in a page that scrolls it gives way under a finger resting
  // on it at 390 ms, and ours fires at 330 ms to start its drop then. Elsewhere both are 150 ms sooner. When its rows first show, on a 10 ms
  // clock.
  Future<int?> firstRows(WidgetTester t, int from, int until) async {
    for (var ms = from; ms <= until; ms += 10) {
      if (find.text('Copy').evaluate().isNotEmpty) return ms;
      await t.pump(const Duration(milliseconds: 10));
    }
    return null;
  }

  testWidgets(
    'a tap opens it at once as the finger lifts, with no wait for a rest',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(menu()));
      final finger = await t.startGesture(t.getCenter(button));
      expect(
        await firstRows(t, 0, 60),
        isNull,
        reason: 'nothing while the finger is down',
      );
      await finger.up();
      await t.pump();
      expect(await firstRows(t, 0, 200), 0, reason: 'opening on the lift');
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
    },
  );

  testWidgets(
    'a finger resting on it opens it at 180 ms, and at 330 ms in a page that scrolls; it stays open as the finger lifts',
    (t) async {
      await ready(t);
      for (final (place, opens) in [
        (menu(), 180),
        (CustomScrollView(slivers: [SliverFillRemaining(child: menu())]), 330),
      ]) {
        await t.pumpWidget(stage(place));
        final finger = await t.startGesture(t.getCenter(button));
        expect(
          await firstRows(t, 0, 500),
          inInclusiveRange(opens, opens + 20),
          reason: 'opening after a rest of $opens ms',
        );
        await finger.up();
        await t.pumpAndSettle();
        expect(find.text('Copy'), findsOneWidget);
        expect(chosen, isEmpty);
        await t.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets(
    'from the accessibility text sizes on its rows show their words alone',
    (t) async {
      for (final (scale, icons) in [
        (1.0, findsNWidgets(3)),
        (1.4, findsNWidgets(3)),
        (1.65, findsNothing),
        (3.1, findsNothing),
      ]) {
        await ready(t);
        await t.pumpWidget(stage(menu(), text: scale));
        await t.tap(button);
        await t.pumpAndSettle();
        expect(find.text('Copy'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) => w is ColoredBox && w.color == const Color(0xFF606060),
          ),
          icons,
          reason: 'at $scale',
        );
        await t.pumpWidget(const SizedBox());
      }
    },
  );
}
