import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const white = Color(0xFFFFFFFF);
const black = Color(0xFF000000);
const navy = Color(0xFF1F3A68);
const gold = Color(0xFFC9A227);
const cream = Color(0xFFFFF4EC);
const nightPage = Color(0xFF121212);
const nightPanel = Color(0xFF1E1E1E);
const darkInk = Color(0xFF111111);

double worst(Color c, List<Color> on) => on
    .map((g) => RawPalette.contrastRatio(c, g))
    .reduce((a, b) => a < b ? a : b);

// The hue distance, in degrees, between two colours' HCT hues.
double hueApart(Color a, Color b) {
  final d = (RawHct.fromColor(a).hue - RawHct.fromColor(b).hue).abs() % 360;
  return d > 180 ? 360 - d : d;
}

double toneOf(Color c) => RawHct.fromColor(c).tone;

// [c]'s hue and chroma at [tone], as readableTone walks them.
Color atTone(Color c, double tone) {
  final h = RawHct.fromColor(c);
  return RawHct.fromColor(c).withTone(tone).withChroma(h.chroma).toColor();
}

void main() {
  group('RawPalette.contrastRatio', () {
    test('runs from 1 to 21, either way round', () {
      expect(RawPalette.contrastRatio(black, white), closeTo(21, 1e-9));
      expect(RawPalette.contrastRatio(white, black), closeTo(21, 1e-9));
      expect(RawPalette.contrastRatio(navy, navy), closeTo(1, 1e-9));
      expect(
        RawPalette.contrastRatio(navy, cream),
        RawPalette.contrastRatio(cream, navy),
      );
    });

    test('reads a translucent foreground laid over the ground', () {
      const half = Color(0x80000000);
      final seen = Color.alphaBlend(half, white);
      expect(
        RawPalette.contrastRatio(half, white),
        RawPalette.contrastRatio(seen, white),
      );
      expect(RawPalette.contrastRatio(half, white), lessThan(5));
    });

    test('reads the ground as opaque', () {
      expect(
        RawPalette.contrastRatio(black, const Color(0x00FFFFFF)),
        closeTo(21, 1e-9),
      );
    });
  });

  group('RawPalette.readableTone', () {
    test('gives the colour itself when it reads on every ground', () {
      expect(
        RawPalette.readableTone(navy, on: const [white, cream], ratio: 4.5),
        navy,
      );
      expect(RawPalette.readableTone(navy, on: const [], ratio: 4.5), navy);
    });

    test('lightens a navy for a night page and panel, its hue kept', () {
      const on = [nightPage, nightPanel];
      final c = RawPalette.readableTone(navy, on: on, ratio: 4.5);
      expect(worst(c, on), greaterThanOrEqualTo(4.5));
      expect(toneOf(c), greaterThan(toneOf(navy)));
      expect(hueApart(c, navy), lessThan(2));
      // The nearest tone that reads: half a tone back toward the navy does not.
      expect(worst(atTone(navy, toneOf(c) - 0.5), on), lessThan(4.5));
    });

    test('darkens a gold for words on a white page, its hue kept', () {
      const on = [white];
      final c = RawPalette.readableTone(gold, on: on, ratio: 4.5);
      expect(worst(c, on), greaterThanOrEqualTo(4.5));
      expect(toneOf(c), lessThan(toneOf(gold)));
      expect(hueApart(c, gold), lessThan(2));
      expect(worst(atTone(gold, toneOf(c) + 0.5), on), lessThan(4.5));
    });

    test('reads on every ground given, the worst one included', () {
      const on = [white, Color(0xFFE8E8E8), Color(0xFFD0D0D0)];
      final c = RawPalette.readableTone(gold, on: on, ratio: 4.5);
      expect(worst(c, on), greaterThanOrEqualTo(4.5));
      expect(
        RawPalette.contrastRatio(c, const Color(0xFFD0D0D0)),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('walks whichever way is nearer', () {
      const ground = Color(0xFF777777);
      final g = toneOf(ground);
      final above = atTone(navy, g + 8);
      final below = atTone(navy, g - 8);
      final up = RawPalette.readableTone(above, on: const [ground], ratio: 3);
      final down = RawPalette.readableTone(below, on: const [ground], ratio: 3);
      expect(toneOf(up), greaterThan(toneOf(above)));
      expect(toneOf(down), lessThan(toneOf(below)));
    });

    test('takes the ratio it is given', () {
      const on = [white];
      final aa = RawPalette.readableTone(gold, on: on, ratio: 4.5);
      final aaa = RawPalette.readableTone(gold, on: on, ratio: 7);
      expect(worst(aaa, on), greaterThanOrEqualTo(7));
      expect(toneOf(aaa), lessThan(toneOf(aa)));
    });

    test('when no tone reads on all, the one that reads best on the worst', () {
      const on = [white, black];
      final c = RawPalette.readableTone(navy, on: on, ratio: 7);
      // A mid tone reads about 4.58:1 on both; none reaches 7:1 on both.
      expect(worst(c, on), greaterThan(4.5));
      expect(worst(c, on), lessThan(7));
    });

    test('keeps the alpha, reading the colour laid over each ground', () {
      const glass = Color(0x99C9A227);
      const on = [white];
      final c = RawPalette.readableTone(glass, on: on, ratio: 4.5);
      expect(c.a, closeTo(glass.a, 1e-9));
      expect(worst(c, on), greaterThanOrEqualTo(4.5));
    });
  });

  group('RawPalette.accentFill', () {
    test('scheme, by day: light words, the fill darkened to carry them', () {
      final f = RawPalette.accentFill(
        gold,
        brightness: Brightness.light,
        ratio: 4.5,
      );
      expect(f.foreground, white);
      expect(toneOf(f.fill), lessThan(toneOf(gold)));
      expect(hueApart(f.fill, gold), lessThan(2));
      expect(
        RawPalette.contrastRatio(f.foreground, f.fill),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('scheme, by night: dark words, the fill lightened to carry them', () {
      final f = RawPalette.accentFill(
        navy,
        brightness: Brightness.dark,
        ratio: 4.5,
      );
      expect(f.foreground, darkInk);
      expect(toneOf(f.fill), greaterThan(toneOf(navy)));
      expect(
        RawPalette.contrastRatio(f.foreground, f.fill),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('scheme keeps a fill its ink already reads on', () {
      final f = RawPalette.accentFill(
        navy,
        brightness: Brightness.light,
        ratio: 4.5,
      );
      expect(f, const RawAccentFill(fill: navy, foreground: white));
    });

    test('named keeps the gold by day, with the dark ink', () {
      final f = RawPalette.accentFill(
        gold,
        brightness: Brightness.light,
        rule: RawAccentRule.named,
        ratio: 4.5,
      );
      expect(f, const RawAccentFill(fill: gold, foreground: darkInk));
    });

    test('named keeps the navy by night, with the light ink', () {
      final f = RawPalette.accentFill(
        navy,
        brightness: Brightness.dark,
        rule: RawAccentRule.named,
        ratio: 4.5,
      );
      expect(f, const RawAccentFill(fill: navy, foreground: white));
    });

    test("named prefers the brightness's own ink when both read", () {
      const pale = Color(0xFFF4A7B9);
      final night = RawPalette.accentFill(
        pale,
        brightness: Brightness.dark,
        rule: RawAccentRule.named,
        darkForeground: black,
        ratio: 1.5,
      );
      expect(night.foreground, black);
      final day = RawPalette.accentFill(
        pale,
        brightness: Brightness.light,
        rule: RawAccentRule.named,
        darkForeground: black,
        ratio: 1.5,
      );
      expect(day.foreground, white);
      expect(day.fill, pale);
    });

    test('named moves a fill neither ink reads on, as little as it must', () {
      const mid = Color(0xFF787878);
      expect(RawPalette.contrastRatio(white, mid), lessThan(4.5));
      expect(RawPalette.contrastRatio(darkInk, mid), lessThan(4.5));
      final f = RawPalette.accentFill(
        mid,
        brightness: Brightness.light,
        rule: RawAccentRule.named,
        ratio: 4.5,
      );
      expect(
        RawPalette.contrastRatio(f.foreground, f.fill),
        greaterThanOrEqualTo(4.5),
      );
      final forWhite = RawPalette.readableTone(
        mid,
        on: const [white],
        ratio: 4.5,
      );
      final forDark = RawPalette.readableTone(
        mid,
        on: const [darkInk],
        ratio: 4.5,
      );
      final moved = (toneOf(f.fill) - toneOf(mid)).abs();
      expect(
        moved,
        closeTo(
          [
            (toneOf(forWhite) - toneOf(mid)).abs(),
            (toneOf(forDark) - toneOf(mid)).abs(),
          ].reduce((a, b) => a < b ? a : b),
          1e-9,
        ),
      );
    });

    test('reads the accent as opaque', () {
      final f = RawPalette.accentFill(
        const Color(0x40C9A227),
        brightness: Brightness.light,
        rule: RawAccentRule.named,
        ratio: 4.5,
      );
      expect(f.fill.a, 1);
    });
  });

  group('RawNeutralTones', () {
    test("keeps the neutral's hue and chroma at the light end", () {
      final tones = RawNeutralTones.of(cream);
      final own = RawHct.fromColor(cream);
      expect(tones.ownTone, closeTo(own.tone, 1e-9));
      expect(tones.chroma, closeTo(own.chroma, 1e-9));
      final day = RawHct.fromColor(tones.tone(own.tone));
      expect(day.chroma, closeTo(own.chroma, 0.6));
      expect(hueApart(tones.tone(80), cream), lessThan(3));
    });

    test('holds the dark end to darkChroma, so a cream is never brown', () {
      const sand = Color(0xFFE9D3A6);
      final tones = RawNeutralTones.of(sand);
      expect(RawHct.fromColor(sand).chroma, greaterThan(12));
      for (final t in [4.0, 10.0, 20.0, 40.0]) {
        expect(RawHct.fromColor(tones.tone(t)).chroma, lessThanOrEqualTo(6.6));
      }
      expect(
        RawHct.fromColor(RawNeutralTones.of(sand, darkChroma: 2).tone(10))
            .chroma,
        lessThanOrEqualTo(2.6),
      );
      final mid = RawHct.fromColor(tones.tone(50)).chroma;
      expect(mid, greaterThan(6.6));
      expect(mid, lessThan(RawHct.fromColor(sand).chroma));
    });

    test('a grey neutral gives greys, and the ends are black and white', () {
      final tones = RawNeutralTones.of(white);
      final grey = tones.tone(30);
      expect(grey.r, grey.g);
      expect(grey.g, grey.b);
      expect(RawHct.fromColor(grey).tone, closeTo(30, 0.5));
      final fromBlack = RawNeutralTones.of(black).tone(60);
      expect([fromBlack.r, fromBlack.g], [fromBlack.b, fromBlack.b]);
      expect(tones.tone(120), white);
      expect(tones.tone(-5), black);
    });

    test('a near-white cream is a tint, not a grey: its night stays warm', () {
      // Its chroma (2.65) is under white's own in HCT (2.9, leaning blue),
      // but its hue is the far side of grey.
      const cream = Color(0xFFFFFBF5);
      final night = RawNeutralTones.of(cream).tone(10);
      expect({night.r, night.g, night.b}, hasLength(greaterThan(1)));
      final hue = RawHct.fromColor(night).hue;
      final own = RawHct.fromColor(cream).hue;
      expect((hue - own).abs(), lessThan(20));
      // A grey off by a level stays a grey.
      final off = RawNeutralTones.of(const Color(0xFFFAFAFA)).tone(10);
      expect({off.r, off.g, off.b}, hasLength(1));
    });
  });

  group('RawHct', () {
    test('round-trips an sRGB colour, its alpha left out', () {
      expect(RawHct.fromColor(navy).toColor(), navy);
      expect(RawHct.fromColor(const Color(0x801F3A68)).toColor(), navy);
    });

    test('withTone keeps the hue; withChroma the hue and tone', () {
      final h = RawHct.fromColor(const Color(0xFF2E7D32));
      final lighter = h.withTone(80);
      expect(lighter.tone, closeTo(80, 0.5));
      expect((lighter.hue - h.hue).abs(), lessThan(2));
      final duller = h.withChroma(10);
      expect(duller.chroma, closeTo(10, 0.5));
      expect(duller.tone, closeTo(h.tone, 0.5));
    });

    test('two of the same colour are equal', () {
      expect(RawHct.fromColor(navy), RawHct.fromColor(navy));
      expect(RawHct.fromColor(navy).hashCode, RawHct.fromColor(navy).hashCode);
      expect(RawHct.fromColor(navy) == RawHct.fromColor(gold), isFalse);
    });
  });

  test('a ratio under 1 or a chroma under 0 is a mistake', () {
    expect(
      () => RawPalette.readableTone(navy, on: const [white], ratio: 0.5),
      throwsAssertionError,
    );
    expect(
      () => RawPalette.accentFill(
        navy,
        brightness: Brightness.light,
        rule: RawAccentRule.named,
        ratio: 0.5,
      ),
      throwsAssertionError,
    );
    expect(
      () => RawNeutralTones.of(cream, darkChroma: -1),
      throwsAssertionError,
    );
    expect(
      () => RawPalette.accentFill(
        navy,
        brightness: Brightness.light,
        lightForeground: const Color(0xB3FFFFFF),
        ratio: 4.5,
      ),
      throwsAssertionError,
    );
  });

  group('lerpForeground', () {
    List<double> read(Color a, Color b, Color onA, Color onB, {Color? page}) =>
        [
          for (var i = 0; i <= 50; i++)
            RawPalette.contrastRatio(
              RawPalette.lerpForeground(
                a,
                b,
                i / 50,
                onA: onA,
                onB: onB,
                page: page,
              ),
              Color.alphaBlend(
                Color.lerp(onA, onB, i / 50)!,
                page ?? const Color(0xFFFFFFFF),
              ),
            ),
        ];

    test('words that pass their background can be read all the way', () {
      for (final (a, b, onA, onB) in const [
        (black, white, white, black),
        (white, black, black, white),
        (darkInk, white, cream, navy),
        (cream, darkInk, nightPanel, gold),
      ]) {
        final least = read(a, b, onA, onB).reduce((x, y) => x < y ? x : y);
        expect(least, greaterThan(4), reason: '$a on $onA to $b on $onB');
        // Fading with it, they are gone half way.
        expect(
          [
            for (var i = 0; i <= 50; i++)
              RawPalette.contrastRatio(
                Color.lerp(a, b, i / 50)!,
                Color.lerp(onA, onB, i / 50)!,
              ),
          ].reduce((x, y) => x < y ? x : y),
          lessThan(1.5),
        );
      }
    });

    test('they change once, and are what they should be at both ends', () {
      Color at(double t) =>
          RawPalette.lerpForeground(black, white, t, onA: white, onB: black);
      expect(at(0), black);
      expect(at(1), white);
      expect(at(-0.1), black);
      expect(at(1.1), white);
      final all = [for (var i = 0; i <= 100; i++) at(i / 100)];
      expect(all.toSet(), {black, white});
      expect(all.lastIndexOf(black), all.indexOf(white) - 1);
    });

    test('words that stay darker, or lighter, than it fade', () {
      const grey = Color(0xFF666666);
      expect(
        RawPalette.lerpForeground(grey, black, 0.5, onA: white, onB: cream),
        Color.lerp(grey, black, 0.5),
      );
    });

    test('a background that comes out of nothing is read on its page', () {
      const none = Color(0x00000000);
      expect(
        read(
          black,
          white,
          none,
          black,
          page: white,
        ).reduce((x, y) => x < y ? x : y),
        greaterThan(4),
      );
    });
  });

  group('the colours of the series in a chart', () {
    const page = Color(0xFFFFFFFF), night = Color(0xFF121212);
    const accent = Color(0xFF2F6BD8), blue = Color(0xFF3A74DC);
    const green = Color(0xFF1C8A4B), red = Color(0xFFC2372E);

    List<Color> all(List<Color> colors, int count, {Color on = page}) => [
      for (var i = 0; i < count; i++)
        RawPalette.seriesColor(colors, i, on: [on], ratio: 3),
    ];
    double apart(Color a, Color b) =>
        (RawHct.fromColor(a).tone - RawHct.fromColor(b).tone).abs();

    test('stay what they are where they differ', () {
      expect(all(const [accent, green, red], 3), [accent, green, red]);
    });

    test('one that is like the accent is lighter or darker', () {
      final colors = all(const [accent, blue, green], 3);
      expect(colors.first, accent);
      expect(apart(colors[1], accent), greaterThan(8));
      expect(
        RawHct.fromColor(colors[1]).hue,
        closeTo(RawHct.fromColor(blue).hue, 6),
      );
      expect(colors.last, green);
    });

    test('there are more series than colours', () {
      final colors = all(const [accent, green, red], 9);
      expect(colors.toSet(), hasLength(9));
      expect(apart(colors[3], colors[0]), greaterThan(8));
    });

    for (final (name, ground) in [('light', page), ('dark', night)]) {
      test('five of one colour can be seen on a $name page', () {
        final ink = ground == page ? accent : const Color(0xFF7FA8F0);
        final colors = all([ink], 5, on: ground);
        for (final (i, a) in colors.indexed) {
          expect(
            RawPalette.contrastRatio(a, ground),
            greaterThanOrEqualTo(3),
            reason: 'series $i',
          );
          for (final b in colors.skip(i + 1)) {
            expect(apart(a, b), greaterThan(8));
          }
        }
      });
    }

    test('a series keeps its colour when others are added', () {
      expect(
        all(const [accent, blue, green], 8).take(3),
        all(const [accent, blue, green], 3),
      );
    });

    test('a colour that is hard to see is not harder to see after', () {
      const pale = Color(0xFFBFD3F5);
      final colors = all(const [pale, pale], 2);
      expect(
        RawPalette.contrastRatio(colors.last, page),
        greaterThanOrEqualTo(RawPalette.contrastRatio(pale, page)),
      );
    });
  });
}
