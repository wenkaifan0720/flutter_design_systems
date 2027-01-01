import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/source.dart' show HeldBy;

import 'scene.dart';

// A row of a menu opens a page, or leaves the one it is on. As Apple's (iOS 27.2) the menu folds back into the bar meanwhile, over both pages,
// for about .3 s, and doesn't go in one frame.
void main() {
  final nav = GlobalKey<NavigatorState>();

  Widget page(int n, {bool button = true}) => Builder(
    builder: (context) {
      void go(Widget page) =>
          Navigator.of(context)
              .push(GlassPageRoute<void>(builder: (_) => page));
      return Stack(
        children: [
          ListView(
            children: [
              Text('This is page $n'),
              const SizedBox(height: 300),
              if (button)
                Center(
                  child: GlassMenu(
                    items: [
                      GlassMenuItem(
                        label: 'From the page',
                        onPressed: () => go(page(n + 1)),
                      ),
                    ],
                    child: const SizedBox(width: 90, child: Text('On it')),
                  ),
                ),
            ],
          ),
          Align(
            alignment: Alignment.topCenter,
            child: GlassNavigationBar(
              title: Text('Title $n'),
              leading: [
                if (n > 0)
                  GlassButtonGroup(
                    items: [
                      GlassBarItem.back(
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
              ],
              trailing: [
                if (button)
                  GlassButtonGroup(
                    items: [
                      GlassBarItem.menu(
                        icon: const Text('M'),
                        semanticLabel: 'More',
                        menu: [
                          GlassMenuItem(
                            label: 'Open',
                            onPressed: () => go(page(n + 1)),
                          ),
                          GlassMenuItem(
                            label: 'Open a bare one',
                            onPressed: () => go(page(n + 1, button: false)),
                          ),
                          GlassMenuItem(
                            label: 'Ask',
                            onPressed: () => showGlassAlert(
                              context,
                              title: 'Sure?',
                              actions: [
                                GlassAlertAction(label: 'OK', onPressed: () {}),
                              ],
                            ),
                          ),
                          GlassMenuItem(
                            label: 'Leave',
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      );
    },
  );

  Future<void> start(WidgetTester t) async {
    await ready(t, size: const Size(390, 800));
    await t.pumpWidget(GlassApp(navigatorKey: nav, home: page(0)));
    nav.currentState!.push(GlassPageRoute<void>(builder: (_) => page(1)));
    await t.pumpAndSettle();
  }

  // Chooses [row] and says where that row is, as the menu goes, every 16 ms.
  Future<List<Rect?>> choose(WidgetTester t, String row) async {
    final words = find.descendant(
      of: find.byWidgetPredicate((w) => '${w.runtimeType}' == 'GlassRow'),
      matching: find.text(row),
    );
    await t.tap(words);
    final at = <Rect?>[];
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 16));
      at.add(words.evaluate().isEmpty ? null : t.getRect(words));
      expect(t.takeException(), isNull);
    }
    return at;
  }

  // It is there for a quarter of a second, and no longer than the page is on its way.
  void folds(List<Rect?> at) {
    final there = at.indexWhere((rect) => rect == null);
    expect(there, inInclusiveRange(15, 30), reason: '$at');
    expect(at.skip(there), everyElement(isNull));
  }

  Future<void> more(WidgetTester t) async {
    await t.tap(find.text('M').last);
    await t.pumpAndSettle();
  }

  testWidgets('as it opens a page it folds back into the bar', (t) async {
    await start(t);
    await more(t);
    final at = await choose(t, 'Open');
    folds(at);
    // The page under it goes to the left, and it stays where the button is.
    for (final rect in at.nonNulls) {
      expect(rect.right, greaterThan(195));
    }
    await t.pumpAndSettle();
    expect(find.text('This is page 2'), findsOne);
  });

  testWidgets('it is drawn over the page that comes, and under an alert', (
    t,
  ) async {
    await start(t);
    Finder over() => find.byWidgetPredicate(
      (w) => w is HeldBy && w.source.size == const Size(390, 800),
    );
    await more(t);
    await t.tap(find.text('Open'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 16));
    await t.pump(const Duration(milliseconds: 84));
    expect(over(), findsOne);
    await t.pumpAndSettle();
    expect(over(), findsNothing);
    await more(t);
    await t.tap(find.text('Ask'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 16));
    await t.pump(const Duration(milliseconds: 84));
    expect(find.text('Ask'), findsOne);
    expect(over(), findsNothing);
    await t.pumpAndSettle();
    expect(find.text('Ask'), findsNothing);
    expect(find.text('Sure?'), findsOne);
  });

  testWidgets('as it leaves the page too', (t) async {
    await start(t);
    await more(t);
    final at = await choose(t, 'Leave');
    folds(at);
    for (final rect in at.nonNulls) {
      expect(rect.left, lessThan(300));
    }
    await t.pumpAndSettle();
    expect(find.text('This is page 0'), findsOne);
  });

  testWidgets('and where the next page has no such button', (t) async {
    await start(t);
    await more(t);
    folds(await choose(t, 'Open a bare one'));
    await t.pumpAndSettle();
    expect(find.text('This is page 2'), findsOne);
  });

  testWidgets("out of a button of the page it follows that", (t) async {
    await start(t);
    await t.tap(find.text('On it').last);
    await t.pumpAndSettle();
    folds(await choose(t, 'From the page'));
    await t.pumpAndSettle();
    expect(find.text('This is page 2'), findsOne);
  });

  testWidgets("Back's menu stays at Back's place", (t) async {
    await start(t);
    await t.longPressAt(const Offset(38, 34));
    await t.pumpAndSettle();
    final at = await choose(t, 'Title 0');
    folds(at);
    await t.pumpAndSettle();
    expect(find.text('This is page 0'), findsOne);
    for (final rect in at.nonNulls) {
      expect(rect.left, lessThan(200));
    }
  });

  testWidgets('open, it folds back under an alert that comes by itself', (
    t,
  ) async {
    await start(t);
    await more(t);
    unawaited(
      showGlassAlert(
        t.element(find.text('This is page 1')),
        title: 'By itself',
        actions: [GlassAlertAction(label: 'OK', onPressed: () {})],
      ),
    );
    final there = <bool>[];
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 16));
      there.add(find.text('Leave').evaluate().isNotEmpty);
      expect(t.takeException(), isNull);
    }
    expect(there.indexOf(false), inInclusiveRange(15, 30));
    await t.pumpAndSettle();
    expect(find.text('By itself'), findsOne);
    expect(find.text('Leave'), findsNothing);
  });

  testWidgets('with Reduce Motion it fades', (t) async {
    await ready(t, size: const Size(390, 800));
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(390, 800),
          disableAnimations: true,
        ),
        child: GlassApp(navigatorKey: nav, home: page(1)),
      ),
    );
    await t.pumpAndSettle();
    await more(t);
    await choose(t, 'Open');
    await t.pumpAndSettle();
    expect(find.text('This is page 2'), findsOne);
    expect(find.text('Leave'), findsNothing);
  });

  // Whether what has the keyboard lies in the page or the alert with these [words].
  bool keysIn(WidgetTester t, String words) =>
      FocusScope.of(t.element(find.text(words))).hasFocus;

  testWidgets('the keyboard goes along to the page that comes, to an alert, '
      'and back with the page that goes', (t) async {
    await start(t);
    await more(t);
    await choose(t, 'Open');
    await t.pumpAndSettle();
    expect(keysIn(t, 'This is page 2'), isTrue);
    await more(t);
    await choose(t, 'Ask');
    await t.pumpAndSettle();
    expect(keysIn(t, 'Sure?'), isTrue);
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    await more(t);
    await choose(t, 'Leave');
    await t.pumpAndSettle();
    expect(keysIn(t, 'This is page 1'), isTrue);
  });

  Future<void> reopens(WidgetTester t, Offset beside, int after) async {
    await more(t);
    await t.tapAt(beside);
    for (var ms = 0; ms < after; ms += 16) {
      await t.pump(const Duration(milliseconds: 16));
    }
    await more(t);
    expect(find.text('Ask').hitTestable(), findsOne, reason: '$after ms');
    await t.tapAt(beside);
    await t.pumpAndSettle();
  }

  testWidgets('closed, its button opens it again whenever it is pressed, on a '
      'page that a menu has opened', (t) async {
    await start(t);
    await more(t);
    await choose(t, 'Open');
    await t.pumpAndSettle();
    for (final after in [100, 300, 500, 700, 900, 1100]) {
      await reopens(t, const Offset(20, 700), after);
    }
  });

  testWidgets('and beside a field of another navigator that has the keyboard', (
    t,
  ) async {
    await ready(t, size: const Size(800, 800));
    Widget pages(Widget page) => Navigator(
      onGenerateRoute: (_) => GlassPageRoute<void>(builder: (_) => page),
    );
    await t.pumpWidget(
      GlassApp(
        home: Row(
          children: [
            Expanded(
              child: pages(
                const Center(child: GlassTextField(autofocus: true)),
              ),
            ),
            Expanded(child: pages(page(0))),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    for (final after in [100, 300, 500, 700, 900, 1100]) {
      await reopens(t, const Offset(500, 700), after);
    }
    expect(
      t.state<EditableTextState>(find.byType(EditableText)).widget.focusNode,
      FocusManager.instance.primaryFocus,
    );
  });
}
