import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawScrollPadding;

// Apple's page under a large title, measured on an iPhone 17 Pro (iOS 27.2): 0 with the page at its top, 52 with the title just gone.
const iPhone = TargetPlatformVariant(<TargetPlatform>{TargetPlatform.iOS}),
    phones = TargetPlatformVariant(<TargetPlatform>{
      TargetPlatform.iOS,
      TargetPlatform.android,
    });

void main() {
  setUpAll(loadGlass);

  late ScrollController page;

  // A page whose rows are [rows] high in all, in a phone's window 874 high.
  Future<void> open(
    WidgetTester t, {
    double rows = 3000,
    double at = 0,
    bool large = true,
    GlassToolbarSearch? search,
    Widget? row,
  }) async {
    t.view
      ..devicePixelRatio = 3
      ..physicalSize = const Size(402, 874) * 3
      ..viewPadding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3)
      ..padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    addTearDown(t.view.reset);
    page = ScrollController(initialScrollOffset: at);
    addTearDown(page.dispose);
    await t.pumpWidget(
      GlassApp(
        home: GlassBarRoom(
          bar: GlassNavigationBar(
            title: const Text('People'),
            large: large,
            controller: page,
            search: search,
          ),
          builder: (context, top) => ListView(
            controller: page,
            padding: EdgeInsets.only(top: top, bottom: 34),
            children: [
              ?row,
              SizedBox(key: const Key('rows'), height: rows),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // A finger that takes the page to [to], stands there, and lets go.
  Future<void> leave(WidgetTester t, double to) async {
    final from = page.offset,
        finger = await t.startGesture(const Offset(200, 500));
    await finger.moveBy(Offset(0, to > from ? -20 : 20));
    await finger.moveBy(Offset(0, page.offset - to));
    expect(page.offset, closeTo(to, .01));
    await t.pump(const Duration(milliseconds: 300));
    await finger.up();
  }

  testWidgets('let go of halfway the page goes to the nearer of two places', (
    t,
  ) async {
    await open(t);
    for (final (from, to, rests) in <(double, double, double)>[
      (0, 8, 0),
      (0, 26, 0),
      (0, 28, 52),
      (0, 46, 52),
      (0, 56, 56),
      (70, 44.3, 52),
      (70, 30.3, 52),
      (70, 24.3, 0),
    ]) {
      page.jumpTo(from);
      await t.pump();
      await leave(t, to);
      await t.pumpAndSettle();
      expect(page.offset, rests, reason: 'from $from to $to');
    }
  }, variant: phones);

  testWidgets('from a still finger it goes at once and slows all the way', (
    t,
  ) async {
    await open(t);
    await leave(t, 28);
    await t.pump();
    // Of the way that was left at the start, after so many pictures.
    for (final part in [.790, .616, .481, .378, .293, .229]) {
      await t.pump(const Duration(microseconds: 16667));
      expect((52 - page.offset) / 24, closeTo(part, .01));
    }
  }, variant: iPhone);

  testWidgets('a throw that would end in between slows to the place itself', (
    t,
  ) async {
    await open(t);
    for (final (speed, rests) in [(658.0, 0.0), (600.0, 52.0)]) {
      page.jumpTo(405);
      await t.pump();
      final before = page.offset;
      await t.flingFrom(const Offset(200, 300), const Offset(0, 60), speed);
      final left = page.offset;
      expect(left, lessThan(before));
      var last = left;
      while (t.binding.hasScheduledFrame) {
        await t.pump(const Duration(milliseconds: 16));
        // It never turns back, nor passes the place.
        expect(page.offset, lessThanOrEqualTo(last));
        last = page.offset;
      }
      expect(page.offset, rests, reason: 'at $speed');
    }
  }, variant: iPhone);

  testWidgets('a short flick goes on to the place ahead of it', (t) async {
    await open(t);
    for (final (from, by, rests) in [(0.0, -12.0, 52.0), (48.0, 12.0, 0.0)]) {
      page.jumpTo(from);
      await t.pump();
      final finger = await t.startGesture(const Offset(200, 500));
      // 250 points a second, after the finger's first 20.
      await finger.moveBy(Offset(0, by.sign * 20));
      final begun = page.offset;
      for (var i = 1; i <= 6; i++) {
        await finger.moveBy(
          Offset(0, by / 6),
          timeStamp: Duration(milliseconds: 8 * i),
        );
      }
      final left = page.offset;
      expect((left - begun).sign, -by.sign);
      await finger.up(timeStamp: const Duration(milliseconds: 48));
      await t.pump();
      await t.pump(const Duration(milliseconds: 16));
      // At the finger's speed, 4 points a picture, and not much quicker.
      expect((page.offset - left).abs(), inInclusiveRange(2.5, 5));
      await t.pumpAndSettle();
      expect(page.offset, rests, reason: 'from $from');
    }
  }, variant: const TargetPlatformVariant({TargetPlatform.android}));

  testWidgets('without a large title it stays where it is let go of', (
    t,
  ) async {
    await open(t, large: false);
    await leave(t, 30);
    await t.pumpAndSettle();
    expect(page.offset, 30);
  }, variant: phones);

  testWidgets('the place is where the titles change', (t) async {
    await open(t);
    await leave(t, 40);
    await t.pumpAndSettle();
    expect(page.offset, GlassNavigationBar.largeHeight - 10);
  }, variant: iPhone);

  testWidgets('the place is where the bar says it covers least', (t) async {
    await open(t);
    final covers = t.widget<RawScrollPadding>(
      find
          .ancestor(
            of: find.byType(ListView),
            matching: find.byType(RawScrollPadding),
          )
          .first,
    );
    await leave(t, 40);
    await t.pumpAndSettle();
    expect(page.offset, covers.padding.top - covers.scrolled.top);
  }, variant: iPhone);

  testWidgets('a page opened halfway stays there until a finger has it', (
    t,
  ) async {
    await open(t, at: 30);
    expect(page.offset, 30);
    await t.pump(const Duration(seconds: 1));
    expect(page.offset, 30);
    // Also where the page is laid out anew.
    t.view.physicalSize = const Size(402, 800) * 3;
    await t.pumpAndSettle();
    expect(page.offset, 30);
    await leave(t, 32);
    await t.pumpAndSettle();
    expect(page.offset, 52);
  }, variant: phones);

  testWidgets('what the app, a reader, a focus or a wheel do stays', (t) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await open(
      t,
      row: Padding(
        padding: const EdgeInsets.only(top: 714),
        child: Focus(focusNode: focus, child: const SizedBox(height: 40)),
      ),
    );
    page.jumpTo(30);
    await t.pumpAndSettle();
    expect(page.offset, 30);
    page.jumpTo(0);
    page.animateTo(
      20,
      duration: const Duration(milliseconds: 100),
      curve: Curves.linear,
    );
    await t.pumpAndSettle();
    expect(page.offset, 20);

    // A reader brings a row into sight that lies just under the screen's foot; a field that gets the focus does the same.
    page.jumpTo(0);
    await t.pump();
    final row = t.renderObject(
      find.byWidgetPredicate((w) => w is SizedBox && w.height == 40),
    );
    row.showOnScreen();
    await t.pumpAndSettle();
    final shown = page.offset;
    expect(shown, inExclusiveRange(20, 52));
    page.jumpTo(0);
    await t.pump();
    focus.requestFocus();
    await t.pump();
    await Scrollable.ensureVisible(
      focus.context!,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
    await t.pumpAndSettle();
    expect(page.offset, shown);

    page.jumpTo(0);
    await t.pump();
    final wheel = TestPointer(7, PointerDeviceKind.mouse);
    await t.sendEventToBinding(wheel.hover(const Offset(200, 500)));
    await t.sendEventToBinding(wheel.scroll(const Offset(0, 12)));
    await t.sendEventToBinding(wheel.scroll(const Offset(0, 12)));
    await t.pumpAndSettle();
    expect(page.offset, 24);
  }, variant: phones);

  testWidgets('with a search that comes out there are three places', (t) async {
    await open(t, search: const GlassToolbarSearch());
    double stands() => t.getTopLeft(find.byKey(const Key('rows'))).dy;
    final top = stands();
    Future<double> after(double by) async {
      final finger = await t.startGesture(const Offset(200, 400));
      await finger.moveBy(Offset(0, by.sign * 20));
      await finger.moveBy(Offset(0, by - by.sign * 20));
      await t.pump(const Duration(milliseconds: 300));
      await finger.up();
      await t.pumpAndSettle();
      return top - stands();
    }

    final out = await after(50);
    expect(out, inInclusiveRange(-60, -44));
    expect(await after(-24), out);
    expect(await after(-32), 0);
    expect(await after(-24), 0);
    expect(await after(-32), 52);
    expect(await after(24), 52);
    expect(await after(32), 0);
    expect(await after(50), out);
    // Past the search and on: by the same halves.
    expect(await after(out - 24), 0);
    await after(50);
    expect(await after(out - 32), 52);
  }, variant: phones);

  testWidgets("a screen reader's scroll stays where it ends", (t) async {
    final reader = t.ensureSemantics();
    await open(t);
    page.jumpTo(740);
    await t.pumpAndSettle();
    t.semantics.scrollDown();
    await t.pumpAndSettle();
    expect(page.offset, closeTo(740 - 874 * .8, .01));
    reader.dispose();
  }, variant: phones);

  testWidgets('caught on its way and let go of, it goes on or back', (t) async {
    await open(t);
    await leave(t, 28);
    await t.pump();
    await t.pump(const Duration(milliseconds: 34));
    final caught = page.offset;
    expect(caught, inExclusiveRange(30, 50));
    final finger = await t.startGesture(const Offset(200, 500));
    await t.pump(const Duration(milliseconds: 400));
    expect(page.offset, caught);
    await finger.up();
    await t.pumpAndSettle();
    expect(page.offset, 52);
  }, variant: phones);

  testWidgets('a list that is given another controller knows its title still', (
    t,
  ) async {
    await open(t);
    final first = page, list = t.state(find.byType(Scrollable).first);
    await open(t);
    expect(page, isNot(first));
    expect(t.state(find.byType(Scrollable).first), list);
    await leave(t, 40);
    await t.pumpAndSettle();
    expect(page.offset, 52);
  }, variant: phones);

  group('a page that changes on the way', () {
    late StateSetter change;
    late double rows;
    Future<void> leaveAnd(WidgetTester t, double to) async {
      rows = 3000;
      await open(
        t,
        rows: 0,
        row: StatefulBuilder(
          builder: (context, set) {
            change = set;
            return SizedBox(height: rows);
          },
        ),
      );
      await leave(t, 40);
      await t.pump();
      await t.pump(const Duration(milliseconds: 34));
      expect(page.offset, inExclusiveRange(40, 51));
      change(() => rows = to);
      await t.pumpAndSettle();
      final position = page.position;
      expect(position.isScrollingNotifier.value, isFalse);
    }

    for (final to in [5000.0, 900.0]) {
      testWidgets('now ${to.round()} high, it goes where it was going', (
        t,
      ) async {
        await leaveAnd(t, to);
        expect(page.offset, 52);
      }, variant: phones);
    }

    testWidgets('all of it in sight, it goes back to its top', (t) async {
      await leaveAnd(t, 300);
      expect(page.offset, 0);
    }, variant: phones);

    testWidgets('a little longer than the screen, it ends where a page ends', (
      t,
    ) async {
      await leaveAnd(t, 874 - 168 - 34 + 20);
      expect(
        page.offset,
        defaultTargetPlatform == TargetPlatform.iOS ? 52 : 20,
      );
    }, variant: phones);
  });

  testWidgets('a page a little longer than the screen goes until it is gone', (
    t,
  ) async {
    await open(t, rows: 874 - 168 - 34 + 20);
    expect(page.position.maxScrollExtent, closeTo(20, .01));
    await leave(t, 42.7);
    await t.pumpAndSettle();
    expect(page.offset, 52);
    await leave(t, 20);
    await t.pumpAndSettle();
    expect(page.offset, 0);
  }, variant: iPhone);

  testWidgets('a page that stops dead at its end keeps that end', (t) async {
    await open(t, rows: 874 - 168 - 34 + 20);
    await leave(t, 18);
    await t.pumpAndSettle();
    expect(page.offset, 18);
  }, variant: const TargetPlatformVariant({TargetPlatform.android}));

  testWidgets('a page all in sight goes back to its top', (t) async {
    await open(t, rows: 400);
    await leave(t, 40);
    await t.pumpAndSettle();
    expect(page.offset, 0);
  }, variant: iPhone);
}
