import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A sheet's heights as an app has them: in points beside shares of the room, one it sets and hears of, a page that answers under it up to
// one of them, and a sheet that only the app closes. Against SwiftUI's presentationDetents, presentationBackgroundInteraction and
// interactiveDismissDisabled on the iOS 27.2 simulator (an iPhone 17 Pro, 402 by 874).
void main() {
  late GlobalKey<NavigatorState> nav;
  late bool open;
  late double? height;
  late bool takes; // whether the app takes a new height over
  late List<double> heights;
  late List<bool> closes;
  late List<double> goes;
  late int taps;
  late StateSetter set;
  final list = ScrollController(), typed = TextEditingController();
  tearDownAll(() {
    list.dispose();
    typed.dispose();
  });
  setUp(() {
    nav = GlobalKey();
    open = true;
    height = null;
    takes = true;
    heights = const [240, .5, 1];
    closes = [];
    goes = [];
    taps = 0;
    typed.clear();
  });
  const body = Key('body');

  Widget page({double? undimmedUpTo, bool dismissible = true, bool? grabber}) =>
      StatefulBuilder(
        builder: (context, setState) {
          set = setState;
          return GlassSheet(
            open: open,
            heights: heights,
            height: height,
            onHeightChanged: (to) {
              goes.add(to);
              if (takes && height != null) setState(() => height = to);
            },
            undimmedUpTo: undimmedUpTo,
            dismissible: dismissible,
            grabber: grabber,
            onOpenChanged: (on) {
              closes.add(on);
              setState(() => open = on);
            },
            semanticLabel: 'Places',
            content: (context) => SizedBox.expand(
              key: body,
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: GlassButton(
                    onPressed: () {},
                    child: const Text('On the sheet'),
                  ),
                ),
              ),
            ),
            child: ColoredBox(
              color: const Color(0xFFFFFFFF),
              child: ListView(
                controller: list,
                padding: const EdgeInsets.only(top: 80),
                children: [
                  GlassTextField(controller: typed, hintText: 'On the page'),
                  Align(
                    child: GlassButton(
                      onPressed: () => taps++,
                      child: const Text('Page'),
                    ),
                  ),
                  const SizedBox(height: 2000),
                ],
              ),
            ),
          );
        },
      );

  Future<void> show(
    WidgetTester t, {
    double? undimmedUpTo,
    bool dismissible = true,
    bool? grabber,
    bool desk = false,
    bool pushed = false,
    bool still = false,
    TextDirection way = TextDirection.ltr,
    Size size = const Size(402, 874),
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 62, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
    if (still) {
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    }
    addTearDown(t.view.reset);
    Widget sheet() => page(
      undimmedUpTo: undimmedUpTo,
      dismissible: dismissible,
      grabber: grabber,
    );
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        navigatorKey: nav,
        builder: (context, child) => Directionality(
          textDirection: way,
          child: desk
              ? GlassSizes.desktop(child: child!)
              : GlassSizes.touch(child: child!),
        ),
        home: pushed ? const Text('The first page') : sheet(),
      ),
    );
    if (pushed) {
      nav.currentState!.push(
        GlassPageRoute<void>(builder: (context) => sheet()),
      );
    }
    await t.pumpAndSettle();
  }

  double top(WidgetTester t) => t.getRect(find.byKey(body)).top;
  Finder handle() => find.bySemanticsLabel('Drag handle');
  // Where it is with its glass so many points high, and at a height in points: above the safe area.
  double topOf(double high) => 874 - 8 - high;
  double points(double high) => 874 - 34 - high;
  const half = .5 * (874 - 16 - 62);

  // How dark the page beside it is.
  double shade(WidgetTester t) {
    var seen = 0.0;
    expect(
      t.renderObject(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_Shade',
        ),
      ),
      paints..everything((method, args) {
        if (method == #drawRect) seen = (args[1] as Paint).color.a;
        return true;
      }),
    );
    return seen;
  }

  // A slow pull that comes to rest under the finger.
  Future<void> pull(WidgetTester t, double by, {double? from}) async {
    final finger = await t.startGesture(Offset(201, from ?? top(t) + 14));
    for (var i = 0; i < 20; i++) {
      await finger.moveBy(Offset(0, by / 20));
      await t.pump(const Duration(milliseconds: 16));
    }
    await t.pump(const Duration(milliseconds: 300));
    await finger.moveBy(Offset.zero);
    await finger.up();
    await t.pumpAndSettle();
  }

  testWidgets('a height above 1 is in points', (t) async {
    await show(t);
    expect(top(t), closeTo(points(240), .5));
    await t.tap(handle());
    await t.pumpAndSettle();
    expect(top(t), closeTo(topOf(half), .5));
    await t.tap(handle());
    await t.pumpAndSettle();
    expect(top(t), 62);
    // In a window lower than that it is as high as the room.
    set(() => heights = const [900]);
    await t.pumpAndSettle();
    expect(top(t), closeTo(62 + 8, .5));
  });

  testWidgets('a card is as high as its points, on an iPad', (t) async {
    heights = const [300];
    await show(t, size: const Size(834, 1210));
    expect(t.getSize(find.byKey(body)), const Size(580, 300));
    set(() => heights = const [900]);
    await t.pumpAndSettle();
    expect(t.getSize(find.byKey(body)).height, 660);
  });

  testWidgets('it stays at its height as others come and go', (t) async {
    heights = const [240];
    await show(t);
    set(() => heights = const [240, 1]);
    await t.pumpAndSettle();
    expect(top(t), closeTo(points(240), .5));
    await t.tap(handle());
    await t.pumpAndSettle();
    expect(top(t), 62);
    // The nearest to the one that has gone.
    set(() => heights = const [240, .5]);
    await t.pumpAndSettle();
    expect(top(t), closeTo(topOf(half), .5));
    expect(goes, [1]);
    expect(closes, isEmpty);
  });

  testWidgets('a height of none it can have is a mistake that says so', (
    t,
  ) async {
    for (final (all, one, text) in [
      (const [1.2], null, '1.2'),
      (const [0.0, 1.0], null, '0.0'),
      (const [240.0, 1.0], .5, 'height'),
    ]) {
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: GlassSheet(
            open: false,
            heights: all,
            height: one,
            onOpenChanged: (_) {},
            content: (context) => const SizedBox(),
            child: const SizedBox(),
          ),
        ),
      );
      expect('${t.takeException()}', contains(text), reason: '$all');
    }
  });

  testWidgets('it opens at the height the app sets, and goes where that goes', (
    t,
  ) async {
    height = .5;
    await show(t);
    expect(top(t), closeTo(topOf(half), .5));
    set(() => height = 240);
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    expect(top(t), inExclusiveRange(topOf(half) + 1, points(240) - 1));
    await t.pumpAndSettle();
    expect(top(t), closeTo(points(240), .5));
    set(() => height = 1);
    await t.pumpAndSettle();
    expect(top(t), 62);
    expect(goes, isEmpty, reason: 'the app knows');
    // Set while it is away, or on its way out.
    set(() => open = false);
    await t.pumpAndSettle();
    set(() => height = .5);
    await t.pumpAndSettle();
    set(() => open = true);
    await t.pumpAndSettle();
    expect(top(t), closeTo(topOf(half), .5));
    set(() => open = false);
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    set(() {
      open = true;
      height = 240;
    });
    await t.pumpAndSettle();
    expect(top(t), closeTo(points(240), .5));
  });

  testWidgets('with Reduce Motion it is there at once', (t) async {
    height = .5;
    await show(t, still: true);
    expect(top(t), closeTo(topOf(half), .5));
    set(() => height = 240);
    await t.pump();
    await t.pump();
    expect(top(t), closeTo(points(240), .5));
  });

  testWidgets(
    'a finger and the grabber tell the app of a new height, and it goes back where the app keeps the old one',
    (t) async {
      height = 240;
      await show(t);
      await pull(t, -160);
      expect(goes, [.5]);
      expect(top(t), closeTo(topOf(half), .5));
      await t.tap(handle());
      await t.pumpAndSettle();
      expect(goes, [.5, 1]);
      expect(top(t), 62);
      takes = false;
      await t.tap(handle());
      await t.pumpAndSettle();
      expect(goes, [.5, 1, 240]);
      expect(top(t), 62, reason: 'the app kept it');
      // Back at the height it was: nothing to tell.
      await pull(t, 30);
      expect(goes, hasLength(3));
    },
  );

  testWidgets('without a height of the app it keeps its own and tells it', (
    t,
  ) async {
    await show(t);
    await pull(t, -160);
    expect(goes, [.5]);
    expect(top(t), closeTo(topOf(half), .5));
  });

  testWidgets('a keyboard takes it up without telling, and lets it back', (
    t,
  ) async {
    height = 240;
    await show(t);
    Future<void> keyboard(double high) async {
      t.view.viewInsets = FakeViewPadding(bottom: high);
      await t.pumpAndSettle();
    }

    await keyboard(336);
    expect(top(t), 62);
    await keyboard(0);
    expect(top(t), closeTo(points(240), .5));
    // One the app sets meanwhile waits for the keyboard to go.
    await keyboard(336);
    set(() => height = .5);
    await t.pumpAndSettle();
    expect(top(t), 62);
    await keyboard(0);
    expect(top(t), closeTo(topOf(half), .5));
    expect(goes, isEmpty);
  });

  group('up to undimmedUpTo', () {
    testWidgets('the page keeps its light and answers a finger', (t) async {
      await show(t, undimmedUpTo: .5);
      for (final lower in [true, false]) {
        expect(shade(t), 0);
        await t.tap(find.text('Page'));
        await t.pumpAndSettle();
        expect(taps, lower ? 1 : 2);
        expect(open, isTrue, reason: 'a tap beside it is the page\'s');
        await t.dragFrom(const Offset(201, 300), const Offset(0, -30));
        await t.pumpAndSettle();
        expect(list.offset, greaterThan(0));
        list.jumpTo(0);
        if (lower) {
          await t.tap(handle());
          await t.pumpAndSettle();
        }
      }
      expect(closes, isEmpty);
    });

    for (final way in TextDirection.values) {
      testWidgets('it answers right beside the glass: ${way.name}', (t) async {
        height = 240;
        await show(t, undimmedUpTo: .5, way: way);
        for (final x in [4.0, 398.0]) {
          list.jumpTo(0);
          await t.dragFrom(Offset(x, 700), const Offset(0, -100));
          await t.pumpAndSettle();
          expect(list.offset, greaterThan(50), reason: '$x');
          expect(top(t), closeTo(points(240), .5));
        }
      });
    }

    testWidgets('above it the page is dark and waits', (t) async {
      await show(t, undimmedUpTo: .5);
      set(() => height = 1);
      await t.pumpAndSettle();
      expect(shade(t), closeTo(.2, .005));
      await t.tapAt(const Offset(201, 30));
      await t.pumpAndSettle();
      expect(closes, [false], reason: 'beside it is outside again');
    });

    testWidgets('the page gets darker as far as the sheet has come', (t) async {
      height = .5;
      await show(t, undimmedUpTo: .5);
      final finger = await t.startGesture(Offset(201, top(t) + 14));
      final from = top(t), way = from - 62;
      for (var i = 0; i < 24; i++) {
        await finger.moveBy(const Offset(0, -10));
        await t.pump(const Duration(milliseconds: 16));
        expect(
          shade(t),
          closeTo(.2 * ((from - top(t)) / way).clamp(0, 1), .008),
        );
      }
      await finger.up();
      await t.pumpAndSettle();
    });

    testWidgets('null: dark under every height, and a tap beside it closes', (
      t,
    ) async {
      await show(t);
      expect(shade(t), closeTo(.2, .005));
      await t.tap(find.text('Page'), warnIfMissed: false);
      await t.pumpAndSettle();
      expect(taps, 0);
      expect(closes, [false]);
    });

    testWidgets('a screen reader reaches the page, and not above it', (
      t,
    ) async {
      final hears = t.ensureSemantics();
      await show(t, undimmedUpTo: .5);
      expect(find.semantics.byLabel('Page'), findsOne);
      expect(find.semantics.byLabel('On the sheet'), findsOne);
      set(() => height = 1);
      await t.pumpAndSettle();
      expect(find.semantics.byLabel('Page'), findsNothing);
      expect(find.semantics.byLabel('On the sheet'), findsOne);
      set(() => height = 240);
      await t.pumpAndSettle();
      expect(find.semantics.byLabel('Page'), findsOne);
      hears.dispose();
    });

    testWidgets('Tab goes on into the page and back into the sheet', (t) async {
      await show(t, undimmedUpTo: .5);
      final seen = <String>[];
      for (var i = 0; i < 8; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        final now = FocusManager.instance.primaryFocus!;
        seen.add(
          Focus.maybeOf(now.context!) != null &&
                  t.getRect(find.byKey(body)).overlaps(now.rect.deflate(1))
              ? 'sheet'
              : 'page',
        );
      }
      expect(seen, containsAll(['sheet', 'page']), reason: '$seen');
      // Enter on the page's button is the page's.
      while (FocusManager.instance.primaryFocus!.rect.center.dy > 200) {
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
      }
    });

    testWidgets('a field of the page has the keyboard, the sheet stays', (
      t,
    ) async {
      height = 240;
      await show(t, undimmedUpTo: .5);
      await t.tap(find.byType(GlassTextField));
      await t.pumpAndSettle();
      t.view.viewInsets = const FakeViewPadding(bottom: 336);
      await t.pumpAndSettle();
      expect(top(t), closeTo(points(240), .5));
      t.testTextInput.enterText('Meadow');
      await t.pump();
      expect(typed.text, 'Meadow');
      // Closed, it takes nothing from it.
      set(() => open = false);
      await t.pumpAndSettle();
      expect(t.testTextInput.isVisible, isTrue);
    });

    testWidgets(
      'the page goes back with its own button, and the sheet too',
      (t) async {
        await show(t, undimmedUpTo: .5, pushed: true);
        expect(await nav.currentState!.maybePop(), isTrue);
        await t.pump();
        await t.pump();
        await t.pump(const Duration(milliseconds: 150));
        if (defaultTargetPlatform == TargetPlatform.android) {
          // Android's back closes what lies over the page first.
          expect(closes, [false]);
          await t.pumpAndSettle();
          expect(find.text('Page'), findsOne);
          return;
        }
        expect(
          top(t),
          greaterThan(points(240) + 20),
          reason: 'on its way down',
        );
        await t.pumpAndSettle();
        expect(find.text('The first page'), findsOne);
        expect(find.byKey(body), findsNothing);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
    );

    testWidgets('a finger from the edge takes the page back', (t) async {
      await show(t, undimmedUpTo: .5, pushed: true);
      await t.timedDragFrom(
        const Offset(3, 300),
        const Offset(300, 0),
        const Duration(milliseconds: 300),
      );
      await t.pumpAndSettle();
      expect(find.text('The first page'), findsOne);
      expect(find.byKey(body), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('a pull still takes it away', (t) async {
      await show(t, undimmedUpTo: .5);
      await pull(t, 200);
      expect(closes, [false]);
      expect(find.byKey(body), findsNothing);
    });
  });

  group('one that is not dismissible', () {
    testWidgets(
      'stays for a tap beside it, a pull, Escape and back',
      (t) async {
        await show(t, dismissible: false, pushed: true);
        final rest = top(t);
        await t.tapAt(const Offset(201, 300));
        await t.pumpAndSettle();
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        await nav.currentState!.maybePop();
        await t.pumpAndSettle();
        await t.timedDragFrom(
          const Offset(3, 300),
          const Offset(300, 0),
          const Duration(milliseconds: 300),
        );
        await t.pumpAndSettle();
        await pull(t, 220);
        await t.timedDragFrom(
          Offset(201, rest + 14),
          const Offset(0, 200),
          const Duration(milliseconds: 120),
        );
        await t.pumpAndSettle();
        expect(top(t), closeTo(rest, .5));
        expect(closes, isEmpty);
        expect(taps, 0);
        set(() => open = false);
        await t.pumpAndSettle();
        expect(find.byKey(body), findsNothing);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
    );

    // Apple's, pulled 260 points at 200 a second from .medium: 24, 45.7, 57, 67, 76.7 and 80.7 points down as the finger has come 50, 101, 136,
    // 167, 211 and 238.
    testWidgets('gives a little under a finger, as Apple\'s', (t) async {
      heights = const [.5, 1];
      await show(t, dismissible: false);
      final rest = top(t);
      final finger = await t.startGesture(Offset(201, rest + 14));
      await finger.moveBy(const Offset(0, 10));
      await finger.moveBy(const Offset(0, .1));
      await t.pump();
      final from = top(t);
      var at = 0.0;
      for (final (way, apple) in const [
        (50.0, 24.0),
        (101.0, 45.7),
        (136.0, 57.0),
        (167.0, 67.0),
        (211.0, 76.7),
        (238.0, 80.7),
      ]) {
        await finger.moveBy(Offset(0, way - at));
        at = way;
        await t.pump();
        expect(top(t) - from, closeTo(apple, 2.5), reason: '$way');
      }
      await finger.up();
      await t.pumpAndSettle();
      expect(top(t), closeTo(rest, .5));
    });

    testWidgets('has a grabber only to go to another height', (t) async {
      heights = const [.5];
      await show(t, dismissible: false, grabber: true);
      expect(handle(), findsNothing);
      set(() => heights = const [240, .5]);
      await t.pumpAndSettle();
      await t.tap(handle());
      await t.pumpAndSettle();
      expect(top(t), closeTo(points(240), .5));
      await t.tap(handle());
      await t.pumpAndSettle();
      expect(top(t), closeTo(topOf(half), .5));
      expect(closes, isEmpty);
    });
  });

  // Opened from what lies on the first, as SwiftUI's from within one.
  testWidgets('a second sheet lies over it, and leaves it there', (t) async {
    t.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 62, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(t.view.reset);
    var second = false;
    await t.pumpWidget(
      GlassApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return GlassSheet(
              open: open,
              onOpenChanged: (on) => setState(() {
                closes.add(on);
                open = on;
              }),
              heights: heights,
              undimmedUpTo: .5,
              content: (context) => GlassSheet(
                open: second,
                onOpenChanged: (on) => setState(() => second = on),
                heights: const [300],
                content: (context) => const SizedBox.expand(
                  child: Center(child: Text('The second')),
                ),
                child: const SizedBox.expand(key: body),
              ),
              child: Center(
                child: GlassButton(
                  onPressed: () => taps++,
                  child: const Text('Page'),
                ),
              ),
            );
          },
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(top(t), closeTo(points(240), .5));
    await t.tap(find.text('Page'));
    expect(taps, 1);
    set(() => second = true);
    await t.pumpAndSettle();
    expect(find.text('The second'), findsOne);
    expect(top(t), closeTo(points(240), .5));
    // The page waits under the second, and a tap beside that closes it alone.
    await t.tap(find.text('Page'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect((taps, second, open), (1, false, true));
    set(() => second = true);
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect((second, open), (false, true));
    expect(top(t), closeTo(points(240), .5));
    await t.tap(find.text('Page'));
    expect(taps, 2);
    expect(closes, isEmpty);
  });

  testWidgets('a Mac\'s sheet has no heights, and stays where it may not go', (
    t,
  ) async {
    height = .5;
    await show(
      t,
      desk: true,
      undimmedUpTo: .5,
      dismissible: false,
      size: const Size(1280, 800),
    );
    final at = t.getRect(find.byKey(body));
    expect(at.width, 580);
    expect(at.center.dy, closeTo(400, 1));
    expect(handle(), findsNothing);
    expect(shade(t), greaterThan(.5));
    set(() => height = 1);
    await t.pumpAndSettle();
    expect(t.getRect(find.byKey(body)), at);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.tapAt(const Offset(100, 400));
    await t.pumpAndSettle();
    expect(t.getRect(find.byKey(body)), at);
    expect(closes, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
