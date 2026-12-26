import 'dart:ui' show ViewFocusDirection, ViewFocusEvent, ViewFocusState;

// Flutter 3.47's widgets don't pass it on yet.
// ignore: unnecessary_import
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A page scrolls under its bars as Tab walks down it: Tab goes through the bar, the page from top to bottom and what is at its foot, and
// Shift+Tab the same way back, whatever lies under a bar by then.
void main() {
  Future<FocusNode> step(WidgetTester t, {bool back = false}) async {
    if (back) await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    if (back) await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await t.pump(const Duration(milliseconds: 50));
    return FocusManager.instance.primaryFocus!;
  }

  // Where [node] is: the number of its row on the page, or the name round it.
  Object placeOf(FocusNode node) {
    Object? place;
    node.context!.visitAncestorElements((element) {
      if (element.widget.key case ValueKey<Object>(:final value)
          when value is int || value is String) {
        place = value;
      }
      return place == null;
    });
    return place!;
  }

  // Walks forwards till Tab comes round, then back; gives where it came by.
  Future<List<Object>> walk(WidgetTester t) async {
    final stops = <FocusNode>[], places = <Object>[];
    for (
      var node = await step(t);
      !stops.contains(node);
      node = await step(t)
    ) {
      stops.add(node);
      places.add(placeOf(node));
      expect(stops.length, lessThan(100), reason: 'Tab never came round');
    }
    expect(FocusManager.instance.primaryFocus, stops.first);
    final back = [
      for (var i = 0; i < stops.length; i++)
        stops.indexOf(await step(t, back: true)),
    ];
    expect(back, [for (var i = stops.length - 1; i >= 0; i--) i]);
    return places;
  }

  Widget rows(int n, {EdgeInsets? padding, ScrollController? scroll}) =>
      ListView(
        controller: scroll,
        padding: padding,
        // All of them are there from the start, for Tab to come round.
        scrollCacheExtent: const ScrollCacheExtent.pixels(1e5),
        children: [
          for (var i = 0; i < n; i++)
            Align(
              key: ValueKey(i),
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: GlassButton(onPressed: () {}, child: Text('$i')),
              ),
            ),
        ],
      );

  Widget button(String name) => GlassButton.round(
    semanticLabel: name,
    icon: const SizedBox.square(dimension: 20),
    onPressed: () {},
  );

  Widget bar({ScrollController? scroll, bool large = false}) => KeyedSubtree(
    key: const ValueKey('bar'),
    child: GlassNavigationBar(
      title: const Text('T'),
      large: large,
      controller: scroll,
      leading: [button('Back')],
      trailing: [button('Add'), button('Find')],
    ),
  );

  final feet = <String, Widget Function()>{
    'a toolbar': () => GlassToolbar(
      children: [button('Bin'), const GlassBarSpacer(), button('Reply')],
    ),
    'a tab bar': () => Padding(
      padding: const EdgeInsets.all(21),
      child: GlassTabBar(
        index: 0,
        onChanged: (_) {},
        tabs: const [
          GlassTab(label: 'A'),
          GlassTab(label: 'B'),
        ],
      ),
    ),
  };

  Widget page(Widget foot, {ScrollController? scroll, bool grouped = false}) {
    final list = rows(
      14,
      scroll: scroll,
      padding: const EdgeInsets.symmetric(vertical: 120),
    );
    return Stack(
      children: [
        Positioned.fill(
          child: grouped ? FocusTraversalGroup(child: list) : list,
        ),
        Positioned(top: 0, left: 0, right: 0, child: bar(scroll: scroll)),
        Positioned(
          key: const ValueKey('foot'),
          bottom: 0,
          left: 0,
          right: 0,
          child: foot,
        ),
      ],
    );
  }

  Future<void> show(
    WidgetTester t,
    Widget home, {
    Size size = const Size(402, 874),
    TextDirection way = TextDirection.ltr,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: Directionality(textDirection: way, child: home),
      ),
    );
    await t.pumpAndSettle();
  }

  void inOrder(List<Object> places, {int rows = 14, bool foot = true}) {
    expect(places.whereType<int>(), [for (var i = 0; i < rows; i++) i]);
    expect(
      [
        for (final (i, place) in places.indexed)
          if (i == 0 || places[i - 1].runtimeType != place.runtimeType)
            place is int ? 'page' : place,
      ],
      ['bar', 'page', if (foot) 'foot'],
    );
  }

  for (final (name, platform, size) in const [
    ('a phone', TargetPlatform.iOS, Size(402, 874)),
    ('an iPad', TargetPlatform.iOS, Size(1024, 768)),
    ('a low window on a Mac', TargetPlatform.macOS, Size(1100, 420)),
  ]) {
    for (final MapEntry(key: foot, value: build) in feet.entries) {
      for (final way in TextDirection.values) {
        testWidgets('on $name, ${way.name}: the bar, the page, $foot', (
          t,
        ) async {
          await show(t, page(build()), size: size, way: way);
          inOrder(await walk(t));
        }, variant: TargetPlatformVariant.only(platform));
      }
    }
  }

  testWidgets('a page scrolled to its middle, too', (t) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await show(t, page(feet['a toolbar']!(), scroll: scroll));
    scroll.jumpTo(300);
    await t.pumpAndSettle();
    inOrder(await walk(t));
  });

  testWidgets("a page in a group of the app's own, too", (t) async {
    await show(t, page(feet['a tab bar']!(), grouped: true));
    inOrder(await walk(t));
  });

  // A browser hands the app the keyboard between its first build and its first layout.
  for (final (name, next, app) in [
    ('an app', 'bar', () => GlassApp(home: page(feet['a toolbar']!()))),
    // Its buttons are the host's own to sort, and the first has the keyboard at once.
    (
      'an app without a navigator',
      0,
      () => WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, _) => GlassHost(
          child: Stack(
            children: [
              rows(14, padding: const EdgeInsets.symmetric(vertical: 120)),
              Align(
                key: const ValueKey('bar'),
                alignment: Alignment.topCenter,
                child: button('Add'),
              ),
              Align(
                key: const ValueKey('foot'),
                alignment: Alignment.bottomCenter,
                child: button('Bin'),
              ),
            ],
          ),
        ),
      ),
    ),
  ]) {
    testWidgets('$name takes the keyboard before its first layout', (t) async {
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(402, 874);
      addTearDown(t.view.reset);
      await t.pumpWidget(app(), phase: EnginePhase.build);
      t.binding.handleViewFocusChanged(
        ViewFocusEvent(
          viewId: t.view.viewId,
          state: ViewFocusState.focused,
          direction: ViewFocusDirection.forward,
        ),
      );
      expect(t.takeException(), isNull);
      await t.pumpAndSettle();
      expect(placeOf(await step(t)), next);
    });
  }

  testWidgets('a page a route brings, too', (t) async {
    await show(t, const SizedBox.expand());
    t
        .state<NavigatorState>(find.byType(Navigator))
        .push(GlassPageRoute<void>(builder: (_) => page(feet['a toolbar']!())));
    await t.pumpAndSettle();
    inOrder(await walk(t));
  });

  testWidgets('a page in a GlassBarRoom, with a large title', (t) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await show(
      t,
      GlassBarRoom(
        bar: GlassNavigationBar(
          key: const ValueKey('bar'),
          title: const Text('T'),
          large: true,
          controller: scroll,
          trailing: [button('Add'), button('Find')],
        ),
        builder: (context, top) => rows(
          14,
          scroll: scroll,
          padding: EdgeInsets.only(top: top),
        ),
      ),
    );
    inOrder(await walk(t), foot: false);
  });

  // A list under a bar, in a pane 500 high.
  Widget headed(BuildContext context) => SizedBox(
    width: 350,
    height: 500,
    child: Stack(
      children: [
        Positioned.fill(
          child: rows(14, padding: const EdgeInsets.only(top: 80)),
        ),
        Positioned(top: 0, left: 0, right: 0, child: bar()),
      ],
    ),
  );

  for (final (name, pane) in [
    (
      'a sheet as high as its content',
      GlassSheet(open: true, content: headed, child: const SizedBox.expand()),
    ),
    (
      'a sheet of two heights',
      GlassSheet(
        open: true,
        heights: const [.5, 1.0],
        content: headed,
        child: const SizedBox.expand(),
      ),
    ),
    (
      'a popover',
      GlassPopover(
        open: true,
        content: headed,
        child: const SizedBox(width: 40, height: 40),
      ),
    ),
  ]) {
    testWidgets('$name with a head over what scrolls in it', (t) async {
      await show(t, Align(alignment: Alignment.topCenter, child: pane));
      // Up to the first row again, whatever had the keyboard as it opened; a sheet's grabber comes after all of its content.
      final stops = <Object>[];
      while (stops.length < 40 && (stops.isEmpty || stops.last != 13)) {
        final node = await step(t);
        // Over the rows: not in their list (a popover's content is in a scroll view of its own, for when it has too little room).
        stops.add(
          node.context!.findAncestorWidgetOfExactType<ListView>() == null
              ? 'over'
              : placeOf(node),
        );
      }
      final first = stops.indexOf(0);
      expect(stops.sublist(first), [for (var i = 0; i < 14; i++) i]);
      expect(stops.sublist(0, first), everyElement('over'));
      final back = [
        for (var i = 0; i < 14; i++) placeOf(await step(t, back: true)),
      ];
      expect(back, [for (var i = 12; i >= 0; i--) i, 'bar']);
    });
  }

  testWidgets('a row that scrolls sideways between two buttons', (t) async {
    await show(
      t,
      Stack(
        children: [
          Center(
            child: SizedBox(
              height: 80,
              child: ListView(
                scrollDirection: Axis.horizontal,
                scrollCacheExtent: const ScrollCacheExtent.pixels(1e5),
                children: [
                  for (var i = 0; i < 9; i++)
                    SizedBox(key: ValueKey(i), width: 90, child: button('$i')),
                ],
              ),
            ),
          ),
          Align(
            key: const ValueKey('before'),
            alignment: AlignmentDirectional.centerStart,
            child: button('Before'),
          ),
          Align(
            key: const ValueKey('after'),
            alignment: AlignmentDirectional.centerEnd,
            child: button('After'),
          ),
        ],
      ),
    );
    expect(await walk(t), ['before', for (var i = 0; i < 9; i++) i, 'after']);
  });
}
