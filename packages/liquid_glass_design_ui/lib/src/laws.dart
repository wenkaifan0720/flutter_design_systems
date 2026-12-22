import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show internal;

import 'motion.dart';

/// How much of the page a glass lets through.
enum GlassKind {
  /// Scatters the page widely and keeps its own tone, so text on it stays readable over anything.
  regular,

  /// Almost see-through: for glass over photos and video, with large or bold content on it.
  clear,

  /// Regular glass for a sheet, which lies over a page that has been made darker: it is a little closer to that page.
  @internal
  sheet,
}

// Every constant is fitted to how Apple's glass looks on screen.
/// The measured behaviour of the glass, as functions of its size. Lengths are in points.
class GlassLaws {
  /// Works out the numbers for one glass.
  ///
  /// In a group all glass takes its tone, its scatter and its shadow from the [thickest] piece and its lens from the [thinnest]:
  /// the short sides of those.
  GlassLaws({
    required this.size,
    required this.radius,
    required this.kind,
    required this.dark,
    this.dense = false,
    this.contrast = false,
    this.column = false,
    required bool rounded,
    double? foot,
    this.tail,
    this.tint,
    double? thickest,
    double? thinnest,
  }) {
    this.foot = switch (tail) {
      null => foot ?? radius,
      (final tip, final way) => math.min(
        radius,
        math.max(
              (way.dx == 0
                      ? size.width / 2 - tip.dx.abs()
                      : size.height / 2 - tip.dy.abs()) -
                  15,
              0,
            ) /
            1.528,
      ),
    };
    // The tail counts for the tone.
    final whole = switch (tail) {
      null => size,
      (_, final way) => ui.Size(
        size.width + way.dx.abs() * tailed,
        size.height + way.dy.abs() * tailed,
      ),
    };
    final s = this.thickest = thickest ?? size.shortestSide,
        edge = this.thinnest = thinnest ?? size.shortestSide,
        clear = kind == GlassKind.clear;
    final beyond = math.max(s - 64, 0.0),
        more = math.max((thickest ?? whole.shortestSide) - 64, 0.0);
    depth = math.min((clear ? .65 : .49) * edge, 60);
    width = math.min((clear ? .36 : .25) * edge, 20);
    // Larger regular rectangles lean the pull towards their middle.
    final roundness = (radius / (s / 2)).clamp(0.0, 1.0);
    lean =
        clear ||
            thickest != null ||
            rounded && roundness >= .999 && size.width == size.height
        ? 0
        : .5 *
              (1 - .5 * ((roundness - .5) / .5).clamp(0, 1)) *
              (beyond / 8).clamp(0, 1);
    thick = clear ? 0 : (beyond / 96).clamp(0, 1);
    grown = switch (kind) {
      GlassKind.clear => 0,
      GlassKind.sheet when contrast && !dense => dark ? 1 : 0,
      _ when contrast && !dense && dark =>
        math.pow((more / 96).clamp(0, 1), 1.25).toDouble(),
      _ => (more / (dark ? 40.2 : 96)).clamp(0, 1),
    };
    detailBlur = math.sqrt(
      .283 * .283 + (dense ? 0 : 5.667 * 5.667 * thick * thick),
    );
  }

  /// Everything its drawing depends on: two laws with equal keys draw the same.
  List<Object?> get key => [
    size,
    radius,
    foot,
    tail,
    thickest,
    thinnest,
    kind,
    dark,
    dense,
    contrast,
    column,
    tint,
    depth,
    width,
    lean,
    thick,
    grown,
    detailBlur,
  ];

  /// The glass's size.
  final ui.Size size;

  /// Its corner radius, and that of its two lower corners.
  final double radius;

  /// See [radius]: that of the two lower corners, or of the two beside the tail, which leave room for it.
  late final double foot;

  /// Where the tip of its tail is, from its middle, and which way it points; null for none.
  final (ui.Offset, ui.Offset)? tail;

  /// How far a tail comes out of its side.
  static const tailed = 12.7;

  /// The short sides that tone and lens go by.
  late final double thickest, thinnest;

  /// Regular or clear.
  final GlassKind kind;

  /// Whether it sits in a dark interface. Clear glass looks the same in both.
  final bool dark;

  /// Whether only a hint of the page's colours gets through: for people who reduce transparency.
  final bool dense;

  /// Whether its tone stands out from what is on it: for people who increase contrast.
  final bool contrast;

