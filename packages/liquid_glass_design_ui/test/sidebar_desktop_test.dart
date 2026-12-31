import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

// A tab view's sidebar beside the page on a desktop, against an NSSplitViewController's sidebar on macOS 27 (220 wide in a window 1,200 by
// 700), filmed closing and opening: it slides out past the window's edge at its full size, and back, in .25 s eased in and out (cubic .42,
// 0, .58, 1); the page's edge stays on its edge and the page is laid out at every frame; the button that hides and shows it stands in one
// place, the sidebar going away under it; a press on the way turns it round from where it is. On an iPad it grows out of the strip as before.
void main() {
  const size = Size(1440, 900), wide = 220.0;
  const names = ['Today', 'Tasks', 'Time', 'Settings'];

  late double inset;
  late int shown;

  Future<void> desk(
    WidgetTester t, {
    TargetPlatform platform = TargetPlatform.macOS,
    TextDirection way = TextDirection.ltr,
    bool still = false,
    Size size = size,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var columns = GlassSplitColumns.all;
    shown = 0;
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: Directionality(
            textDirection: way,
            child: RawPlatformScope(
              platform: platform,
              child: GlassScope(child: child!),
            ),
          ),
        ),
        home: StatefulBuilder(
          builder: (context, setState) => GlassSplitView.tabs(
            columns: columns,
            onColumnsChanged: (c) => setState(() => columns = c),
            sidebar: GlassSidebar<int>.tabs(
              value: 0,
              onChanged: (_) {},
              buttons: [
                GlassButton.round(
                  semanticLabel: 'More',
                  onPressed: () {},
                  icon: const SizedBox.square(dimension: 16),
                ),
              ],
              sections: [
                GlassSidebarSection(
                  items: [
                    for (final (i, name) in names.indexed)
                      GlassSidebarItem(
                        value: i,
                        icon: const SizedBox.square(dimension: 20),
                        label: Text(name),
                      ),
                  ],
                ),
              ],
            ),
            detail: Builder(
              builder: (context) {
                inset = way == TextDirection.ltr
                    ? MediaQuery.paddingOf(context).left
                    : MediaQuery.paddingOf(context).right;
                return Stack(
                  children: [
                    const Positioned.fill(
                      child: ColoredBox(color: Color(0xFFFFFFFF)),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      // The app's own Show Sidebar, as a page's bar has it where the sidebar is hidden.
                      child: GlassNavigationBar(
                        title: const Text('Proof the studio map'),
                        leading: [
                          if (columns == GlassSplitColumns.detailOnly)
                            GlassButtonGroup(
                              items: [
                                GlassBarItem.sidebar(
                                  onPressed: () {
                                    shown++;
                                    setState(
                                      () => columns = GlassSplitColumns.all,
                                    );
                                  },
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  final side = find.byType(GlassSidebar<int>);
  Finder toggle() => find.bySemanticsLabel(RegExp(r'^(Show|Hide) Sidebar$'));
  Rect pane(WidgetTester t) => t.getRect(side);

  // How far out it is, 0 to 1, by where it lies.
  double out(WidgetTester t, {bool rtl = false}) => side.evaluate().isEmpty
      ? 0
      : rtl
      ? (size.width - pane(t).left) / wide
      : pane(t).right / wide;

  // Frame by frame, 10 ms apart, for [ms]: how far out it is, its width, the page's inset, the toggle's place and the title's start.
  Future<
    List<({double out, double width, double inset, Rect toggle, double title})>
  >
  run(WidgetTester t, int ms, {bool rtl = false}) async {
    final seen =
        <
          ({double out, double width, double inset, Rect toggle, double title})
        >[];
    for (var at = 0; at <= ms; at += 10) {
      expect(toggle(), findsOneWidget, reason: 'at $at ms');
      seen.add((
        out: out(t, rtl: rtl),
        width: side.evaluate().isEmpty ? wide : pane(t).width,
        inset: inset,
        toggle: t.getRect(toggle()),
        title: t.getRect(find.text('Proof the studio map')).left,
      ));
      await t.pump(const Duration(milliseconds: 10));
    }
    return seen;
  }

  void expectAsAMac(
    List<({double out, double width, double inset, Rect toggle, double title})>
    seen, {
    required bool opening,
  }) {
    for (final (i, f) in seen.indexed) {
      final ms = i * 10.0;
      // Eased in and out over .25 s, from the first frame.
      final p = Curves.easeInOut.transform((ms / 250).clamp(0.0, 1.0));
      expect(
        f.out,
        moreOrLessEquals(opening ? p : 1 - p, epsilon: .061),
        reason: '$ms ms',
      );
      // Its size never changes, and the page's edge is on its edge.
      expect(f.width, wide, reason: '$ms ms');
      expect(
        f.inset,
        moreOrLessEquals(f.out * wide, epsilon: .01),
        reason: '$ms ms',
      );
      // The button stands still; the title keeps off it.
      expect(f.toggle, seen.first.toggle, reason: '$ms ms');
    }
  }

  testWidgets(
    'on a Mac it slides out past the window\'s edge at its full size and back, the page on its edge, under one button',
    (t) async {
      await desk(t);
      expect(out(t), 1);
      final open = t.getRect(toggle());
      expect(find.bySemanticsLabel('Hide Sidebar'), findsOneWidget);
      // The More button stays in the head, at its end.
      expect(
        t.getRect(find.bySemanticsLabel('More')).right,
        greaterThan(wide - 40),
      );
      await t.tap(toggle());
      await t.pump();
      final closing = await run(t, 260);
      expectAsAMac(closing, opening: false);
      await t.pumpAndSettle();
      expect(side, findsNothing);
      expect(inset, 0);
      // Closed, the same button in the same place shows it, and the bar's own gives way to it.
      expect(find.bySemanticsLabel('Show Sidebar'), findsOneWidget);
      expect(t.getRect(toggle()), open);
      for (final f in closing) {
        expect(f.title, greaterThanOrEqualTo(open.right + 8 - .01));
      }
      await t.tap(toggle());
      await t.pump();
      final opening = await run(t, 260);
      expectAsAMac(opening, opening: true);
      expect(shown, 0);
      await t.pumpAndSettle();
      expect(out(t), 1);
      expect(t.getRect(toggle()), open);
    },
  );

  for (final way in TextDirection.values) {
    testWidgets(
      'Tab comes to Hide Sidebar first, as it stands, then to the head and the chosen place, in the accent only there: ${way.name}',
      (t) async {
        await desk(t, way: way);
        final stops = {
          'Hide Sidebar': toggle(),
          'More': find.bySemanticsLabel('More'),
          'Today': find.text('Today'),
        };
        bool accent() => t
            .widgetList<DecoratedBox>(
              find.ancestor(
                of: find.text('Today'),
                matching: find.byType(DecoratedBox),
              ),
            )
            .any(
              (box) => switch (box.decoration) {
                ShapeDecoration(:final color) =>
                  color == const Color(0xFF0070F5),
                _ => false,
              },
            );
        Future<(String?, bool)> step({bool back = false}) async {
          if (back) await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          if (back) await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          await t.pumpAndSettle();
          final at = FocusManager.instance.primaryFocus!.rect;
          return (
            stops.entries
                .where((e) => at.contains(t.getCenter(e.value)))
                .firstOrNull
                ?.key,
            accent(),
          );
        }

        expect(await step(), ('Hide Sidebar', false));
        final hide = FocusManager.instance.primaryFocus!;
        expect(await step(), ('More', false));
        expect(await step(), ('Today', true));
        expect(await step(back: true), ('More', false));
        expect(await step(back: true), ('Hide Sidebar', false));
        // Straight from the place to Hide Sidebar, too.
        expect(await step(), ('More', false));
        expect(await step(), ('Today', true));
        hide.requestFocus();
        await t.pumpAndSettle();
        expect(accent(), isFalse);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }

  testWidgets(
    'a press on its way turns it round from where it is, the rest in .25 s, without a jump',
    (t) async {
      await desk(t);
      await t.tap(toggle());
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      final from = out(t);
      expect(from, inExclusiveRange(.3, .9));
      await t.tap(toggle());
      await t.pump();
      final back = await run(t, 260);
      var step = 0.0;
      for (var i = 1; i < back.length; i++) {
        step = (back[i].out - back[i - 1].out).abs() > step
            ? (back[i].out - back[i - 1].out).abs()
            : step;
      }
      // From where it was, never further in than that, at most a step of a whole way (.25 s: 7 percent in 10 ms at its quickest).
      expect(back.first.out, moreOrLessEquals(from, epsilon: .02));
      expect(
        back.map((f) => f.out).reduce((a, b) => a < b ? a : b),
        greaterThanOrEqualTo(from - .02),
      );
      expect(step, lessThan(.075));
      expect(back.last.out, 1);
      await t.pumpAndSettle();
      expect(out(t), 1);
    },
  );

  testWidgets('right to left it slides out past the right edge', (t) async {
    await desk(t, way: TextDirection.rtl);
    final open = t.getRect(toggle());
    expect(open.right, greaterThan(size.width - 60));
    await t.tap(toggle());
    await t.pump();
    final closing = await run(t, 260, rtl: true);
    expectAsAMac(closing, opening: false);
    await t.pumpAndSettle();
    expect(t.getRect(toggle()), open);
  });

  testWidgets('with Reduce Motion it is there or gone at once', (t) async {
    await desk(t, still: true);
    await t.tap(toggle());
    await t.pump();
    expect(side, findsNothing);
    expect(inset, 0);
    await t.tap(toggle());
    await t.pump();
    expect(out(t), 1);
  });

  testWidgets(
    'on an iPad it still grows out of its place, with Hide Sidebar in its head',
    (t) async {
      await desk(t, platform: TargetPlatform.iOS, size: const Size(1194, 834));
      expect(find.bySemanticsLabel('Hide Sidebar'), findsOneWidget);
      // The head's, at its end, beside More.
      expect(
        t.getRect(find.bySemanticsLabel('Hide Sidebar')).left,
        greaterThan(t.getRect(find.bySemanticsLabel('More')).left),
      );
      await t.tap(find.bySemanticsLabel('Hide Sidebar'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 60));
      // Not a slide at its full size: its glass goes up into its corner.
      final glass = t.getRect(
        find.descendant(of: side, matching: find.byType(Glass)).first,
      );
      expect(glass.height, lessThan(834 - 100));
      expect(glass.left, lessThanOrEqualTo(0));
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel('Hide Sidebar'), findsNothing);
    },
  );

  // A split view whose sidebar is hidden, [page] on it.
  Future<void> hidden(
    WidgetTester t,
    Widget page, {
    TextDirection way = TextDirection.ltr,
    GlassSplitColumns columns = GlassSplitColumns.detailOnly,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, _) => Overlay.wrap(
          child: Directionality(
            textDirection: way,
            child: RawPlatformScope(
              platform: TargetPlatform.macOS,
              child: GlassScope(
                child: GlassSplitView.tabs(
                  columns: columns,
                  onColumnsChanged: (_) {},
                  sidebar: GlassSidebar<int>.tabs(
                    value: 0,
                    onChanged: (_) {},
                    sections: const [
                      GlassSidebarSection(
                        items: [
                          GlassSidebarItem(
                            value: 0,
                            icon: SizedBox.square(dimension: 20),
                            label: Text('Today'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  detail: page,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Widget back() => GlassButtonGroup(
    items: [GlassBarItem.back(onPressed: () {}, semanticLabel: 'Back')],
  );

  testWidgets('a page that changes leaves the sidebar where it is', (t) async {
    await desk(t);
    final bar = find.byType(GlassNavigationBar);
    for (final (now, edge) in [('hidden', 0.0), ('shown', wide)]) {
      await t.tap(toggle());
      await t.pumpAndSettle();
      expect(inset, edge, reason: now);
      // The view is built anew, as by an app that shows another tab's page.
      t
          .state<State<StatefulBuilder>>(find.byType(StatefulBuilder).first)
          // ignore: invalid_use_of_protected_member
          .setState(() {});
      for (var i = 0; i < 4; i++) {
        await t.pump(const Duration(milliseconds: 60));
        expect(inset, edge, reason: '$now, ${60 * (i + 1)} ms');
      }
    }
    expect(bar, findsOneWidget);
  });

  for (final way in TextDirection.values) {
    testWidgets(
      'what a bar has at its start comes after the button, ${way.name}',
      (t) async {
        final rtl = way == TextDirection.rtl;
        double from(Rect r) => rtl ? size.width - r.right : r.left;
        double to(Rect r) => rtl ? size.width - r.left : r.right;
        Widget bar(List<Widget> leading) => Align(
          alignment: Alignment.topCenter,
          child: GlassNavigationBar(leading: leading),
        );
        // The button's glass ends at 46, and the next comes 8 after it.
        await hidden(t, bar(const [Text('Today')]), way: way);
        expect(from(t.getRect(find.text('Today').last)), 54);
        await hidden(t, bar([back()]), way: way);
        expect(from(t.getRect(find.byType(GlassButtonGroup).first)), 54);
        // Beside the sidebar the bar starts at the page's own edge.
        await hidden(
          t,
          bar(const [Text('Words')]),
          way: way,
          columns: GlassSplitColumns.all,
        );
        expect(from(t.getRect(find.text('Words'))), wide + 10);
        expect(to(t.getRect(toggle())), lessThan(54));
      },
    );
  }

  testWidgets(
    'on a list with a page beside it the list alone keeps off the button',
    (t) async {
      await hidden(
        t,
        const GlassSplitPage(
          content: Align(
            alignment: Alignment.topCenter,
            child: GlassNavigationBar(leading: [Text('List')]),
          ),
          detail: Align(
            alignment: Alignment.topCenter,
            child: GlassNavigationBar(leading: [Text('Page')]),
          ),
        ),
      );
      expect(t.getRect(find.text('List')).left, 54);
      expect(t.getRect(find.text('Page')).left, 340 + 10);
    },
  );

  testWidgets('tabs along the top have no second button for it', (t) async {
    await hidden(
      t,
      Align(
        alignment: Alignment.topCenter,
        child: GlassTabBar.strip(
          index: 0,
          onChanged: (_) {},
          onShowSidebar: () {},
          tabs: const [
            GlassTab(label: 'Today'),
            GlassTab(label: 'Tasks'),
          ],
        ),
      ),
    );
    expect(toggle(), findsOneWidget);
  });

  // A plain split view, with a list beside the page or without.
  Future<void> plain(
    WidgetTester t, {
    TargetPlatform platform = TargetPlatform.macOS,
    bool list = false,
    Size size = size,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var columns = GlassSplitColumns.all;
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => RawPlatformScope(
          platform: platform,
          child: GlassScope(child: child!),
        ),
        home: StatefulBuilder(
          builder: (context, setState) => GlassSplitView(
            columns: columns,
            onColumnsChanged: (c) => setState(() => columns = c),
            sidebar: GlassSidebar<int>(
              title: const Text('Mail'),
              value: 0,
              onChanged: (_) {},
              sections: [
                GlassSidebarSection(
                  items: [
                    for (final (i, name) in names.indexed)
                      GlassSidebarItem(
                        value: i,
                        icon: const SizedBox.square(dimension: 20),
                        label: Text(name),
                      ),
                  ],
                ),
              ],
            ),
            content: list
                ? const Stack(
                    children: [
                      Positioned.fill(
                        child: ColoredBox(color: Color(0xFFF2F2F7)),
                      ),
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: GlassNavigationBar(title: Text('Inbox')),
                      ),
                    ],
                  )
                : null,
            detail: Builder(
              builder: (context) {
                inset = MediaQuery.paddingOf(context).left;
                return const Stack(
                  children: [
                    Positioned.fill(
                      child: ColoredBox(color: Color(0xFFFFFFFF)),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: GlassNavigationBar(
                        title: Text('Proof the studio map'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets(
    'a plain split view on a Mac slides its sidebar as a tab view\'s, under the same one button',
    (t) async {
      await plain(t);
      final open = t.getRect(toggle());
      expect(find.bySemanticsLabel('Hide Sidebar'), findsOneWidget);
      // Its head's title keeps off it.
      expect(
        t.getRect(find.text('Mail')).left,
        greaterThanOrEqualTo(open.right),
      );
      await t.tap(toggle());
      await t.pump();
      final closing = await run(t, 260);
      expectAsAMac(closing, opening: false);
      await t.pumpAndSettle();
      expect(side, findsNothing);
      expect(inset, 0);
      // The page's bar has no Show Sidebar of its own: the one button is it, in its place.
      expect(find.bySemanticsLabel('Show Sidebar'), findsOneWidget);
      expect(t.getRect(toggle()), open);
      for (final f in closing) {
        expect(f.title, greaterThanOrEqualTo(open.right + 8 - .01));
      }
      await t.tap(toggle());
      await t.pump();
      expectAsAMac(await run(t, 260), opening: true);
    },
  );

  testWidgets(
    'beside a list, the list goes with the sidebar\'s edge, and the one button brings the sidebar back',
    (t) async {
      await plain(t, list: true);
      final open = t.getRect(toggle()), inbox = find.text('Inbox');
      await t.tap(toggle());
      await t.pump();
      for (var ms = 0; ms <= 250; ms += 10) {
        final p = Curves.easeInOut.transform(ms / 250);
        expect(
          out(t),
          moreOrLessEquals(1 - p, epsilon: .061),
          reason: '$ms ms',
        );
        // Gone once it is all the way back.
        if (side.evaluate().isNotEmpty) expect(pane(t).width, wide);
        expect(
          t.getRect(inbox).left,
          greaterThanOrEqualTo(open.right + 8 - .01),
        );
        expect(t.getRect(toggle()), open);
        await t.pump(const Duration(milliseconds: 10));
      }
      await t.pumpAndSettle();
      // The list stays, at the window's start, its bar's title off the button.
      expect(inbox, findsOneWidget);
      expect(find.bySemanticsLabel('Show Sidebar'), findsOneWidget);
      await t.tap(toggle());
      await t.pumpAndSettle();
      expect(out(t), 1);
    },
  );

  testWidgets(
    'a plain split view on an iPad keeps its way: Hide Sidebar in its head, Show Sidebar on the page\'s bar',
    (t) async {
      await plain(t, platform: TargetPlatform.iOS, size: const Size(1194, 834));
      final hide = find.bySemanticsLabel('Hide Sidebar');
      expect(find.descendant(of: side, matching: hide), findsOneWidget);
      final open = pane(t).right;
      await t.tap(hide);
      await t.pump();
      await t.pump(const Duration(milliseconds: 58));
      // Quickest at first, not eased in: more than a third of the way after 58 ms.
      expect(pane(t).right / open, lessThan(.7));
      await t.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(GlassNavigationBar),
          matching: find.bySemanticsLabel('Show Sidebar'),
        ),
        findsOneWidget,
      );
    },
  );

  // Hidden in a window of these widths, the bar's words keep off the one button, and there is one Show Sidebar to Tab to and to hear.
  for (final width in [1024.0, 1200.0, 1400.0]) {
    for (final list in [false, true]) {
      testWidgets(
        'hidden in a window ${width.round()} wide${list ? ' beside a list' : ''}, the title keeps off the one button, there once',
        (t) async {
          final handle = t.ensureSemantics();
          await plain(t, list: list, size: Size(width, 900));
          await t.tap(toggle());
          await t.pumpAndSettle();
          final button = t.getRect(toggle());
          final title = t.getRect(
            find.text(list ? 'Inbox' : 'Proof the studio map'),
          );
          expect(title.left, greaterThanOrEqualTo(button.right + 8 - .01));
          expect(title.overlaps(button), isFalse);
          expect(find.bySemanticsLabel('Show Sidebar'), findsOneWidget);
          handle.dispose();
        },
      );
    }
  }
}
