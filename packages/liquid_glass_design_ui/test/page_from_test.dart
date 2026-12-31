import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/bar_flight.dart' show BarFlight;
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;
import 'package:liquid_glass_design_ui/src/page_zoom.dart';
import 'package:liquid_glass_design_ui/src/source.dart';

import 'scene.dart';

enum _Asks { card, button, bar }

// A page that comes out of the button or the card that asked for it (GlassPageRoute.from), against SwiftUI's zoom on the iOS 27.2 simulator
// (an iPhone 17 Pro, 402 by 874).
void main() {
  SceneBinding.instance;
  const key = Key('from'),
      blue = Color(0xFF1A4DBF),
      frame = Duration(milliseconds: 8);
  late GlobalKey<NavigatorState> nav;
  late bool there;
  late int copies;
  late Widget? holds;
  late StateSetter set;
  late ScrollController list;
  final asks = FocusNode(debugLabel: 'asks');
  tearDownAll(asks.dispose);
  setUp(() {
    nav = GlobalKey();
    there = true;
    copies = 1;
    holds = null;
    list = ScrollController();
    addTearDown(list.dispose);
  });

  GlassPageRoute<void> what({bool from = true, String title = 'Harbour'}) =>
      GlassPageRoute<void>(
        from: from ? key : null,
        builder: (context) => ColoredBox(
          color: blue,
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.only(top: 140),
                  child: holds ?? const Text('What came out'),
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: GlassNavigationBar(
                  title: Text(title),
                  leading: [
                    GlassButtonGroup(
                      items: [
                        GlassBarItem.back(
                          onPressed: () => nav.currentState!.pop(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  Widget app({
    required _Asks by,
    bool dark = false,
    bool desk = false,
    TextDirection way = TextDirection.ltr,
  }) => GlassApp(
    debugShowCheckedModeBanner: false,
    navigatorKey: nav,
    brightness: dark ? Brightness.dark : Brightness.light,
    builder: (context, child) => Directionality(
      textDirection: way,
      child: desk
          ? GlassSizes.desktop(child: child!)
          : GlassSizes.touch(child: child!),
    ),
    home: StatefulBuilder(
      builder: (context, setState) {
        set = setState;
        void ask() => nav.currentState!.push(what());
        return ColoredBox(
          color: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
          child: Stack(
            children: [
              ListView(
                controller: list,
                padding: const EdgeInsets.fromLTRB(16, 132, 16, 0),
                children: [
                  for (var i = 0; i < 14; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: GlassSource(
                          key:
                              by == _Asks.card &&
                                  there &&
                                  i >= 1 &&
                                  i < 1 + copies
                              ? key
                              : ValueKey(i),
                          shape: const GlassShape.rounded(20),
                          child: Container(
                            width: 177,
                            height: 150,
                            color: const Color(0xFFCA3125),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Align(
                alignment: const Alignment(-.8, .7),
                child: GlassButton(
                  key: by == _Asks.button && there ? key : null,
                  focusNode: asks,
                  semanticLabel: 'Add',
                  onPressed: ask,
                  child: const SizedBox.square(dimension: 20),
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: GlassNavigationBar(
                  title: const Text('Cards'),
                  trailing: [
                    GlassButtonGroup(
                      key: by == _Asks.bar && there ? key : null,
                      items: [
                        GlassBarItem(
                          icon: const SizedBox.square(
                            dimension: 20,
                            child: ColoredBox(color: Color(0xFFFF0000)),
                          ),
                          semanticLabel: 'New',
                          onPressed: ask,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );

  void screen(WidgetTester t, [Size size = const Size(402, 874)]) {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 62, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(t.view.reset);
  }

  // The page's own box, wherever it is.
  final page = find.byType(ZoomedPage, skipOffstage: false);
  double least(List<Rect> film) => film.map((r) => r.width).reduce(math.min);

  Rect box(WidgetTester t) => t.getRect(
    find.descendant(of: page.last, matching: find.byType(ClipPath)).first,
  );
  // Without motion a page is not shown by one at all.
  bool zooms(WidgetTester t) =>
      page.evaluate().isNotEmpty && t.widget<ZoomedPage>(page.last).zoom.zooms;
  // How far to the side it is, where it comes from there.
  double aside(WidgetTester t) => t.getTopLeft(find.text('What came out')).dx;
  SourceBox source(WidgetTester t) => t.renderObject(
    find
        .descendant(
          of: find.byKey(key, skipOffstage: false),
          matching: find.byElementPredicate(
            (e) => e.renderObject is SourceBox,
            skipOffstage: false,
          ),
          matchRoot: true,
          skipOffstage: false,
        )
        .first,
  );
  Rect place(WidgetTester t) {
    final box = source(t);
    return box.localToGlobal(Offset.zero) & box.size;
  }

  // Where it is from now on for [frames] of 8 ms, as long as it is there: after the first, the last and every [step]th of them, 2 being a screen
  // that draws 60 a second. Building one takes 40 ms at a phone's size and four times that in a wide window. At rest it ends.
  Future<List<Rect>> film(WidgetTester t, int frames, {int step = 2}) async {
    final all = <Rect>[];
    for (var i = 0; i < frames;) {
      if (i > 0 && !t.binding.hasScheduledFrame) break;
      final by = i == 0 ? 1 : math.min(step, frames - i);
      await t.pump(frame * by);
      i += by;
      expect(t.takeException(), isNull, reason: 'frame $i');
      if (page.evaluate().isNotEmpty) all.add(box(t));
    }
    return all;
  }

  Future<void> opened(WidgetTester t, Widget app) async {
    await t.pumpWidget(app);
    await t.pump(const Duration(seconds: 1));
    nav.currentState!.push(what());
    await t.pumpAndSettle();
    expect(box(t), Offset.zero & t.view.physicalSize);
  }

  for (final by in _Asks.values) {
    final what_ = switch (by) {
      _Asks.card => 'a card',
      _Asks.button => 'a button',
      _Asks.bar => "a bar's button",
    };
    for (final (name, dark, way, size) in [
      ('light', false, TextDirection.ltr, const Size(402, 874)),
      ('dark', true, TextDirection.ltr, const Size(402, 874)),
      ('right to left', false, TextDirection.rtl, const Size(402, 874)),
      ('an iPad', false, TextDirection.ltr, const Size(834, 1210)),
      ('a wide window', false, TextDirection.ltr, const Size(1100, 700)),
    ]) {
      testWidgets('grows out of $what_ and goes back into it: $name', (
        t,
      ) async {
        screen(t, size);
        await t.pumpWidget(app(by: by, dark: dark, way: way));
        await t.pump(const Duration(seconds: 1));
        final from = place(t), whole = Offset.zero & size;
        // One is looked at in every frame; the others go the same way.
        final step = name == 'light' ? 2 : 4;
        nav.currentState!.push(what());
        final out = await film(t, 90, step: step);
        expect(zooms(t), isTrue);
        expect((out.first.center - from.center).distance, lessThan(8));
        expect((out.first.width - from.width).abs(), lessThan(12));
        expect((out.last.width - size.width).abs(), lessThan(.5));
        // Past the edges of the screen it may swing back a little.
        for (final (i, at) in out.indexed.skip(1)) {
          if (at.width > size.width) break;
          expect(at.width, greaterThan(out[i - 1].width - .5));
        }
        expect(
          out.map((r) => r.width).reduce(math.max),
          lessThan(size.width * 1.02),
        );
        await t.pumpAndSettle();
        expect(box(t), whole);
        expect(source(t).lent, isFalse);
        expect(t.binding.transientCallbackCount, 0);

        nav.currentState!.pop();
        final back = await film(t, 14, step: step);
        expect(source(t).lent, by != _Asks.bar);
        back.addAll(await film(t, 160, step: step));
        expect(
          (back.first.width - size.width).abs(),
          lessThan(size.width / 20),
        );
        expect((back.last.center - from.center).distance, lessThan(3));
        expect((back.last.width - from.width).abs(), lessThan(4));
        expect(page, findsNothing);
        expect(source(t).lent, isFalse);
        expect(place(t), from);
        expect(t.binding.transientCallbackCount, 0);
      });
    }

    testWidgets('turned round half way it goes on from where it is: $what_', (
      t,
    ) async {
      screen(t);
      await t.pumpWidget(app(by: by));
      await t.pump(const Duration(seconds: 1));
      nav.currentState!.push(what());
      final out = await film(t, 11), at = out.last;
      expect(at.width, inInclusiveRange(100, 380));
      nav.currentState!.pop();
      final back = await film(t, 160);
      expect((back.first.width - at.width).abs(), lessThan(30));
      expect(
        back.map((r) => r.width).reduce(math.max),
        lessThan(at.width + 40),
      );
      expect(page, findsNothing);
      expect(source(t).lent, isFalse);
    });

    testWidgets('goes back to where $what_ is by then', (t) async {
      screen(t);
      await opened(t, app(by: by));
      t.view.physicalSize = const Size(600, 700);
      if (by == _Asks.card) list.jumpTo(120);
      await t.pump();
      nav.currentState!.pop();
      final back = await film(t, 160), now = place(t);
      expect(page, findsNothing);
      expect((back.last.center - now.center).distance, lessThan(3));
    });

    testWidgets('comes and goes from the side without $what_', (t) async {
      screen(t);
      there = false;
      await t.pumpWidget(app(by: by));
      nav.currentState!.push(what());
      await t.pump();
      await t.pump(const Duration(milliseconds: 60));
      expect(zooms(t), isFalse);
      expect(aside(t), greaterThan(20));
      expect(box(t), Offset.zero & const Size(402, 874));
      await t.pumpAndSettle();
      nav.currentState!.pop();
      await t.pump();
      await t.pump(const Duration(milliseconds: 120));
      expect(aside(t), greaterThan(20));
      await t.pumpAndSettle();
      expect(page, findsNothing);
    });

    testWidgets('goes to the side once $what_ has gone', (t) async {
      screen(t);
      await opened(t, app(by: by));
      set(() => there = false);
      await t.pump();
      nav.currentState!.pop();
      await t.pump();
      await t.pump(const Duration(milliseconds: 120));
      expect(aside(t), greaterThan(20));
      expect(box(t), Offset.zero & const Size(402, 874));
      await t.pumpAndSettle();
      expect(page, findsNothing);
    });

    testWidgets(
      "with less motion or a Mac's sizes nothing grows out of $what_",
      (t) async {
        screen(t);
        addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
        for (final desk in [false, true]) {
          if (!desk) {
            t.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(reduceMotion: true);
          } else {
            t.platformDispatcher.clearAccessibilityFeaturesTestValue();
          }
          await t.pumpWidget(app(by: by, desk: desk));
          nav.currentState!.push(what());
          await t.pump();
          await t.pump(const Duration(milliseconds: 60));
          expect(zooms(t), isFalse);
          await t.pumpAndSettle();
          nav.currentState!.pop();
          await t.pumpAndSettle();
        }
      },
    );

    testWidgets('a finger takes it back into $what_', (t) async {
      screen(t);
      await opened(t, app(by: by));
      final finger = await t.startGesture(const Offset(200, 500));
      for (var i = 0; i < 40; i++) {
        await finger.moveBy(const Offset(0, 6));
        await t.pump(frame);
      }
      // A finger that is still doesn't throw it.
      await t.pump(const Duration(milliseconds: 200));
      final at = box(t);
      expect(at.width, closeTo(402 * (1 - 234 / 1.55 / 874), 2));
      expect(source(t).lent, by != _Asks.bar);
      await finger.up();
      final back = await film(t, 160);
      expect((back.first.width - at.width).abs(), lessThan(20));
      expect((back.last.center - place(t).center).distance, lessThan(3));
      expect(page, findsNothing);
      expect(nav.currentState!.userGestureInProgress, isFalse);
      expect(source(t).lent, isFalse);
      expect(t.binding.transientCallbackCount, 0);
    });
  }

  // Apple's page out of a card and out of a bar's button: how wide it is, by the film's own clock.
  for (final (by, all) in [
    (_Asks.card, [(74, 285.0), (105, 325.0), (141, 352.0), (208, 384.0)]),
    (_Asks.bar, [(125, 239.0), (160, 308.0), (188, 355.0), (246, 398.0)]),
  ]) {
    testWidgets("is as wide on its way as Apple's: ${by.name}", (t) async {
      screen(t);
      await t.pumpWidget(app(by: by));
      await t.pump(const Duration(seconds: 1));
      nav.currentState!.push(what());
      final out = await film(t, 40, step: 1);
      // From the first of them on, within a frame of a screen that draws 60 a second: a film doesn't tell when the finger came.
      int when(double wide) => 8 * out.indexWhere((r) => r.width >= wide);
      final (first, least) = all.first;
      for (final (ms, wide) in all.skip(1)) {
        expect(
          when(wide) - when(least),
          closeTo(ms - first, 17),
          reason: '$wide wide',
        );
      }
    });
  }

  for (final dark in [false, true]) {
    testWidgets(
      'the page beneath is drawn back on its own ground, and comes forward: '
      '${dark ? 'dark' : 'light'}',
      (t) async {
        screen(t);
        await t.pumpWidget(app(by: _Asks.card, dark: dark));
        await t.pump(const Duration(seconds: 1));
        // The button beneath, not carried and not in a bar.
        Rect other() => t.getRect(
          find.byWidgetPredicate(
            (w) => w is GlassButton && w.semanticLabel == 'Add',
          ),
        );
        final was = other();
        nav.currentState!.push(what());
        await film(t, 25);
        expect(other().width / was.width, closeTo(.915, .008));
        final ground = find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is Stack && w.fit == StackFit.passthrough,
          ),
          matching: find.byType(ColoredBox),
        );
        expect(
          t.widgetList<ColoredBox>(ground).map((b) => b.color),
          contains(dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF)),
        );
        await t.pumpAndSettle();
        nav.currentState!.pop();
        await t.pumpAndSettle();
        expect(other(), was);
      },
    );
  }

  testWidgets(
    "out of a bar's button glass lies under it until it is all there",
    (t) async {
      screen(t);
      final pane = find.descendant(of: page, matching: find.byType(GlassPane));
      // The buttons of its own bar have panes too.
      Iterable<GlassPane> under() =>
          t.widgetList<GlassPane>(pane).where((p) => p.child == null);
      for (final by in _Asks.values) {
        await t.pumpWidget(app(by: by));
        await t.pump(const Duration(seconds: 1));
        nav.currentState!.push(what());
        await film(t, 12);
        expect(under().length, by == _Asks.bar ? 1 : 0, reason: by.name);
        await t.pumpAndSettle();
        expect(under(), isEmpty);
        nav.currentState!.pop();
        await film(t, 6);
        expect(under().length, by == _Asks.bar ? 1 : 0, reason: by.name);
        await t.pumpAndSettle();
      }
    },
  );

  testWidgets('the titles stay in the bar and change over', (t) async {
    screen(t);
    await t.pumpWidget(app(by: _Asks.card));
    await t.pump(const Duration(seconds: 1));
    final flight = BarFlight.of(nav.currentState!),
        cards = t.getTopLeft(find.text('Cards'));
    expect(flight.titles, isEmpty);
    nav.currentState!.push(what());
    final shares = <double>[];
    for (var i = 0; i < 17; i++) {
      await t.pump(frame);
      if (flight.titles.isEmpty) continue;
      expect(flight.titles, hasLength(2));
      // A little of what lies round it is in its picture.
      expect((flight.titles.first.at - cards).distance, lessThan(8));
      shares.add(flight.titles.first.there);
      expect(flight.titles.last.there, closeTo(1 - shares.last, .12));
    }
    // Apple's: .6 of it after 58 ms, .32 after 105.
    expect(shares[7], closeTo(.6, .06));
    expect(shares[13], closeTo(.32, .06));
    await t.pumpAndSettle();
    expect(flight.titles, isEmpty);
    nav.currentState!.pop();
    await t.pump();
    await t.pump(frame);
    expect(flight.titles, hasLength(2));
    await t.pumpAndSettle();
    expect(flight.titles, isEmpty);
  });

  // Apple's: how much of the title that goes and of the next one is there, by how much smaller a finger has made the page. The two cross where
  // little is left of either, and the back button stays.
  for (final (name, from, way) in [
    ('down', const Offset(200, 300), const Offset(0, 1)),
    ('to the side', const Offset(100, 500), const Offset(1, 0)),
  ]) {
    testWidgets('pulled $name the title goes first and the next one after', (
      t,
    ) async {
      screen(t);
      await opened(t, app(by: _Asks.card));
      final flight = BarFlight.of(nav.currentState!),
          whole = box(t).width,
          words = t.getRect(find.text('Harbour')),
          finger = await t.startGesture(from);
      for (final (smaller, goes, comes) in [
        (.056, .773, .0),
        (.133, .466, .0),
        (.177, .278, .059),
        (.198, .179, .149),
        (.239, .035, .303),
        (.366, .0, .858),
      ]) {
        for (var i = 0; i < 300; i++) {
          if (1 - box(t).width / whole >= smaller) break;
          await finger.moveBy(way * 2);
          await t.pump(frame);
        }
        expect(flight.titles, hasLength(2));
        final [first, last] = flight.titles;
        expect(first.there, closeTo(goes, .03), reason: '$smaller');
        expect(last.there, closeTo(comes, .03), reason: '$smaller');
        for (final (:id, :at, :there) in flight.signs) {
          expect(there, 1, reason: '$id $at');
        }
        // As it is painted: black on what is seen beside it.
        final seen = await see(t),
            ink = seen.at(words.centerLeft + const Offset(4, 0)),
            beside = seen.at(words.centerLeft - const Offset(12, 0));
        expect(
          1 - ink / beside,
          closeTo(flight.titles.first.there, .06),
          reason: '$smaller, painted',
        );
      }
      await finger.up();
      await t.pumpAndSettle();
      expect(page, findsNothing);
      expect(flight.titles, isEmpty);
    });
  }

  // How far a slow finger goes: from there on Apple's closes.
  for (final (name, from, by, goes) in [
    ('down 140', const Offset(200, 400), const Offset(0, 140), false),
    ('down 190', const Offset(200, 400), const Offset(0, 190), true),
    ('170 from the edge', const Offset(5, 400), const Offset(170, 0), false),
    ('190 to the side', const Offset(150, 400), const Offset(190, 0), true),
    ('up', const Offset(200, 600), const Offset(0, -300), false),
    ('to the other side', const Offset(300, 400), const Offset(-250, 0), false),
  ]) {
    testWidgets('a finger that lets go of it after $name', (t) async {
      screen(t);
      await opened(t, app(by: _Asks.card));
      final finger = await t.startGesture(from);
      for (var i = 0; i < 50; i++) {
        await finger.moveBy(by / 50);
        await t.pump(frame);
      }
      await t.pump(const Duration(milliseconds: 200));
      final moved = by.dy > 0 || by.dx > 0;
      expect(box(t).width, moved ? lessThan(380) : 402);
      // The point under a finger that goes to the side stays there.
      if (by.dx > 0) {
        final at = box(t), k = at.width / 402;
        expect(at.top + from.dy * k, closeTo(from.dy, 1));
        expect(at.left + from.dx * k, closeTo(from.dx + by.dx, 1));
      }
      await finger.up();
      await t.pumpAndSettle();
      expect(page, goes ? findsNothing : findsOneWidget);
      if (!goes) expect(box(t), Offset.zero & const Size(402, 874));
      expect(nav.currentState!.userGestureInProgress, isFalse);
      expect(t.binding.transientCallbackCount, 0);
      expect(BarFlight.of(nav.currentState!).flown, isEmpty);
    });
  }

  // The same number of points on an iPad.
  for (final (way, goes) in [
    (const Offset(0, 120), false),
    (const Offset(0, 150), true),
    (const Offset(170, 0), false),
    (const Offset(220, 0), true),
  ]) {
    testWidgets('on an iPad after ${way.dx} and ${way.dy}', (t) async {
      screen(t, const Size(834, 1210));
      await opened(t, app(by: _Asks.card));
      final finger = await t.startGesture(
        way.dx > 0 ? const Offset(5, 500) : const Offset(400, 500),
      );
      for (var i = 0; i < 50; i++) {
        await finger.moveBy(way / 50);
        await t.pump(frame);
      }
      await t.pump(const Duration(milliseconds: 200));
      await finger.up();
      await t.pumpAndSettle();
      expect(page, goes ? findsNothing : findsOneWidget);
    });
  }

  // And how far a quick one, in points and points a second.
  for (final (way, speed, goes) in [
    (const Offset(70, 0), 1400.0, false),
    (const Offset(100, 0), 1400.0, false),
    (const Offset(140, 0), 1400.0, true),
    (const Offset(140, 0), 600.0, false),
    (const Offset(0, 40), 1400.0, true),
    (const Offset(0, 70), 1400.0, true),
    (const Offset(0, 70), 600.0, false),
    (const Offset(0, 140), 1400.0, true),
  ]) {
    testWidgets('one thrown ${way.dx} and ${way.dy} at $speed', (t) async {
      screen(t);
      await opened(t, app(by: _Asks.card));
      // A step every 8 ms, as a screen of 120 Hz tells them.
      final steps = (way.distance / speed * 125).round(),
          finger = await t.startGesture(
            way.dx > 0 ? const Offset(5, 400) : const Offset(200, 400),
          );
      for (var i = 1; i <= steps; i++) {
        await finger.moveBy(
          way / steps.toDouble(),
          timeStamp: Duration(milliseconds: 8 * i),
        );
      }
      await finger.up(timeStamp: Duration(milliseconds: 8 * steps));
      await t.pumpAndSettle();
      expect(page, goes ? findsNothing : findsOneWidget);
    });
  }

  testWidgets('a finger takes hold of it on its way out', (t) async {
    screen(t);
    await t.pumpWidget(app(by: _Asks.card));
    await t.pump(const Duration(seconds: 1));
    nav.currentState!.push(what());
    final out = await film(t, 18),
        finger = await t.startGesture(out.last.center);
    var last = out.last;
    for (var i = 0; i < 30; i++) {
      await finger.moveBy(const Offset(0, 7));
      await t.pump(frame);
      expect(t.takeException(), isNull);
      final now = box(t);
      expect((now.center - last.center).distance, lessThan(28));
      last = now;
    }
    await finger.up();
    await t.pumpAndSettle();
    expect(page, findsNothing);
    expect(source(t).lent, isFalse);
  });

  testWidgets('a list on it hands the finger over at its top', (t) async {
    screen(t);
    final rows = ScrollController();
    addTearDown(rows.dispose);
    holds = ListView(
      controller: rows,
      children: [
        for (var i = 0; i < 40; i++) SizedBox(height: 44, child: Text('$i')),
      ],
    );
    await opened(t, app(by: _Asks.card));
    Future<void> pull(double by) async {
      final finger = await t.startGesture(const Offset(200, 400));
      for (var i = 0; i < 50; i++) {
        await finger.moveBy(Offset(0, by / 50));
        await t.pump(frame);
      }
      await t.pump(const Duration(milliseconds: 200));
      await finger.up();
    }

    // Up, the list scrolls.
    await pull(-200);
    await t.pumpAndSettle();
    expect(rows.offset, greaterThan(150));
    expect(box(t).width, 402);
    // Down from there it goes to its top, and the page stays.
    await pull(420);
    await t.pumpAndSettle();
    expect(rows.offset, 0);
    expect(page, findsOneWidget);
    expect(box(t).width, 402);
    // From its top it takes the page, and pushes it back up before it scrolls.
    final finger = await t.startGesture(const Offset(200, 400));
    for (var i = 0; i < 20; i++) {
      await finger.moveBy(const Offset(0, 6));
      await t.pump(frame);
    }
    expect(box(t).width, lessThan(380));
    expect(rows.offset, 0);
    for (var i = 0; i < 30; i++) {
      await finger.moveBy(const Offset(0, -6));
      await t.pump(frame);
    }
    expect(box(t).width, 402);
    expect(rows.offset, greaterThan(20));
    await finger.up();
    await t.pumpAndSettle();
    expect(page, findsOneWidget);
    rows.jumpTo(0);
    await t.pump();
    await pull(260);
    await t.pumpAndSettle();
    expect(page, findsNothing);
  });

  testWidgets('a mouse drags nothing away', (t) async {
    screen(t, const Size(834, 1210));
    await opened(t, app(by: _Asks.card));
    final mouse = await t.startGesture(
      const Offset(400, 400),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(0, 30));
    await mouse.moveBy(const Offset(0, 300));
    await t.pump();
    expect(box(t).width, 834);
    await mouse.up();
    await t.pumpAndSettle();
    expect(page, findsOneWidget);
  });

  testWidgets(
    'the same key may be on another page; twice on one is a mistake',
    (t) async {
      screen(t);
      await opened(t, app(by: _Asks.card));
      // A second page whose card has the key as well: the third comes out of that one.
      holds = Align(
        alignment: Alignment.topLeft,
        child: GlassSource(
          key: key,
          shape: const GlassShape.rounded(20),
          child: Container(width: 60, height: 60, color: blue),
        ),
      );
      nav.currentState!.pop();
      await t.pumpAndSettle();
      nav.currentState!.push(what());
      await t.pumpAndSettle();
      holds = null;
      nav.currentState!.push(what(title: 'Third'));
      final out = await film(t, 1);
      expect(out.first.width, closeTo(60, 6));
      await t.pumpAndSettle();
      nav.currentState!
        ..pop()
        ..pop();
      await t.pumpAndSettle();
      set(() => copies = 2);
      await t.pump();
      nav.currentState!.push(what());
      expect(
        t.takeException().toString(),
        allOf(contains('Two things on one page'), contains("'from'")),
      );
      copies = 1;
    },
  );

  testWidgets('the keyboard goes back to what asked', (t) async {
    screen(t);
    await t.pumpWidget(app(by: _Asks.button));
    asks.requestFocus();
    await t.pump();
    expect(asks.hasPrimaryFocus, isTrue);
    nav.currentState!.push(what());
    await t.pumpAndSettle();
    expect(asks.hasFocus, isFalse);
    nav.currentState!.pop();
    await t.pumpAndSettle();
    expect(asks.hasPrimaryFocus, isTrue);
  });

  testWidgets('a screen reader hears each page once, and nothing of the way', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    screen(t);
    await t.pumpWidget(app(by: _Asks.button));
    await t.pump(const Duration(seconds: 1));
    nav.currentState!.push(what());
    await film(t, 8);
    expect(find.semantics.byLabel('Harbour'), findsOne);
    expect(find.semantics.byLabel('Add'), findsNothing);
    await t.pumpAndSettle();
    nav.currentState!.pop();
    await t.pumpAndSettle();
    expect(find.semantics.byLabel('Cards'), findsOne);
    expect(find.semantics.byLabel('Add'), findsOne);
    expect(find.semantics.byLabel('Harbour'), findsNothing);
    semantics.dispose();
  });

  testWidgets('one replaced or removed on its way leaves nothing behind', (
    t,
  ) async {
    screen(t);
    await t.pumpWidget(app(by: _Asks.card));
    await t.pump(const Duration(seconds: 1));
    final first = what();
    nav.currentState!.push(first);
    await film(t, 8);
    expect(source(t).lent, isTrue);
    nav.currentState!.removeRoute(first);
    await t.pumpAndSettle();
    expect(source(t).lent, isFalse);
    expect(page, findsNothing);
    nav.currentState!.push(what());
    await film(t, 8);
    nav.currentState!.pushReplacement(what(from: false, title: 'Third'));
    await t.pumpAndSettle();
    expect(find.text('Third'), findsOneWidget);
    nav.currentState!.pop();
    await t.pumpAndSettle();
    expect(source(t).lent, isFalse);
    nav.currentState!.push(what());
    await film(t, 8);
    await t.pumpWidget(const SizedBox());
    expect(t.takeException(), isNull);
  });

  // Apple's page out of tabViewBottomAccessory: 21 to 381 across, it draws together to 280 or so on its way to 402, and back to 244.
  testWidgets('grows out of what stands over a tab bar, and goes back', (
    t,
  ) async {
    screen(t);
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        navigatorKey: nav,
        home: Align(
          alignment: const Alignment(0, .97),
          child: SizedBox(
            width: 360,
            child: GlassTabBar(
              index: 0,
              onChanged: (_) {},
              tabs: const [
                GlassTab(icon: SizedBox.square(dimension: 20), label: 'Today'),
                GlassTab(icon: SizedBox.square(dimension: 20), label: 'All'),
              ],
              accessory: const Center(key: key, child: Text('Coast path')),
            ),
          ),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    final glass = find.ancestor(
          of: find.text('Coast path'),
          matching: find.byType(Glass),
        ),
        pill = t.getRect(glass.first),
        tabs = t.getRect(find.text('Today').first);
    expect(pill.width, 360);
    nav.currentState!.push(what());
    final out = await film(t, 60);
    expect(out.first.width, inInclusiveRange(300, 361));
    expect(out.first.bottom, moreOrLessEquals(pill.bottom, epsilon: 12));
    expect(least(out), inInclusiveRange(260, 300));
    // Its height is a page's all the while, for how wide it is.
    expect(out.map((r) => r.center.dx), everyElement(closeTo(201, .5)));
    await t.pumpAndSettle();
    expect(box(t), Offset.zero & const Size(402, 874));
    nav.currentState!.pop();
    final back = await film(t, 60);
    expect(least(back), inInclusiveRange(225, 265));
    await t.pumpAndSettle();
    expect(page, findsNothing);
    expect(t.getRect(glass.first), pill);
    expect(t.getRect(find.text('Today').first), tabs);
  });

  testWidgets('a page of a list of pages grows out of a card too', (t) async {
    screen(t);
    var more = false;
    late StateSetter change;
    await t.pumpWidget(
      GlassApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            change = setState;
            return Navigator(
              onDidRemovePage: (page) => more = false,
              pages: [
                const GlassPage(
                  key: ValueKey('cards'),
                  child: ColoredBox(
                    color: Color(0xFFFFFFFF),
                    child: Align(
                      alignment: Alignment(-.6, 0),
                      child: GlassSource(
                        key: key,
                        shape: GlassShape.rounded(20),
                        child: SizedBox.square(
                          dimension: 90,
                          child: ColoredBox(color: Color(0xFFCA3125)),
                        ),
                      ),
                    ),
                  ),
                ),
                if (more)
                  const GlassPage(
                    key: ValueKey('card'),
                    from: key,
                    child: ColoredBox(color: blue),
                  ),
              ],
            );
          },
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    change(() => more = true);
    await t.pump();
    await t.pump(frame);
    expect(zooms(t), isTrue);
    expect(box(t).width, lessThan(140));
    await t.pumpAndSettle();
    change(() => more = false);
    await t.pump();
    await t.pump(const Duration(milliseconds: 80));
    expect(box(t).width, inInclusiveRange(100, 380));
    await t.pumpAndSettle();
    expect(page, findsNothing);
  });
}
