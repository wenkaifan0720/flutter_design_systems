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
              matching: find.bySubtype<ClipRRect>(),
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

  testWidgets(
    "with Reduce Motion a page comes and goes from the side as ever, as an iPhone's does",
    (t) async {
      final ways = <bool, List<(double, double)>>{};
      for (final reduced in [false, true]) {
        final way = ways[reduced] = [];
        await open(t, reduceMotion: reduced);
        await push(t, 'Second');
        Future<void> watch() async {
          for (var i = 0; i < 12; i++) {
            way.add((at(t, 'First'), at(t, 'Second')));
            await t.pump(const Duration(milliseconds: 16));
          }
        }

        await watch();
        await t.pumpAndSettle();
        expect(at(t, 'Second'), 0);
        navigator.currentState!.pop();
        await t.pump();
        await watch();
        await t.pumpAndSettle();
        expect(find.text('Second'), findsNothing);
        await t.pumpWidget(const SizedBox());
      }
      expect(ways[true], ways[false]);
      expect(ways[true]![6].$2, inExclusiveRange(20, 370));
    },
  );

  testWidgets('without animations a page is there at once, and gone at once', (
    t,
  ) async {
    navigator = GlobalKey();
    await t.pumpWidget(
      RawMotionScope(
        mode: RawMotionMode.off,
        child: GlassApp(
          navigatorKey: navigator,
          home: const GlassScope(child: Text('First')),
        ),
      ),
    );
    await push(t, 'Second');
    await t.pump();
    expect(at(t, 'Second'), 0);
    expect(find.text('First'), findsNothing);
    navigator.currentState!.pop();
    await t.pump();
    await t.pump();
    expect(find.text('Second'), findsNothing);
    expect(at(t, 'First'), 0);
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
