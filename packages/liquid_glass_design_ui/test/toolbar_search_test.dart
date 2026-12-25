import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassLed;
import 'package:liquid_glass_design_ui/src/motion.dart'
    show GlassMotionScope, GlassPose;

import 'scene.dart';

// The search in the bar at the foot of an iPhone Air: 420 by 912, 34 for the home indicator, a keyboard of 347. The places are Apple's,
// read from its own search on the same screen.
void main() {
  SceneBinding.instance;

  const screen = Size(420, 912), beat = Duration(microseconds: 16667);

  Future<void> ready0(WidgetTester t, [Size size = screen]) async {
    await ready(t, size: size);
  }

  GlassButtonGroup button(String name, [VoidCallback? onPressed]) =>
      GlassButtonGroup(
        items: [
          GlassBarItem(
            icon: const SizedBox.square(dimension: 24),
            semanticLabel: name,
            onPressed: onPressed ?? () {},
          ),
        ],
      );

  Widget screenOf(
    List<Widget> children, {
    double keyboard = 0,
    TextDirection way = TextDirection.ltr,
    double text = 1,
    bool still = false,
    Size size = screen,
    EdgeInsets safe = const EdgeInsets.only(bottom: 34),
  }) => MediaQuery(
    data: MediaQueryData(
      size: size,
      viewPadding: safe,
      padding: keyboard > safe.bottom ? safe.copyWith(bottom: 0) : safe,
      viewInsets: EdgeInsets.only(bottom: keyboard),
      textScaler: TextScaler.linear(text),
      disableAnimations: still,
    ),
    child: Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: WidgetsApp.defaultActions,
        child: Directionality(
          textDirection: way,
          child: GlassScope(
            child: Overlay.wrap(
              child: FocusScope(
                autofocus: true,
                child: ColoredBox(
                  color: const Color(0xFF6FB0D6),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: GlassToolbar(
                          semanticLabel: 'Trees',
                          children: children,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  final words = find.byType(EditableText);
  Rect field(WidgetTester t) =>
      t.getRect(find.ancestor(of: words, matching: find.byType(Glass)).first);
  Rect glassOf(WidgetTester t, String name) => t.getRect(
    find
        .ancestor(of: find.bySemanticsLabel(name), matching: find.byType(Glass))
        .first,
  );
  Rect close(WidgetTester t) => t.getRect(find.byType(GlassButton));

  // What a screen reader finds, in its order.
  List<String> heard(WidgetTester t) {
    final all = <String>[];
    void visit(SemanticsNode node) {
      final said = node.getSemanticsData();
      if (said.label.isNotEmpty && !node.isMergedIntoParent) {
        all.add(said.label);
      }
      node
          .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
          .forEach(visit);
    }

    visit(
      t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
    );
    return all;
  }

  // The keyboard comes or goes, as a phone's: over some 20 frames.
  Future<void> keyboard(
    WidgetTester t,
    Widget Function(double keyboard) page, {
    required bool up,
    void Function(double keyboard)? each,
  }) async {
    for (var i = 1; i <= 24; i++) {
      final q = 24.0 * i / 60, part = 1 - (1 + q) * math.exp(-q);
      final high = 347 * (up ? part : 1 - part);
      await t.pumpWidget(page(i == 24 ? (up ? 347 : 0) : high), duration: beat);
      each?.call(high);
    }
    await t.pumpAndSettle();
  }

  testWidgets(
    "at rest the field takes the room between its neighbours; used, it goes over the keyboard with a round button beside it, as Apple's",
    (t) async {
      await ready0(t);
      final said = <String>[], opened = <bool>[];
      final children = [
        button('Filter'),
        GlassToolbarSearch(onChanged: said.add, onOpenChanged: opened.add),
        button('Compose'),
      ];
      Widget page(double high) => screenOf(children, keyboard: high);
      await t.pumpWidget(page(0));
      expect(field(t), const Rect.fromLTWH(88, 836, 244, 48));
      expect(glassOf(t, 'Filter'), const Rect.fromLTWH(28, 836, 48, 48));
      expect(glassOf(t, 'Compose'), const Rect.fromLTWH(344, 836, 48, 48));
      expect(find.byType(GlassButton), findsNothing);
      final before = t.state(words);
      await t.tap(words);
      await t.pump();
      expect(opened, [true]);
      await keyboard(
        t,
        page,
        up: true,
        // In the keyboard's own frame.
        each: (high) => expect(
          912 - field(t).bottom - high,
          inInclusiveRange(7.99, 28.01),
          reason: 'with the keyboard at $high',
        ),
      );
      expect(field(t), const Rect.fromLTWH(8, 509, 344, 48));
      expect(close(t), const Rect.fromLTWH(364, 509, 48, 48));
      expect(t.state(words), same(before), reason: 'one field the whole way');
      expect(heard(t), ['Trees', 'Search', 'Close']);
      expect(find.byType(GlassButtonGroup).hitTestable(), findsNothing);
      await t.enterText(words, 'elm');
      expect(said, ['elm']);

      // Ended by the round button: the words go at once, and all is as before.
      await t.tapAt(close(t).center);
      expect(said, ['elm', '']);
      expect(opened, [true, false]);
      await t.pump();
      await keyboard(t, page, up: false);
      expect(field(t), const Rect.fromLTWH(88, 836, 244, 48));
      expect(glassOf(t, 'Filter'), const Rect.fromLTWH(28, 836, 48, 48));
      expect(find.byType(GlassButton), findsNothing);
      expect(t.testTextInput.isVisible, isFalse);
      expect(t.state(words), same(before));
    },
  );

  testWidgets(
    "the keyboard's search key puts the keyboard away; the field stays at the foot with its words and the round button",
    (t) async {
      await ready0(t);
      final opened = <bool>[], found = <String>[];
      final children = [
        button('Filter'),
        GlassToolbarSearch(onOpenChanged: opened.add, onSubmitted: found.add),
        button('Compose'),
      ];
      Widget page(double high) => screenOf(children, keyboard: high);
      await t.pumpWidget(page(0));
      await t.tap(words);
      await t.pump();
      await keyboard(t, page, up: true);
      await t.enterText(words, 'elm');
      await t.testTextInput.receiveAction(TextInputAction.search);
      await t.pump();
      await keyboard(t, page, up: false);
      expect(found, ['elm']);
      expect(opened, [true]);
      expect(field(t), const Rect.fromLTWH(28, 836, 304, 48));
      expect(close(t), const Rect.fromLTWH(344, 836, 48, 48));
      expect(find.text('elm'), findsOneWidget);
      expect(heard(t), isNot(contains('Filter')));
      await t.tapAt(close(t).center);
      await t.pumpAndSettle();
      expect(opened, [true, false]);
      expect(field(t), const Rect.fromLTWH(88, 836, 244, 48));
      expect(find.text('elm'), findsNothing);
    },
  );

  testWidgets(
    'as a button it is round until used, and the field comes out of it: higher on its way, back to 48',
    (t) async {
      await ready0(t);
      final children = [
        button('Filter'),
        const GlassBarSpacer(),
        const GlassToolbarSearch.button(),
      ];
      Widget page(double high) => screenOf(children, keyboard: high);
      await t.pumpWidget(page(0));
      expect(field(t), const Rect.fromLTWH(344, 836, 48, 48));
      expect(find.bySemanticsLabel('Search'), findsOneWidget);
      final before = t.state(words);
      await t.tapAt(field(t).center);
      await t.pump();
      var high = 48.0, low = 48.0;
      await keyboard(
        t,
        page,
        up: true,
        each: (_) {
          high = math.max(high, field(t).height);
          low = math.min(low, field(t).height);
        },
      );
      expect(high, closeTo(57.6, .8), reason: "Apple's: 57.6 at most");
      expect(low, closeTo(47.4, .5), reason: "Apple's: 47.2 at least");
      expect(field(t), const Rect.fromLTWH(8, 509, 344, 48));
      expect(t.state(words), same(before));
      await t.tapAt(close(t).center);
      await t.pump();
      // The round button is gone at once, and the others are there, at the field's ends.
      final cross = t.widget<GlassLed>(
        find.ancestor(
          of: find.byType(GlassButton),
          matching: find.byType(GlassLed),
        ),
      );
      expect(cross.presence.gone, isTrue);
      expect(glassOf(t, 'Filter').left, closeTo(8, 1));
      expect(glassOf(t, 'Filter').top, closeTo(509, 1));
      await keyboard(t, page, up: false);
      expect(field(t), const Rect.fromLTWH(344, 836, 48, 48));
      expect(glassOf(t, 'Filter'), const Rect.fromLTWH(28, 836, 48, 48));
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'by the keys: Enter on the button opens it with the focus in the field, Escape ends it and gives the focus back',
    (t) async {
      await ready0(t);
      final opened = <bool>[];
      await t.pumpWidget(
        screenOf([
          button('Filter'),
          GlassToolbarSearch.button(onOpenChanged: opened.add),
        ]),
      );
      FocusNode? now() => FocusManager.instance.primaryFocus;
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      expect(now()?.debugLabel, 'GlassToolbarSearch button');
      // Its words can't be reached before it is open: the arrow goes round to the first button.
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      expect(now()?.debugLabel, 'GlassBarItem');
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(now()?.debugLabel, 'GlassToolbarSearch');
      expect(opened, [true]);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(opened, [true, false]);
      expect(now()?.debugLabel, 'GlassToolbarSearch button');
    },
  );

  testWidgets('right to left it is mirrored', (t) async {
    await ready0(t);
    final children = [
      button('Filter'),
      const GlassToolbarSearch(),
      button('Compose'),
    ];
    Widget page(double high) =>
        screenOf(children, keyboard: high, way: TextDirection.rtl);
    await t.pumpWidget(page(0));
    expect(glassOf(t, 'Filter'), const Rect.fromLTWH(344, 836, 48, 48));
    expect(field(t), const Rect.fromLTWH(88, 836, 244, 48));
    await t.tap(words);
    await t.pump();
    await keyboard(t, page, up: true);
    expect(field(t), const Rect.fromLTWH(68, 509, 344, 48));
    expect(close(t), const Rect.fromLTWH(8, 509, 48, 48));
  });

  testWidgets(
    'its glass stays 48 at the largest text, and with less motion it goes at once and nothing swells',
    (t) async {
      await ready0(t);
      const children = [GlassToolbarSearch.button()];
      await t.pumpWidget(screenOf(children, text: 3.12));
      expect(field(t), const Rect.fromLTWH(186, 836, 48, 48));
      await t.pumpWidget(screenOf(children, text: 3.12, still: true));
      await t.tapAt(field(t).center);
      await t.pump();
      await t.pumpWidget(
        screenOf(children, text: 3.12, still: true, keyboard: 347),
      );
      expect(field(t), const Rect.fromLTWH(8, 509, 344, 48));
      expect(close(t), const Rect.fromLTWH(364, 509, 48, 48));
    },
  );

  testWidgets('turned back on its way nothing jumps', (t) async {
    await ready0(t);
    final children = [
      button('Filter'),
      const GlassToolbarSearch(),
      button('Compose'),
    ];
    Widget page(double high) => screenOf(children, keyboard: high);
    await t.pumpWidget(page(0));
    await t.tap(words);
    await t.pump();
    await keyboard(t, page, up: true);
    await t.tapAt(close(t).center);
    await t.pump();
    List<Offset> places() => [
      field(t).topLeft,
      close(t).topLeft,
      for (final e in find.byType(GlassButtonGroup).evaluate())
        t.getTopLeft(find.byElementPredicate((o) => o == e)),
    ];
    var before = places();
    void quiet(String when) {
      final now = places();
      for (final (i, p) in now.indexed) {
        expect(
          (p - before[i]).distance,
          lessThan(64),
          reason: 'piece $i, $when',
        );
      }
      before = now;
    }

    for (var i = 1; i <= 5; i++) {
      await t.pumpWidget(page(347 - 30.0 * i), duration: beat);
      quiet('closing, frame $i');
    }
    await t.tap(words);
    await t.pump();
    quiet('turned back');
    for (var i = 1; i <= 5; i++) {
      await t.pumpWidget(page(197 + 30.0 * i), duration: beat);
      quiet('opening, frame $i');
    }
    await t.pumpAndSettle();
    expect(field(t), const Rect.fromLTWH(8, 509, 344, 48));
    expect(close(t), const Rect.fromLTWH(364, 509, 48, 48));
  });

  testWidgets('it sets off with the keyboard, and by itself where none comes', (
    t,
  ) async {
    await ready0(t);
    final children = [button('Filter'), const GlassToolbarSearch()];
    const rest = Rect.fromLTRB(88, 836, 392, 884);
    await t.pumpWidget(screenOf(children));
    expect(field(t), rest);
    await t.tapAt(rest.center);
    for (var i = 0; i < 4; i++) {
      await t.pump(beat);
      expect(field(t), rest);
    }
    await t.pumpWidget(screenOf(children, keyboard: 20), duration: beat);
    await t.pump(beat);
    expect(field(t).left, lessThan(rest.left - 1));
    await t.pumpWidget(screenOf(children, keyboard: 347), duration: beat);
    await t.pumpAndSettle();
    final up = field(t);
    await t.tapAt(close(t).center);
    for (var i = 0; i < 4; i++) {
      await t.pump(beat);
      expect(field(t), up);
    }
    // A keyboard of keys, or one that is late.
    await t.pump(const Duration(milliseconds: 40));
    await t.pump(const Duration(milliseconds: 40));
    expect(field(t).left, greaterThan(up.left + 1));
    await t.pumpWidget(screenOf(children), duration: beat);
    await t.pumpAndSettle();
    expect(field(t), rest);
  });

  testWidgets(
    "a keyboard that is there at once, as a browser's, is followed smoothly",
    (t) async {
      await ready0(t);
      const children = [GlassToolbarSearch()];
      await t.pumpWidget(screenOf(children));
      await t.tap(words);
      await t.pump();
      await t.pumpWidget(screenOf(children, keyboard: 347));
      var last = field(t).top, most = 0.0;
      for (var i = 0; i < 40; i++) {
        await t.pump(beat);
        most = math.max(most, (field(t).top - last).abs());
        last = field(t).top;
      }
      expect(most, lessThan(70));
      expect(field(t).top, 509);
    },
  );

  testWidgets(
    'a title bar that is not shown is gone at once for fingers, keys and screen readers, fades out, and fades back in',
    (t) async {
      await ready0(t);
      Widget page(bool shown) => stage(
        GlassNavigationBar(
          title: const Text('Trees'),
          shown: shown,
          trailing: [button('Share')],
        ),
        size: screen,
      );
      double there() => t
          .widget<Opacity>(
            find
                .ancestor(
                  of: find.byType(GlassButtonGroup),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity;
      await t.pumpWidget(page(true));
      expect(there(), 1);
      expect(heard(t), containsAll(<String>['Trees', 'Share']));
      await t.pumpWidget(page(false));
      expect(find.byType(GlassButtonGroup).hitTestable(), findsNothing);
      expect(heard(t), isEmpty);
      // Apple's, one picture after the other: .9, .56, .3, .15.
      for (final left in [.9, .56, .3, .17]) {
        await t.pump(const Duration(microseconds: 14500));
        expect(there(), closeTo(left, .08));
      }
      await t.pump(const Duration(milliseconds: 130));
      expect(there(), 0);
      await t.pumpWidget(page(true));
      await t.pump(const Duration(milliseconds: 100));
      expect(there(), inExclusiveRange(.2, .99));
      await t.pumpAndSettle();
      expect(there(), 1);
    },
  );

  for (final moves in RawMotionMode.values) {
    testWidgets(
      "a page goes up into its bar's place on Apple's spring and comes down at once, scrolled or not: $moves",
      (t) async {
        await ready0(t);
        final scroll = ScrollController(initialScrollOffset: 200);
        addTearDown(scroll.dispose);
        Widget page(bool shown) => stage(
          RawMotionScope(
            mode: moves,
            child: GlassBarRoom(
              bar: GlassNavigationBar(
                title: const Text('Trees'),
                controller: scroll,
                shown: shown,
              ),
              builder: (context, top) => ListView(
                controller: scroll,
                padding: EdgeInsets.only(top: top),
                itemExtent: 50,
                children: [for (var i = 0; i < 60; i++) Text('row $i')],
              ),
            ),
          ),
          size: screen,
        );
        double at() => t.getTopLeft(find.text('row 10')).dy;
        await t.pumpWidget(page(true));
        final rest = at();
        await t.pumpWidget(page(false));
        if (moves == RawMotionMode.off) {
          expect(at(), rest - 54);
        } else {
          expect(at(), rest);
          // Read off Apple's film, one picture after the other.
          for (final up in [
            2.3,
            7.3,
            14,
            21,
            27.7,
            33.7,
            39,
            43.3,
            46.7,
            49.3,
            51.3,
            52.7,
            53.7,
            54.3, //
          ]) {
            await t.pump(const Duration(microseconds: 16667));
            expect(rest - at(), closeTo(up, 1.5));
          }
          await t.pumpAndSettle();
          expect(at(), rest - 54);
        }
        expect(scroll.offset, 200);
        await t.pumpWidget(page(true));
        expect(at(), rest);
      },
    );
  }

  testWidgets(
    "a page starts where Apple's does under each bar, on a phone and on an iPad",
    (t) async {
      await ready0(t);
      for (final (size, safe, large, start) in const [
        (Size(420, 912), 68.0, false, 122.0),
        (Size(420, 912), 68.0, true, 174.0),
        (Size(834, 1210), 32.0, false, 86.0),
        (Size(834, 1210), 32.0, true, 138.0),
        // Without a safe area an iPad's bar has 10 points over its buttons.
        (Size(834, 1210), 0.0, false, 64.0),
      ]) {
        var top = 0.0;
        await t.pumpWidget(
          stage(
            MediaQuery(
              data: MediaQueryData(
                size: size,
                padding: EdgeInsets.only(top: safe),
              ),
              child: GlassBarRoom(
                bar: GlassNavigationBar(
                  title: const Text('Trees'),
                  large: large,
                ),
                builder: (context, t) {
                  top = t;
                  return const SizedBox();
                },
              ),
            ),
            size: size,
          ),
        );
        expect(top, start, reason: '$size $safe $large');
      }
    },
  );

  testWidgets("Android's back ends the search first", (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      await ready0(t);
      final opened = <bool>[], focus = FocusNode();
      addTearDown(focus.dispose);
      await t.pumpWidget(
        GlassApp(
          home: Align(
            alignment: Alignment.bottomCenter,
            child: GlassToolbar(
              children: [
                GlassToolbarSearch(focusNode: focus, onOpenChanged: opened.add),
              ],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      focus.requestFocus();
      await t.pumpAndSettle();
      expect(opened, [true]);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(opened, [true, false]);
      expect(focus.hasFocus, isFalse);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets(
    "the light of the finger stays on the field until it is nearly over the keyboard, as Apple's",
    (t) async {
      for (final search in const [
        GlassToolbarSearch(),
        GlassToolbarSearch.button(),
      ]) {
        await ready0(t);
        final children = [button('Filter'), search];
        GlassPose pose() => t
            .widget<GlassMotionScope>(
              find
                  .ancestor(of: words, matching: find.byType(GlassMotionScope))
                  .first,
            )
            .motion!
            .pose;
        await t.pumpWidget(screenOf(children));
        await t.pumpAndSettle();
        final finger = await t.startGesture(field(t).center);
        await t.pump(beat);
        await t.pump(beat * 4);
        await finger.up();
        await t.pump(beat);
        final wide = <double>[];
        for (var i = 1; i <= 24; i++) {
          final q = 24.0 * i / 60;
          await t.pumpWidget(
            screenOf(children, keyboard: 347 * (1 - (1 + q) * math.exp(-q))),
            duration: beat,
          );
          if (pose().lift > .02) wide.add(field(t).width);
        }
        await t.pumpWidget(screenOf(children, keyboard: 347));
        await t.pumpAndSettle();
        expect(wide.last, greaterThan(.8 * field(t).width));
        expect(pose().lift, 0);
        expect(pose().light, 0);
        // Asked for by a key there is no light.
        await t.tapAt(close(t).center);
        await t.pumpWidget(screenOf(children));
        await t.pumpAndSettle();
        await t.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets(
    "out of a button's field the others' signs grow from half their size",
    (t) async {
      await ready0(t);
      final children = [
        button('Filter'),
        const GlassToolbarSearch.button(),
        button('Compose'),
      ];
      double sign() => t
          .widget<GlassLed>(
            find
                .ancestor(
                  of: find.bySemanticsLabel(RegExp('Filter|Search')),
                  matching: find.byType(GlassLed),
                )
                .first,
          )
          .presence
          .sign
          .scale;
      await t.pumpWidget(screenOf(children));
      expect(sign(), 1);
      await t.tapAt(field(t).center);
      await keyboard(t, (high) => screenOf(children, keyboard: high), up: true);
      await t.tapAt(close(t).center);
      await t.pump();
      final all = <double>[sign()];
      await keyboard(
        t,
        (high) => screenOf(children, keyboard: high),
        up: false,
        each: (_) => all.add(sign()),
      );
      expect(all.first, closeTo(.55, .01));
      expect(all.last, 1);
      for (var i = 1; i < all.length; i++) {
        expect(all[i], greaterThanOrEqualTo(all[i - 1]));
      }
    },
  );

  testWidgets(
    'on a Mac it is a field that stays where it is, in the bar at the top',
    (t) async {
      const window = Size(1200, 800);
      await ready0(t, window);
      final opened = <bool>[], said = <String>[];
      Widget page(Widget bar) => stage(
        Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: GlassSizes.desktop(
            child: Overlay.wrap(
              child: Align(alignment: Alignment.topCenter, child: bar),
            ),
          ),
        ),
        size: window,
      );
      for (final search in [
        GlassToolbarSearch(onChanged: said.add, onOpenChanged: opened.add),
        GlassToolbarSearch.button(
          onChanged: said.add,
          onOpenChanged: opened.add,
        ),
      ]) {
        opened.clear();
        said.clear();
        await t.pumpWidget(
          page(
            GlassNavigationBar(
              title: const Text('Trees'),
              trailing: [button('Filter'), search],
            ),
          ),
        );
        final rest = field(t), beside = glassOf(t, 'Filter');
        expect(rest.width, 240);
        expect(rest.height, beside.height);
        expect(rest.right, window.width - 10);
        expect(beside.right, rest.left - 8);
        await t.tap(words);
        await t.pumpAndSettle();
        await t.enterText(words, 'el');
        await t.pumpAndSettle();
        expect((field(t), glassOf(t, 'Filter')), (rest, beside));
        expect(opened, [true]);
        expect(said, ['el']);
        // With words it goes on without the focus; Escape ends it.
        FocusManager.instance.primaryFocus!.unfocus();
        await t.pumpAndSettle();
        expect(opened, [true]);
        await t.tap(words);
        await t.pumpAndSettle();
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(opened, [true, false]);
        expect(said, ['el', '']);
        await t.pumpWidget(const SizedBox());
      }
      // In the bar at the foot too it stays with its neighbours.
      await t.pumpWidget(
        page(
          GlassToolbar(
            children: [button('Filter'), const GlassToolbarSearch()],
          ),
        ),
      );
      expect(field(t).width, 240);
    },
  );

  group("in an iPad's bar at the top", () {
    const pad = Size(834, 1194);
    Widget page(Widget search) => stage(
      Shortcuts(
        shortcuts: WidgetsApp.defaultShortcuts,
        // As in every WidgetsApp.
        child: TapRegionSurface(
          child: Overlay.wrap(
            child: Stack(
              children: [
                const Positioned.fill(
                  child: ColoredBox(color: Color(0xFFFFFFFF)),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: GlassNavigationBar(
                    title: const Text('Trees'),
                    // Apart: right beside one another they'd share their glass.
                    trailing: [button('Info'), const GlassBarSpacer(), search],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      size: pad,
    );

    testWidgets(
      'a field widens to 280 on its spring, its neighbour ahead of it, and is back at once',
      (t) async {
        await ready0(t, pad);
        final opened = <bool>[];
        await t.pumpWidget(page(GlassToolbarSearch(onOpenChanged: opened.add)));
        final rest = field(t), beside = glassOf(t, 'Info');
        expect(rest.width, 240);
        expect(rest.height, 44);
        expect(rest.right, pad.width - 10);
        expect(beside.right, rest.left - 12);
        await t.tap(words);
        await t.pump();
        // Read off Apple's film, one picture after the other.
        for (final wider in [2, 5, 10, 15, 20, 24, 28, 31.5, 34, 36, 38, 40]) {
          await t.pump(const Duration(microseconds: 16667));
          expect(field(t).width - 240, closeTo(wider, 2.5));
          expect(glassOf(t, 'Info').right, closeTo(field(t).left - 12, .01));
        }
        await t.pumpAndSettle();
        expect(field(t).width, 280);
        expect(field(t).right, rest.right);
        expect(find.text('Trees').hitTestable(), findsOneWidget);
        expect(opened, [true]);
        // A touch on the page ends it while there are no words.
        await t.tapAt(const Offset(300, 700));
        await t.pump();
        await t.pump();
        expect((field(t), glassOf(t, 'Info')), (rest, beside));
        expect(opened, [true, false]);
      },
    );

    testWidgets('given a width it is that wide, and 40 wider in use', (
      t,
    ) async {
      await ready0(t, pad);
      for (final (search, rest) in [
        (const GlassToolbarSearch(width: 180), 180.0),
        (const GlassToolbarSearch.button(width: 180), 44.0),
      ]) {
        await t.pumpWidget(page(search));
        expect(field(t).width, rest);
        await t.tap(find.byType(GlassToolbarSearch));
        await t.pumpAndSettle();
        expect(field(t).width, 220);
        await t.pumpWidget(const SizedBox());
      }
    });

    testWidgets(
      'with words it goes on without the keyboard; cleared then, or by Escape, it ends',
      (t) async {
        await ready0(t, pad);
        final opened = <bool>[], said = <String>[];
        await t.pumpWidget(
          page(
            GlassToolbarSearch(onOpenChanged: opened.add, onChanged: said.add),
          ),
        );
        await t.tap(words);
        await t.pumpAndSettle();
        await t.enterText(words, 'el');
        await t.pumpAndSettle();
        await t.tapAt(const Offset(300, 700));
        FocusManager.instance.primaryFocus!.unfocus();
        await t.pumpAndSettle();
        expect(field(t).width, 280);
        expect(opened, [true]);
        await t.tap(find.bySemanticsLabel('Clear text'));
        await t.pumpAndSettle();
        expect(field(t).width, 240);
        expect(opened, [true, false]);
        expect(said, ['el', '']);
        await t.tap(words);
        await t.pumpAndSettle();
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(field(t).width, 240);
        expect(opened, [true, false, true, false]);
      },
    );

    testWidgets(
      'a round button becomes the field and takes it in again, its glass higher on the way',
      (t) async {
        await ready0(t, pad);
        await t.pumpWidget(page(const GlassToolbarSearch.button()));
        final rest = field(t), beside = glassOf(t, 'Info');
        expect(rest.size, const Size(44, 44));
        expect(beside.right, rest.left - 12);
        await t.tap(find.byType(GlassToolbarSearch));
        await t.pump();
        var most = 0.0, end = 0.0;
        Future<void> run() async {
          most = end = 0;
          for (var i = 0; i < 40; i++) {
            await t.pump(const Duration(microseconds: 16667));
            most = math.max(most, field(t).height);
            end = math.max(end, field(t).right - rest.right);
          }
        }

        await run();
        // Apple's: 57 high on the way, its end 13 points out.
        expect(most, closeTo(57, 1.5));
        expect(end, closeTo(13, 1.5));
        expect(field(t).size, const Size(280, 44));
        expect(field(t).right, rest.right);
        expect(find.text('Trees').hitTestable(), findsOneWidget);
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pump();
        await run();
        // Apple's: 53 to 54, and 10.
        expect(most, closeTo(53, 1.5));
        expect(end, closeTo(10, 1.5));
        expect((field(t), glassOf(t, 'Info')), (rest, beside));
        expect(t.takeException(), isNull);
      },
    );

    group('beside a button', () {
      const info = GlassButtonGroup(
        items: [GlassBarItem(label: Text('Info'), onPressed: _nothing)],
      );
      Widget pair({
        List<Widget> before = const [info],
        TextDirection way = TextDirection.ltr,
        Widget? title,
      }) => Directionality(
        textDirection: way,
        child: stage(
          Directionality(
            textDirection: way,
            child: TapRegionSurface(
              child: Overlay.wrap(
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: ColoredBox(color: Color(0xFFFFFFFF)),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      child: GlassNavigationBar(
                        title: title,
                        trailing: [
                          ...before,
                          const GlassToolbarSearch.button(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          size: pad,
        ),
      );

      for (final way in TextDirection.values) {
        testWidgets(
          'it shares one glass, parts from it as it opens and joins it again, ${way.name}',
          (t) async {
            await ready0(t, pad);
            await t.pumpWidget(pair(way: way));
            final rtl = way == TextDirection.rtl;
            // How far from the bar's end something begins or ends.
            double off(double x) => rtl ? x : pad.width - x;
            final both = field(t);
            expect(find.byType(Glass), findsOneWidget);
            expect(glassOf(t, 'Info'), both);
            expect(both.height, 44);
            expect(off(rtl ? both.left : both.right), 10);
            final name = t.getRect(find.text('Info'));
            await t.tap(find.bySemanticsLabel('Search').last);
            await t.pump();
            await t.pump(const Duration(milliseconds: 17));
            // Two pieces from the first picture on, 12 points apart.
            expect(find.byType(Glass), findsNWidgets(2));
            await t.pumpAndSettle();
            final open = field(t), alone = glassOf(t, 'Info');
            expect(open.size, const Size(280, 44));
            expect(off(rtl ? open.left : open.right), 10);
            expect(
              rtl ? alone.left - open.right : open.left - alone.right,
              closeTo(12, .01),
            );
            await t.sendKeyEvent(LogicalKeyboardKey.escape);
            await t.pump();
            // The field's glass takes the button in.
            expect(find.byType(Glass), findsOneWidget);
            await t.pumpAndSettle();
            expect(field(t), both);
            expect(t.getRect(find.text('Info')), name);
            expect(t.takeException(), isNull);
          },
        );
      }

      testWidgets('its neighbour works on the shared glass and off it', (
        t,
      ) async {
        await ready0(t, pad);
        var pressed = 0;
        await t.pumpWidget(
          pair(
            before: [
              GlassButtonGroup(
                items: [
                  GlassBarItem(
                    label: const Text('Info'),
                    onPressed: () => pressed++,
                  ),
                ],
              ),
            ],
          ),
        );
        await t.tap(find.text('Info'));
        await t.pumpAndSettle();
        expect(pressed, 1);
        expect(find.byType(Glass), findsOneWidget);
        await t.tap(find.bySemanticsLabel('Search').last);
        await t.pumpAndSettle();
        await t.tap(find.text('Info'));
        await t.pumpAndSettle();
        expect(pressed, 2);
      });

      for (final way in TextDirection.values) {
        testWidgets('a press between them is the nearer one\'s, ${way.name}', (
          t,
        ) async {
          await ready0(t, pad);
          var pressed = 0;
          await t.pumpWidget(
            pair(
              way: way,
              before: [
                GlassButtonGroup(
                  items: [
                    GlassBarItem(
                      label: const Text('Info'),
                      onPressed: () => pressed++,
                    ),
                  ],
                ),
              ],
            ),
          );
          final out = way == TextDirection.rtl ? 1.0 : -1.0,
              lens = t.getCenter(find.bySemanticsLabel('Search').last);
          // Apple's: 26 points from the lens opens the search, 31 presses the button.
          await t.tapAt(lens + Offset(31 * out, 0));
          await t.pumpAndSettle();
          expect((pressed, field(t).height), (1, 44));
          expect(field(t).width, lessThan(280));
          await t.tapAt(lens + Offset(26 * out, 0));
          await t.pumpAndSettle();
          expect((pressed, field(t).width), (1, 280));
        });

        testWidgets(
          'the title goes to the start where the field leaves it no room, and back, ${way.name}',
          (t) async {
            await ready0(t, pad);
            await t.pumpWidget(
              pair(
                way: way,
                title: const Text('Trees'),
                before: const [
                  GlassButtonGroup(
                    items: [
                      GlassBarItem(label: Text('Star'), onPressed: _nothing),
                      GlassBarItem(label: Text('Info'), onPressed: _nothing),
                    ],
                  ),
                ],
              ),
            );
            Rect title() => t.getRect(find.text('Trees'));
            double from(Rect r) =>
                way == TextDirection.rtl ? pad.width - r.right : r.left;
            Future<List<double>> run() async {
              await t.pump();
              final at = <double>[from(title())];
              for (var i = 0; i < 60; i++) {
                await t.pump(beat);
                at.add(from(title()));
                // It never comes under the buttons.
                final star = t.getRect(find.text('Star'));
                expect(title().overlaps(star.inflate(12)), isFalse);
              }
              return at;
            }

            final rest = title();
            expect(rest.center.dx, closeTo(pad.width / 2, .1));
            await t.tap(find.bySemanticsLabel('Search').last);
            final going = await run(), start = going.last;
            expect(start, closeTo(20, .1));
            // Apple's, ms after it sets off: .30 of the way at 67, .52 at 100, .89 at 183, then a little too far.
            double share(double x) => (from(rest) - x) / (from(rest) - start);
            expect(share(going[4]), closeTo(.3, .08));
            expect(share(going[6]), closeTo(.52, .08));
            expect(share(going[11]), closeTo(.9, .05));
            expect(going.map(share).reduce(math.max), closeTo(1.025, .01));
            await t.sendKeyEvent(LogicalKeyboardKey.escape);
            final back = await run();
            expect(1 - share(back[6]), closeTo(.52, .08));
            expect(title().left, closeTo(rest.left, .1));
          },
        );
      }

      testWidgets('a spacer, a tint or other glass keeps them apart', (
        t,
      ) async {
        await ready0(t, pad);
        for (final before in <List<Widget>>[
          [info, const GlassBarSpacer()],
          [
            const GlassButtonGroup(
              tint: Color(0xFF0088FF),
              items: [GlassBarItem(label: Text('Info'), onPressed: _nothing)],
            ),
          ],
          [
            const GlassButtonGroup(
              kind: GlassKind.clear,
              items: [GlassBarItem(label: Text('Info'), onPressed: _nothing)],
            ),
          ],
        ]) {
          await t.pumpWidget(pair(before: before));
          expect(field(t).size, const Size(44, 44));
          expect(field(t).left - glassOf(t, 'Info').right, 12);
          await t.pumpWidget(const SizedBox());
        }
      });

      testWidgets('turned back on its way it goes on from as wide as it is', (
        t,
      ) async {
        await ready0(t, pad);
        await t.pumpWidget(pair());
        await t.tap(find.bySemanticsLabel('Search').last);
        await t.pump();
        for (var i = 0; i < 9; i++) {
          await t.pump(const Duration(milliseconds: 16));
        }
        final before = field(t).width;
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pump();
        await t.pump(const Duration(milliseconds: 1));
        expect(field(t).width, closeTo(before, 12));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    });

    group('in the middle of the bar', () {
      Widget middle({
        Size size = pad,
        TextDirection way = TextDirection.ltr,
        String title = 'Trees',
      }) => Directionality(
        textDirection: way,
        child: stage(
          Directionality(
            textDirection: way,
            child: TapRegionSurface(
              child: Overlay.wrap(
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      child: GlassNavigationBar(
                        title: Text(title),
                        leading: [button('Back')],
                        trailing: [button('Info')],
                        search: const GlassToolbarSearch(),
                        searchInMiddle: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          size: size,
        ),
      );

      for (final way in TextDirection.values) {
        testWidgets(
          'it fills the bar from the title at the start to the buttons, ${way.name}',
          (t) async {
            await ready0(t, pad);
            await t.pumpWidget(middle(way: way));
            final rtl = way == TextDirection.rtl,
                rest = field(t),
                title = t.getRect(find.text('Trees')),
                back = glassOf(t, 'Back'),
                info = glassOf(t, 'Info');
            expect(rest.height, 44);
            if (rtl) {
              expect(back.left - title.right, closeTo(12, .5));
              expect(title.left - rest.right, closeTo(12, .5));
              expect(rest.left - info.right, closeTo(12, .5));
            } else {
              expect(title.left - back.right, closeTo(12, .5));
              expect(rest.left - title.right, closeTo(12, .5));
              expect(info.left - rest.right, closeTo(12, .5));
            }
            // Used, nothing moves, as on Apple's.
            await t.tap(words);
            await t.pumpAndSettle();
            expect((field(t), glassOf(t, 'Info')), (rest, info));
            expect(t.getRect(find.text('Trees')), title);
          },
        );
      }

      testWidgets('a long title gives way to it', (t) async {
        await ready0(t, pad);
        await t.pumpWidget(middle(title: 'Trees of the northern woods ' * 4));
        // Apple's: the two share the room.
        final title = t.getRect(find.textContaining('Trees of'));
        expect(field(t).width, closeTo(title.width, 1));
        expect(t.takeException(), isNull);
      });
    });

    testWidgets('a touch elsewhere ends it as the finger goes up', (t) async {
      await ready0(t, pad);
      await t.pumpWidget(page(const GlassToolbarSearch.button()));
      await t.tap(find.byType(GlassToolbarSearch));
      await t.pumpAndSettle();
      expect(field(t).width, 280);
      final finger = await t.startGesture(const Offset(300, 700));
      await t.pumpAndSettle();
      expect(field(t).width, 280);
      await finger.up();
      await t.pumpAndSettle();
      expect(field(t).width, lessThan(50));
    });

    testWidgets('with larger text its lens on the button stays as large', (
      t,
    ) async {
      await ready0(t, pad);
      Future<Rect> lens(double scale) async {
        await t.pumpWidget(
          page(
            Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: const GlassToolbarSearch.button(),
              ),
            ),
          ),
        );
        final glass = find.ancestor(of: words, matching: find.byType(Glass));
        final signs = find
            .descendant(of: glass.first, matching: find.byType(CustomPaint))
            .evaluate();
        return [
          for (final sign in signs)
            t.getRect(find.byElementPredicate((e) => e == sign)),
        ].firstWhere((r) => (r.width - 25.6).abs() < .1);
      }

      final plain = await lens(1), large = await lens(1.6);
      expect(large.center.dx, closeTo(plain.center.dx, .1));
      expect(large.center.dy, closeTo(plain.center.dy, .6));
      expect(t.takeException(), isNull);
    });

    testWidgets('by the keys the button opens it and gets the focus back', (
      t,
    ) async {
      await ready0(t, pad);
      await t.pumpWidget(page(const GlassToolbarSearch.button()));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(field(t).width, 280);
      expect(t.widget<EditableText>(words).focusNode.hasPrimaryFocus, isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(field(t).width, 44);
      expect(
        FocusManager.instance.primaryFocus!.debugLabel,
        'GlassToolbarSearch button',
      );
    });

    for (final scale in [1.0, 1.6, 3.0]) {
      testWidgets('its words stand in the middle beside the lens, x$scale', (
        t,
      ) async {
        await ready0(t, pad);
        await t.pumpWidget(
          page(
            Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: const GlassToolbarSearch(),
              ),
            ),
          ),
        );
        final glass = field(t);
        final line = t.state<EditableTextState>(words).renderEditable,
            caret = line.getLocalRectForCaret(const TextPosition(offset: 0));
        expect(line.textScaler.scale(1), greaterThan(scale > 1 ? 1.2 : .99));
        expect(
          line.localToGlobal(caret.center).dy,
          closeTo(glass.center.dy, .8),
        );
      });
    }

    testWidgets('without motion it is there at once', (t) async {
      await ready0(t, pad);
      await t.pumpWidget(
        RawMotionScope(
          mode: RawMotionMode.off,
          child: page(const GlassToolbarSearch.button()),
        ),
      );
      await t.tap(find.byType(GlassToolbarSearch));
      await t.pump();
      await t.pump();
      expect(field(t).size, const Size(280, 44));
    });
  });
}

void _nothing() {}
