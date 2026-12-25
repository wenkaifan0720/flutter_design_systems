import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/choice.dart';
import 'package:ui_core/ui_core.dart' show RawButton;

import 'scene.dart';

// A tab bar that shrinks while its page scrolls down, as Apple Music's on iOS 27.2: after 64 points in one go, to a circle of the chosen tab,
// the accessory beside it and search apart at its end.
void main() {
  SceneBinding.instance;
  const size = Size(402, 874);
  late ScrollController page;
  late GlassAccessoryPlace place;
  late List<int> chosen;
  var clock = Duration.zero;
  setUp(() {
    page = ScrollController();
    chosen = [];
    clock = Duration.zero;
  });
  tearDown(() => page.dispose());

  Widget app({
    int index = 0,
    bool follow = true,
    bool backOnScrollUp = false,
    int rows = 80,
    double tall = 68,
  }) => stage(
    SizedBox.fromSize(
      size: size,
      child: Stack(
        children: [
          ListView.builder(
            controller: page,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            itemCount: rows,
            itemBuilder: (context, i) =>
                SizedBox(height: tall, child: Text('Track ${i + 1}')),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GlassTabBar(
              index: index,
              onChanged: chosen.add,
              controller: page,
              shrinksOnScroll: follow,
              backOnScrollUp: backOnScrollUp,
              search: const GlassSearchTab(),
              accessory: Builder(
                builder: (context) {
                  place = GlassTabBar.accessoryPlaceOf(context);
                  return const SizedBox(height: 48, child: Text('Now playing'));
                },
              ),
              tabs: const [
                GlassTab(label: 'Listen', icon: SizedBox.square(dimension: 24)),
                GlassTab(label: 'Browse', icon: SizedBox.square(dimension: 24)),
                GlassTab(
                  label: 'Library',
                  icon: SizedBox.square(dimension: 24),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    size: size,
  );

  const frame = Duration(microseconds: 16667);
  // A finger drags [by] points down the screen at a steady [speed] points a second, is held still a moment, then lifts.
  Future<void> drag(WidgetTester t, double by, double speed) async {
    final finger = await t.createGesture();
    await finger.down(const Offset(200, 400), timeStamp: clock);
    final step = speed / 60 * by.sign;
    for (var gone = 0.0; gone.abs() < by.abs(); gone += step) {
      clock += frame;
      await finger.moveBy(Offset(0, step), timeStamp: clock);
      await t.pump(frame);
    }
    for (var i = 0; i < 18; i++) {
      clock += frame;
      await t.pump(frame);
    }
    await finger.up(timeStamp: clock);
    await t.pumpAndSettle();
  }

  test('one that shrinks needs the controller of its page', () {
    GlassTabBar bar({ScrollController? of}) => GlassTabBar(
      tabs: const [
        GlassTab(label: 'Listen'),
        GlassTab(label: 'Library'),
      ],
      index: 0,
      onChanged: (_) {},
      controller: of,
      shrinksOnScroll: true,
    );
    expect(bar, throwsAssertionError);
    bar(of: page);
  });

  testWidgets('unless it is asked to, it never shrinks', (t) async {
    await t.pumpWidget(app(follow: false));
    await drag(t, -400, 300);
    expect(page.offset, greaterThan(300));
    expect(place, GlassAccessoryPlace.above);
  });

  testWidgets(
    'it shrinks once 64 points have gone in one go; shorter drags do not add up',
    (t) async {
      await t.pumpWidget(app());
      await drag(t, -50, 150);
      expect(page.offset, moreOrLessEquals(50, epsilon: 4));
      expect(place, GlassAccessoryPlace.above);
      await drag(t, -40, 150);
      expect(page.offset, moreOrLessEquals(90, epsilon: 8));
      expect(place, GlassAccessoryPlace.above);
      await drag(t, -72, 150);
      expect(place, GlassAccessoryPlace.inline);
    },
  );

  testWidgets(
    'shrunk, it stays small scrolled up, and is whole again at the top, after a tap of its circle and when another tab is chosen',
    (t) async {
      await t.pumpWidget(app());
      await drag(t, -400, 300);
      expect(place, GlassAccessoryPlace.inline);
      await drag(t, 60, 150);
      expect(place, GlassAccessoryPlace.inline);
      await t.tap(find.bySemanticsLabel('Listen').hitTestable().first);
      await t.pumpAndSettle();
      expect(place, GlassAccessoryPlace.above);
      await drag(t, -200, 300);
      expect(place, GlassAccessoryPlace.inline);
      await t.pumpWidget(app(index: 1));
      await t.pumpAndSettle();
      expect(place, GlassAccessoryPlace.above);
    },
  );

  testWidgets('with backOnScrollUp, 16 points up make it whole', (t) async {
    await t.pumpWidget(app(backOnScrollUp: true));
    await drag(t, -400, 300);
    expect(place, GlassAccessoryPlace.inline);
    await drag(t, 24, 150);
    expect(page.offset, greaterThan(100));
    expect(place, GlassAccessoryPlace.above);
  });

  testWidgets('on a page too short to scroll 64 points it stays whole', (
    t,
  ) async {
    // 60 points to scroll: a finger can take it 64 down past its end, but not by scrolling.
    await t.pumpWidget(app(rows: 9, tall: 660 / 9));
    expect(page.position.maxScrollExtent, moreOrLessEquals(60, epsilon: .5));
    await drag(t, -200, 300);
    expect(place, GlassAccessoryPlace.above);
  });

  testWidgets(
    'shrunk, search stands apart and chooses the tab after the last',
    (t) async {
      await t.pumpWidget(app());
      await drag(t, -400, 300);
      expect(place, GlassAccessoryPlace.inline);
      await t.tap(find.bySemanticsLabel('Search').hitTestable().first);
      await t.pumpAndSettle();
      expect(chosen, [3]);
    },
  );

  testWidgets('a wheel that scrolls the page 64 points down shrinks it', (
    t,
  ) async {
    await t.pumpWidget(app());
    final mouse = TestPointer(9, PointerDeviceKind.mouse);
    await t.sendEventToBinding(
      mouse.hover(const Offset(200, 300), timeStamp: clock),
    );
    clock += frame;
    await t.sendEventToBinding(
      mouse.scroll(const Offset(0, 100), timeStamp: clock),
    );
    await t.pumpAndSettle();
    expect(page.offset, 100);
    expect(place, GlassAccessoryPlace.inline);
  });

  // What the keys are on: the label of the button, null on a tab.
  String? on() => FocusManager.instance.primaryFocus!.context!
      .findAncestorWidgetOfExactType<RawButton>()
      ?.semanticLabel;
  bool inTabs() =>
      FocusManager.instance.primaryFocus!.context!
          .findAncestorWidgetOfExactType<GlassChoice>() !=
      null;

  testWidgets('the keys find only what shows of it', (t) async {
    await t.pumpWidget(app());
    Future<List<String?>> stops() async {
      final at = <Element>{}, names = <String?>[];
      for (;;) {
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        final here = FocusManager.instance.primaryFocus!.context! as Element;
        if (!at.add(here)) return names;
        names.add(inTabs() ? 'tabs' : on());
      }
    }

    expect(await stops(), ['tabs']);
    FocusManager.instance.primaryFocus!.unfocus();
    await t.pump();
    await drag(t, -100, 600);
    expect(place, GlassAccessoryPlace.inline);
    expect(await stops(), ['Listen', 'Search']);
  });

  testWidgets('it stays while the keys are on a tab', (t) async {
    await t.pumpWidget(app());
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(inTabs(), isTrue);
    await drag(t, -100, 600);
    expect(place, GlassAccessoryPlace.above);
    expect(inTabs(), isTrue);
  });

  testWidgets('from its circle the keys go on to the chosen tab', (t) async {
    await t.pumpWidget(app(index: 1));
    await drag(t, -100, 600);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(on(), 'Browse');
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(place, GlassAccessoryPlace.above);
    expect(inTabs(), isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    expect(chosen, [2]);
  });

  testWidgets('a tab clicked with a mouse does not hold it', (t) async {
    await t.pumpWidget(app());
    await t.tap(
      find.bySemanticsLabel('Browse').hitTestable().first,
      kind: PointerDeviceKind.mouse,
    );
    await t.pumpWidget(app(index: 1));
    await t.pumpAndSettle();
    await drag(t, -100, 600);
    expect(place, GlassAccessoryPlace.inline);
  });
}
