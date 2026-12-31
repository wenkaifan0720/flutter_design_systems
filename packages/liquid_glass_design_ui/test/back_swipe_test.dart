import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A finger at the leading edge of a page that was pushed: what takes the page back, and what must not.
void main() {
  late GlobalKey<NavigatorState> navigator;

  Future<void> push(
    WidgetTester t,
    WidgetBuilder page, {
    Set<PointerDeviceKind>? drags,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    navigator = GlobalKey();
    await t.pumpWidget(
      GlassApp(
        navigatorKey: navigator,
        builder: drags == null
            ? null
            : (context, page) => ScrollConfiguration(
                behavior: const ScrollBehavior().copyWith(dragDevices: drags),
                child: page!,
              ),
        home: const GlassScope(child: Text('First')),
      ),
    );
    navigator.currentState!.push(
      GlassPageRoute<void>(
        builder: (context) => GlassScope(child: Builder(builder: page)),
      ),
    );
    await t.pump();
  }

  Future<void> swipe(WidgetTester t) async {
    await t.timedDragFrom(
      const Offset(5, 400),
      const Offset(300, 0),
      const Duration(milliseconds: 200),
    );
    await t.pumpAndSettle();
  }

  bool open() => find.text('Second').evaluate().isNotEmpty;

  testWidgets('a swipe takes the page back', (t) async {
    await push(t, (_) => const Text('Second'));
    await t.pumpAndSettle();
    await swipe(t);
    expect(open(), isFalse);
    expect(navigator.currentState!.userGestureInProgress, isFalse);
  });

  testWidgets(
    'a mouse leaves the page where it is, unless it drags lists too',
    (t) async {
      for (final drags in [false, true]) {
        await push(
          t,
          (_) => const Text('Second'),
          drags: {
            ...const ScrollBehavior().dragDevices,
            if (drags) PointerDeviceKind.mouse,
          },
        );
        await t.pumpAndSettle();
        await t.dragFrom(
          const Offset(5, 400),
          const Offset(300, 0),
          kind: PointerDeviceKind.mouse,
        );
        await t.pumpAndSettle();
        expect(open(), !drags);
        await t.pumpWidget(const SizedBox());
      }
    },
  );

  for (final ms in [16, 50, 120, 200, 260, 400]) {
    testWidgets('a tap at the edge $ms ms into a push leaves the page', (
      t,
    ) async {
      var taps = 0;
      await push(
        t,
        (_) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => taps++,
          child: const SizedBox.expand(child: Text('Second')),
        ),
      );
      await t.pump(Duration(milliseconds: ms));
      await t.tapAt(const Offset(10, 400));
      await t.pumpAndSettle();
      expect(open(), isTrue);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('a scroll at the edge during a push leaves the page', (t) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await push(
      t,
      (_) => ListView(
        controller: scroll,
        children: const [Text('Second'), SizedBox(height: 3000)],
      ),
    );
    await t.pump(const Duration(milliseconds: 250));
    await t.dragFrom(const Offset(10, 600), const Offset(0, -200));
    await t.pumpAndSettle();
    expect(open(), isTrue);
    expect(navigator.currentState!.userGestureInProgress, isFalse);
    await t.dragFrom(const Offset(10, 600), const Offset(0, -200));
    await t.pumpAndSettle();
    expect(scroll.offset, greaterThan(100));
    navigator.currentState!.pop();
    await t.pumpAndSettle();
    expect(open(), isFalse);
  });

  testWidgets('a page caught on its way in stays where it shows', (t) async {
    await push(t, (_) => const Text('Second'));
    await t.pump(const Duration(milliseconds: 160));
    double at() => t.getTopLeft(find.text('Second')).dx;
    final before = at(), finger = await t.startGesture(const Offset(5, 400));
    expect(before, inExclusiveRange(20, 370));
    await finger.moveBy(const Offset(20, 0));
    await t.pump();
    expect(at(), moreOrLessEquals(before + 20, epsilon: 1));
    await finger.moveBy(const Offset(-20, 0));
    await finger.up();
    await t.pumpAndSettle();
    expect(navigator.currentState!.userGestureInProgress, isFalse);
  });

  testWidgets('pages replaced under a finger let go of it', (t) async {
    await push(t, (_) => const Text('Second'));
    await t.pumpAndSettle();
    final finger = await t.startGesture(const Offset(5, 400));
    await finger.moveBy(const Offset(60, 0));
    await t.pump();
    expect(navigator.currentState!.userGestureInProgress, isTrue);
    navigator.currentState!.pushAndRemoveUntil(
      GlassPageRoute<void>(
        builder: (_) => const GlassScope(child: Text('Third')),
      ),
      (_) => false,
    );
    await t.pumpAndSettle();
    await finger.up();
    await t.pumpAndSettle();
    expect(navigator.currentState!.userGestureInProgress, isFalse);
    expect(find.text('Third'), findsOneWidget);
  });

  testWidgets('a page with unsaved work stays, from the moment it has some', (
    t,
  ) async {
    var unsaved = false;
    late StateSetter set;
    final asked = <bool>[];
    await push(
      t,
      (_) => StatefulBuilder(
        builder: (context, setState) {
          set = setState;
          return PopScope(
            canPop: !unsaved,
            onPopInvokedWithResult: (popped, _) => asked.add(popped),
            child: const Text('Second'),
          );
        },
      ),
    );
    await t.pumpAndSettle();
    set(() => unsaved = true);
    await t.pump();
    await swipe(t);
    expect(open(), isTrue);
    set(() => unsaved = false);
    await t.pump();
    await swipe(t);
    expect(open(), isFalse);
    expect(asked, [true]);
  });

  testWidgets('a page with something of its own to close first stays', (
    t,
  ) async {
    late BuildContext page;
    await push(t, (context) {
      page = context;
      return const Text('Second');
    });
    await t.pumpAndSettle();
    final entry = LocalHistoryEntry();
    ModalRoute.of(page)!.addLocalHistoryEntry(entry);
    await t.pump();
    await swipe(t);
    expect(open(), isTrue);
    entry.remove();
    await t.pump();
    await swipe(t);
    expect(open(), isFalse);
  });

  // Apple's pushed page, iOS 27.2: 12 points behind the finger; let go at rest it stayed at 208 and left at 213, on an iPhone and an iPad.
  group('from the middle of the page', () {
    Future<void> pull(
      WidgetTester t,
      Offset from,
      double way, {
      int frames = 40,
      int rest = 400,
      Offset across = Offset.zero,
    }) async {
      final finger = await t.startGesture(from);
      for (var i = 1; i <= frames; i++) {
        await finger.moveTo(from + (Offset(way, 0) + across) * (i / frames));
        await t.pump(const Duration(milliseconds: 16));
      }
      if (rest > 0) await t.pump(Duration(milliseconds: rest));
      await finger.up();
      await t.pumpAndSettle();
    }

    Widget list(BuildContext context) => ListView(
      children: [
        for (var i = 0; i < 40; i++)
          SizedBox(height: 50, child: Text('Row $i')),
      ],
    );

    testWidgets('it follows the finger, 12 points behind it', (t) async {
      await push(t, list);
      await t.pumpAndSettle();
      final finger = await t.startGesture(const Offset(150, 420));
      for (var i = 1; i <= 10; i++) {
        await finger.moveBy(const Offset(10, 0));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(t.getTopLeft(find.text('Row 3')).dx, closeTo(88, .5));
      await finger.up();
      await t.pumpAndSettle();
    });

    testWidgets('it goes 230 points on, and comes back from 200', (t) async {
      await push(t, list);
      await t.pumpAndSettle();
      await pull(t, const Offset(120, 420), 200);
      expect(find.text('Row 3'), findsOneWidget);
      await pull(t, const Offset(120, 420), 230);
      expect(find.text('Row 3'), findsNothing);
      expect(find.text('First'), findsOneWidget);
    });

    testWidgets(
      'it goes 230 points on also where the page is as wide as an iPad',
      (t) async {
        await push(t, list);
        t.view.physicalSize = const Size(834, 1210);
        await t.pumpAndSettle();
        await pull(t, const Offset(300, 420), 230);
        expect(find.text('First'), findsOneWidget);
      },
    );

    testWidgets('it goes when it is thrown', (t) async {
      await push(t, list);
      await t.pumpAndSettle();
      await pull(t, const Offset(120, 420), 90, frames: 6, rest: 0);
      expect(find.text('First'), findsOneWidget);
    });

    testWidgets('a finger that goes the other way, or down, leaves it', (
      t,
    ) async {
      await push(t, list);
      await t.pumpAndSettle();
      await pull(t, const Offset(340, 420), -260);
      expect(find.text('Row 3'), findsOneWidget);
      await pull(t, const Offset(120, 420), 60, across: const Offset(0, -240));
      expect(find.text('First'), findsNothing);
      expect(find.text('Row 3'), findsNothing); // scrolled away
    });

    testWidgets('a row that swipes and a slider keep their finger', (t) async {
      var level = .3, asked = 0;
      await push(
        t,
        (context) => StatefulBuilder(
          builder: (context, set) => ListView(
            children: [
              GlassSwipeRow(
                startActions: [
                  GlassSwipeAction(
                    label: 'Read',
                    icon: const SizedBox(),
                    onPressed: () => asked++,
                  ),
                ],
                child: const SizedBox(height: 60, child: Text('A row')),
              ),
              SizedBox(
                height: 60,
                child: GlassSlider(
                  value: level,
                  onChanged: (to) => set(() => level = to),
                ),
              ),
            ],
          ),
        ),
      );
      await t.pumpAndSettle();
      await pull(t, t.getCenter(find.text('A row')) + const Offset(40, 0), 100);
      expect(find.text('Read'), findsOneWidget);
      final box = t.getRect(find.byType(GlassSlider));
      await pull(t, Offset(box.left + box.width * .3, box.center.dy), 230);
      expect(level, greaterThan(.7));
      expect(find.text('First'), findsNothing);
    });

    testWidgets('right to left it goes the other way', (t) async {
      await push(
        t,
        (context) => Directionality(
          textDirection: TextDirection.rtl,
          child: list(context),
        ),
      );
      await t.pumpAndSettle();
      // The page's own way is the app's: left to right here.
      await pull(t, const Offset(120, 420), 230);
      expect(find.text('First'), findsOneWidget);
    });
  });
}
