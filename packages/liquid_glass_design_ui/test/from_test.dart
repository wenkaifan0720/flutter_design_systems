import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Glass that names the glass it comes out of (Glass.from). Where that goes as this comes, the one turns into the other as two views of one
// glassEffectID do in a GlassEffectContainer (iOS 27.2 simulator, filmed: a 48 point circle and a 240 x 180 card at one corner,
// withAnimation(.bouncy)).
void main() {
  SceneBinding.instance;

  const blue = Color(0xFF0A84FF), black = Color(0xFF000000);
  const button = ValueKey('button');

  Widget page({
    required bool open,
    GlassStyle? style,
    bool calm = false,
    bool marks = false,
    Offset card = const Offset(40, 140),
    Key? from = button,
    bool twice = false,
    bool edge = false,
  }) => Directionality(
    textDirection: TextDirection.ltr,
    child: RawMotionScope(
      mode: calm ? RawMotionMode.reduced : RawMotionMode.full,
      child: GlassScope(
        style: style,
        child: ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: GlassGroup(
            child: Stack(
              children: [
                if (twice)
                  const Positioned(
                    left: 300,
                    top: 40,
                    child: Glass(
                      key: button,
                      tint: blue,
                      child: SizedBox.square(dimension: 48),
                    ),
                  ),
                Positioned(
                  left: 40,
                  top: 140,
                  child: Glass(
                    key: button,
                    shown: !open,
                    tint: blue,
                    child: SizedBox.square(
                      dimension: 48,
                      child: marks
                          ? const Center(
                              child: ColoredBox(
                                color: black,
                                child: SizedBox.square(dimension: 16),
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
                Positioned(
                  left: card.dx,
                  top: card.dy,
                  child: Glass(
                    from: from,
                    shown: open,
                    tint: blue,
                    shape: const GlassShape.rounded(24),
                    child: SizedBox(
                      width: 240,
                      height: 180,
                      child: marks
                          ? const Center(
                              child: ColoredBox(
                                color: black,
                                child: SizedBox(width: 60, height: 20),
                              ),
                            )
                          : edge
                          ? const Align(
                              alignment: Alignment.centerRight,
                              child: Padding(
                                padding: EdgeInsets.only(right: 10),
                                child: ColoredBox(
                                  color: black,
                                  child: SizedBox.square(dimension: 20),
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  // The box around what is blue.
  Rect glassIn(Seen s) {
    final px = s.rgba;
    var l = s.width, t = s.height, r = 0, b = 0;
    for (var y = 0; y < s.height; y++) {
      for (var x = 0; x < s.width; x++) {
        final i = (y * s.width + x) * 4;
        if (px[i + 2] - px[i] <= 80) continue;
        if (x < l) l = x;
        if (x + 1 > r) r = x + 1;
        if (y < t) t = y;
        if (y + 1 > b) b = y + 1;
      }
    }
    return r > l
        ? Rect.fromLTRB(l.toDouble(), t.toDouble(), r.toDouble(), b.toDouble())
        : Rect.zero;
  }

  // Apple's width and height of the glass, milliseconds after the tap: the circle opens into the card, and the card shrinks back into it
  // as a circle. Each film frame is a frame after the change, 1/60 s apart.
  const opens = <int, (double, double)>{
    50: (61.3, 57.3),
    84: (92.7, 78.7),
    117: (129.3, 104),
    150: (164, 128),
    184: (193.3, 148),
    217: (216, 164),
    250: (231.3, 174.7),
    284: (241.3, 181.3),
    317: (246.7, 184.7),
    350: (248.7, 186),
    384: (248.7, 186.7),
    450: (246, 184),
    517: (243.3, 182.7),
    584: (241.3, 181.3),
    650: (240.7, 180.7),
  };
  const closes = <int, double>{
    50: 172,
    83: 151.3,
    117: 125.4,
    150: 101.3,
    183: 80,
    217: 65.3,
    250: 54.6,
    283: 47.3,
    317: 42.7,
    350: 40.7,
    417: 42,
    483: 45.3,
    550: 47.3,
    650: 48.7,
  };
  int frame(int ms) => (ms / (1000 / 60)).round() - 1;

  // The next [count] frames go by, with pictures of those that [which] names: drawing one takes fifty times as long as all else.
  Future<Map<int, Seen>> look(
    WidgetTester t,
    int count,
    Iterable<int> which,
  ) async {
    final wanted = {...which}, seen = <int, Seen>{};
    assert(wanted.every((i) => i >= 0 && i < count), 'one of these frames');
    for (var i = 0; i < count; i++) {
      wanted.contains(i) ? seen[i] = await see(t) : await pass(t);
    }
    return seen;
  }

  Future<void> goOn(WidgetTester t, int count) => look(t, count, const []);
  Iterable<int> every(int step, int count) => [
    for (var i = 0; i < count; i += step) i,
  ];
  // As large as the card at its usual place needs.
  const small = Size(300, 340);

  // A circle at the top left that stays, and glass at the bottom right that comes out of it.
  Widget far({required bool more, GlassStyle? style, bool marks = false}) =>
      Directionality(
        textDirection: TextDirection.ltr,
        child: GlassScope(
          style: style,
          child: ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: GlassGroup(
              child: Stack(
                children: [
                  Positioned(
                    left: 40,
                    top: 140,
                    child: Glass(
                      key: button,
                      tint: blue,
                      child: SizedBox.square(
                        dimension: 48,
                        child: marks
                            ? const Center(
                                child: ColoredBox(
                                  color: black,
                                  child: SizedBox.square(dimension: 16),
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 340,
                    top: 380,
                    child: Glass(
                      from: button,
                      shown: more,
                      tint: blue,
                      child: const SizedBox.square(dimension: 48),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  testWidgets(
    'glass turns into the glass it comes out of as that goes, as one glass of Apple\'s does',
    (t) async {
      await ready(t, size: small);
      await t.pumpWidget(page(open: false));
      final shut = glassIn(await seeLast(t, 40));
      await t.pumpWidget(page(open: true));
      final opening = await look(t, 50, [...opens.keys.map(frame), 49]);
      final open = glassIn(opening[49]!);
      expect(shut.width, closeTo(48, 3));
      expect(open.size, within(distance: 3, from: const Size(240, 180)));
      for (final MapEntry(key: ms, value: (w, h)) in opens.entries) {
        final box = glassIn(opening[frame(ms)]!);
        // Shares of the way, as Apple's glass is measured with its rim.
        expect(
          (box.width - shut.width) / (open.width - shut.width),
          closeTo((w - 48.7) / 192, .04),
          reason: 'width at $ms ms',
        );
        expect(
          (box.height - shut.height) / (open.height - shut.height),
          closeTo((h - 48.7) / 132, .045),
          reason: 'height at $ms ms',
        );
        // It grows from the corner they share.
        expect(
          box.topLeft,
          within(distance: 2.5, from: shut.topLeft),
          reason: 'corner at $ms ms',
        );
      }
      await t.pumpWidget(page(open: false));
      final closing = await look(t, 50, [...closes.keys.map(frame), 49]);
      for (final MapEntry(key: ms, value: d) in closes.entries) {
        final box = glassIn(closing[frame(ms)]!);
        // A circle as high as the box it shrinks through, in its middle.
        expect(box.width, closeTo(box.height, 3), reason: 'round at $ms ms');
        expect(
          (box.height - shut.height) / (open.height - shut.height),
          closeTo((d - 48.7) / 132, .045),
          reason: 'size at $ms ms',
        );
      }
      expect(glassIn(closing[49]!), within(distance: 1.5, from: shut));
    },
  );

  // Apple's, turned back 150 ms after the tap: still growing for a frame or two, then a circle that shrinks to 44.7 and settles at 48.7.
  const turns = <int, double>{
    183: 131.3,
    217: 122.7,
    250: 107.3,
    283: 91.3,
    317: 77.3,
    350: 65.3,
    383: 56.7,
    417: 50.7,
    450: 47.3,
    517: 44.7,
    583: 45.3,
    650: 46.7,
    750: 48.7,
  };

  testWidgets(
    'turned back half way it turns at the speed it has, round at once',
    (t) async {
      await ready(t, size: small);
      await t.pumpWidget(page(open: false));
      final shut = glassIn(await seeLast(t, 40));
      await t.pumpWidget(page(open: true));
      final there = await look(t, 8, [5, 6, 7]);
      await t.pumpWidget(
        page(open: false),
        duration: const Duration(microseconds: 16667),
      );
      // Every frame round the turn, and then those that Apple's are known of.
      int after(int ms) => ((ms - 150) / (1000 / 60)).round() - 1;
      final back = {
        for (final MapEntry(key: i, value: f) in (await look(t, 50, [
          for (var i = 0; i < 10; i++) i,
          ...turns.keys.map(after),
          49,
        ])).entries)
          i: glassIn(f),
      };
      final boxes = [for (final f in there.values) glassIn(f), ...back.values];
      for (var i = 1; i < boxes.length; i++) {
        expect(
          (boxes[i].width - boxes[i - 1].width).abs(),
          lessThan(40),
          reason: 'no jump at the ${i}th picture',
        );
      }
      for (final b in back.values.skip(2)) {
        expect(b.width, closeTo(b.height, 3));
      }
      for (final MapEntry(key: ms, value: h) in turns.entries) {
        final box = back[after(ms)]!;
        expect(
          (box.height - shut.height) / 132,
          closeTo((h - 48.7) / 132, .05),
          reason: 'size at $ms ms',
        );
      }
      expect(back[49], within(distance: 1.5, from: shut));
    },
  );

  testWidgets('what lies on each fades where it is, in Apple\'s time', (
    t,
  ) async {
    await ready(t, size: small);
    await t.pumpWidget(page(open: false, marks: true));
    await goOn(t, 40);
    await t.pumpWidget(page(open: true, marks: true));
    final early = [0, 2, 4], late = [8, 9, 10, 12, frame(284), 22, 29];
    final f = await look(t, 30, [...early, ...late]);
    // The old mark is blurred away by 150 ms; the new one is not there before 100 ms and is sharp by 280.
    expect(
      f[0]!.at(const Offset(64, 164)),
      lessThan(f[0]!.at(const Offset(52, 150)) - 40),
    );
    expect(late.first, frame(150));
    for (final s in late.map((i) => f[i]!)) {
      expect(
        s.at(const Offset(64, 164)),
        closeTo(s.at(const Offset(52, 150)), 14),
      );
    }
    expect(early.last, frame(100) - 1);
    for (final s in early.map((i) => f[i]!)) {
      expect(s.at(const Offset(160, 230)), greaterThan(180));
    }
    expect(f[frame(284)]!.at(const Offset(160, 230)), lessThan(40));
  });

  testWidgets('out of reach it comes out of the glass it names, which stays', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(far(more: false));
    await goOn(t, 10);
    await t.pumpWidget(far(more: true));
    // On its way from the circle at the top left to its place at the bottom right it is over the middle for a frame or two.
    bool on(Seen s) {
      final [r, _, b] = s.colour(const Offset(214, 284));
      return b - r > 80;
    }

    Future<Seen> crosses(int within) async {
      var i = 0;
      while (!on(await see(t))) {
        expect(++i, lessThan(within), reason: 'it never crosses the page');
      }
      return seeLast(t, 59 - i);
    }

    expect(
      glassIn(await crosses(frame(500))),
      within(distance: 2, from: const Rect.fromLTRB(40, 140, 388, 428)),
    );
    // And back into it.
    await t.pumpWidget(far(more: false));
    expect(
      glassIn(await crosses(58)),
      within(distance: 2, from: const Rect.fromLTRB(40, 140, 88, 188)),
    );
  });

  testWidgets(
    'rigid glass out of reach fades in where it is, as it comes out of no glass',
    (t) async {
      await ready(t);
      await t.pumpWidget(far(more: false, style: GlassStyle.ice));
      await goOn(t, 10);
      await t.pumpWidget(far(more: true, style: GlassStyle.ice));
      final f = await look(t, 60, [...every(3, 45), 59]);
      bool on(Seen s, Offset p) => s.colour(p)[2] - s.colour(p)[0] > 80;
      expect(
        f.values.where((s) => on(s, const Offset(214, 284))),
        isEmpty,
        reason: 'nothing crosses the page',
      );
      expect(
        glassIn(f[59]!),
        within(distance: 2, from: const Rect.fromLTRB(40, 140, 388, 428)),
      );
    },
  );

  testWidgets(
    'rigid glass: the one fades out and the other in, each where it is',
    (t) async {
      await ready(t, size: small);
      await t.pumpWidget(page(open: false, style: GlassStyle.ice));
      await goOn(t, 40);
      await t.pumpWidget(page(open: true, style: GlassStyle.ice));
      final f = await look(t, 50, [...every(3, 36), 49]);
      for (final s in f.values) {
        final w = glassIn(s).width;
        expect(w < 56 || w > 232, isTrue, reason: 'nothing grows: $w');
      }
    },
  );

  const styles = {
    'Default': GlassStyle.standard,
    'Soap bubble': GlassStyle.soapBubble,
    'Ice': GlassStyle.ice,
  };
  int blueAt(Seen s, Offset p) => s.colour(p)[2] - s.colour(p)[0];

  for (final MapEntry(key: name, value: style) in styles.entries) {
    testWidgets(
      'glass that turns into glass in its place comes once and stays, and leaves nothing of the other at its edge, in $name',
      (t) async {
        await ready(t, size: small);
        await t.pumpWidget(page(open: false, style: style));
        await goOn(t, 10);
        await t.pumpWidget(page(open: true, style: style));
        // Every frame while it comes: it may be gone in one alone.
        final f = await look(t, 80, [
          for (var i = 0; i < 60; i++) i,
          64,
          69,
          74,
          79,
        ]);
        // The middle of the card, away from the circle it comes out of.
        const p = Offset(200, 260);
        final last = blueAt(f[59]!, p);
        expect(last, greaterThan(60));
        final there = f.keys.firstWhere((i) => blueAt(f[i]!, p) >= last / 2);
        for (final MapEntry(key: i, value: seen) in f.entries) {
          if (i >= there) {
            expect(
              blueAt(seen, p),
              greaterThan(last * .4),
              reason: 'frame $i: the card is gone again',
            );
          }
          if (i >= frame(700)) {
            expect(
              glassIn(seen),
              within(
                distance: 1.5,
                from: const Rect.fromLTRB(40, 140, 280, 320),
              ),
              reason: 'frame $i',
            );
          }
        }
      },
    );

    testWidgets(
      'glass that names glass across the page leaves what lies on that as it is, in $name',
      (t) async {
        await ready(t);
        for (final more in [true, false]) {
          await t.pumpWidget(far(more: !more, style: style, marks: true));
          await goOn(t, 60);
          await t.pumpWidget(far(more: more, style: style, marks: true));
          // Blurred it would be for some twenty frames.
          final f = await look(t, 50, every(4, 50));
          for (final MapEntry(key: i, value: seen) in f.entries) {
            expect(
              seen.at(const Offset(64, 164)),
              lessThan(40),
              reason:
                  '${more ? 'coming' : 'going'}, frame $i: the mark on the glass that stays is blurred',
            );
          }
        }
      },
    );

    testWidgets(
      'what lies on glass that comes or goes is cut at its outline, in $name',
      (t) async {
        await ready(t, size: small);
        // A mark at the right edge of the card, which its glass reaches last.
        const p = Offset(260, 230);
        for (final open in [true, false]) {
          await t.pumpWidget(page(open: !open, style: style, edge: true));
          await goOn(t, 60);
          await t.pumpWidget(page(open: open, style: style, edge: true));
          final f = await look(t, 40, [...every(2, 24), 30, 39]);
          var outside = 0;
          for (final MapEntry(key: i, value: seen) in f.entries) {
            // Where any of the glass is there, faint as it may be, so is what lies on it.
            if (glassIn(seen).inflate(1).contains(p) ||
                blueAt(seen, const Offset(275, 230)) > 10) {
              continue;
            }
            outside++;
            expect(
              seen.at(p),
              greaterThan(225),
              reason:
                  '${open ? 'opening' : 'closing'}, frame $i: what lies on the card shows outside its glass',
            );
          }
          expect(
            outside,
            isPositive,
            reason: 'its glass is not there for a while',
          );
        }
      },
    );
  }

  testWidgets(
    'rigid glass fades out in the time the glass it turns into fades in',
    (t) async {
      await ready(t, size: const Size(400, 340));
      // Apart, so that each is seen by itself.
      Widget apart({required bool open}) =>
          page(open: open, style: GlassStyle.ice, card: const Offset(140, 140));
      const circle = Offset(64, 164), card = Offset(300, 260);
      await t.pumpWidget(apart(open: true));
      final whole = blueAt(await seeLast(t, 60), card);
      await t.pumpWidget(apart(open: false));
      final shut = blueAt(await seeLast(t, 60), circle);
      await t.pumpWidget(apart(open: true));
      var out = -1, into = -1;
      for (var i = 0; i < 60 && (out < 0 || into < 0); i++) {
        final now = await see(t);
        if (out < 0 && blueAt(now, circle) < shut / 2) out = i;
        if (into < 0 && blueAt(now, card) > whole / 2) into = i;
      }
      expect(into, greaterThan(0));
      expect(out, greaterThan(0));
      expect(
        (out - into).abs(),
        lessThanOrEqualTo(1),
        reason: 'half gone at frame $out, half there at $into',
      );
    },
  );

  testWidgets(
    'within reach what lies on glass that stays blurs while glass comes out of it, as Apple\'s does',
    (t) async {
      await ready(t, size: const Size(200, 240));
      // Apple's: from 50 ms, wholly from 117 to 330, sharp again by 470 (a 64 point circle with a symbol, 6 apart).
      Widget two({required bool more}) => Directionality(
        textDirection: TextDirection.ltr,
        child: GlassScope(
          child: ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: GlassGroup(
              child: Stack(
                children: [
                  const Positioned(
                    left: 40,
                    top: 140,
                    child: Glass(
                      key: button,
                      tint: blue,
                      child: SizedBox.square(
                        dimension: 48,
                        child: Center(
                          child: ColoredBox(
                            color: black,
                            child: SizedBox.square(dimension: 16),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 94,
                    top: 140,
                    child: Glass(
                      shown: more,
                      tint: blue,
                      child: const SizedBox.square(dimension: 48),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await t.pumpWidget(two(more: false));
      await goOn(t, 10);
      await t.pumpWidget(two(more: true));
      final f = await look(t, 40, [frame(200), frame(500)]);
      final mid = f[frame(200)]!.at(const Offset(64, 164));
      expect(mid, greaterThan(60), reason: 'blurred at 200 ms');
      expect(
        f[frame(500)]!.at(const Offset(64, 164)),
        lessThan(40),
        reason: 'sharp by 500 ms',
      );
    },
  );

  // Two buttons that stand exactly as far apart as their group reaches. Let go, the pressed one springs back past its size: it was out of reach
  // for a moment, and what lies on it sharp, half way through the change.
  testWidgets('it blurs once each way under a finger too', (t) async {
    await ready(t);
    var more = false, left = 96.0;
    late StateSetter set;
    const sign = ColoredBox(
      color: black,
      child: SizedBox.square(dimension: 16),
    );
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: GlassScope(
          child: ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: StatefulBuilder(
              builder: (context, setState) {
                set = setState;
                return GlassGroup(
                  child: Stack(
                    children: [
                      Positioned(
                        left: 40,
                        top: 140,
                        child: GlassButton.round(
                          diameter: 48,
                          semanticLabel: 'More',
                          onPressed: () => set(() => more = !more),
                          icon: sign,
                        ),
                      ),
                      Positioned(
                        left: 40,
                        top: 300,
                        child: GlassButton.round(
                          diameter: 48,
                          semanticLabel: 'By itself',
                          onPressed: () {},
                          icon: sign,
                        ),
                      ),
                      Positioned(
                        left: left,
                        top: 140,
                        child: Glass(
                          shown: more,
                          child: const SizedBox.square(dimension: 48),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await film(t, 10);
    const middle = Offset(64, 164), alone = Offset(64, 324);
    // Tapped along with the button by itself, which shows the light that a press lays on what is on it.
    Future<List<Seen>> tapped(int frames) async {
      final fingers = [
        await t.startGesture(middle),
        await t.startGesture(alone),
      ];
      await film(t, 6);
      for (final finger in fingers) {
        await finger.up();
      }
      return film(t, frames);
    }

    // How bright the dark sign is, frame by frame, which is how blurred.
    Future<List<double>> plain({required bool on}) async {
      set(() => more = on);
      return [for (final s in await film(t, 60)) s.at(middle)];
    }

    Future<List<double>> pressed() async => [
      for (final s in await tapped(60))
        255 * (s.at(middle) - s.at(alone)) / (255 - s.at(alone)),
    ];
    Future<void> rest() => t.pump(const Duration(seconds: 3));
    void same(
      List<double> pressed,
      List<double> plain,
      String way, {
      double within = 25,
    }) {
      expect(plain.reduce(math.max), greaterThan(100), reason: way);
      expect(
        [for (final (i, tone) in pressed.indexed) (tone - plain[i]).abs()],
        everyElement(lessThan(within)),
        reason: way,
      );
    }

    final out = await plain(on: true);
    await rest();
    final back = await plain(on: false);
    await rest();
    same(await pressed(), out, 'out');
    await rest();
    same(await pressed(), back, 'back');
    await rest();

    // Turned back half way by a second tap. It is blurred as that comes, and the same blur shows less on what a press has enlarged.
    set(() => more = true);
    await film(t, 16);
    final turned = await plain(on: false);
    await rest();
    await tapped(10);
    same(await pressed(), turned, 'turned back', within: 45);
    await rest();

    // The other one is carried off meanwhile: then it is out of reach.
    await tapped(12);
    set(() => left = 200);
    await film(t, 1);
    for (final s in await film(t, 30)) {
      expect(s.at(middle), lessThan(40), reason: 'carried apart');
    }
  });

  testWidgets(
    'with less motion it turns in place as without, as Apple\'s does, and nothing crosses the page',
    (t) async {
      await ready(t);
      await t.pumpWidget(page(open: false, calm: true));
      final shut = glassIn(await seeLast(t, 40));
      await t.pumpWidget(page(open: true, calm: true));
      final opening = await look(t, 50, opens.keys.map(frame));
      for (final MapEntry(key: ms, value: (w, _)) in opens.entries) {
        final box = glassIn(opening[frame(ms)]!);
        expect(
          (box.width - shut.width) / 192,
          closeTo((w - 48.7) / 192, .04),
          reason: 'width at $ms ms',
        );
      }
      await t.pumpWidget(
        page(open: false, calm: true, card: const Offset(160, 280)),
      );
      await goOn(t, 60);
      await t.pumpWidget(
        page(open: true, calm: true, card: const Offset(160, 280)),
      );
      final f = await look(t, 50, [...every(3, 45), 49]);
      for (final s in f.values) {
        final c = s.colour(const Offset(128, 225));
        expect(c[2] - c[0], lessThan(80), reason: 'nothing travels');
      }
    },
  );

  testWidgets('from has to name one piece of its group', (t) async {
    await ready(t);
    for (final (from, twice) in [
      (const ValueKey('nobody'), false),
      (button, true),
    ]) {
      await t.pumpWidget(page(open: false, from: from, twice: twice));
      await goOn(t, 2);
      await t.pumpWidget(page(open: true, from: from, twice: twice));
      expect(
        t.takeException(),
        isA<AssertionError>().having(
          (e) => e.message,
          'message',
          contains('has to name one piece of glass'),
        ),
      );
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets(
    'keys and screen readers find the button that is there, at once',
    (t) async {
      await ready(t);
      final semantics = t.ensureSemantics();
      Widget buttons({required bool open}) => stage(
        SizedBox(
          width: 440,
          height: 480,
          child: GlassGroup(
            child: Stack(
              children: [
                Positioned(
                  left: 40,
                  top: 140,
                  child: GlassButton.round(
                    key: button,
                    shown: !open,
                    onPressed: () {},
                    semanticLabel: 'Add',
                    icon: const SizedBox.square(dimension: 20),
                  ),
                ),
                Positioned(
                  left: 40,
                  top: 140,
                  child: GlassButton(
                    from: button,
                    shown: open,
                    onPressed: () {},
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        ),
        color: const Color(0xFFFFFFFF),
      );
      await t.pumpWidget(buttons(open: false));
      await t.pump(const Duration(seconds: 1));
      expect(find.semantics.byLabel('Add'), findsOneWidget);
      expect(find.semantics.byLabel('Done'), findsNothing);
      await t.pumpWidget(buttons(open: true));
      await t.pump(const Duration(milliseconds: 100));
      expect(find.semantics.byLabel('Add'), findsNothing);
      expect(find.semantics.byLabel('Done'), findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(Focus.of(t.element(find.text('Done'))).hasFocus, isTrue);
      await t.pump(const Duration(seconds: 1));
      semantics.dispose();
    },
  );
}
