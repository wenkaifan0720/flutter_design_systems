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
    TextDirection way = TextDirection.ltr,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    navigator = GlobalKey();
    await t.pumpWidget(
      GlassApp(
        navigatorKey: navigator,
        builder: (context, page) => Directionality(
          textDirection: way,
          child: drags == null
              ? page!
              : ScrollConfiguration(
                  behavior: const ScrollBehavior().copyWith(dragDevices: drags),
                  child: page!,
                ),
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

  // Apple's pushed page follows 12 points behind the finger (iOS 27.2).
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
        await finger.moveTo(
          from + (Offset(way, 0) + across) * (i / frames),
          timeStamp: Duration(milliseconds: 16 * i),
        );
        await t.pump(const Duration(milliseconds: 16));
      }
      if (rest > 0) await t.pump(Duration(milliseconds: rest));
      await finger.up(timeStamp: Duration(milliseconds: 16 * frames + rest));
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

    testWidgets('it goes from past half way, and comes back from less', (
      t,
    ) async {
      await push(t, list);
      await t.pumpAndSettle();
      await pull(t, const Offset(120, 420), 200);
      expect(find.text('Row 3'), findsOneWidget);
      await pull(t, const Offset(120, 420), 230);
      expect(find.text('Row 3'), findsNothing);
      expect(find.text('First'), findsOneWidget);
    });

    testWidgets('on an iPad too it goes from 200 points on', (t) async {
      await push(t, list);
      t.view.physicalSize = const Size(834, 1210);
      await t.pumpAndSettle();
      await pull(t, const Offset(300, 420), 160);
      expect(find.text('First'), findsNothing);
      await pull(t, const Offset(300, 420), 240);
      expect(find.text('First'), findsOneWidget);
    });

    testWidgets('it goes when it is thrown', (t) async {
      await push(t, list);
      await t.pumpAndSettle();
      // At 570 points a second it comes back, at 940 it goes.
      await pull(t, const Offset(120, 420), 100, frames: 11, rest: 0);
      expect(find.text('First'), findsNothing);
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
      // A finger that misses the knob does nothing, as with Apple's.
      final there = level;
      await pull(t, Offset(box.left + box.width * .2, box.center.dy), 230);
      expect(level, there);
      expect(find.text('First'), findsNothing);
    });

    testWidgets('what scrolls sideways takes a finger on a slider', (t) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await push(
        t,
        (context) => SingleChildScrollView(
          controller: scroll,
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: 1200,
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 300,
                child: GlassSlider(value: .8, onChanged: (_) {}),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final box = t.getRect(find.byType(GlassSlider));
      await pull(t, Offset(box.left + 120, box.center.dy), -100);
      expect(scroll.offset, greaterThan(60));
    });

    testWidgets(
      'a finger on the caret or a handle of a field keeps it, one elsewhere in the field takes it',
      (t) async {
        final words = TextEditingController(text: 'Heather grows on the moor');
        addTearDown(words.dispose);
        await push(
          t,
          (context) => ListView(
            children: [
              const SizedBox(height: 200),
              GlassTextField(controller: words),
              const SizedBox(height: 900),
            ],
          ),
        );
        await t.pumpAndSettle();
        final field = find.byType(GlassTextField), box = t.getRect(field);
        final text = t.state<EditableTextState>(find.byType(EditableText));
        Offset letter(int at) {
          final it = text.renderEditable;
          return it.localToGlobal(
            it.getLocalRectForCaret(TextPosition(offset: at)).center,
          );
        }

        await t.tapAt(letter(1));
        await t.pumpAndSettle();
        words.selection = const TextSelection.collapsed(offset: 3);
        await t.pump(const Duration(seconds: 1));
        // From the caret on, which goes along.
        await pull(t, letter(3), letter(15).dx - letter(3).dx);
        expect(words.selection.isCollapsed, isTrue);
        expect(words.selection.baseOffset, closeTo(15, 1));
        expect(find.text('First'), findsNothing);
        // The handle at the end of a marked word.
        words.selection = const TextSelection.collapsed(offset: 0);
        await t.pump(const Duration(seconds: 1));
        await t.tapAt(letter(2));
        await t.pump(const Duration(milliseconds: 60));
        await t.tapAt(letter(2));
        await t.pumpAndSettle();
        expect(words.selection.textInside(words.text), 'Heather');
        final ends = text.renderEditable.getEndpointsForSelection(
          words.selection,
        );
        final handle =
            text.renderEditable.localToGlobal(ends.last.point) +
            const Offset(0, 4);
        await pull(t, handle, letter(16).dx - letter(7).dx);
        expect(words.selection.start, 0);
        expect(words.selection.end, greaterThan(12));
        expect(find.text('First'), findsNothing);
        // Apple's page goes under a finger that began elsewhere in it (iOS 27.2, with the keyboard and without).
        words.selection = const TextSelection.collapsed(offset: 0);
        await t.pump(const Duration(seconds: 1));
        await pull(t, letter(8), box.width * .65);
        expect(find.text('First'), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets('right to left it goes the other way', (t) async {
      await push(t, list, way: TextDirection.rtl);
      await t.pumpAndSettle();
      await pull(t, const Offset(100, 420), 260);
      expect(find.text('First'), findsNothing);
      await pull(t, const Offset(300, 420), -260);
      expect(find.text('First'), findsOneWidget);
    });

    testWidgets('what scrolls sideways under the finger keeps it', (t) async {
      final aside = ScrollController(initialScrollOffset: 400);
      addTearDown(aside.dispose);
      await push(
        t,
        (context) => ListView(
          children: [
            SizedBox(
              height: 100,
              child: ListView(
                controller: aside,
                scrollDirection: Axis.horizontal,
                children: [
                  for (var i = 0; i < 20; i++)
                    SizedBox(width: 100, child: Text('Tile $i')),
                ],
              ),
            ),
          ],
        ),
      );
      await t.pumpAndSettle();
      await pull(t, const Offset(120, 50), 240);
      expect(find.text('First'), findsNothing);
      expect(aside.offset, lessThan(200));
      // At its start too it is the list's, which gives there.
      aside.jumpTo(0);
      await t.pump();
      await pull(t, const Offset(120, 50), 240);
      expect(find.text('First'), findsNothing);
      expect(aside.offset, 0);
    });

    testWidgets('a finger that is taken away, as by a browser, leaves it', (
      t,
    ) async {
      await push(t, list);
      await t.pumpAndSettle();
      for (final x in [4.0, 100.0]) {
        final finger = await t.startGesture(Offset(x, 420));
        for (var i = 0; i < 12; i++) {
          await finger.moveBy(const Offset(22, 0));
          await t.pump(const Duration(milliseconds: 16));
        }
        await finger.cancel();
        await t.pumpAndSettle();
        expect(find.text('First'), findsNothing, reason: 'from $x');
        expect(t.getTopLeft(find.text('Row 3')).dx, 0);
      }
    });
  });
}