  /// Whether it is a column's glass, along a side of the screen (see ColumnGlass): plain, it takes a column's own tone.
  final bool column;

  /// The colour it is dyed in, or null for none. Its opacity is the strength of the dye.
  final ui.Color? tint;

  /// How far the rim moves the page, and over what width.
  late final double depth, width;

  /// How far the pull leans to the middle, 0 to 1.
  late final double lean;

  /// 0 up to 64 points, 1 from 160: regular glass scatters more and casts more shadow as it grows.
  late final double thick;

  /// The same for its tone, which is sooner done in the dark.
  late final double grown;

  /// The blur of the detail under regular glass.
  late final double detailBlur;

  // Brightness to the powers 0 to 3, colour to 0 to 2, brightness to 4.
  static const _clear = [.125, .9548, .001, .0, 1.0628, -.011, .01, .0];
  static const _small = [
    [0.5209, 0.4932, -0.001, -0.0283, 0.9621, -0.0471, 0.0043, 0.0084],
    [0.125, 0.9936, -0.3673, -0.0546, 1.3, -0.3618, -0.0676, 0.0284],
  ];
  static const _large = [
    [0.5337, 0.5453, -0.0134, -0.0439, 0.9729, -0.0423, 0.1236, -0.0246],
    [0.1244, 0.8809, -0.1928, -0.599, 1.2589, -0.4582, -0.2504, 0.2621],
  ];
  // A column's, light and dark (Apple's sidebar over six greys and three colours, iPad, iPadOS 27.2). Dark, it is 26 + .385 of the
  // page's grey, and it lifts colours: within half a level of every shot. Light, within half a level of the greys and 1.6 of blue; red
  // comes out 10 levels redder. Both lie under a cool tint of their own, 5 levels of green and 9 of blue.
  static const _column = [
    [0.509, 0.5039, -0.1166, 0.0337, 0.9961, -0.3166, 0.5002, -0.0368],
    [0.1037, 0.3862, -0.0427, 0.0822, 1.0058, -0.66, 0.2545, -0.0423],
  ];

  // What large dark glass takes off dim pages, above 120 points.
  static const _deep = [0, -1, 2, -1, -1, 2, -1, 0];

  // What a sheet adds to large glass.
  static const _sheet = [
    [-.0109, -.06006, .02584, .03305, -.02, .0, .0, .0],
    [.0, .18817, -.61753, .57436, .045, .0, .0, .0],
  ];

  // The same for people who increase contrast, reduce transparency, or both: small and large, light and dark.
  static const _clearBold = [
    .0666,
    .3061,
    .0604,
    -.069,
    .5211,
    .0013,
    -.0003,
    .0249,
  ];
  static const _clearDense = [
    [.3452, -.1074, .0443, -.0558, .6752, .0023, -.0099, .0242],
    [.0939, -.0941, -.0221, .0573, .5218, .0202, -.0157, -.0376],
  ];
  static const _bold = [
    [.7249, .286, -.0029, -.0198, .4385, -.0171, .0003, .011],
    [.1082, .1069, .0149, -.0959, .4811, -.1435, -.0128, .0458],
  ];
  static const _boldLarge = [
    [.7491, .305, -.0338, -.0264, .5423, .1401, .1249, .0059],
    [.1179, .2351, -.0753, -.0092, .7397, -.2521, .0458, .0258],
  ];
  static const _dense = [
    [.98, .0224, .0311, -.0762, .1789, -.0239, .0234, .0546],
    [.0782, .0063, -.0161, .0128, .2811, -.0904, .0169, -.0027],
  ];
  static const _denseLarge = [
    [.98, .0224, .0311, -.0762, .1789, -.0239, .0234, .0546],
    [.0781, .0095, -.0345, .0431, .2807, -.1392, -.0049, -.0176],
  ];
  static const _both = [
    [.8981, .1264, -.0615, .0507, .1602, -.0173, .0096, -.0142],
    [.109, .0992, .0402, -.1277, .4812, -.1409, -.0079, .0594],
  ];
  static const _bothLarge = [
    [.8981, .126, -.0598, .0482, .1601, -.017, .0092, -.0132],
    [.1086, .1135, -.0595, -.026, .4776, -.2069, -.0636, .0133],
  ];

