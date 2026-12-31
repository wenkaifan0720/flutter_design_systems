import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart';
import 'package:liquid_glass_design_ui/src/source.dart';
import 'package:liquid_glass_design_ui/src/unfold.dart';

import 'scene.dart';

enum _Asks { card, button, bar }

// A sheet that comes out of the button or the card that asked for it (GlassSheet.from), against SwiftUI's on the iOS 27.2 simulator (an
// iPhone 17 Pro, 402 by 874).
void main() {
  SceneBinding.instance;
  const key = Key('from');
  late bool open;
  late bool there;
  late int copies;
  late StateSetter set;
  late Widget? carries;
  final list = ScrollController();
  setUp(() {
    open = false;
    there = true;
    copies = 1;
    carries = null;
  });

  // A page of cards that scrolls, with a glass button over its foot and one in a bar there; [by] tells which of them asks.
  Widget app({
    required _Asks by,
    List<double>? heights = const [.5, 1],
    bool dark = false,
    bool desk = false,
    bool from = true,
    bool top = false,
    TextDirection way = TextDirection.ltr,
  }) {
    void ask() => set(() => open = true);
    Widget one({Key? key}) => GlassSource(
      key: key ?? const Key('other'),
      shape: const GlassShape.rounded(20),
      child: GestureDetector(
        onTap: ask,
        child: Focus(
          child: Container(
            width: 177,
            height: 150,
            color: const Color(0xFFCA3125),
          ),
        ),
      ),
    );
    return GlassApp(
      debugShowCheckedModeBanner: false,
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
          final group = GlassButtonGroup(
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
          );
          return GlassSheet(
            open: open,
            onOpenChanged: (on) => set(() => open = on),
            from: from ? key : null,
            heights: heights,
            content: (context) => SizedBox(
              height: 300,
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: carries ?? const Text('What came out'),
                ),
              ),
            ),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: ColoredBox(color: Color(0xFFFFFFFF)),
                ),
                ListView(
                  controller: list,
                  padding: const EdgeInsets.fromLTRB(16, 132, 16, 0),
                  children: [
                    for (var i = 0; i < 12; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: one(
                            key:
                                by == _Asks.card &&
                                    there &&
                                    i >= 1 &&
                                    i < 1 + copies
                                ? key
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
                Align(
                  alignment: const Alignment(-.8, .7),
                  child: GlassButton(
                    key: by == _Asks.button && there ? key : null,
                    semanticLabel: 'Add',
                    onPressed: ask,
                    child: const SizedBox.square(dimension: 20),
                  ),
                ),
                Align(
                  alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
                  child: top
                      ? GlassNavigationBar(trailing: [group])
                      : GlassToolbar(children: [const GlassBarSpacer(), group]),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void screen(WidgetTester t, [Size size = const Size(402, 874)]) {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 62, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(t.view.reset);
  }

  final words = find.text('What came out'),
      glass = find.ancestor(of: words, matching: find.byType(GlassPane));
  Rect sheet(WidgetTester t) => t.getRect(glass.last);
  SourceBox source(WidgetTester t) => t.renderObject(
    find
        .descendant(
          of: find.byKey(key),
          matching: find.byElementPredicate((e) => e.renderObject is SourceBox),
          matchRoot: true,
        )
        .first,
  );
  Rect place(WidgetTester t) {
    final box = source(t);
    return box.localToGlobal(Offset.zero) & box.size;
  }

  // Where it is from now on for [frames] of 8 ms: after [each] of them, or after the first, every other one and the last, as on a screen that
  // draws 60 a second.
  Future<List<Rect>> film(
    WidgetTester t,
    int frames, {
    bool each = false,
  }) async {
    final all = <Rect>[];
    for (var i = 0; i < frames;) {
      final by = each || i == 0 || i + 1 == frames ? 1 : 2;
      await t.pump(Duration(milliseconds: 8 * by));
      i += by;
      expect(t.takeException(), isNull, reason: 'frame $i');
      if (glass.evaluate().isNotEmpty) all.add(sheet(t));
    }
    return all;
  }

  Future<Rect> rest(WidgetTester t, Widget app) async {
    await t.pumpWidget(app);
    set(() => open = true);
    await t.pumpAndSettle();
    final at = sheet(t);
    set(() => open = false);
    await t.pumpAndSettle();
    return at;
  }

  for (final by in _Asks.values) {
    final card = by == _Asks.card,
        what = switch (by) {
          _Asks.card => 'a card',
          _Asks.button => 'a button',
          _Asks.bar => 'a button in a bar',
        };
    for (final (name, heights, size, dark, way) in [
      ('half', const [.5, 1.0], const Size(402, 874), false, 1),
      ('half, dark', const [.5, 1.0], const Size(402, 874), true, 1),
      ('full', const [1.0], const Size(402, 874), false, 1),
      ('as high as its content', null, const Size(402, 874), false, 1),
      ('half, right to left', const [.5, 1.0], const Size(402, 874), false, -1),
      ('on an iPad', null, const Size(834, 1210), false, 1),
    ]) {
      testWidgets('grows out of $what and goes back into it: $name', (t) async {
        screen(t, size);
        Widget it({bool from = true}) => app(
          by: by,
          heights: heights,
          dark: dark,
          from: from,
          way: way > 0 ? TextDirection.ltr : TextDirection.rtl,
        );
        final to = await rest(t, it(from: false));
        await t.pumpWidget(it());
        final from = place(t);
        set(() => open = true);
        await t.pump();
        final out = await film(t, 60);
        final first = out.firstWhere((r) => r.width > 1);
        expect(first.overlaps(from), isTrue, reason: '$first from $from');
        expect(first.width, lessThan(to.width * .75));
        expect(source(t).lent, isTrue);
        await t.pumpAndSettle();
        expect(sheet(t), rectMoreOrLessEquals(to), reason: 'as without from');
        expect(source(t).lent, isTrue, reason: 'its place stays empty');
        // What lies on it is laid out for its place all the way.
        set(() => open = false);
        await t.pump();
        // One is looked at in every frame; the others go the same way.
        final each = name == 'half', back = await film(t, 80, each: each);
        for (final (i, r) in back.indexed.skip(1)) {
          expect(
            (r.width - back[i - 1].width).abs(),
            lessThan(size.width * (each ? .16 : .32)),
            reason: 'frame $i',
          );
        }
        final last = back.last;
        expect(last.overlaps(from.inflate(30)), isTrue, reason: '$last');
        await t.pumpAndSettle();
        expect(words, findsNothing);
        expect(source(t).lent, isFalse);
      });
    }

    // The frame of its way back in which what it came out of is on the page again: the same in the light and in the dark.
    int? home;
    for (final dark in [false, true]) {
      testWidgets(
        'nothing is gone or doubled for a frame: $what${dark ? ', dark' : ''}',
        (t) async {
          const size = Size(402, 874);
          screen(t, size);
          await ready(t, size: size);
          await t.pumpWidget(app(by: by, dark: dark));
          await t.pumpAndSettle();
          // Every frame of the way: it is drawn in its place, or where something comes out of it, or that has taken its place.
          // Only the frames round the one in which it sets off or is back again are read from the screen; the others are shown and not drawn.
          // Returns the one in which it is back.
          Future<int?> watch(String way, int frames, (int, int)? looks) async {
            bool read(int i) => looks != null && i >= looks.$1 && i <= looks.$2;
            final all = <int, Seen>{
              if (read(0)) 0: await see(t, Duration.zero),
            };
            var empty = source(t).lent;
            int? there;
            set(() => open = way == 'out');
            for (var i = 1; i <= frames; i++) {
              const frame = Duration(milliseconds: 8);
              if (read(i)) {
                all[i] = await see(t, frame);
              } else {
                await pass(t, frame);
              }
              final carried =
                  find.byType(HeldBy).evaluate().isNotEmpty ||
                  words.evaluate().isNotEmpty;
              // What is lent once a frame is drawn leaves its place in the next one. What comes back is in its place at once: the pictures
              // tell.
              if (empty && source(t).lent) {
                expect(carried, isTrue, reason: '$way, gone in frame $i');
              }
              final was = empty;
              empty = source(t).lent;
              if (was && !empty) there = i;
              if (!empty) {
                expect(carried, isFalse, reason: '$way, twice in frame $i');
              }
            }
            // Nothing passes by before it sets off and after it is back.
            for (var i = 1; i < frames; i++) {
              if (!read(i - 1) || !read(i + 1)) continue;
              expect(
                all[i]!.flash(all[i - 1]!, all[i + 1]!),
                0,
                reason: '$way, points that flash in frame $i',
              );
            }
            return there;
          }

          if (home == null) {
            // Once without looking, to learn when it is back.
            set(() => open = true);
            await t.pumpAndSettle();
            home = await watch('back', 140, null);
            await t.pumpWidget(const SizedBox());
            await t.pumpWidget(app(by: by, dark: dark));
            await t.pumpAndSettle();
          }
          final at = home!;

          // The second time what is there from the first isn't built again.
          for (var time = 0; time < 2; time++) {
            await watch('out', 24, (0, 5));
            await t.pumpAndSettle();
            final back = await watch('back', at + 8, (at - 4, at + 6));
            expect(back, closeTo(at, 2), reason: 'it was looked at');
            await t.pumpAndSettle();
          }
        },
      );
    }

    testWidgets('turned round half way it goes on from where it is: $what', (
      t,
    ) async {
      screen(t);
      await t.pumpWidget(app(by: by));
      set(() => open = true);
      await t.pump();
      Rect? before;
      for (var i = 0; i < 100; i++) {
        if (i == 20 || i == 56) set(() => open = false);
        if (i == 38) set(() => open = true);
        await t.pump(const Duration(milliseconds: 8));
        expect(t.takeException(), isNull);
        final now = glass.evaluate().isEmpty ? null : sheet(t);
        if (before != null && now != null && now.width > 1) {
          expect(
            (now.center - before.center).distance,
            lessThan(40),
            reason: 'frame $i',
          );
        }
        before = now;
      }
      await t.pumpAndSettle();
      expect(words, findsNothing);
      expect(source(t).lent, isFalse);
    });

    testWidgets('asked for again at any moment it comes: $what', (t) async {
      screen(t);
      await t.pumpWidget(app(by: by));
      Future<void> run(int frames) async {
        for (var i = 0; i < frames; i += 2) {
          await t.pump(const Duration(milliseconds: 32));
        }
      }

      // The last of it settles for about a second.
      for (final wait in const [24, 52, 64, 70]) {
        await t.tapAt(place(t).center);
        await run(30);
        expect(words, findsOne);
        await t.tapAt(const Offset(200, 100));
        await run(wait);
        expect(open, isFalse);
        await t.tapAt(place(t).center);
        await run(4);
        expect(open, isTrue);
        expect(words, findsOne, reason: 'after $wait frames');
        set(() => open = false);
        await t.pumpAndSettle();
        expect(source(t).lent, isFalse);
      }
    });

    testWidgets('goes back to where $what is by then', (t) async {
      screen(t);
      await t.pumpWidget(app(by: by));
      set(() => open = true);
      await t.pumpAndSettle();
      if (card) {
        list.jumpTo(100);
      } else {
        t.view.physicalSize = const Size(402, 700);
      }
      await t.pumpAndSettle();
      final now = place(t);
      set(() => open = false);
      await t.pump();
      final back = await film(t, 80);
      expect(
        (back.last.center - now.center).distance,
        lessThan(20),
        reason: '${back.last} to $now',
      );
      await t.pumpAndSettle();
      expect(source(t).lent, isFalse);
    });

    testWidgets('closes as any sheet without $what', (t) async {
      screen(t);
      await t.pumpWidget(app(by: by));
      set(() => open = true);
      await t.pumpAndSettle();
      final at = sheet(t);
      if (card) {
        list.jumpTo(900);
      } else {
        set(() => there = false);
      }
      await t.pump();
      set(() => open = false);
      final back = await film(t, 40);
      expect(back.last.top, greaterThan(at.top + 100));
      expect(back.last.width, closeTo(at.width, .1), reason: 'it goes down');
      await t.pumpAndSettle();
      expect(words, findsNothing);
    });

    testWidgets('pulled away by a finger it goes back into $what', (t) async {
      screen(t);
      await t.pumpWidget(app(by: by, heights: const [.5]));
      final from = place(t);
      set(() => open = true);
      await t.pumpAndSettle();
      final finger = await t.startGesture(
        sheet(t).topCenter + const Offset(0, 120),
      );
      for (var i = 0; i < 12; i++) {
        await finger.moveBy(const Offset(0, 25));
        await t.pump(const Duration(milliseconds: 16));
      }
      final held = sheet(t);
      await finger.up();
      final back = await film(t, 80);
      expect(open, isFalse);
      expect((back.first.center - held.center).distance, lessThan(30));
      expect(back.last.overlaps(from.inflate(30)), isTrue);
      await t.pumpAndSettle();
      expect(source(t).lent, isFalse);
    });

    // Apple's was seen to lose a pull that begins 100 to 485 ms after it opens, and to follow one after 1100. Ours takes it at once, and
    // goes on growing under it.
    for (final low in const [.5, 1.0]) {
      testWidgets('a finger takes hold of it on its way: $what, $low', (
        t,
      ) async {
        screen(t);
        await t.pumpWidget(app(by: by, heights: [low]));
        Future<void> close() async {
          if (open) set(() => open = false);
          await t.pumpAndSettle();
          expect(source(t).lent, isFalse);
        }

        await t.tapAt(place(t).center);
        await t.pump();
        // After the first 8 ms and every 16 from there.
        final free = await film(t, 90);
        await close();
        for (final start in const [120, 312]) {
          await t.tapAt(place(t).center);
          await t.pump();
          var at = start ~/ 8;
          await t.pump(const Duration(milliseconds: 8));
          await t.pump(Duration(milliseconds: 8 * (at - 1)));
          final from = Offset(sheet(t).center.dx, sheet(t).top + 60),
              finger = await t.startGesture(from);
          var way = 0.0;
          for (; at < 88; at += 2) {
            if (way < 256) await finger.moveBy(const Offset(0, 16));
            way = math.min(way + 16, 256);
            await t.pump(const Duration(milliseconds: 16));
            final now = sheet(t),
                then = free[(at + 1) ~/ 2],
                pulled = now.top - then.top;
            expect(
              pulled,
              inInclusiveRange(math.max(way - 34, 0), way),
              reason: 'from $start, at ${at * 8}',
            );
            expect(
              now.width,
              moreOrLessEquals(then.width * (1 - pulled / 780), epsilon: .6),
              reason: 'from $start, at ${at * 8}',
            );
          }
          // Back up, and it is where it would be.
          await finger.moveBy(const Offset(0, -300));
          await film(t, 1);
          await finger.up();
          await t.pumpAndSettle();
          expect(open, isTrue);
          expect(sheet(t), rectMoreOrLessEquals(free.last, epsilon: .6));
          await close();
        }

        // Let go on its way out, it closes when it is far enough down or quick enough, and else comes to its place.
        for (final (quick, stays) in const [(false, true), (true, false)]) {
          await t.tapAt(place(t).center);
          await t.pump();
          await t.pump(const Duration(milliseconds: 8));
          await t.pump(const Duration(milliseconds: 136));
          final finger = await t.startGesture(
            Offset(sheet(t).center.dx, sheet(t).top + 60),
          );
          var before = sheet(t);
          Future<void> smooth(int frames) async {
            for (final r in await film(t, frames, each: true)) {
              expect((r.center - before.center).distance, lessThan(60));
              expect((r.width - before.width).abs(), lessThan(50));
              before = r;
            }
          }

          for (var i = 1; i <= 6; i++) {
            await finger.moveBy(
              Offset(0, quick ? 24 : 6),
              timeStamp: Duration(milliseconds: 8 * i),
            );
            await smooth(1);
          }
          await finger.up(timeStamp: const Duration(milliseconds: 56));
          await smooth(40);
          expect(open, stays);
          await t.pumpAndSettle();
          if (stays) {
            expect(sheet(t), rectMoreOrLessEquals(free.last, epsilon: .6));
          } else {
            expect(words, findsNothing);
          }
          await close();
        }
      });
    }

    testWidgets('all on the screen answers while it comes: $what', (t) async {
      screen(t);
      var done = 0;
      carries = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('What came out'),
          GlassButton(onPressed: () => done++, child: const Text('Done')),
        ],
      );
      await t.pumpWidget(app(by: by, heights: const [.5]));
      // The page behind closes it again from where it is (Apple's did after 200 ms).
      await t.tapAt(place(t).center);
      await t.pump();
      final on = (await film(t, 25)).last;
      await t.tapAt(const Offset(200, 100));
      expect(open, isFalse);
      final back = (await film(t, 2)).last;
      expect((back.center - on.center).distance, lessThan(40));
      await t.pumpAndSettle();
      expect(words, findsNothing);

      await t.tapAt(place(t).center);
      await t.pump();
      await film(t, 38);
      await t.tap(find.text('Done'));
      expect(done, 1);
      await t.pumpAndSettle();
    });

    for (final low in const [.5, 1.0]) {
      testWidgets("gets smaller under a finger as Apple's: $what, $low", (
        t,
      ) async {
        screen(t);
        await t.pumpWidget(app(by: by, heights: [low]));
        await t.tap(find.byKey(key));
        await t.pumpAndSettle();
        final rest = sheet(t), text = t.getRect(words);
        final finger = await t.startGesture(
          Offset(201, rest.top + 200),
          kind: PointerDeviceKind.touch,
        );
        await finger.moveBy(const Offset(0, 12));
        await t.pump();
        final top = sheet(t).top;
        for (final way in const [78.0, 247.0]) {
          await finger.moveBy(Offset(0, way));
          await t.pump();
          final r = sheet(t), pulled = r.top - rest.top;
          expect(r.top, greaterThan(top));
          expect(r.center.dx, closeTo(201, .5));
          // 343 wide after 90 points and 219 after 337, from 386.
          expect(r.width / rest.width, closeTo(1 - pulled / 780, .003));
          expect(r.height / rest.height, closeTo(r.width / rest.width, .003));
          final now = t.getRect(words), k = r.width / rest.width;
          expect(now.width, closeTo(text.width * k, .5));
          expect(now.left, closeTo(r.left + (text.left - rest.left) * k, 1));
          expect(now.top, closeTo(r.top + (text.top - rest.top) * k, 1));
        }

        // Pushed back up again it goes to its place.
        await finger.moveBy(const Offset(0, -300));
        await t.pump(const Duration(milliseconds: 100));
        await finger.moveBy(Offset.zero);
        await finger.up();
        await t.pumpAndSettle();
        expect(open, isTrue);
        expect(sheet(t), rectMoreOrLessEquals(rest, epsilon: .6));
        expect(t.getRect(words), rectMoreOrLessEquals(text, epsilon: .6));

        // Let go of further down, it goes back from where it is and as large as it is.
        final again = await t.startGesture(Offset(201, rest.top + 200));
        await again.moveBy(const Offset(0, 12));
        await again.moveBy(Offset(0, low == 1 ? 450 : 330));
        await t.pump(const Duration(milliseconds: 300));
        await again.moveBy(Offset.zero);
        final held = sheet(t);
        await again.up();
        await t.pump();
        expect(open, isFalse);
        final back = await film(t, 160, each: true);
        expect((back.first.center - held.center).distance, lessThan(6));
        expect((back.first.width - held.width).abs(), lessThan(6));
        for (final (i, r) in back.indexed.skip(1)) {
          expect((r.center - back[i - 1].center).distance, lessThan(45));
        }
        final to = place(t);
        expect((back.last.center - to.center).distance, lessThan(3));
        await t.pumpAndSettle();
        expect(source(t).lent, isFalse);
        expect(words, findsNothing);
      });
    }

    testWidgets('with less motion it is there at once and fades: $what', (
      t,
    ) async {
      screen(t);
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await t.pumpWidget(app(by: by));
      set(() => open = true);
      await t.pump();
      final out = await film(t, 10);
      expect(out.toSet(), hasLength(1));
      await t.pumpAndSettle();
      expect(sheet(t), out.first);
      set(() => open = false);
      final back = await film(t, 30);
      expect(back.toSet(), {out.first});
      await t.pumpAndSettle();
      expect(words, findsNothing);
      expect(source(t).lent, isFalse);
    });

    testWidgets("with a Mac's sizes nothing grows out of $what", (t) async {
      screen(t, const Size(1440, 900));
      await t.pumpWidget(app(by: by, desk: true));
      set(() => open = true);
      await t.pump();
      final out = await film(t, 60);
      expect(out.map((r) => r.width).toSet(), hasLength(1));
      expect(source(t).lent, isFalse);
    });
  }

  double corner(WidgetTester t) {
    final pane = t.widget<GlassPane>(glass.last), size = sheet(t).size;
    return pane.shape.resolve(size) / (size.shortestSide / 2);
  }

  // As Apple's: out of a bar a drop where some of the page is left to see, else carried along with the button.
  for (final (by, heights, size, round) in [
    (_Asks.bar, const [.5, 1.0], const Size(402, 874), true),
    (_Asks.bar, null, const Size(402, 874), true),
    (_Asks.bar, const [1.0], const Size(402, 874), false),
    (_Asks.bar, const [1.0], const Size(834, 1210), true),
    (_Asks.button, const [.5, 1.0], const Size(402, 874), false),
    (_Asks.button, const [1.0], const Size(402, 874), false),
  ]) {
    testWidgets(
      '${round ? 'a drop' : 'carried along'}: out of ${by.name}, ${heights?.first} of ${size.width.round()}',
      (t) async {
        screen(t, size);
        await t.pumpWidget(app(by: by, heights: heights));
        set(() => open = true);
        await t.pump();
        await film(t, 17);
        expect(sheet(t).width, inInclusiveRange(100, size.width * .9));
        expect(corner(t), round ? greaterThan(.9) : lessThan(.85));
        await t.pumpAndSettle();
      },
    );
  }

  // What lies on it is as wide as its glass all the way, out and back.
  for (final by in _Asks.values) {
    for (final heights in const [
      [.5, 1.0],
      [1.0],
    ]) {
      testWidgets('what lies on it keeps to it: ${by.name}, ${heights.first}', (
        t,
      ) async {
        screen(t);
        await t.pumpWidget(app(by: by, heights: heights));
        double share() => t.getRect(words).width / sheet(t).width;
        set(() => open = true);
        await t.pumpAndSettle();
        final whole = share();
        Future<void> all() async {
          await t.pump();
          for (var i = 0; i < 40; i++) {
            await t.pump(const Duration(milliseconds: 8));
            if (words.evaluate().isEmpty || sheet(t).width < 80) continue;
            // A card runs ahead of a low sheet that comes out of it, as Apple's does.
            final ahead = by == _Asks.card && heights.first < 1 ? .2 : .12;
            expect(share(), closeTo(whole, whole * ahead), reason: 'frame $i');
          }
        }

        set(() => open = false);
        await all();
        await t.pumpAndSettle();
        set(() => open = true);
        await all();
        await t.pumpAndSettle();
      });
    }
  }

  // Every size of Apple's that a film showed, with the milliseconds since the finger left the glass.
  for (final (name, top, sizes) in const [
    (
      'at the foot',
      false,
      [
        (142, 191, 197),
        (158, 161, 174),
        (175, 134, 142),
        (190, 112, 117),
        (212, 91, 95),
        (227, 74, 77),
        (240, 60, 63),
      ],
    ),
    (
      'at the top',
      true,
      [
        (140, 194, 210),
        (177, 136, 145),
        (193, 113, 119),
        (212, 93, 97),
        (232, 75, 79),
        (238, 60, 62),
      ],
    ),
  ]) {
    for (final dark in [false, true]) {
      testWidgets(
        "runs into a bar $name as one drop, as small as Apple's${dark ? ', dark' : ''}",
        (t) async {
          screen(t);
          await t.pumpWidget(
            app(by: _Asks.bar, heights: const [.558, 1], top: top, dark: dark),
          );
          set(() => open = true);
          await t.pumpAndSettle();
          set(() => open = false);
          await t.pump();
          var now = 0;
          for (final (ms, width, height) in sizes) {
            await t.pump(Duration(milliseconds: ms - now));
            now = ms;
            final r = sheet(t);
            expect(r.width, closeTo(width, 9), reason: 'after $ms ms');
            expect(r.height, closeTo(height, 15), reason: 'after $ms ms');
            // Its glass and the bar's are one piece, and the button's sign lies on it.
            final drop = find.byType(UnfoldPool);
            expect(
              find.descendant(of: drop, matching: find.byType(GlassGroup)),
              findsOne,
            );
            if (top && ms < 177) continue;
            expect(
              find.descendant(of: drop, matching: find.byType(UnfoldSource)),
              findsOne,
            );
          }
          await t.pumpAndSettle();
          expect(source(t).lent, isFalse);
        },
      );
    }
  }

  testWidgets("goes back into a bar with its content fading as Apple's", (
    t,
  ) async {
    screen(t);
    await t.pumpWidget(app(by: _Asks.bar, heights: const [.558, 1]));
    set(() => open = true);
    await t.pumpAndSettle();
    set(() => open = false);
    await t.pump();
    // What is left of it, frame by frame: the first is the one in which the glass is 10 points narrower.
    var now = 0;
    for (final (ms, left) in const [
      (42, .83),
      (59, .6),
      (76, .41),
      (92, .26),
      (109, .17),
      (126, .1),
    ]) {
      await t.pump(Duration(milliseconds: ms - now));
      now = ms;
      final motion = t.widget<UnfoldPool>(find.byType(UnfoldPool)).motion;
      expect(motion.words.share, closeTo(left, .05), reason: 'after $ms ms');
      if (ms == 42) expect(sheet(t).width, closeTo(376, 5));
    }
  });

  testWidgets('the keyboard goes into it and back to the button', (t) async {
    screen(t);
    await t.pumpWidget(app(by: _Asks.button));
    bool on(Finder part) => find
        .ancestor(
          of: find.byElementPredicate(
            (e) => e == FocusManager.instance.primaryFocus?.context,
          ),
          matching: part,
          matchRoot: true,
        )
        .evaluate()
        .isNotEmpty;
    for (var i = 0; i < 20 && !on(find.byKey(key)); i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
    }
    expect(on(find.byKey(key)), isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(on(glass), isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(open, isFalse);
    expect(on(find.byKey(key)), isTrue);
  });

  testWidgets('a screen reader hears nothing of the glass on its way', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    screen(t);
    await t.pumpWidget(app(by: _Asks.button));
    expect(find.semantics.byLabel('Add'), findsOne);
    set(() => open = true);
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 16));
      expect(
        find.semantics.byLabel('Add').evaluate().length,
        lessThan(2),
        reason: 'frame $i',
      );
    }
    await t.pumpAndSettle();
    expect(find.semantics.byLabel('Add'), findsNothing);
    set(() => open = false);
    await t.pumpAndSettle();
    expect(find.semantics.byLabel('Add'), findsOne);
    semantics.dispose();
  });

  testWidgets('two with one key on a page are a mistake it names', (t) async {
    screen(t);
    copies = 2;
    await t.pumpWidget(app(by: _Asks.card));
    set(() => open = true);
    // The first of them: Flutter complains of the page it leaves half built too.
    final told = FlutterError.onError, said = <String>[];
    FlutterError.onError = (e) => said.add('${e.exception}');
    await t.pump();
    await t.pumpWidget(const SizedBox());
    FlutterError.onError = told;
    expect(said.first, contains("[<'from'>]"));
  });

  for (final by in _Asks.values) {
    testWidgets(
      'the page darkens as it comes and clears as it goes: ${by.name}',
      (t) async {
        screen(t);
        await ready(t, size: const Size(402, 874));
        await t.pumpWidget(app(by: by, heights: const [.5]));
        await t.pumpAndSettle();
        const beside = Offset(8, 200), frame = Duration(milliseconds: 16);
        Future<List<double>> levels(int frames) async => [
          for (var i = 0; i < frames; i++)
            (await see(t, frame, const Size(40, 240))).at(beside),
        ];
        set(() => open = true);
        final came = await levels(24);
        expect(came.first, greaterThan(250));
        expect(came[7], inExclusiveRange(206, 250), reason: '$came');
        for (final (i, l) in came.indexed.skip(1)) {
          expect(l, lessThan(came[i - 1] + 1), reason: '$came');
        }
        await t.pumpAndSettle();
        expect((await levels(1)).single, closeTo(204, 1));

        // Not under a finger, however far it is pulled.
        final finger = await t.startGesture(
          sheet(t).topCenter + const Offset(0, 90),
        );
        await finger.moveBy(const Offset(0, 12));
        await finger.moveBy(const Offset(0, 300));
        expect((await levels(2)).last, closeTo(204, 1));
        await finger.up();
        final went = await levels(24);
        expect(went.first, closeTo(204, 6), reason: '$went');
        expect(went.last, greaterThan(250), reason: '$went');
        for (final (i, l) in went.indexed.skip(1)) {
          expect(l, greaterThan(went[i - 1] - 1), reason: '$went');
        }
        await t.pumpAndSettle();
      },
    );
  }
}
