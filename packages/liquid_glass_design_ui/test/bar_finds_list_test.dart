import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/found_scroll.dart';
import 'package:liquid_glass_design_ui/src/scroll_edge.dart';

// A bar in a GlassBarRoom that was given no controller follows the page's list as one that was.
void main() {
  setUpAll(loadGlass);

  List<Widget> rows(int count, [String name = 'Row']) => [
    for (var i = 0; i < count; i++)
      SizedBox(height: 50, child: Text('$name $i')),
  ];
  Widget list(
    double top, {
    int count = 60,
    String name = 'Row',
    ScrollController? controller,
    bool reverse = false,
  }) => ListView(
    key: ValueKey(name),
    controller: controller,
    reverse: reverse,
    padding: EdgeInsets.only(top: top),
    children: rows(count, name),
  );

  Future<void> show(
    WidgetTester t,
    Widget Function(BuildContext context, double top) page, {
    bool large = false,
    bool hides = false,
    ScrollController? controller,
    GlassToolbarSearch? search,
    bool settle = true,
  }) async {
    t.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 62, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: GlassBarRoom(
          bar: GlassNavigationBar(
            title: const Text('Walks'),
            large: large,
            hidesOnScroll: hides,
            controller: controller,
            search: search,
          ),
          builder: page,
        ),
      ),
    );
    if (settle) await t.pumpAndSettle();
  }

  // How much of the soft edge under the bar there is.
  double edge(WidgetTester t) {
    final found = t.widgetList<GlassScrollEdge>(find.byType(GlassScrollEdge));
    return found.isEmpty ? 0 : found.single.shown;
  }

  ScrollPosition at(WidgetTester t, [String name = 'Row']) =>
      Scrollable.of(t.element(find.textContaining('$name ').first)).position;
  double title(WidgetTester t) => t.getRect(find.text('Walks').first).top;

  testWidgets('its edge comes as the page goes under it, not before', (
    t,
  ) async {
    await show(t, (context, top) => list(top), settle: false);
    expect(edge(t), 0);
    await t.pumpAndSettle();
    expect(edge(t), 0);
    at(t).jumpTo(100);
    await t.pumpAndSettle();
    expect(edge(t), 1);
    at(t).jumpTo(0);
    await t.pumpAndSettle();
    expect(edge(t), 0);
  });

  testWidgets('nor over a page that is built as it is laid out', (t) async {
    await show(
      t,
      (context, top) => LayoutBuilder(builder: (context, box) => list(top)),
      settle: false,
    );
    expect(edge(t), 0);
    at(t).jumpTo(100);
    await t.pumpAndSettle();
    expect(edge(t), 1);
  });

  testWidgets('over a page that opens scrolled it has its edge', (t) async {
    final start = ScrollController(initialScrollOffset: 300);
    addTearDown(start.dispose);
    await show(t, (context, top) => list(top, controller: start), large: true);
    expect(edge(t), 1);
    final away = title(t);
    start.jumpTo(0);
    await t.pumpAndSettle();
    expect(edge(t), 0);
    expect(title(t), greaterThan(away));
  });

  testWidgets('its large title goes up with the page', (t) async {
    final given = ScrollController();
    addTearDown(given.dispose);
    final ways = <List<double>>[];
    for (final controller in [given, null]) {
      await t.pumpWidget(const SizedBox());
      await show(
        t,
        (context, top) => list(top, controller: controller),
        large: true,
        controller: controller,
      );
      final way = [title(t)];
      for (final to in [20.0, 45.0, 90.0]) {
        at(t).jumpTo(to);
        await t.pumpAndSettle();
        way.add(title(t));
      }
      ways.add(way);
    }
    expect(ways.last, ways.first);
    expect(ways.last[1], ways.last[0] - 20);
  });

  testWidgets('one that hides on scroll goes and comes back', (t) async {
    await show(t, (context, top) => list(top), hides: true);
    final there = title(t);
    await t.drag(find.text('Row 5'), const Offset(0, -300));
    await t.pumpAndSettle();
    expect(find.text('Walks').hitTestable(), findsNothing);
    await t.drag(find.text('Row 10'), const Offset(0, 200));
    await t.pumpAndSettle();
    expect(title(t), there);
  });

  testWidgets('a tap on the status bar takes the list to its top', (t) async {
    await show(t, (context, top) => list(top));
    at(t).jumpTo(900);
    await t.pumpAndSettle();
    await t.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.statusBar.name,
      SystemChannels.statusBar.codec.encodeMethodCall(
        const MethodCall('handleScrollToTop'),
      ),
      (_) {},
    );
    await t.pumpAndSettle();
    expect(at(t).pixels, 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  for (final large in [false, true]) {
    testWidgets(
      'a page too short to scroll gives as far as with a controller${large ? ', under a large title' : ''}',
      (t) async {
        final given = ScrollController();
        addTearDown(given.dispose);
        final gives = <double>[];
        for (final controller in [given, null]) {
          await t.pumpWidget(const SizedBox());
          await show(
            t,
            (context, top) => list(top, count: 3, controller: controller),
            large: large,
            controller: controller,
          );
          expect(edge(t), 0);
          final finger = await t.startGesture(t.getCenter(find.text('Row 1')));
          for (var i = 0; i < 10; i++) {
            await finger.moveBy(const Offset(0, 20));
            await t.pump(const Duration(milliseconds: 16));
          }
          gives.add(at(t).pixels);
          await finger.up();
          await t.pumpAndSettle();
        }
        expect(gives.last, lessThan(-40));
        expect(gives.last, gives.first);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }

  testWidgets('a search under its title goes in and comes out', (t) async {
    await show(
      t,
      (context, top) => list(top),
      search: const GlassToolbarSearch(),
    );
    final first = t.getRect(find.text('Row 0')).top;
    await t.drag(find.text('Row 5'), const Offset(0, -200));
    await t.pumpAndSettle();
    at(t).jumpTo(0);
    await t.pumpAndSettle();
    expect(t.getRect(find.text('Row 0')).top, lessThan(first - 30));
  });

  testWidgets('it goes over to a list that takes the place of the first', (
    t,
  ) async {
    var name = 'Row';
    late StateSetter set;
    await show(
      t,
      (context, top) => StatefulBuilder(
        builder: (context, setState) {
          set = setState;
          return name.isEmpty ? const SizedBox.expand() : list(top, name: name);
        },
      ),
    );
    at(t).jumpTo(100);
    await t.pumpAndSettle();
    expect(edge(t), 1);
    set(() => name = 'Hill');
    await t.pumpAndSettle();
    expect(edge(t), 0);
    at(t, 'Hill').jumpTo(100);
    await t.pumpAndSettle();
    expect(edge(t), 1);
    // With no list it has its edge, and a list that comes later counts again.
    at(t, 'Hill').jumpTo(0);
    await t.pumpAndSettle();
    set(() => name = '');
    await t.pumpAndSettle();
    expect(edge(t), 1);
    set(() => name = 'Row');
    await t.pumpAndSettle();
    expect(edge(t), 0);
  });

  testWidgets(
    'of the pages of tabs that all stay it follows the one in sight',
    (t) async {
      var tab = 0;
      late StateSetter set;
      for (final kept in [true, false]) {
        tab = 0;
        await t.pumpWidget(const SizedBox());
        await show(
          t,
          (context, top) => StatefulBuilder(
            builder: (context, setState) {
              set = setState;
              final pages = [list(top), list(top, name: 'Hill')];
              return kept
                  ? IndexedStack(
                      index: tab,
                      sizing: StackFit.expand,
                      children: pages,
                    )
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        for (final (i, page) in pages.indexed)
                          Visibility.maintain(visible: i == tab, child: page),
                      ],
                    );
            },
          ),
        );
        at(t).jumpTo(100);
        await t.pumpAndSettle();
        expect(edge(t), 1);
        set(() => tab = 1);
        await t.pumpAndSettle();
        expect(edge(t), 0);
        set(() => tab = 0);
        await t.pumpAndSettle();
        expect(edge(t), 1);
      }
    },
  );

  testWidgets('of pages beside each other it follows the one that is there', (
    t,
  ) async {
    final pages = PageController();
    addTearDown(pages.dispose);
    await show(
      t,
      (context, top) => PageView(
        controller: pages,
        children: [
          list(top),
          list(top, name: 'Hill'),
        ],
      ),
    );
    at(t).jumpTo(100);
    await t.pumpAndSettle();
    expect(edge(t), 1);
    pages.jumpToPage(1);
    await t.pumpAndSettle();
    expect(edge(t), 0);
  });

  testWidgets('of the pages of a Navigator it follows the one on top', (
    t,
  ) async {
    final pages = GlobalKey<NavigatorState>();
    Route<void> route(Widget page) => PageRouteBuilder<void>(
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (context, _, _) => page,
    );
    await show(
      t,
      (context, top) =>
          Navigator(key: pages, onGenerateRoute: (_) => route(list(top))),
    );
    at(t).jumpTo(100);
    await t.pumpAndSettle();
    expect(edge(t), 1);
    pages.currentState!.push(route(list(116, name: 'Hill')));
    await t.pumpAndSettle();
    expect(edge(t), 0);
    pages.currentState!.pop();
    await t.pumpAndSettle();
    expect(edge(t), 1);
  });

  testWidgets('a list in a list does not count, nor one further down', (
    t,
  ) async {
    await show(
      t,
      (context, top) => ListView(
        padding: EdgeInsets.only(top: top),
        children: [
          SizedBox(height: 300, child: list(0, name: 'Hill')),
          ...rows(60),
        ],
      ),
    );
    at(t, 'Hill').jumpTo(100);
    await t.pumpAndSettle();
    expect(edge(t), 0);
    at(t).jumpTo(100);
    await t.pumpAndSettle();
    expect(edge(t), 1);

    await t.pumpWidget(const SizedBox());
    await show(
      t,
      (context, top) => Padding(
        padding: EdgeInsets.only(top: top + 80),
        child: list(0),
      ),
    );
    expect(edge(t), 1);
  });

  testWidgets('the page is gone through once, whatever changes in its list', (
    t,
  ) async {
    for (final reverse in [false, true]) {
      var words = 1;
      late StateSetter set;
      await t.pumpWidget(const SizedBox());
      FoundScroll.walks = 0;
      await show(
        t,
        (context, top) => StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return ListView(
              reverse: reverse,
              padding: EdgeInsets.only(top: top),
              children: [
                SizedBox(
                  height: 100,
                  child: SingleChildScrollView(
                    child: SizedBox(height: words * 80, child: const Text('…')),
                  ),
                ),
                ...rows(20 + words),
              ],
            );
          },
        ),
      );
      final once = FoundScroll.walks;
      expect(once, lessThanOrEqualTo(2));
      for (var i = 0; i < 20; i++) {
        set(() => words++);
        await t.pump();
      }
      at(t).jumpTo(200);
      await t.pumpAndSettle();
      expect(FoundScroll.walks, once);
    }
  });

  testWidgets('it is the same bar with the list as without', (t) async {
    const bar = GlassNavigationBar(
      key: ValueKey('bar'),
      title: Text('Walks'),
      subtitle: Text('Three this week'),
      leading: [SizedBox(width: 1)],
      trailing: [SizedBox(width: 2)],
      large: true,
      titleInRow: true,
      smallTitle: false,
      hidesOnScroll: true,
      backOnScrollUp: false,
      scrollEdge: false,
      scrollEdgeStyle: GlassScrollEdgeStyle.soft,
      scrollEdgeColor: Color(0xFF112233),
      shown: false,
      search: GlassToolbarSearch(),
      searchStays: true,
      searchInMiddle: true,
      brightness: Brightness.dark,
    );
    await t.pumpWidget(
      GlassApp(
        home: GlassBarRoom(bar: bar, builder: (context, top) => list(top)),
      ),
    );
    final shown = t.widget<GlassNavigationBar>(
      find.byType(GlassNavigationBar, skipOffstage: false),
    );
    expect(shown.controller, isA<FoundScroll>());
    List<Object?> all(GlassNavigationBar bar) => [
      bar.key,
      bar.title,
      bar.subtitle,
      bar.leading,
      bar.trailing,
      bar.large,
      bar.titleInRow,
      bar.smallTitle,
      bar.hidesOnScroll,
      bar.backOnScrollUp,
      bar.scrollEdge,
      bar.scrollEdgeStyle,
      bar.scrollEdgeColor,
      bar.shown,
      bar.search,
      bar.searchStays,
      bar.searchInMiddle,
      bar.brightness,
    ];
    expect(all(shown), all(bar));
    // Each is unlike a bar's that was given none of them.
    final plain = all(const GlassNavigationBar());
    for (final (i, value) in all(bar).indexed) {
      expect(value, isNot(plain[i]));
    }
  });

  testWidgets('without a list, and over a chat, its edge is always there', (
    t,
  ) async {
    await show(t, (context, top) => const SizedBox.expand(), settle: false);
    expect(edge(t), 1);
    await t.pumpWidget(const SizedBox());
    await show(t, (context, top) => list(top, reverse: true));
    expect(edge(t), 1);
  });

  testWidgets('a controller that is given counts', (t) async {
    final given = ScrollController();
    addTearDown(given.dispose);
    await show(t, (context, top) => list(top), controller: given);
    at(t).jumpTo(100);
    await t.pumpAndSettle();
    expect(edge(t), 0);
  });
}