  /// The glass's tone, as `glass.frag` takes it.
  List<double> get tone {
    final i = dark ? 1 : 0;
    if (kind == GlassKind.clear) {
      return contrast ? _clearBold : (dense ? _clearDense[i] : _clear);
    }
    if (column && !dense && !contrast) return _column[i];
    if (dense || contrast) {
      // On a sheet, dark glass of more contrast is as calm as dense glass.
      final (small, large) = !contrast
          ? (_dense, _denseLarge)
          : dense || dark && kind == GlassKind.sheet
          ? (_both, _bothLarge)
          : (_bold, _boldLarge);
      return [
        for (var k = 0; k < 8; k++)
          small[i][k] + (large[i][k] - small[i][k]) * grown,
      ];
    }
    final deep = dark ? .0473 * ((thickest - 120) / 30).clamp(0, 1) : 0;
    return [
      for (var k = 0; k < 8; k++)
        _small[i][k] +
            (_large[i][k] - _small[i][k]) * grown +
            deep * _deep[k] +
            (kind == GlassKind.sheet ? _sheet[i][k] : 0),
    ];
  }

  /// Line and glow: strength, more with the source's brightness, with the glass's, width. Then three falls and the width of the
  /// colour; colour from the source and the glass, near and in the glow; headroom; the hairline (see `glass.frag`).
  ///
  /// Dyed glass lights up like dark glass in either interface.
  List<double> get rim {
    final own = _rim(dark),
        dye = kind != GlassKind.clear && !dark ? tint?.a ?? 0 : 0;
    if (dye == 0) return own;
    final other = _rim(true);
    return [
      for (var k = 0; k < own.length; k++)
        k < 16 ? own[k] + (other[k] - own[k]) * dye : own[k],
    ];
  }

  // Dense glass and glass of more contrast light up from within: nothing of it comes from the page.
  List<double> _rim(bool dark) => switch ((kind, dark)) {
    (GlassKind.clear, _) when contrast => const [
      .1469,
      0,
      .2021,
      1.18549,
      .0609,
      0,
      .0771,
      1.9914,
      .60959,
      1.11233,
      .60959,
      1.18549,
      0,
      .2492,
      0,
      .1004,
      5,
      0,
    ],
    (GlassKind.clear, _) when dense => const [
      .2697,
      0,
      .3668,
      1.18549,
      .1093,
      0,
      .1384,
      1.9914,
      .60959,
      1.11233,
      .60959,
      1.18549,
      0,
      .4508,
      0,
      .1838,
      5,
      0,
    ],
    (_, false) when dense && contrast => const [
      .1165,
      0,
      0,
      1.1515,
      .0231,
      0,
      0,
      2.61007,
      .6035,
      .8427,
      .3617,
      1.0779,
      0,
      .5212,
      0,
      .033,
      50,
      .35,
    ],
    (_, false) when dense => const [
      .1262,
      0,
      0,
      1.1515,
      .0101,
      0,
      0,
      2.61007,
      .6035,
      .8427,
      .3617,
      1.0779,
      0,
      .6155,
      0,
      -.0773,
      50,
      .35,
    ],
    (_, false) when contrast => const [
      .196,
      0,
      -.1202,
      1.1515,
      .0829,
      0,
      -.0324,
      2.61007,
      .6035,
      .8427,
      .3617,
      1.0779,
      0,
      .2693,
      0,
      .0738,
      50,
      .35,
    ],
    (_, true) when dense && contrast => const [
      .2121,
      0,
      -.1383,
      1.17013,
      .0671,
      0,
      -.0288,
      2.3156,
      .5783,
      .9481,
      .484,
      1.07217,
      0,
      .2584,
      0,
      .0824,
      50,
      0,
    ],
    (_, true) when dense => const [
      .2355,
      0,
      -.4321,
      1.17013,
      .0556,
      0,
      .1274,
      2.3156,
      .5783,
      .9481,
      .484,
      1.07217,
      0,
      .2512,
      0,
      .0841,
      50,
      0,
    ],
    (_, true) when contrast => const [
      .197,
      0,
      -.0601,
      1.17013,
      .0879,
      0,
      -.133,
      2.3156,
      .5783,
      .9481,
      .484,
      1.07217,
      0,
      .2696,
      0,
      .0822,
      50,
      0,
    ],
    (GlassKind.clear, _) => const [
      0.31034,
      0.34279,
      0,
      1.18549,
      0.12773,
      0.14109,
      0,
      1.9914,
      0.60959,
      1.11233,
      0.60959,
      1.18549,
      0.46777,
      0,
      0.19253,
      0,
      4.2953,
      0,
    ],
    (_, false) => const [
      0.5027,
      0.2798,
      -0.71037,
      1.1515,
      0.0623,
      -0.01424,
      -0.0143,
      2.61007,
      0.6035,
      0.8427,
      0.3617,
      1.0779,
      0.6125,
      -0.44,
      0.0561,
      0.0213,
      50,
      0.35,
    ],
    (_, true) => const [
      0.2213,
      0.0796,
      -0.26917,
      1.17013,
      0.059,
      -0.01948,
      0.01841,
      2.3156,
      0.5783,
      0.9481,
      0.484,
      1.07217,
      0.642,
      -0.3847,
      -0.0024,
      0.0956,
      50,
      0,
    ],
  };

