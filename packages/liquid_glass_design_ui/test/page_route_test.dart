import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A page on its way in or out: turned round there it goes back from where it shows, and it leaves nothing behind.
void main() {
  late GlobalKey<NavigatorState> navigator;

  Future<void> open(WidgetTester t, {bool reduceMotion = false}) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    t.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(reduceMotion: reduceMotion);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    navigator = GlobalKey();
    await t.pumpWidget(
      GlassApp(
        navigatorKey: navigator,
        home: const GlassScope(child: Text('First')),
      ),
    );
  }

  Future<void> push(WidgetTester t, String name) {
    navigator.currentState!.push(
      GlassPageRoute<void>(builder: (_) => GlassScope(child: Text(name))),
    );
    return t.pump();
  }

  double at(WidgetTester t, String page) => t.getTopLeft(find.text(page)).dx;

  double opacity(WidgetTester t, String page) => t
      .widgetList<FadeTransition>(
        find.ancestor(
          of: find.text(page),
          matching: find.byType(FadeTransition),
        ),
      )
      .fold(1, (all, fade) => all * fade.opacity.value);

  for (final ms in [80, 160, 300]) {
    testWidgets('Back $ms ms into a push takes the page from where it is', (
      t,
    ) async {
      await open(t);
      await push(t, 'Second');
      await t.pump(Duration(milliseconds: ms));
      final page = at(t, 'Second'), under = at(t, 'First');
      expect(page, inExclusiveRange(0, 390));
      navigator.currentState!.pop();
      await t.pump();
      expect(at(t, 'Second'), moreOrLessEquals(page, epsilon: .5));
      expect(at(t, 'First'), moreOrLessEquals(under, epsilon: .5));
      // And on, out of the window.
      var last = page;
      while (find.text('Second').evaluate().isNotEmpty) {
        expect(at(t, 'Second'), greaterThanOrEqualTo(last - .01));
        last = at(t, 'Second');
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(last, greaterThan(350));
      expect(at(t, 'First'), 0);
    });
  }

  testWidgets(
    "on its way over another a page has the screen's round corners, as Apple's, where the phone tells them",
    (t) async {
      const round = BorderRadius.all(Radius.circular(50));
      Future<void> on(Size room, BorderRadius? radii) async {
        t.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(390, 844);
        addTearDown(t.view.reset);
        navigator = GlobalKey();
        await t.pumpWidget(
          GlassApp(
            key: UniqueKey(),
            navigatorKey: navigator,
            builder: (context, child) => MediaQuery(
              data: MediaQueryData(
                size: const Size(390, 844),
                displayCornerRadii: radii,
              ),
              child: Align(
                child: SizedBox.fromSize(size: room, child: child),
              ),
            ),
            home: const GlassScope(child: Text('First')),
          ),
        );
      }

      // The corner a page is cut to, or none.
      double? corner(String page) => t
          .renderObjectList<RenderClipRRect>(
            find.ancestor(
              of: find.text(page),
              matching: find.byType(ClipRRect),
            ),
          )
          .where((clip) => clip.clipBehavior != Clip.none)
          .map((clip) => clip.clipper!.getClip(clip.size).tlRadiusX)
          .firstOrNull;

      await on(const Size(390, 844), round);
      expect(corner('First'), null);
      await push(t, 'Second');
      await t.pump(const Duration(milliseconds: 16));
      expect((corner('First'), corner('Second')), (null, 50));
      await t.pumpAndSettle();
      expect((corner('Second')), null);
      navigator.currentState!.pop();
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect((corner('First'), corner('Second')), (null, 50));
      await t.pumpAndSettle();
      expect(corner('First'), null);

      // A page in a part of the screen is not the screen's.
      await on(const Size(390, 600), round);
      await push(t, 'Second');
      await t.pump(const Duration(milliseconds: 100));
      expect(corner('Second'), 0);
      await t.pumpAndSettle();

      await on(const Size(390, 844), null);
      await push(t, 'Second');
      await t.pump(const Duration(milliseconds: 100));
      expect(corner('Second'), null);
      await t.pumpAndSettle();
    },
  );

  testWidgets('with Reduce Motion Back fades the page from where it is', (
    t,
  ) async {
    await open(t, reduceMotion: true);
    await push(t, 'Second');
    await t.pump(const Duration(milliseconds: 160));
    final shown = opacity(t, 'Second');
    expect(shown, inExclusiveRange(0, 1));
    navigator.currentState!.pop();
    await t.pump();
    expect(opacity(t, 'Second'), moreOrLessEquals(shown, epsilon: .01));
    await t.pumpAndSettle();
    expect(find.text('Second'), findsNothing);
  });

  testWidgets(
    'a page still leaving goes on as a finger takes the one under it',
    (t) async {
      await open(t);
      await push(t, 'Second');
      await t.pumpAndSettle();
      await push(t, 'Third');
      await t.pumpAndSettle();
      navigator.currentState!.pop();
      await t.pump();
      await t.pump(const Duration(milliseconds: 275));
      final leaving = at(t, 'Third'), under = at(t, 'Second');
      expect(leaving, inExclusiveRange(370, 390));
      final finger = await t.startGesture(const Offset(5, 400));
      await finger.moveBy(const Offset(30, 0));
      await t.pump();
      expect(navigator.currentState!.userGestureInProgress, isTrue);
      expect(at(t, 'Third'), moreOrLessEquals(leaving, epsilon: 1));
      expect(at(t, 'Second'), moreOrLessEquals(under + 30, epsilon: 1));
      await finger.up();
      await t.pumpAndSettle();
      expect(at(t, 'Second'), 0);
    },
  );

  testWidgets('pages that come and go leave no animation behind', (t) async {
    var held = 0;
    void count(ObjectEvent event) {
      if (event.object is! CurvedAnimation) return;
      if (event is ObjectCreated) held++;
      if (event is ObjectDisposed) held--;
    }

    FlutterMemoryAllocations.instance.addListener(count);
    addTearDown(() => FlutterMemoryAllocations.instance.removeListener(count));
    await open(t);
    final alone = held;
    await push(t, 'Second');
    final two = held;
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(held, two);
    navigator.currentState!.pop();
    await t.pumpAndSettle();
    expect(held, alone);
  });
}
