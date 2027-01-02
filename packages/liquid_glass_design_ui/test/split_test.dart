import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// The numbers are Apple's, from our captures of SwiftUI's split views, sidebar and inspector on the iPadOS 27.2 simulator, an iPad Pro
// 11-inch: 1210 by 834 points in landscape, 834 by 1210 upright.
void main() {
  const wide = Size(1210, 834), tall = Size(834, 1210);

  // The column it goes to comes first in its name.
  final back = RegExp(r'(^|, )Back$');

  Future<void> pad(
    WidgetTester t,
    Widget home, {
    Size size = wide,
    TextDirection way = TextDirection.ltr,
    bool contrast = false,
    double text = 1,
    EdgeInsets safe = const EdgeInsets.only(bottom: 20),
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: safe,
            highContrast: contrast,
            textScaler: TextScaler.linear(text),
          ),
          child: Directionality(
            textDirection: way,
            child: GlassScope(child: child!),
          ),
        ),
        home: home,
      ),
    );
    await t.pumpAndSettle();
  }

  Widget page({List<Widget> trailing = const []}) => Stack(
    children: [
      const Positioned.fill(
        child: ColoredBox(key: Key('page'), color: Color(0xFFFFFFFF)),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: 0,
        child: GlassNavigationBar(
          title: const Text('Coast'),
          trailing: trailing,
        ),
      ),
    ],
  );

  GlassButtonGroup share() => GlassButtonGroup(
    items: [
      GlassBarItem(
        icon: const SizedBox.square(dimension: 24),
        semanticLabel: 'Share',
        onPressed: () {},
      ),
    ],
  );

  late List<int> chosen;
  setUp(() => chosen = []);

  Widget sidebar({
    int value = 0,
    Set<int> off = const {},
    ValueChanged<int>? onChanged,
  }) => GlassSidebar<int>(
    title: const Text('Mail'),
    value: value,
    onChanged: onChanged ?? chosen.add,
    sections: [
      GlassSidebarSection(
        items: [
          for (final (i, name) in [
            'Inbox',
            'Drafts',
            'Sent',
            'Flagged',
            'Archive',
            'Trash',
          ].indexed)
            GlassSidebarItem(
              value: i,
              icon: const SizedBox.square(dimension: 24),
              label: Text(name),
              enabled: !off.contains(i),
            ),
        ],
      ),
      GlassSidebarSection(
        title: const Text('Folders'),
        items: [
          for (final (i, name) in ['Work', 'Travel', 'Receipts'].indexed)
            GlassSidebarItem(
              value: 6 + i,
              icon: const SizedBox.square(dimension: 24),
              label: Text(name),
            ),
        ],
      ),
    ],
  );

  // The chosen place's capsule: in the system's blue, a colour of the column behind it.
  Finder capsule() => find.ancestor(
    of: find.text('Inbox'),
    matching: find.byType(BackdropFilter),
  );
  bool vibrant(WidgetTester t, String words) => find
      .ancestor(of: find.text(words), matching: find.byType(BackdropFilter))
      .evaluate()
      .isNotEmpty;

  testWidgets(
    'with larger text the places grow to their words, their symbols more slowly, the title no more than a bar\'s',
    (t) async {
      // Short words, as the test's font is wider than any (a square a letter).
      Widget side() => GlassSidebar<int>(
        title: const Text('Mail'),
        value: 0,
        onChanged: chosen.add,
        sections: [
          GlassSidebarSection(
            items: [
              for (final (i, name) in ['In', 'Out', 'Flagged'].indexed)
                GlassSidebarItem(
                  value: i,
                  icon: Builder(
                    builder: (context) => SizedBox.square(
                      key: Key('symbol $name'),
                      dimension: IconTheme.of(context).size,
                    ),
                  ),
                  label: Text(name),
                ),
            ],
          ),
        ],
      );
      double symbol(String name) =>
          t.getSize(find.byKey(Key('symbol $name'))).width;
      // The second accessibility size, 33 points for 17: places 61.5 apart (the words' line and 11 above and below), symbols 36.5 for 24, the
      // title 21 points.
      await pad(
        t,
        GlassSplitView(sidebar: side(), detail: page()),
        text: 33 / 17,
      );
      var line = t.getSize(find.text('Out')).height;
      expect(line, closeTo(33 * 1.2, .5));
      expect(
        t
            .getRect(
              find.ancestor(
                of: find.text('In'),
                matching: find.byType(BackdropFilter),
              ),
            )
            .height,
        closeTo(line + 22, .01),
      );
      expect(
        t.getCenter(find.text('Out')).dy - t.getCenter(find.text('In')).dy,
        closeTo(line + 22, .01),
      );
      expect(symbol('Out'), closeTo(36.5, .01));
      expect(t.getSize(find.text('Mail')).height, closeTo(21 * 1.2, .5));
      // The largest, 53 points: one line 85.5 high, symbols 40.3, the title still 21; words too long for a line go on to the next, with the
      // place as tall as they are and none cut short.
      await pad(
        t,
        GlassSplitView(sidebar: side(), detail: page()),
        text: 53 / 17,
      );
      line = t.getSize(find.text('Out')).height;
      expect(line, closeTo(53 * 1.2, .5));
      expect(
        t
            .getRect(
              find.ancestor(
                of: find.text('In'),
                matching: find.byType(BackdropFilter),
              ),
            )
            .height,
        closeTo(line + 22, .01),
      );
      expect(symbol('Out'), closeTo(40.3, .01));
      expect(t.getSize(find.text('Mail')).height, closeTo(21 * 1.2, .5));
      final words = t.getSize(find.text('Flagged')).height;
      expect(words, greaterThan(line * 1.5));
      expect(
        t
            .widget<RichText>(
              find.descendant(
                of: find.text('Flagged'),
                matching: find.byType(RichText),
              ),
            )
            .overflow,
        isNot(TextOverflow.ellipsis),
      );
      expect(
        t.getCenter(find.text('Flagged')).dy - t.getCenter(find.text('Out')).dy,
        closeTo((line + 22) / 2 + (words + 22) / 2, .01),
      );
    },
  );

  testWidgets(
    'beside one column the sidebar is 320 wide: its head 64, places 52 apart, the chosen one on the accent 16 in',
    (t) async {
      await pad(t, GlassSplitView(sidebar: sidebar(), detail: page()));
      expect(t.getRect(capsule()), const Rect.fromLTRB(16, 64, 304, 116));
      expect(t.getCenter(find.text('Mail')).dy, 32);
      expect(t.getCenter(find.text('Mail')).dx, 160);
      // The toggle: a circle of 44, 10 from the top and the end (266 to 310, 10 to 54); its button lies 4 inside.
      expect(
        t.getRect(find.bySemanticsLabel('Hide Sidebar')),
        const Rect.fromLTRB(270, 14, 306, 50),
      );
      // Drafts 116 to 168; after six places the heading takes 54 (Work 430 to 482).
      expect(t.getCenter(find.text('Drafts')).dy, 142);
      expect(t.getCenter(find.text('Work')).dy, 456);
      expect(t.getTopLeft(find.text('Drafts')).dx, 66.5);
      // The page goes on under the sidebar; its bar starts after it, its buttons 10 from the top and the end.
      expect(t.getRect(find.byKey(const Key('page'))).left, 0);
      expect(t.getCenter(find.text('Coast')), const Offset(765, 32));
      expect(find.bySemanticsLabel('Show Sidebar'), findsNothing);
    },
  );

  testWidgets(
    'a place is chosen as the finger lets go, by Enter, not where it is off',
    (t) async {
      await pad(
        t,
        GlassSplitView(
          sidebar: sidebar(off: {3}),
          detail: page(),
        ),
      );
      final at = t.getCenter(find.text('Sent'));
      final finger = await t.startGesture(at);
      await t.pump(const Duration(milliseconds: 1200));
      expect(chosen, isEmpty);
      await finger.up();
      await t.tap(find.text('Flagged'));
      expect(chosen, [2]);
      final semantics = t.ensureSemantics();
      expect(
        t.getSemantics(find.text('Inbox')),
        isSemantics(
          isSelected: true,
          isButton: true,
          isEnabled: true,
          hasTapAction: true,
          label: 'Inbox',
        ),
      );
      expect(
        t.getSemantics(find.text('Flagged')),
        isSemantics(isSelected: false, isEnabled: false),
      );
      semantics.dispose();
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      expect(chosen.length, 2);
    },
  );

  testWidgets(
    'Hide Sidebar leaves the page alone, its bar starting with Show Sidebar',
    (t) async {
      final columns = <GlassSplitColumns>[];
      await pad(
        t,
        GlassSplitView(
          sidebar: sidebar(),
          detail: page(),
          onColumnsChanged: columns.add,
        ),
      );
      await t.tap(find.bySemanticsLabel('Hide Sidebar'));
      await t.pumpAndSettle();
      expect(columns, [GlassSplitColumns.detailOnly]);
      expect(find.text('Inbox'), findsNothing);
      expect(
        t.getRect(find.bySemanticsLabel('Show Sidebar')),
        const Rect.fromLTRB(14, 14, 50, 50),
      );
    },
  );

  testWidgets(
    'an upright iPad starts with the sidebar beside the page, or with the list, a small one with the page alone',
    (t) async {
      const mini = Size(744, 1133);
      Future<(bool, bool)> shows(Size size, {required bool list}) async {
        await t.pumpWidget(const SizedBox());
        await pad(
          t,
          GlassSplitView(
            sidebar: sidebar(),
            content: list ? const Text('Letters') : null,
            detail: page(),
          ),
          size: size,
        );
        return (
          find.text('Inbox').evaluate().isNotEmpty,
          find.text('Letters').evaluate().isNotEmpty,
        );
      }

      expect(await shows(mini, list: false), (true, false));
      expect(await shows(tall, list: false), (true, false));
      expect(t.getRect(capsule()).right, 304);
      expect(await shows(mini, list: true), (false, false));
      expect(await shows(tall, list: true), (false, true));
      expect(await shows(wide, list: true), (true, true));
      expect(await shows(const Size(640, 900), list: false), (false, false));
    },
  );

  testWidgets(
    'Show Sidebar brings the sidebar beside an upright page, sliding in as the page narrows',
    (t) async {
      await pad(
        t,
        GlassSplitView(
          columns: GlassSplitColumns.detailOnly,
          sidebar: sidebar(),
          detail: page(),
        ),
        size: tall,
      );
      expect(find.text('Inbox'), findsNothing);
      expect(t.getCenter(find.text('Coast')).dx, 417);
      await t.tap(find.bySemanticsLabel('Show Sidebar'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 105));
      // 64 percent of the way at 105 ms (Apple: the sidebar's edge 128 of 320 at 57 ms, 240 at 128).
      expect(
        t.getRect(capsule()).right,
        moreOrLessEquals(
          304 - 320 * (1 - Curves.easeOutCubic.transform(105 / 350)),
          epsilon: .5,
        ),
      );
      await t.pumpAndSettle();
      expect(t.getRect(capsule()), const Rect.fromLTRB(16, 64, 304, 116));
      expect(t.getCenter(find.text('Coast')).dx, 577);
      expect(find.bySemanticsLabel('Show Sidebar'), findsNothing);
      await t.tap(find.bySemanticsLabel('Hide Sidebar'));
      await t.pumpAndSettle();
      expect(find.text('Inbox'), findsNothing);
    },
  );

  testWidgets(
    'with three columns Hide Sidebar leaves the list and the page, Show Sidebar on the list brings it back',
    (t) async {
      const list = Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: GlassNavigationBar(title: Text('Inbox list')),
          ),
        ],
      );
      await pad(
        t,
        GlassSplitView(sidebar: sidebar(), content: list, detail: page()),
      );
      await t.tap(find.bySemanticsLabel('Hide Sidebar'));
      await t.pumpAndSettle();
      expect(find.text('Inbox'), findsNothing);
      expect(
        t.getRect(find.bySemanticsLabel('Show Sidebar')),
        const Rect.fromLTRB(14, 14, 50, 50),
      );
      expect(t.getCenter(find.text('Inbox list')).dx, 170);
      expect(t.getCenter(find.text('Coast')).dx, 775);
      await t.tap(find.bySemanticsLabel('Show Sidebar'));
      await t.pumpAndSettle();
      expect(t.getCenter(find.text('Inbox list')).dx, 450);
    },
  );

  testWidgets(
    'beside two columns the sidebar is 280, the list 340, the page after them',
    (t) async {
      await pad(
        t,
        GlassSplitView(
          sidebar: sidebar(),
          content: const ColoredBox(key: Key('list'), color: Color(0xFFFFFFFF)),
          detail: page(),
        ),
      );
      expect(t.getRect(capsule()), const Rect.fromLTRB(16, 64, 264, 116));
      expect(
        t.getRect(find.byKey(const Key('list'))),
        const Rect.fromLTRB(280, 0, 620, 834),
      );
      expect(
        t.getRect(find.byKey(const Key('page'))),
        const Rect.fromLTRB(620, 0, 1210, 834),
      );
    },
  );

  testWidgets(
    'the page reads a padding that clears the sidebar, as a safe area: at the start, by its width, upright too',
    (t) async {
      late EdgeInsets seen;
      Widget probe() => Builder(
        builder: (context) {
          seen = MediaQuery.paddingOf(context);
          return page();
        },
      );
      await pad(t, GlassSplitView(sidebar: sidebar(), detail: probe()));
      expect(seen, const EdgeInsets.only(left: 320, bottom: 20));
      await t.tap(find.bySemanticsLabel('Hide Sidebar'));
      await t.pumpAndSettle();
      expect(seen, const EdgeInsets.only(bottom: 20));
      // Another view, whose sidebar nobody has hidden.
      await t.pumpWidget(const SizedBox());
      await pad(
        t,
        GlassSplitView(sidebar: sidebar(), detail: probe()),
        way: TextDirection.rtl,
      );
      expect(seen, const EdgeInsets.only(right: 320, bottom: 20));
      await pad(
        t,
        GlassSplitView(sidebar: sidebar(), detail: probe()),
        size: tall,
      );
      expect(seen, const EdgeInsets.only(left: 320, bottom: 20));
    },
  );

  testWidgets('right to left the sidebar lies along the right', (t) async {
    await pad(
      t,
      GlassSplitView(sidebar: sidebar(), detail: page()),
      way: TextDirection.rtl,
    );
    expect(t.getRect(capsule()), const Rect.fromLTRB(906, 64, 1194, 116));
    expect(
      t.getRect(find.bySemanticsLabel('Hide Sidebar')),
      const Rect.fromLTRB(904, 14, 940, 50),
    );
  });

  // An iPhone 17 Pro upright, as the stack was recorded.
  const phone = Size(402, 874), island = EdgeInsets.only(top: 62, bottom: 34);
  Rect rowOf(WidgetTester t, String words) => t.getRect(
    find.ancestor(
      of: find.text(words, skipOffstage: false),
      matching: find.byType(GlassListRow, skipOffstage: false),
    ),
  );
  // How grey a place's row is held: none at 0, as held down at 1.
  double grey(WidgetTester t, String words) {
    final paint = t.widget<CustomPaint>(
      find.descendant(
        of: find.ancestor(
          of: find.text(words, skipOffstage: false),
          matching: find.byType(GlassListRow, skipOffstage: false),
        ),
        matching: find.byWidgetPredicate(
          (w) =>
              w is CustomPaint &&
              w.painter.runtimeType.toString() == '_HeldPainter',
          skipOffstage: false,
        ),
      ),
    );
    return ((paint.painter! as dynamic).held as Animation<double>).value.clamp(
      0.0,
      1.0,
    );
  }

  testWidgets(
    'on a narrow screen the columns are a stack, the sidebar first: an inset list under its large title',
    (t) async {
      await pad(
        t,
        GlassSplitView(sidebar: sidebar(), detail: page()),
        size: phone,
        safe: island,
      );
      expect(find.text('Coast'), findsNothing);
      expect(find.text('Mail'), findsWidgets);
      expect(find.bySemanticsLabel('Show Sidebar'), findsNothing);
      expect(find.bySemanticsLabel('Hide Sidebar'), findsNothing);
      expect(find.bySemanticsLabel(back), findsNothing);
      // Apple's first card from 168, 16 in, its places 52 apart, their words 60 into the card after an icon centred 32 in.
      expect(rowOf(t, 'Inbox').top, 168);
      expect(rowOf(t, 'Inbox').left, 16);
      expect(t.getRect(find.text('Inbox')).left, 76);
      expect(rowOf(t, 'Drafts').top, 220);
      // A section's heading over its card.
      expect(find.text('Folders'), findsOneWidget);
    },
  );

  testWidgets(
    'a place brings its page up over the sidebar; Back, a swipe from the leading edge and the system\'s back take it back',
    (t) async {
      await pad(
        t,
        GlassSplitView(sidebar: sidebar(), detail: page()),
        size: phone,
        safe: island,
      );
      await t.tap(find.text('Drafts'));
      await t.pumpAndSettle();
      expect(chosen, [1]);
      expect(find.text('Coast'), findsOneWidget);
      expect(find.text('Inbox'), findsNothing);
      // Back starts the page's bar.
      expect(
        t.getRect(find.bySemanticsLabel(back)).left,
        lessThan(t.getRect(find.text('Coast')).left),
      );
      await t.tap(find.bySemanticsLabel(back));
      await t.pumpAndSettle();
      expect(find.text('Coast'), findsNothing);
      expect(find.text('Inbox'), findsOneWidget);

      await t.tap(find.text('Sent'));
      await t.pumpAndSettle();
      expect(chosen, [1, 2]);
      await t.dragFrom(const Offset(4, 500), const Offset(320, 0));
      await t.pumpAndSettle();
      expect(find.text('Coast'), findsNothing);
      expect(find.text('Inbox'), findsOneWidget);

      await t.tap(find.text('Inbox'));
      await t.pumpAndSettle();
      expect(find.text('Coast'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Coast'), findsNothing);
      expect(find.text('Inbox'), findsOneWidget);
    },
  );

  testWidgets(
    'the place whose page is up stays grey under it, the grey going as the page goes back, under a finger too',
    (t) async {
      var box = 0;
      await pad(
        t,
        StatefulBuilder(
          builder: (context, set) => GlassSplitView(
            sidebar: sidebar(value: box, onChanged: (v) => set(() => box = v)),
            detail: page(),
          ),
        ),
        size: phone,
        safe: island,
      );
      await t.tap(find.text('Drafts'));
      await t.pumpAndSettle();
      expect(grey(t, 'Drafts'), 1);
      expect(grey(t, 'Inbox'), 0);
      // A finger takes the page part of the way back: the grey follows it.
      final finger = await t.startGesture(const Offset(4, 500));
      await finger.moveBy(const Offset(40, 0));
      await finger.moveBy(const Offset(120, 0));
      await t.pump();
      final half = grey(t, 'Drafts');
      expect(half, inExclusiveRange(.3, .9));
      await finger.moveBy(const Offset(-150, 0));
      await t.pump();
      expect(grey(t, 'Drafts'), greaterThan(half));
      await finger.up();
      await t.pumpAndSettle();
      expect(find.text('Coast'), findsOneWidget);
      expect(grey(t, 'Drafts'), 1);
      await t.tap(find.bySemanticsLabel(back));
      await t.pump();
      await t.pump(const Duration(milliseconds: 60));
      expect(grey(t, 'Drafts'), inExclusiveRange(0, 1));
      await t.pumpAndSettle();
      expect(grey(t, 'Drafts'), 0);
    },
  );

  testWidgets(
    'a column of the app\'s own brings up the next with GlassSplitView.showNext',
    (t) async {
      await pad(
        t,
        GlassSplitView(
          sidebar: Builder(
            builder: (context) => Center(
              child: GestureDetector(
                onTap: () => GlassSplitView.showNext(context),
                child: const Text('Open'),
              ),
            ),
          ),
          detail: page(),
        ),
        size: phone,
        safe: island,
      );
      await t.tap(find.text('Open'));
      await t.pumpAndSettle();
      expect(find.text('Coast'), findsOneWidget);
    },
  );

  testWidgets(
    'narrowed from side by side, the stack starts on the page, the sidebar under it',
    (t) async {
      await pad(t, GlassSplitView(sidebar: sidebar(), detail: page()));
      t.view.physicalSize = phone;
      await t.pumpAndSettle();
      expect(find.text('Coast'), findsOneWidget);
      await t.tap(find.bySemanticsLabel(back));
      await t.pumpAndSettle();
      expect(find.text('Inbox'), findsOneWidget);
    },
  );

  testWidgets('a list that comes with a page shows at once, and goes with it', (
    t,
  ) async {
    late StateSetter set;
    var list = false;
    await pad(
      t,
      StatefulBuilder(
        builder: (context, setState) {
          set = setState;
          return GlassSplitView(
            sidebar: sidebar(),
            content: list
                ? const ColoredBox(key: Key('list'), color: Color(0x00000000))
                : null,
            detail: page(),
          );
        },
      ),
    );
    set(() => list = true);
    await t.pumpAndSettle();
    final side = t.getRect(find.byType(GlassSidebar<int>)).right;
    final shown = t.getRect(find.byKey(const Key('list')));
    expect(shown.left, side);
    expect(t.getRect(find.byKey(const Key('page'))).left, shown.right);
    set(() => list = false);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('list')), findsNothing);
    expect(t.getRect(find.byKey(const Key('page'))).left, 0);
  });

  testWidgets('a sidebar hidden by its key stays hidden as the app rebuilds', (
    t,
  ) async {
    late StateSetter set;
    var name = 'Coast';
    await pad(
      t,
      StatefulBuilder(
        builder: (context, setState) {
          set = setState;
          return GlassSplitView(
            sidebar: sidebar(),
            detail: Center(child: Text(name)),
          );
        },
      ),
    );
    await t.tap(find.bySemanticsLabel('Hide Sidebar'));
    await t.pumpAndSettle();
    expect(find.text('Inbox'), findsNothing);
    set(() => name = 'Hills');
    await t.pumpAndSettle();
    expect(find.text('Hills'), findsOneWidget);
    expect(find.text('Inbox'), findsNothing);
  });

  testWidgets(
    'on a narrow screen a sidebar of tabs leaves the page alone, as a tab view does on an iPhone',
    (t) async {
      await pad(
        t,
        GlassSplitView.tabs(
          sidebar: GlassSidebar<int>.tabs(
            value: 0,
            onChanged: chosen.add,
            sections: [
              const GlassSidebarSection(
                items: [
                  GlassSidebarItem(
                    value: 0,
                    icon: SizedBox.square(dimension: 24),
                    label: Text('Inbox'),
                  ),
                ],
              ),
            ],
          ),
          detail: page(),
        ),
        size: const Size(440, 956),
      );
      expect(find.text('Inbox'), findsNothing);
      expect(find.text('Coast'), findsOneWidget);
      expect(find.bySemanticsLabel(back), findsNothing);
      expect(find.bySemanticsLabel('Show Sidebar'), findsNothing);
    },
  );

  testWidgets(
    'the inspector is a column of 280 at the end; the page bar goes on over it, its buttons at the screen end',
    (t) async {
      await pad(
        t,
        GlassInspector(
          open: true,
          inspector: const ColoredBox(
            key: Key('inspector'),
            color: Color(0x00000000),
          ),
          child: page(trailing: [share()]),
        ),
      );
      expect(
        t.getRect(find.byKey(const Key('inspector'))),
        const Rect.fromLTRB(930, 0, 1210, 834),
      );
      expect(
        t.getRect(find.bySemanticsLabel('Share')),
        const Rect.fromLTRB(1160, 14, 1196, 50),
      );
      await pad(
        t,
        GlassInspector(
          open: false,
          inspector: const ColoredBox(
            key: Key('inspector'),
            color: Color(0x00000000),
          ),
          child: page(trailing: [share()]),
        ),
      );
      expect(find.byKey(const Key('inspector')), findsNothing);
      expect(
        t.getRect(find.bySemanticsLabel('Share')),
        const Rect.fromLTRB(1160, 14, 1196, 50),
      );
    },
  );

  testWidgets(
    'the page bar keeps its title off the inspector: in the middle where it clears it, else just before it',
    (t) async {
      Widget open() => GlassInspector(
        open: true,
        inspector: const SizedBox.expand(),
        child: page(trailing: [share()]),
      );
      await pad(t, open());
      expect(t.getCenter(find.text('Coast')).dx, 605);
      // 640 wide: the middle would put it under the inspector, which starts at 360.
      await pad(t, open(), size: const Size(640, 834));
      expect(t.getRect(find.text('Coast')).right, lessThanOrEqualTo(360 - 8));
      await pad(t, open(), size: const Size(640, 834), way: TextDirection.rtl);
      expect(t.getRect(find.text('Coast')).left, greaterThanOrEqualTo(280 + 8));
    },
  );

  testWidgets(
    'a page with an inspector brings the sidebar back by its bar, open or shut',
    (t) async {
      for (final open in [false, true]) {
        await t.pumpWidget(const SizedBox());
        await pad(
          t,
          GlassSplitView(
            sidebar: sidebar(),
            detail: GlassInspector(
              open: open,
              inspector: const SizedBox.expand(),
              child: page(trailing: [share()]),
            ),
          ),
        );
        await t.tap(find.bySemanticsLabel('Hide Sidebar'));
        await t.pumpAndSettle();
        expect(find.bySemanticsLabel('Hide Sidebar'), findsNothing);
        await t.tap(find.bySemanticsLabel('Show Sidebar'));
        await t.pumpAndSettle();
        expect(find.bySemanticsLabel('Hide Sidebar'), findsOneWidget);
      }
    },
  );

  testWidgets('on a narrow screen the inspector comes up on a sheet', (
    t,
  ) async {
    await pad(
      t,
      GlassInspector(
        open: true,
        inspector: const Text('Details'),
        child: page(),
      ),
      size: const Size(440, 956),
    );
    expect(find.byType(GlassSheet), findsOneWidget);
    expect(find.text('Details'), findsOneWidget);
  });

  // The first fill of a card or capsule round [words]; a list section's card is drawn by its own render object.
  Color? fillOf(WidgetTester t, String words) {
    final fills = find.byWidgetPredicate(
      (w) => w is DecoratedBox || '${w.runtimeType}' == '_CardBody',
    );
    for (final box in t.widgetList(
      find.ancestor(of: find.text(words), matching: fills),
    )) {
      if (box is! DecoratedBox) {
        final look = (box as dynamic).look;
        // None of its own where it is a step from the glass.
        return (look as dynamic).step == null
            ? (look as dynamic).color as Color?
            : null;
      }
      if (box.decoration case ShapeDecoration(:final color?)) return color;
    }
    return null;
  }

  Widget mails(ValueChanged<int> onChanged, int value) => Stack(
    children: [
      GlassColumnList<int>(
        padding: const EdgeInsets.only(top: 116),
        value: value,
        onChanged: onChanged,
        items: [
          for (final (i, name) in ['Ana', 'Ben', 'Chloe', 'Dev'].indexed)
            GlassColumnItem(
              value: i,
              title: Text(name),
              subtitle: Text('Row $i'),
            ),
        ],
      ),
      const Positioned(
        left: 0,
        right: 0,
        top: 0,
        child: GlassNavigationBar(
          large: true,
          scrollEdge: false,
          title: Text('Inbox list'),
        ),
      ),
    ],
  );

  testWidgets(
    'with three columns a place brings up the list, and a row the page',
    (t) async {
      var mail = 1;
      await pad(
        t,
        StatefulBuilder(
          builder: (context, set) => GlassSplitView(
            sidebar: sidebar(),
            content: mails((v) => set(() => mail = v), mail),
            detail: page(),
          ),
        ),
        size: phone,
        safe: island,
      );
      await t.tap(find.text('Inbox'));
      await t.pumpAndSettle();
      expect(find.text('Inbox list'), findsWidgets);
      expect(find.bySemanticsLabel(back), findsOneWidget);
      // At rest the list shows no choice: it shows while the page it brought up lies over it.
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is ShapeDecoration &&
              (w.decoration as ShapeDecoration).color!.a > 0,
        ),
        findsNothing,
      );
      await t.tap(find.text('Chloe'));
      await t.pumpAndSettle();
      expect(mail, 2);
      expect(find.text('Coast'), findsOneWidget);
      await t.tap(find.bySemanticsLabel(back));
      await t.pumpAndSettle();
      expect(find.text('Inbox list'), findsWidgets);
      await t.tap(find.bySemanticsLabel(back));
      await t.pumpAndSettle();
      expect(find.text('Drafts'), findsOneWidget);
    },
  );

  testWidgets(
    'a choice shows in the accent in the column in use and grey in the others; a choice in a column takes the use',
    (t) async {
      var mail = 1;
      await pad(
        t,
        StatefulBuilder(
          builder: (context, set) => GlassSplitView(
            sidebar: sidebar(),
            content: mails((v) => set(() => mail = v), mail),
            detail: page(),
          ),
        ),
      );
      // Three columns: the sidebar is in use, the list's choice grey. Its rows 62.5 high from under the large title, the chosen one's
      // card 16 in, as the large title is; the title 10 higher than on a phone.
      expect(vibrant(t, 'Inbox'), isTrue);
      expect(fillOf(t, 'Ben'), const Color(0x16000000));
      final card = find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is ShapeDecoration &&
            (w.decoration as ShapeDecoration).color == const Color(0x16000000),
      );
      expect(t.getRect(card), const Rect.fromLTRB(296, 178.5, 604, 241));
      final large = find
          .text('Inbox list')
          .evaluate()
          .map((e) => e.renderObject! as RenderBox)
          .reduce((a, b) => a.size.height > b.size.height ? a : b);
      expect(large.localToGlobal(Offset.zero).dx, 296);
      expect(large.localToGlobal(Offset.zero).dy, moreOrLessEquals(67.67));
      // A choice in the list takes the use; a tap on the page leaves it there; a choice in the sidebar takes it back.
      await t.tap(find.text('Dev'));
      await t.pumpAndSettle();
      expect(mail, 3);
      expect(fillOf(t, 'Dev'), const Color(0xFF0088FF));
      expect(fillOf(t, 'Inbox'), const Color(0x16000000));
      // The second line on the accent is white at .7, as in Messages, at half the ink elsewhere.
      Color second(String words) =>
          t.renderObject<RenderParagraph>(find.text(words)).text.style!.color!;
      expect(second('Row 3').toARGB32(), 0xB3FFFFFF);
      expect(second('Row 1').toARGB32(), 0x80000000);
      await t.tapAt(const Offset(900, 500));
      await t.pumpAndSettle();
      expect(fillOf(t, 'Dev'), const Color(0xFF0088FF));
      await t.tap(find.text('Drafts'));
      await t.pumpAndSettle();
      expect(chosen, [1]);
      expect(vibrant(t, 'Inbox'), isTrue);
      expect(fillOf(t, 'Dev'), const Color(0x16000000));
      // Upright, with the sidebar hidden, the list shows the use.
    },
  );

  testWidgets('upright the list beside the page is in use', (t) async {
    await pad(
      t,
      GlassSplitView(
        columns: GlassSplitColumns.doubleColumn,
        sidebar: sidebar(),
        content: mails((_) {}, 1),
        detail: page(),
      ),
      size: tall,
    );
    expect(fillOf(t, 'Ben'), const Color(0xFF0088FF));
  });

  testWidgets(
    'in the system blue the chosen place is a colour of the column behind it; an own accent, more contrast and less transparency keep it flat',
    (t) async {
      // Apple's matrix, light and dark: over the dark column on a white page, 124, 130, 132, the capsule is 77, 222, 255.
      await pad(t, GlassSplitView(sidebar: sidebar(), detail: page()));
      expect(
        find
            .byType(BackdropFilter)
            .evaluate()
            .where(
              (e) => find
                  .ancestor(
                    of: find.byWidget(e.widget),
                    matching: find.byType(GlassSidebar<int>),
                  )
                  .evaluate()
                  .isNotEmpty,
            ),
        hasLength(1),
      );
      // Composed, never a bare ColorFilter: the web renderer on WebAssembly can lose a bare one between frames.
      expect(
        t.widget<BackdropFilter>(capsule()).filter,
        isNot(isA<ColorFilter>()),
      );
      // A pointer over another place lights it without another filter.
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: t.getCenter(find.text('Drafts')));
      await t.pumpAndSettle();
      expect(vibrant(t, 'Drafts'), isFalse);
      await mouse.removePointer();
      for (final (name, wrap) in <(String, Widget Function(Widget))>[
        (
          'own accent',
          (child) => GlassScope(
            accent: GlassAccent.from(const Color(0xFFFF2D55)),
            child: child,
          ),
        ),
        (
          'less transparency',
          (child) => GlassScope(reduceTransparency: true, child: child),
        ),
      ]) {
        await pad(t, wrap(GlassSplitView(sidebar: sidebar(), detail: page())));
        expect(vibrant(t, 'Inbox'), isFalse, reason: name);
        expect(fillOf(t, 'Inbox'), isNotNull, reason: name);
      }
      await pad(
        t,
        GlassSplitView(sidebar: sidebar(), detail: page()),
        contrast: true,
      );
      expect(vibrant(t, 'Inbox'), isFalse);
    },
  );

  testWidgets(
    'a pointer marks no place of the sidebar and no row of a list column, on a desktop or an iPad',
    (t) async {
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
        await pad(
          t,
          RawPlatformScope(
            platform: platform,
            child: GlassSplitView(
              sidebar: sidebar(),
              content: mails((_) {}, 1),
              detail: page(),
            ),
          ),
        );
        for (final words in ['Drafts', 'Chloe']) {
          final rest = fillOf(t, words);
          await mouse.moveTo(t.getCenter(find.text(words)));
          await t.pumpAndSettle();
          expect(fillOf(t, words), rest, reason: '$words on $platform');
          await mouse.moveTo(Offset.zero);
          await t.pumpAndSettle();
        }
      }
    },
  );

  testWidgets('with more contrast the chosen place is the darker blue', (
    t,
  ) async {
    await pad(
      t,
      GlassSplitView(sidebar: sidebar(), detail: page()),
      contrast: true,
    );
    expect(fillOf(t, 'Inbox'), const Color(0xFF1E6EF4));
  });

  testWidgets('on the inspector a section takes the card for glass', (t) async {
    const section = GlassListSection(
      children: [GlassListRow(title: Text('Size'))],
    );
    await pad(
      t,
      GlassInspector(
        open: true,
        inspector: const GlassList(background: false, children: [section]),
        child: page(),
      ),
    );
    expect(fillOf(t, 'Size'), isNull, reason: 'a step from the glass');
    await pad(t, const GlassList(children: [section]));
    expect(fillOf(t, 'Size'), const Color(0xFFFFFFFF));
  });
}