  /// The tint as `glass.frag` takes it: two colours and, for each, one more number.
  ///
  /// Dyed glass keeps the tint's hue. Over black it is darker and more saturated, over white it is the tint itself; dark glass goes from
  /// about the tint to a little lighter. A tint without any hue shifts with the page instead, so that it keeps some contrast.
  List<double> get dye {
    final tint = this.tint?.withValues(colorSpace: ui.ColorSpace.sRGB);
    if (tint == null || tint.a == 0) return const [0, 0, 0, 0, 0, 0, 0, 0];
    final c = [tint.r, tint.g, tint.b],
        top = c.reduce(math.max),
        low = c.reduce(math.min);
    final l = (top + low) / 2, half = (top - low) / 2;
    if (half < .002) {
      return [
        for (final v in c) 1.1782 * v - .2473,
        .3077,
        .3077,
        .3077,
        .3077,
        tint.a,
      ];
    }
    final saturation = half / math.min(l, 1 - l);
    List<double> at(double light, double spread) => [
      for (final v in c) light + (v - l) / half * saturation * spread,
    ];
    final List<double> a, b;
    if (dark && kind != GlassKind.clear) {
      final low = l * .9769, high = l * 1.1412;
      a = at(low, 1.0138 * (l < .5 ? low : 1 - low));
      b = at(high, .9294 * math.max(math.min(high, 1 - high), 0));
    } else {
      final over = math.max(l - .5, 0.0);
      a = at(
        l * .5304,
        .6681 * math.min(l, .5) + 1.2533 * over - 1.5295 * over * over,
      );
      b = c;
    }
    return [...a, 0, for (var i = 0; i < 3; i++) b[i] - a[i], tint.a];
  }

  /// A [dye] as one colour, for glass without its shaders: the tint, as good as it is.
  ui.Color flat(List<double> dye) {
    final k = dark && kind != GlassKind.clear ? 0 : 1;
    return ui.Color.from(
      alpha: dye[7],
      red: (dye[0] + k * dye[4]).clamp(0, 1),
      green: (dye[1] + k * dye[5]).clamp(0, 1),
      blue: (dye[2] + k * dye[6]).clamp(0, 1),
    );
  }

  /// The fill of glass without its shaders: what comes nearest to its [tone] with less transparency or more contrast, and one that words in
  /// the ink of its brightness can be read on otherwise.
  ui.Color get plain => switch ((kind == GlassKind.clear, dark)) {
    (true, _) when contrast => const ui.Color(0xAD191919),
    (true, false) when dense => const ui.Color(0xFF4C4C4C),
    (true, true) when dense => const ui.Color(0xFF121212),
    (_, false) when contrast => const ui.Color(0xE6FFFFFF),
    (_, true) when contrast => const ui.Color(0xED1E1E1E),
    (_, false) when dense => const ui.Color(0xFAFFFFFF),
    (_, true) when dense => const ui.Color(0xFF141414),
    (_, false) => const ui.Color(0xE6FFFFFF),
    (_, true) => const ui.Color(0xE61E1E1E),
  };

  /// How far outside regular glass its rim light comes from; its colour is the page's there, blurred by [aroundBlur].
  double get out => kind == GlassKind.clear || dense || contrast
      ? 0
      : math.max(12, 0.1833 * thickest);

  /// The blur of the page where the rim light comes from.
  double get aroundBlur => 0.4 * out;

