import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Glass of one union is drawn as one (Glass.union), as Apple's glassEffectUnion in a GlassEffectContainer: iOS 27.2 simulator, filmed, two
// 64 point circles 24 apart, tinted blue on white.
void main() {
  SceneBinding.instance;

  const blue = Color(0xFF0A84FF), black = Color(0xFF000000);
  const white = Color(0xFFFFFFFF);

  Widget page({
    Object? union,
    Object? secondUnion,
    bool same = true,
    RawMotionMode mode = RawMotionMode.full,
    bool group = true,
    bool marks = false,
    Size size = const Size.square(64),
    double gap = 24,
    Color second = blue,
    Color first = blue,
    GlassKind secondKind = GlassKind.regular,
    GlassKind firstKind = GlassKind.regular,
    bool touch = false,
  }) {
    Widget piece(
      double left,
      Object? key, {
      Color tint = blue,
      GlassKind kind = GlassKind.regular,
    }) => Positioned(
      left: left,
      top: 200,
      child: Glass(
        tint: tint,
        kind: kind,
        touch: touch ? const GlassTouch() : null,
        union: key,
        child: SizedBox.fromSize(
          size: size,
          child: marks
              ? const Center(
                  child: ColoredBox(
                    color: black,
                    child: SizedBox.square(dimension: 12),
                  ),
                )
              : null,
        ),
      ),
    );
    final row = Stack(
      children: [
        piece(100, union, tint: first, kind: firstKind),
        piece(
          100 + size.width + gap,
          same ? union : secondUnion,
          tint: second,
          kind: secondKind,
        ),
      ],
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: RawMotionScope(
        mode: mode,
        child: GlassScope(
          child: ColoredBox(
            color: white,
            child: group ? GlassGroup(child: row) : row,
          ),
        ),
      ),
    );
  }

  // The box around the points [is_] picks, from [from] to [to] across.
  Rect boxOf(
    Seen s,
    bool Function(int r, int g, int b) is_, {
    int from = 0,
    int? to,
  }) {
    final px = s.rgba;
    var l = s.width, t = s.height, r = 0, b = 0;
    for (var y = 0; y < s.height; y++) {
      for (var x = from; x < (to ?? s.width); x++) {
        final i = (y * s.width + x) * 4;
        if (!is_(px[i], px[i + 1], px[i + 2])) continue;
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

  Rect glassIn(Seen s, {int from = 0, int? to}) =>
      boxOf(s, (r, g, b) => b - r > 80, from: from, to: to);
  Rect marksIn(Seen s) => boxOf(s, (r, g, b) => r < 40 && g < 40 && b < 40);

  // The stretch of blue along the row through the middle of the pieces (y 232) that holds [x], as from and to.
  (int, int) runAt(Seen s, int x) {
    final px = s.rgba;
    bool on(int at) {
      final i = (232 * s.width + at) * 4;
      return px[i + 2] - px[i] > 80;
    }

    if (!on(x)) return (x, x);
    var l = x, r = x;
    while (l > 0 && on(l - 1)) {
      l--;
    }
    while (r < s.width && on(r)) {
      r++;
    }
    return (l, r);
  }

  double middleAt(Seen s, int x) {
    final (l, r) = runAt(s, x);
    return (l + r) / 2;
  }

  int frame(int ms) => (ms / (1000 / 60)).round() - 1;

  // Apple's, milliseconds after the change: how far the middle of the one glass has gone from the first circle's (44 is the middle of the
  // box around both), and how much taller it is than at rest.
  const joins = <int, (double, double)>{
    50: (3, 2),
    100: (15.4, 8),
    150: (26.4, 14),
    167: (30.7, 15),
    200: (36.7, 14),
    250: (42, 9),
    300: (44.7, 3),
    367: (46, -2),
    450: (45, -2),
    650: (44, 0),
  };

  testWidgets(
    'glass of one union is one glass, in the first one\'s shape over the box around both',
    (t) async {
      await ready(t);
      await t.pumpWidget(page());
      final (l, r) = runAt(await see(t), 132);
      final alone = (r - l).toDouble();
      await t.pumpWidget(page(union: 'u'));
      final s = (await film(t, 60)).last, one = glassIn(s);
      // Round glass is a capsule with equal sides, as Apple's glass is by default, and a capsule spans the box: one glass from 100 to 252,
      // as high as either, with no gap between.
      expect(one.left, closeTo(100, 1.5));
      expect(one.right, closeTo(252, 1.5));
      expect(one.height, closeTo(alone, 1));
      expect(runAt(s, 176), (runAt(s, 110).$1, runAt(s, 110).$2));

      // Capsules span the box.
      await t.pumpWidget(page(union: 'u', size: const Size(100, 44), gap: 60));
      final wide = glassIn(await see(t));
      expect(wide.left, closeTo(100, 2));
      expect(wide.right, closeTo(360, 2));
      expect(wide.height, closeTo(44, 2));
    },
  );

  testWidgets(
    'alone in its union, or outside a group, glass is drawn as without one',
    (t) async {
      await ready(t);
      await t.pumpWidget(page());
      final plain = await see(t);
      for (final (what, w) in [
        ('one piece in a union', page(union: 'u', same: false)),
        ('two unions of one', page(union: 'u', secondUnion: 'v', same: false)),
        ('outside a group', page(union: 'u', group: false)),
      ]) {
        await t.pumpWidget(w);
        final s = await see(t);
        expect(s.changed(plain), Rect.zero, reason: what);
        expect(t.takeException(), isNull, reason: what);
      }
    },
  );

  testWidgets(
    'joining, the other\'s glass goes at once and the one glass springs over to the middle, swelling, as Apple\'s does',
    (t) async {
      await ready(t);
      await t.pumpWidget(page());
      final rest = glassIn(await see(t)).height;
      await t.pumpWidget(page(union: 'u'));
      final f = await film(t, 50);
      // At once there is no glass at the second's own place beyond the first's reach.
      expect(glassIn(f[0], from: 200).isEmpty, isTrue);
      for (final MapEntry(key: ms, value: (middle, taller)) in joins.entries) {
        final g = glassIn(f[frame(ms)]);
        expect(
          g.center.dx - 132,
          closeTo(middle, 3),
          reason: 'middle at $ms ms',
        );
        expect(
          g.height - rest,
          closeTo(taller, 2.5),
          reason: 'height at $ms ms',
        );
      }
    },
  );

  testWidgets(
    'parting, the one glass springs back and the other\'s grows again where it is, from a fifth',
    (t) async {
      await ready(t);
      await t.pumpWidget(page(union: 'u'));
      final rest = glassIn(await see(t)).height;
      await t.pumpWidget(page());
      final f = await film(t, 50);
      // Apple's (morph_U, scene 307): the second's glass lies under the capsule as it springs back, and stands apart at its own place by
      // 200 ms, 1.07 of its size, 1.1 at 250 ms.
      final (gl, gr) = runAt(f[frame(250)], 220);
      final (rl, rr) = runAt(f.last, 220);
      expect((gl + gr) / 2, closeTo(220, 2));
      expect((gr - gl) / (rr - rl), inInclusiveRange(1.04, 1.14));
      // The one glass goes back a little past the first's place (Apple's 1.7 points, 317 to 400 ms), dips to 0.91 of its height (59 of 65
      // points at 400 ms), and rests where it was.
      final past = [
        for (var ms = 300; ms <= 450; ms += 17) middleAt(f[frame(ms)], 120),
      ].reduce((a, b) => a < b ? a : b);
      expect(132 - past, inInclusiveRange(.5, 3));
      expect(glassIn(f[frame(417)], to: 175).height - rest, closeTo(-6, 2.5));
      expect(middleAt(f.last, 120), closeTo(132, 1));
      expect(middleAt(f.last, 220), closeTo(220, 1));
    },
  );

  testWidgets(
    'with less motion the one glass glides over without a swell, and glass that parts is there at once',
    (t) async {
      await ready(t);
      await t.pumpWidget(page(mode: RawMotionMode.reduced));
      final rest = glassIn(await see(t)).height;
      await t.pumpWidget(page(union: 'u', mode: RawMotionMode.reduced));
      final f = await film(t, 50);
      var last = 132.0;
      for (final s in f) {
        final g = glassIn(s);
        expect(g.height, closeTo(rest, 1));
        expect(g.center.dx, greaterThanOrEqualTo(last - .6));
        expect(g.center.dx, lessThanOrEqualTo(177));
        last = g.center.dx;
      }
      // Apple's is half way after 150 ms.
      expect(glassIn(f[frame(150)]).center.dx - 132, closeTo(.49 * 44, 4));
      await t.pumpWidget(page(mode: RawMotionMode.reduced));
      final apart = glassIn(await see(t), from: 215);
      expect(apart.right, closeTo(253, 1.5));
      expect(apart.height, closeTo(rest, 1));
    },
  );

  const orange = Color(0xFFFF9500);
  bool isOrange(int r, int g, int b) => r - b > 80 && r > 180;
  bool isBlue(int r, int g, int b) => b - r > 80;

  testWidgets(
    'a union has the first one\'s glass, tint and all, as Apple\'s does',
    (t) async {
      await ready(t);
      for (final (first, second, kept, gone) in [
        (blue, orange, isBlue, isOrange),
        (orange, blue, isOrange, isBlue),
      ]) {
        await t.pumpWidget(page(first: first, second: second));
        await see(t);
        await t.pumpWidget(page(union: 'u', first: first, second: second));
        final s = (await film(t, 60)).last, one = boxOf(s, kept);
        expect(boxOf(s, gone), Rect.zero);
        expect(one.center.dx, closeTo(176, 1.5));
      }
    },
  );

  testWidgets(
    'parting, glass turns from the union\'s tint to its own as Apple\'s does',
    (t) async {
      await ready(t);
      await t.pumpWidget(page(union: 'u', second: orange));
      await film(t, 40);
      await t.pumpWidget(page(second: orange));
      final f = await film(t, 30);
      // How far the middle of the second has gone from the blue of the union to its own orange: Apple's is .3 at 83 ms, .6 at 150 and all at 300.
      double share(Seen s) {
        final c = s.colour(const Offset(220, 232)),
            b = [10, 132, 255],
            o = [255, 149, 0];
        var dot = 0.0, len = 0.0;
        for (var k = 0; k < 3; k++) {
          dot += (c[k] - b[k]) * (o[k] - b[k]);
          len += (o[k] - b[k]) * (o[k] - b[k]);
        }
        return dot / len;
      }

      expect(share(f[frame(83)]), inInclusiveRange(.15, .5));
      expect(share(f[frame(150)]), inInclusiveRange(.45, .8));
      expect(share(f[frame(300)]), greaterThan(.88));
    },
  );

  testWidgets(
    'a finger on any of a union is answered by the one glass, as by glass of its size',
    (t) async {
      await ready(t);
      await t.pumpWidget(page(union: 'u', touch: true));
      final rest = glassIn((await film(t, 40)).last);
      for (final at in const [Offset(132, 232), Offset(220, 232)]) {
        final finger = await t.startGesture(at);
        final held = glassIn((await film(t, 30)).last);
        // Apple's grows from 65 to 72 points; a single circle of 64 grows to 80.
        expect(
          held.height / rest.height,
          inInclusiveRange(1.04, 1.13),
          reason: 'held at $at',
        );
        expect(held.center.dx, closeTo(176, 2), reason: 'held at $at');
        expect(held.left, lessThan(100), reason: 'held at $at');
        expect(held.right, greaterThan(252), reason: 'held at $at');
        await finger.up();
        await film(t, 40);
      }
    },
  );

  testWidgets('without motion it is one at once', (t) async {
    await ready(t);
    await t.pumpWidget(page(mode: RawMotionMode.off));
    final rest = glassIn(await see(t)).height;
    await t.pumpWidget(page(union: 'u', mode: RawMotionMode.off));
    final s = await see(t), g = glassIn(s);
    expect(g.left, closeTo(100, 1.5));
    expect(g.right, closeTo(252, 1.5));
    expect(runAt(s, 176), runAt(s, 110));
    expect(g.height, closeTo(rest, 1));
  });

  testWidgets('what lies on each stays where it is', (t) async {
    await ready(t);
    await t.pumpWidget(page(marks: true));
    final apart = marksIn(await see(t));
    await t.pumpWidget(page(marks: true, union: 'u'));
    for (final s in await film(t, 40)) {
      expect(marksIn(s), apart);
    }
  });

  testWidgets(
    'three round buttons of one union lie on one glass that covers all three',
    (t) async {
      await ready(t);
      Widget button(String name) => GlassButton.round(
        union: 'format',
        tint: blue,
        semanticLabel: name,
        onPressed: () {},
        icon: const SizedBox.square(dimension: 20),
      );
      await t.pumpWidget(
        stage(
          GlassGroup(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                button('Bold'),
                const SizedBox(width: 28),
                button('Italic'),
                const SizedBox(width: 28),
                button('Underline'),
              ],
            ),
          ),
        ),
      );
      final s = (await film(t, 60)).last, one = glassIn(s);
      final boxes = [
        for (final n in ['Bold', 'Italic', 'Underline'])
          t.getRect(find.bySemanticsLabel(n)),
      ];
      // One capsule, as high as a button, from the first one's start to the last one's end, with glass under each.
      expect(one.left, closeTo(boxes.first.left, 1.5));
      expect(one.right, closeTo(boxes.last.right, 1.5));
      expect(one.height, inInclusiveRange(44, 47));
      // Along the middle of the glass it is blue without a break from the first button's start to the last one's end.
      final y = one.center.dy.round(), px = s.rgba;
      bool on(int x) {
        final i = (y * s.width + x) * 4;
        return px[i + 2] - px[i] > 80;
      }

      for (
        var x = boxes.first.left.round() + 2;
        x < boxes.last.right.round() - 2;
        x++
      ) {
        expect(on(x), isTrue, reason: 'at $x');
      }
    },
  );

  testWidgets('buttons of one union keep their own touch, focus and names', (
    t,
  ) async {
    await ready(t);
    final pressed = <String>[];
    final semantics = t.ensureSemantics();
    await t.pumpWidget(
      stage(
        GlassGroup(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassButton.round(
                union: 'u',
                semanticLabel: 'Share',
                onPressed: () => pressed.add('Share'),
                icon: const SizedBox.square(dimension: 20),
              ),
              const SizedBox(width: 24),
              GlassButton.round(
                union: 'u',
                semanticLabel: 'More',
                onPressed: () => pressed.add('More'),
                icon: const SizedBox.square(dimension: 20),
              ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('More'));
    await t.tap(find.bySemanticsLabel('Share'));
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(pressed, ['More', 'Share', 'More']);
    for (final name in ['Share', 'More']) {
      final heard = t
          .getSemantics(find.bySemanticsLabel(name))
          .getSemanticsData();
      expect(heard.flagsCollection.isButton, isTrue);
      expect(heard.rect.size, const Size.square(44));
    }
    semantics.dispose();
  });
}
