import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/choice.dart';
import 'package:liquid_glass_design_ui/src/glass.dart'
    show GlassLayer, GlassPane, GlassShare;
import 'package:liquid_glass_design_ui/src/lens.dart';
import 'package:liquid_glass_design_ui/src/run.dart';

// How everything moves where the system asks for less motion.
void main() {
  const frame = Duration(milliseconds: 16);

  Widget page(Widget child, {Moves moves = Moves.calm}) => RawMotionScope(
    mode: moves == Moves.calm ? RawMotionMode.reduced : RawMotionMode.full,
    child: MediaQuery(
      data: MediaQueryData(disableAnimations: moves == Moves.none),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: GlassScope(
          child: Overlay.wrap(child: Center(child: child)),
        ),
      ),
    ),
  );

  LensMotion motion(WidgetTester t) =>
      t.widget<LensPane>(find.byType(LensPane)).motion;

  // What [read] says in each frame of the next [ms] milliseconds.
  Future<List<T>> watch<T>(WidgetTester t, int ms, T Function() read) async => [
    for (var i = 0; i < ms ~/ 16; i++) ...[
      await t.pump(frame).then((_) => read()),
    ],
  ];

  Future<void> pull(
    WidgetTester t,
    TestGesture finger,
    double way, {
    int steps = 20,
  }) async {
    for (var i = 0; i < steps; i++) {
      await finger.moveBy(Offset(way / steps, 0));
      await t.pump(frame);
    }
  }

  // iOS's and macOS's Reduce Motion is dart:ui's AccessibilityFeatures.reduceMotion, which MediaQuery does not carry before Flutter 3.50;
  // a browser asked for less motion sets both flags.
  testWidgets('what the system asks for', (t) async {
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    for (final (reduced, disabled, moves) in [
      (false, false, Moves.all),
      (true, false, Moves.calm),
      (false, true, Moves.none),
      (true, true, Moves.calm),
    ]) {
      t.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(reduceMotion: reduced);
      await t.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: disabled),
          child: Builder(
            builder: (context) {
              expect(Moves.of(context), moves);
              return const SizedBox();
            },
          ),
        ),
      );
    }
  });

  testWidgets(
    "an app's RawMotionScope asks for less motion or none, and the reader's Reduce Motion holds under a full one",
    (t) async {
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      for (final (mode, reduced, disabled, moves) in [
        (RawMotionMode.full, false, false, Moves.all),
        (RawMotionMode.reduced, false, false, Moves.calm),
        (RawMotionMode.off, false, false, Moves.none),
        (RawMotionMode.full, true, false, Moves.calm),
        (RawMotionMode.off, true, false, Moves.none),
        (RawMotionMode.reduced, false, true, Moves.none),
      ]) {
        t.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(reduceMotion: reduced);
        Moves? seen;
        await t.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: disabled),
            child: RawMotionScope(
              mode: mode,
              child: Builder(
                builder: (context) {
                  seen = Moves.of(context);
                  return const SizedBox();
                },
              ),
            ),
          ),
        );
        expect(
          seen,
          moves,
          reason:
              '${mode.name}, Reduce Motion $reduced, animations off $disabled',
        );
      }
    },
  );

  testWidgets('a change of Reduce Motion alone builds what reads it again', (
    t,
  ) async {
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final seen = <Moves>[];
    await t.pumpWidget(
      Builder(
        builder: (context) {
          seen.add(Moves.of(context));
          return const SizedBox();
        },
      ),
    );
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    await t.pump();
    t.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await t.pump();
    expect(seen, [Moves.all, Moves.calm, Moves.all]);
  });

  group('pressed glass', () {
    for (final moves in Moves.values) {
      testWidgets(
        'with ${moves.name}: ${moves == Moves.all ? 'it grows and lights up' : 'it lights up and keeps its place and size'}',
        (t) async {
          const body = Key('body');
          await t.pumpWidget(
            page(
              const Glass(
                touch: GlassTouch(),
                child: SizedBox(key: body, width: 160, height: 48),
              ),
              moves: moves,
            ),
          );
          final rest = t.getRect(find.byKey(body)),
              finger = await t.startGesture(rest.center);
          final pressed = await watch(
            t,
            400,
            () => t.getRect(find.byKey(body)),
          );
          await pull(t, finger, 250);
          final pulled = t.getRect(find.byKey(body));
          expect(
            t.layers.whereType<GlassLayer>().single.pose.light,
            greaterThan(.05),
          );
          if (moves == Moves.all) {
            expect(pressed.last.width, greaterThan(rest.width + 8));
            expect(pulled.center.dx, greaterThan(rest.center.dx + 2));
          } else {
            expect([
              ...pressed,
              pulled,
            ], everyElement(rectMoreOrLessEquals(rest, epsilon: .01)));
          }
          await finger.up();
          await t.pumpAndSettle();
          expect(
            t.getRect(find.byKey(body)),
            rectMoreOrLessEquals(rest, epsilon: .01),
          );
        },
      );
    }
  });

  group('tabs and segments', () {
    late int chosen;
    Widget row({required bool tabs, Moves moves = Moves.calm}) => page(
      SizedBox(
        width: 400,
        height: 54,
        child: StatefulBuilder(
          builder: (context, set) {
            Widget item(BuildContext context, int i, bool on) =>
                const SizedBox.expand();
            void choose(int i) => set(() => chosen = i);
            return tabs
                ? GlassChoice.tabs(
                    count: 4,
                    chosen: chosen,
                    onChosen: choose,
                    itemBuilder: item,
                  )
                : GlassChoice.segments(
                    count: 4,
                    chosen: chosen,
                    onChosen: choose,
                    fill: const Color(0xFFFFFFFF),
                    itemBuilder: item,
                  );
          },
        ),
      ),
      moves: moves,
    );
    Offset at(WidgetTester t, double place) =>
        t.getTopLeft(find.byType(GlassChoice)) + Offset(50 + 100 * place, 27);
    setUp(() => chosen = 0);

    testWidgets(
      'the mark of a tab bar slides to a tapped place, flat and as large as ever',
      (t) async {
        await t.pumpWidget(row(tabs: true));
        final m = motion(t), rest = m.rect;
        await t.tapAt(at(t, 3));
        final seen = await watch(t, 400, () => (m.rect, m.glass, m.line));
        expect(chosen, 3);
        expect(
          seen.where(
            (s) =>
                s.$1.center.dx > rest.center.dx + 20 &&
                s.$1.center.dx < rest.center.dx + 270,
          ),
          isNotEmpty,
          reason: 'it is seen on its way',
        );
        for (final (rect, glass, line) in seen) {
          expect(rect.size, within(distance: .01, from: rest.size));
          expect((glass, line), (0, 0));
          expect(
            rect.center.dx,
            lessThan(m.room!.middle(3) + .5),
            reason: "it doesn't swing past",
          );
        }
        expect(m.middle, moreOrLessEquals(m.room!.middle(3), epsilon: .1));
      },
    );

    testWidgets('that of a strip gets as wide as each place on its way', (
      t,
    ) async {
      await t.pumpWidget(
        page(
          SizedBox(
            height: 36,
            child: StatefulBuilder(
              builder: (context, set) => GlassChoice.strip(
                count: 3,
                chosen: chosen,
                onChosen: (i) => set(() => chosen = i),
                itemBuilder: (_, i, _) => SizedBox(width: 60.0 + 30 * i),
              ),
            ),
          ),
        ),
      );
      final m = motion(t);
      await t.tapAt(
        t.getTopLeft(find.byType(GlassChoice)) + const Offset(200, 18),
      );
      final seen = await watch(t, 400, () => (m.rect, m.glass));
      var wide = 59.9;
      for (final (rect, glass) in seen) {
        expect((rect.height, glass), (36, 0));
        expect(rect.width, greaterThanOrEqualTo(wide - .01));
        wide = rect.width;
      }
      expect(
        m.rect,
        rectMoreOrLessEquals(const Rect.fromLTWH(150, 0, 120, 36), epsilon: .1),
      );
    });

    testWidgets('it trails a finger a little', (t) async {
      await t.pumpWidget(row(tabs: true));
      final m = motion(t), finger = await t.startGesture(at(t, 0));
      await pull(t, finger, 160, steps: 50); // 200 points a second
      final behind = m.room!.middle(0) + 160 - m.middle;
      expect(behind, inInclusiveRange(8, 17));
      await t.pump(const Duration(seconds: 1));
      expect(m.middle, moreOrLessEquals(m.room!.middle(0) + 160, epsilon: .1));
      await finger.up();
      await t.pumpAndSettle();
      expect(chosen, 2);
    });

    testWidgets('that of segments goes out and comes up where it was let go', (
      t,
    ) async {
      await t.pumpWidget(row(tabs: false));
      final m = motion(t), finger = await t.startGesture(at(t, 0));
      await pull(t, finger, 210);
      expect(
        (m.middle, m.shown),
        (m.room!.middle(0), 1),
        reason: 'it stays while the finger moves',
      );
      await finger.up();
      final seen = await watch(t, 250, () => (m.middle, m.shown));
      expect(
        seen.map((s) => s.$1).toSet().difference({
          m.room!.middle(0),
          m.room!.middle(2),
        }),
        isEmpty,
        reason: 'nothing in between',
      );
      expect(
        seen.map((s) => s.$2).where((x) => x > .1 && x < .9).length,
        greaterThan(3),
      );
      expect(seen.last, (m.room!.middle(2), 1));
      expect(chosen, 2);
      await t.pumpAndSettle();
      expect(t.binding.hasScheduledFrame, isFalse);
    });

    for (final tabs in [true, false]) {
      testWidgets(
        'without animations ${tabs ? 'tabs' : 'segments'} are there at once',
        (t) async {
          await t.pumpWidget(row(tabs: tabs, moves: Moves.none));
          final m = motion(t);
          await t.tapAt(at(t, 3));
          await t.pump();
          expect((m.middle, m.shown, m.glass), (m.room!.middle(3), 1, 0));
        },
      );
    }
  });

  group('switch and slider', () {
    late double value;
    Widget one({required bool slider, Moves moves = Moves.calm}) => page(
      SizedBox(
        width: 340,
        child: StatefulBuilder(
          builder: (context, set) => slider
              ? GlassSlider(
                  value: value,
                  onChanged: (x) => set(() => value = x),
                )
              : Center(
                  child: GlassSwitch(
                    value: value > .5,
                    onChanged: (x) => set(() => value = x ? 1 : 0),
                  ),
                ),
        ),
      ),
      moves: moves,
    );
    Offset thumb(WidgetTester t) =>
        t.getTopLeft(find.byType(LensPane)) + motion(t).rect.center;
    setUp(() => value = 0);

    for (final slider in [false, true]) {
      testWidgets(
        'the thumb of a ${slider ? 'slider' : 'switch'} stays white and keeps its size',
        (t) async {
          await t.pumpWidget(one(slider: slider));
          final m = motion(t),
              rest = m.rect,
              finger = await t.startGesture(thumb(t));
          final held = await watch(t, 300, () => (m.rect, m.glass));
          expect(held, everyElement((rest, 0)));
          await pull(t, finger, 60);
          expect(m.rect.size, within(distance: .01, from: rest.size));
          expect(m.middle, greaterThan(rest.center.dx + 15));
          await finger.up();
          await t.pumpAndSettle();
          expect(value, greaterThan(0));
          expect(m.glass, 0);
        },
      );
    }

    testWidgets('a switch stops at its end, a slider gives way there', (
      t,
    ) async {
      for (final slider in [false, true]) {
        await t.pumpWidget(one(slider: slider));
        final m = motion(t), finger = await t.startGesture(thumb(t));
        await pull(t, finger, 600);
        await t.pump(const Duration(milliseconds: 600));
        expect(
          m.middle - m.room!.middle(1),
          slider ? greaterThan(5) : moreOrLessEquals(0, epsilon: .1),
        );
        await finger.up();
        await t.pumpAndSettle();
        await t.pumpWidget(const SizedBox());
        value = 0;
      }
    });

    testWidgets(
      'a tapped switch slides over, and without animations it is there at once',
      (t) async {
        await t.pumpWidget(one(slider: false));
        await t.tapAt(thumb(t));
        final way = await watch(
          t,
          250,
          () => motion(t).middle - motion(t).room!.middle(0),
        );
        expect(way.where((x) => x > 2 && x < 20).length, greaterThan(3));
        await t.pumpAndSettle();
        await t.pumpWidget(one(slider: false, moves: Moves.none));
        await t.tapAt(thumb(t));
        await t.pump();
        expect(motion(t).middle, motion(t).room!.middle(0));
      },
    );
  });

  group('what opens', () {
    const body = Key('body'), button = SizedBox(width: 48, height: 48);
    Widget content(BuildContext context) =>
        const SizedBox(key: body, width: 200, height: 120);

    testWidgets(
      'a menu fades in at its place, its words first, and its button comes back last',
      (t) async {
        Widget menu(bool open) =>
            page(GlassUnfold(open: open, content: content, child: button));
        Iterable<GlassPane> panes() => t.widgetList<GlassPane>(
          find.byType(GlassPane, skipOffstage: false),
        );
        // The two in the overlay: the button's and the menu's.
        (GlassShare?, GlassShare?) shares() {
          final s = [for (final p in panes()) ?p.share];
          return s.isEmpty
              ? (null, null)
              : (s.length > 1 ? s.first : null, s.last);
        }

        await t.pumpWidget(menu(false));
        await t.pumpWidget(menu(true));
        await t.pump(frame);
        await t.pump(frame);
        final at = t.getRect(find.byKey(body));
        final seen = await watch(
          t,
          800,
          () => (t.getRect(find.byKey(body)), shares().$2!),
        );
        expect(seen.map((s) => s.$1), everyElement(at));
        expect(
          seen.map((s) => s.$2.words - s.$2.glass),
          everyElement(greaterThanOrEqualTo(0)),
        );
        expect(seen.any((s) => s.$2.words > .5 && s.$2.glass < .4), isTrue);
        expect(seen.last.$2, (glass: 1, words: 1));
        await t.pumpAndSettle();
        expect(t.binding.hasScheduledFrame, isFalse);

        await t.pumpWidget(menu(false));
        final back = await watch(t, 250, shares);
        expect(
          back.any((s) => s.$1 != null && s.$1!.words > .3 && s.$1!.glass < .2),
          isTrue,
          reason: "the button's label is back before its glass",
        );
        await t.pumpAndSettle();
        expect(find.byKey(body), findsNothing);
      },
    );

    testWidgets('a menu that is closed on its way goes back from how it was', (
      t,
    ) async {
      Widget menu(bool open) =>
          page(GlassUnfold(open: open, content: content, child: button));
      double there() =>
          t
              .widgetList<GlassPane>(
                find.byType(GlassPane, skipOffstage: false),
              )
              .last
              .share
              ?.glass ??
          0;
      await t.pumpWidget(menu(false));
      await t.pumpWidget(menu(true));
      await watch(t, 350, there);
      final before = there();
      expect(before, inExclusiveRange(.2, .9));
      await t.pumpWidget(menu(false));
      final after = await watch(t, 200, there);
      expect(after.first, moreOrLessEquals(before, epsilon: .12));
      await t.pumpAndSettle();
      expect(find.byKey(body), findsNothing);
    });

    testWidgets('a popover fades in at its full size', (t) async {
      Widget popover(bool open) =>
          page(GlassPopover(open: open, content: content, child: button));
      await t.pumpWidget(popover(false));
      await t.pumpWidget(popover(true));
      final seen = await watch(
        t,
        500,
        () => (
          t.getSize(find.byKey(body)),
          t.getRect(find.byKey(body)).width,
          t.layers.whereType<OpacityLayer>().map((l) => l.alpha).firstOrNull,
        ),
      );
      expect(
        seen.map((s) => s.$2).toSet().difference({0, 200}),
        isEmpty,
        reason: 'it has no other size on the way',
      );
      expect(
        seen
            .map((s) => s.$3)
            .whereType<int>()
            .where((a) => a > 20 && a < 235)
            .length,
        greaterThan(4),
      );
      await t.pumpWidget(popover(false));
      await t.pumpAndSettle();
      expect(find.byKey(body), findsNothing);
    });

    testWidgets('a sheet slides as always', (t) async {
      Future<List<double>> tops(Moves moves) async {
        Widget sheet(bool open) => page(
          GlassSheet(open: open, content: content, child: button),
          moves: moves,
        );
        await t.pumpWidget(sheet(false));
        await t.pumpWidget(sheet(true));
        final tops = await watch(
          t,
          500,
          () => t.getTopLeft(find.byKey(body)).dy,
        );
        await t.pumpWidget(const SizedBox());
        return tops;
      }

      final all = await tops(Moves.all);
      expect(await tops(Moves.calm), all);
      expect(all.toSet().length, greaterThan(10));
      expect((await tops(Moves.none)).toSet(), hasLength(1));
    });
  });

  testWidgets('a fade takes its time where a browser cuts animations short', (
    t,
  ) async {
    debugSemanticsDisableAnimations = true;
    addTearDown(() => debugSemanticsDisableAnimations = null);
    var now = 0.0;
    Widget eased(double to, double seconds) => Eased(
      to: to,
      seconds: seconds,
      curve: Curves.linear,
      builder: (context, x, _) {
        now = x;
        return const SizedBox();
      },
    );
    await t.pumpWidget(eased(0, .4));
    expect(now, 0);
    await t.pumpWidget(eased(1, .4));
    await t.pump(const Duration(milliseconds: 100));
    expect(now, moreOrLessEquals(.25, epsilon: .01));
    await t.pumpWidget(eased(0, .4));
    expect(
      now,
      moreOrLessEquals(.25, epsilon: .01),
      reason: 'it goes on from there',
    );
    await t.pumpAndSettle();
    expect(now, 0);
    await t.pumpWidget(eased(1, 0));
    await t.pump();
    expect(now, 1);
  });

  // A row of a list has four such values. Each one that listened to its route looked through all the others as it left: 5,000 rows froze the
  // page for four seconds.
  testWidgets('what never eases listens to nothing', (t) async {
    final box = GlobalKey();
    var now = 0.0;
    Widget eased(double to) => TickerMode(
      enabled: true,
      child: Eased(
        to: to,
        seconds: .4,
        curve: Curves.linear,
        builder: (context, x, child) {
          now = x;
          return child!;
        },
        child: StatefulBuilder(
          key: box,
          builder: (context, _) => const SizedBox(),
        ),
      ),
    );
    bool heard() {
      final route = TickerMode.getValuesNotifier(box.currentContext!);
      // ignore: invalid_use_of_protected_member
      return (route as ChangeNotifier).hasListeners;
    }

    await t.pumpWidget(eased(0));
    final under = box.currentState;
    expect(heard(), isFalse);
    // Its first change takes its time, and what lies in it stays.
    await t.pumpWidget(eased(1));
    expect(heard(), isTrue);
    await t.pump(const Duration(milliseconds: 100));
    expect(now, moreOrLessEquals(.25, epsilon: .01));
    await t.pumpAndSettle();
    expect(now, 1);
    expect(box.currentState, same(under));
  });
}