  // What regular glass takes up: brighter and darker detail, the colour of its wide surroundings, and how that goes with its own brightness; then
  // the light of brighter and of darker surroundings, and how those go with it. Light glass takes most over a light page, dark glass over a dark one.
  (List<double>, List<double>) get _surroundings {
    if (dense) return ([0, 0, 0, dark ? 1 : -1], const [0, 0, 1]);
    if (!contrast) {
      return dark
          ? (
              [.05 + .02 * thick, .5 - .045 * thick, .24 * thick, 1.65],
              [.22 * thick, .39 * thick * thick, 2.9],
            )
          : (
              [.485 - .074 * thick, .053 + .01 * thick, .55 * thick, -1.23],
              [.28 * thick * thick, .15 * thick, 2.2],
            );
    }
    if (!dark) {
      return (
        [.485 - .09 * thick, .053, .561 * thick, -.001],
        [.11 * thick, .11 * thick, 0],
      );
    }
    final most = 1 - math.pow(1 - thick, 1.9).toDouble();
    return (
      [.1 * (1 - thick), .49 - .38 * math.min(3 * thick, 1), .67 * thick, .001],
      [most, most, 0],
    );
  }

  /// Offset, start, end and amount of the shade inside the rim.
  List<double> get shade {
    if (kind == GlassKind.clear || dense) return const [0, 0, 1, 0];
    final amount = .01685 - (dark ? .002 : .00518) * grown;
    // Large dark glass of more contrast gets darker towards its top.
    final top = dark && contrast && kind == GlassKind.regular
        ? ((thickest - 120) / 160).clamp(0.0, 1.0)
        : 0;
    return [
      5.9395 + (100 - 5.9395) * top,
      1.4137 - (100 + 1.4137) * top,
      16.8307 * (1 - top),
      amount + (.13 - amount) * top,
    ];
  }

  /// Amount, blur and drop of the shadow.
  List<double> get shadow => kind == GlassKind.clear
      ? const [0, 1, 0]
      : [
          .011 + ((dark ? .1791 : .1195) - .011) * thick,
          2.332 + (17.194 - 2.332) * thick,
          8,
        ];

  /// The blur of the wide surroundings that large regular glass picks up, or null when it picks up none.
  double? get far =>
      thick == 0 || dense ? null : 57.67 * math.pow(thickest / 160, .8);

  /// The blur that the glass's tone comes from. Dense clear glass takes a very wide one, regular glass always the same.
  double get softBlur => kind == GlassKind.clear && dense
      ? 110 * math.pow(thickest / 280, .45).toDouble()
      : 16;

  /// How far around itself the glass takes [softBlur] from, or null for the whole page.
  double? get sight => switch (kind) {
    GlassKind.clear => dense ? 8 : null,
    _ => thickest <= 64 ? 16 : null,
  };

  /// How far around itself the page matters to its look: three times the widest blur it reads, and where the rim's light comes from.
  double get seen => math.max(
    far != null ? 3 * far! : (sight == null && dense ? 48 : 5 + (sight ?? 0)),
    out + 3 * aroundBlur,
  );

  /// How far outside its box the glass paints.
  double reach() {
    final [amount, blur, drop] = shadow;
    return math.max(
      amount == 0 ? 2 : 2 + drop + 3 * blur,
      tail == null ? 0 : tailed + 2,
    );
  }

