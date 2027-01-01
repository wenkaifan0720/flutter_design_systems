import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

// An app that keeps its tab bar on all of its pages has them on a Navigator under it. What a page opens goes over the bar, in the look of
// that page, and is gone with it.
void main() {
  const screen = Size(402, 874);
  late GlobalKey<NavigatorState> pages;
  late List<int> chosen;

  setUp(() {
    pages = GlobalKey();
    chosen = [];
  });

  // What the page says to what it opens.
  late ({TextDirection way, double text, GlassStyle style, double foot}) heard;
  final hears = Builder(
    builder: (context) {
      heard = (
        way: Directionality.of(context),
        text: MediaQuery.textScalerOf(context).scale(10),
        style: GlassScope.styleOf(context),
        foot: MediaQuery.paddingOf(context).bottom,
      );
      return const SizedBox(height: 30, child: Text('Heard'));
    },
  );

  Future<void> open(
    WidgetTester t,
    WidgetBuilder page, {
    TargetPlatform platform = TargetPlatform.iOS,
    Size size = screen,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size
      ..padding = const FakeViewPadding(top: 62, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: GlassApp(
          home: Stack(
            children: [
              // The app has told its pages of the bar.
              Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    padding: const EdgeInsets.only(top: 62, bottom: 104),
                  ),
                  child: Navigator(
                    key: pages,
                    onGenerateRoute: (_) => GlassPageRoute<void>(
                      builder: (context) => Directionality(
                        textDirection: TextDirection.rtl,
                        child: MediaQuery(
                          data: MediaQuery.of(
                            context,
                          ).copyWith(textScaler: const TextScaler.linear(1.2)),
                          child: GlassSettings(
                            style: GlassStyle.ice,
                            child: Builder(builder: page),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 21,
                right: 21,
                bottom: 21,
                child: GlassTabBar(
                  index: 0,
                  onChanged: chosen.add,
                  tabs: const [
                    GlassTab(label: 'Today'),
                    GlassTab(label: 'Places'),
                    GlassTab(label: 'Friends'),
                    GlassTab(label: 'More'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // A press where a tab is doesn't reach the bar while something lies over it.
  Future<void> pressTab(WidgetTester t) async {
    await t.tapAt(t.getCenter(find.text('Friends').first));
    await t.pumpAndSettle();
  }

  // The same page with something that is open or not, over a button near its foot.
  Widget held(
    Widget Function(bool open, ValueChanged<bool> ask, Widget child) part,
  ) {
    var there = false;
    return StatefulBuilder(
      builder: (context, set) => Align(
        alignment: const Alignment(0, .7),
        child: part(
          there,
          (open) => set(() => there = open),
          GestureDetector(
            onTap: () => set(() => there = true),
            child: const SizedBox(width: 120, height: 44, child: Text('Open')),
          ),
        ),
      ),
    );
  }

  final parts = <String, WidgetBuilder>{
    'popover': (_) => held(
      (open, ask, child) => GlassPopover(
        open: open,
        onOpenChanged: ask,
        content: (_) => SizedBox(width: 200, child: hears),
        child: child,
      ),
    ),
    'confirmation': (_) => held(
      (open, ask, child) => GlassConfirmationDialog(
        open: open,
        onOpenChanged: ask,
        title: 'Heard',
        actions: [GlassAlertAction(label: 'Delete', onPressed: () {})],
        child: child,
      ),
    ),
    'sheet': (_) => held(
      (open, ask, child) => GlassSheet(
        open: open,
        onOpenChanged: ask,
        content: (_) => hears,
        child: child,
      ),
    ),
    'menu': (_) => Align(
      alignment: const Alignment(0, .7),
      child: GlassMenu(
        items: [
          for (final name in ['Heard', 'Copy', 'Move', 'Delete'])
            GlassMenuItem(label: name, onPressed: () {}),
        ],
        child: const Text('Open'),
      ),
    ),
  };

  for (final MapEntry(key: name, value: page) in parts.entries) {
    testWidgets('a $name goes over the bar, and goes with its page', (t) async {
      await open(t, page);
      await pressTab(t);
      expect(chosen, [2], reason: 'the bar takes a press by itself');
      await t.tap(find.text('Open'));
      await t.pumpAndSettle();
      expect(find.text('Heard'), findsWidgets);
      await pressTab(t);
      expect(chosen, [2], reason: 'the $name lies over the bar');
      if (name == 'popover' || name == 'sheet') {
        expect(heard.way, TextDirection.rtl);
        expect(heard.text, moreOrLessEquals(12));
        expect(heard.style, GlassStyle.ice);
        expect(heard.foot, 34, reason: 'the screen\'s own, not the bar\'s');
      }

      if (find.text('Heard').evaluate().isEmpty) {
        await t.tap(find.text('Open'));
        await t.pumpAndSettle();
      }
      expect(find.text('Heard'), findsWidgets);
      pages.currentState!.push(
        GlassPageRoute<void>(
          builder: (_) => const ColoredBox(
            color: Color(0xFFFFFFFF),
            child: SizedBox.expand(child: Text('Second')),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Heard').hitTestable(), findsNothing);
      await pressTab(t);
      expect(chosen, [2, 2], reason: 'the bar is free again');
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('a menu\'s submenu goes over it too', (t) async {
    await open(
      t,
      (_) => Align(
        alignment: const Alignment(0, .75),
        child: GlassMenu(
          items: [
            GlassMenuItem.submenu(
              label: 'Sort',
              items: [
                for (final name in ['One', 'Two', 'Three'])
                  GlassMenuItem(label: name, onPressed: () {}),
              ],
            ),
          ],
          child: const Text('Open'),
        ),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await t.tap(find.text('Sort').last);
    await t.pumpAndSettle();
    expect(find.text('Two').hitTestable(), findsOneWidget);
    await pressTab(t);
    expect(chosen, isEmpty);
  });

  testWidgets('an alert goes over it, in the look of its page', (t) async {
    await open(
      t,
      (context) => GestureDetector(
        onTap: () => showGlassAlert(
          context,
          title: 'Delete it?',
          content: hears,
          actions: [
            GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
          ],
        ),
        child: const Center(child: Text('Open')),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await pressTab(t);
    expect(chosen, isEmpty);
    expect(heard.way, TextDirection.rtl);
    expect(heard.text, moreOrLessEquals(12));
    expect(heard.style, GlassStyle.ice);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(find.text('Delete it?'), findsNothing);
    await pressTab(t);
    expect(chosen, [2]);
  });

  testWidgets('a tooltip is drawn over it', (t) async {
    await open(
      t,
      (_) => const Align(
        alignment: Alignment(0, .73),
        child: GlassTooltip(
          message: 'Shows the map',
          child: SizedBox(width: 60, height: 30, child: Text('Map')),
        ),
      ),
      platform: TargetPlatform.macOS,
      size: const Size(1024, 700),
    );
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(t.getCenter(find.text('Map')));
    await t.pump();
    await t.pump(GlassTooltip.wait);
    await t.pumpAndSettle();
    final tips = find.text('Shows the map').evaluate(),
        inner = pages.currentContext!.findRenderObject();
    bool within(Element tip) {
      for (var o = tip.renderObject; o != null; o = o.parent) {
        if (o == inner) return true;
      }
      return false;
    }

    expect(tips.where((tip) => !within(tip)), hasLength(1));
    final places = {
      for (final tip in tips)
        (tip.renderObject! as RenderBox).localToGlobal(Offset.zero),
    };
    expect(places, hasLength(1), reason: 'where Flutter has laid it out');
  });

  testWidgets('an app shown in a part of another one keeps them inside', (
    t,
  ) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1000, 900);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 400,
            height: 700,
            child: MediaQuery(
              data: const MediaQueryData(size: Size(400, 700)),
              child: GlassHost(
                child: Navigator(
                  onGenerateRoute: (_) =>
                      GlassPageRoute<void>(builder: parts['sheet']!),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    final at = t.getRect(find.text('Heard'));
    expect(at.right, lessThan(400));
    expect(at.bottom, lessThan(700));
  });
}