  /// Writes every uniform of `glass.frag`, in its order. [toPage] maps the glass's device pixels to the page's;
  /// [near] is the part of the page the 16-point blur was made from, [focus] the part with the finest blur,
  /// and [sharp] the part that isn't blurred. Only the outline follows [pose]: the bevel, the tone and the rim stay as they are at rest.
  void write(
    ui.FragmentShader shader, {
    required double dpr,
    required List<double> toPage,
    required ui.Size page,
    required ui.Rect near,
    required ui.Rect focus,
    required ui.Rect sharp,
    GlassPose pose = GlassPose.rest,
  }) {
    var i = 0;
    void put(Iterable<double> values) {
      for (final v in values) {
        shader.setFloat(i++, v);
      }
    }

    final clear = kind == GlassKind.clear,
        half = thinnest / 2,
        r = radius,
        own = pose.scale * dpr;
    final t = tone, m = rim, z = shade, o = shadow;
    put([
      size.width * own,
      size.height * own,
      r * own,
      math.min(1.53 * r, size.shortestSide / 2) * own,
    ]);
    List<double> eased(double r) => [
      for (final side in [size.width, size.height])
        ((side / 2 - r) / (.6 * r)).clamp(0, 1),
    ];
    put([...eased(r), ...toPage.skip(4)]);
    put(toPage.take(4));
    put([page.width, page.height, dpr, clear && !dense ? 1 : 0]);
    for (final part in [near, focus, sharp]) {
      put([part.left, part.top, part.width, part.height]);
    }
    put([depth * dpr, width * dpr, lean, out * dpr]);
    final (mix, light) = _surroundings;
    put(mix);
    put(
      dense
          ? [2 * dpr, 0, 0, 0]
          : clear
          ? [.433, .387, .49 * (1 - ((thinnest - 100) / 180).clamp(0, 1)), 0]
          : [detailBlur * dpr, ...light],
    );
    put(t);
    put([m[0], m[1], m[2], m[3] * dpr]);
    put([m[4], m[5], m[6], m[7] * dpr]);
    put([m[8], m[9], m[10], m[11] * dpr]);
    put(m.getRange(12, 16));
    put([m[17], 0, 0, 0]);
    put([z[0] * dpr, z[1] * dpr, z[2] * dpr, z[3]]);
    put([o[0], o[1] * dpr, o[2] * dpr, m[16]]);
    put([
      pose.scaleX / pose.scale,
      pose.scaleY / pose.scale,
      half * dpr,
      pose.lift,
    ]);
    final at = (size.center(ui.Offset.zero) + pose.finger) * own,
        spread = pose.spread * own;
    put([at.dx, at.dy, 1 / (2 * spread * spread), pose.light]);
    put(dye);
    put([pose.through, foot * own, ...eased(foot)]);
    if (tail case (final tip, final way)?) {
      put([tip.dx * own, tip.dy * own, way.dx, way.dy]);
    }
  }

  /// Where the uniforms of `group.frag` that `glass.frag` doesn't have begin.
  static const _more = 23 * 4 + 1;

  /// The most pieces that one drawing of `group.frag` takes.
  static const most = 8;

  /// Writes what `group.frag` takes beyond [write]: the rim of dyed glass, and up to [most] pieces of [pieceLength] numbers each.
  void writeGroup(
    ui.FragmentShader shader, {
    required double dpr,
    required double spacing,
    double melt = 0,
    required List<List<double>> pieces,
  }) {
    final m = _rim(true);
    final values = [
      spacing * dpr, pieces.length.toDouble(), melt * dpr, //
      m[0],
      m[1],
      m[2],
      m[3] * dpr,
      m[4],
      m[5],
      m[6],
      m[7] * dpr,
      m[8],
      m[9],
      m[10],
      m[11] * dpr,
      ...m.getRange(12, 16), //
      for (final p in pieces) ...p,
    ];
    for (var i = 0; i < 19 + most * pieceLength; i++) {
      shader.setFloat(_more + i, i < values.length ? values[i] : 0);
    }
  }

  /// See [piece].
  static const pieceLength = 24;

  /// One piece as `group.frag` takes it: an outline of [size] and [radius] around [middle], as [pose] stretches it,
  /// with the light of [pose]. All but [pose] and [dye] in device pixels, of which there are [own] in one of the pose's points.
  static List<double> piece({
    required ui.Offset middle,
    required ui.Size size,
    required double radius,
    double reach = 1,
    GlassPose pose = GlassPose.rest,
    double own = 1,
    required List<double> dye,
  }) {
    final r = radius, spread = pose.spread * own;
    return [
      middle.dx, middle.dy, size.width / 2, size.height / 2, //
      r, reach, 1 / (2 * spread * spread), 0,
      for (final side in [size.width, size.height])
        ((side / 2 - r) / (.6 * r)).clamp(0, 1),
      pose.scaleX / pose.scale,
      pose.scaleY / pose.scale,
      ...dye, //
      pose.finger.dx * own, pose.finger.dy * own, pose.lift, pose.light,
    ];
  }

  /// The middle, the size as stretched, the radius and the dye of a [piece], in points of [dpr] device pixels.
  static (ui.Offset, ui.Size, double, List<double>) pieceOf(
    List<double> piece,
    double dpr,
  ) => (
    ui.Offset(piece[0], piece[1]) / dpr,
    ui.Size(2 * piece[2] * piece[10], 2 * piece[3] * piece[11]) / dpr,
    piece[4] / dpr,
    piece.sublist(12, 20),
  );
}
