import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show internal;

import 'motion.dart';
import 'style.dart' show GlassOptics, GlassSettings;

/// How much of the page a glass lets through.
enum GlassKind {
  /// Scatters the page widely and keeps its own tone, so text on it stays readable over anything.
  regular,

  /// Almost see-through: for glass over photos and video, with large or bold content on it. It is the same in light and dark mode, and
  /// whatever lies on it: over dark pictures give it [Brightness.dark], which makes words and symbols white. Over a bright picture white ones
  /// need a dark layer between the picture and the glass, which is the app's to add: Apple's guidelines ask for black at 35 percent.
  clear,

  /// Regular glass for a sheet, which lies over a page that has been made darker: it is a little closer to that page.
  @internal
  sheet;

  /// Whether glass of the [other] kind can run into it.
  @internal
  bool alike(GlassKind other) => (this == clear) == (other == clear);
}

/// A colour that a dye goes over to, and how far it is on its way there, from 0 to 1.
typedef GlassFade = ({ui.Color to, double share});

/// [boxes] as at most six, as [GlassLaws.words] keeps them: those within 8 points of each other taken as one, then, while there are more,
/// the two that grow least by it.
List<ui.Rect> fewestBoxes(Iterable<ui.Rect> boxes) {
  final found = [...boxes];
  var merged = true;
  while (merged) {
    merged = false;
    for (var i = 0; i < found.length && !merged; i++) {
      for (var j = i + 1; j < found.length && !merged; j++) {
        if (found[i].inflate(4).overlaps(found[j].inflate(4))) {
          found[i] = found[i].expandToInclude(found.removeAt(j));
          merged = true;
        }
      }
    }
  }
  while (found.length > 6) {
    var (a, b, least) = (0, 1, double.infinity);
    for (var i = 0; i < found.length; i++) {
      for (var j = i + 1; j < found.length; j++) {
        final both = found[i].expandToInclude(found[j]),
            grows =
                both.width * both.height -
                found[i].width * found[i].height -
                found[j].width * found[j].height;
        if (grows < least) (a, b, least) = (i, j, grows);
      }
    }
    found[a] = found[a].expandToInclude(found.removeAt(b));
  }
  return found;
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
    this.read = false,
    required bool rounded,
    List<double>? corners,
    this.tail,
    this.tint,
    this.fade,
    this.optics,
    this.words = const [],
    this.wordInk,
    this.thin = 0,
    this.pane = 0,
    this.light = 1,
    this.glass = true,
    this.amount,
    this.face,
    double? thickest,
    double? thinnest,
  }) {
    foot = switch (tail) {
      null => radius,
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
    this.corners =
        corners ??
        [
          for (final down in const [-1, 1])
            for (final right in const [-1, 1])
              switch (tail) {
                (_, final way) when way.dx * right + way.dy * down > 0 => foot,
                _ => radius,
              },
        ];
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
    if (optics case final optics?) {
      // Thicker glass bends the page further, over a wider rim, but never from past its middle.
      final k = optics.thickness;
      depth = math.min(depth * k, .7 * edge);
      width = math.min(width * math.sqrt(k), .32 * edge);
    }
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
    final own = optics?.frost ?? 1;
    frost = toned || own >= 1
        ? own
        : own +
              (1 - own) *
                  math.max(
                    words.isEmpty ? 0 : thick,
                    pane == 0 ? 0 : _eased((size.shortestSide - 44) / 52),
                  );
    detailBlur =
        math.sqrt(.283 * .283 + (dense ? 0 : 5.667 * 5.667 * thick * thick)) *
        frost;
  }

  static double _eased(double t) {
    final x = t.clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }

  /// Whether its style has a tone of its own ([GlassOptics.milk]). Only such glass keeps a brightness behind the words on it (see
  /// shaders/pane.glsl): any other has Apple's tone there, and with it lets through what Apple's does, with words as easy to read.
  bool get toned => (optics?.milk ?? 0) > 0;

  /// Everything its drawing depends on: two laws with equal keys draw the same.
  List<Object?> get key => [
    size,
    radius,
    ...corners,
    tail,
    thickest,
    thinnest,
    optics,
    kind,
    dark,
    dense,
    contrast,
    column,
    read,
    tint,
    fade,
    depth,
    width,
    lean,
    thick,
    grown,
    detailBlur,
    words.length,
    ...words,
    wordInk,
    thin,
    pane,
    light,
    glass,
    amount,
    face,
  ];

  /// Whether glass of [other]'s laws can flow into it: of the same settings ([GlassSettings]). The rest, as its kind and its tint, the two
  /// glasses may differ in.
  bool joins(GlassLaws other) =>
      glass == other.glass &&
      dense == other.dense &&
      optics == other.optics &&
      amount == other.amount;

  /// Whether it is drawn as glass. When not, it is a plain fill of the colours of [dense] glass, which sees nothing of the page
  /// ([GlassSettings.glass]).
  final bool glass;

  /// How tinted it is, from -1 to 1, where a [GlassSettings] says so; null where it is as its page has it.
  final double? amount;

  /// What it is filled with off glass ([glass] false) instead of [opaque], with no rim and no shadow: a button's own face, or none where the
  /// button draws its face itself.
  final ui.Color? face;

  /// The glass's size.
  final ui.Size size;

  /// Its corner radius; where its [corners] differ, that of the rounder of the two upper ones.
  final double radius;

  /// The radius of the two corners beside the tail, which leave room for it.
  late final double foot;

  /// The radii of its corners: upper left, upper right, lower left, lower right.
  late final List<double> corners;

  /// Where the tip of its tail is, from its middle, and which way it points; null for none.
  final (ui.Offset, ui.Offset)? tail;

  /// How far a tail comes out of its side.
  static const tailed = 12.7;

  /// How much of the way to white the light goes that gathers at a tail's tip, and the distance over which it falls to a third.
  (double, double) get gathered => (dark ? .046 : .29, 11.2);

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

  /// Whether small white words on it have to be read over any page (see ReadGlass).
  final bool read;

  /// The most light the glass gives back, from 0 to 1, so that white words on it can be read; 0 for no limit.
  ///
  /// Dark glass that is [read]: over it words at 85 percent read well, on glass of any colour. Clear glass has none, as Apple's.
  double get lightest =>
      kind != GlassKind.clear && read && dark && !dense ? .112 : 0;

  /// The colour it is dyed in, or null for none. Its opacity is the strength of the dye.
  final ui.Color? tint;

  /// What its [tint] is on its way to, or null while it is all there.
  final GlassFade? fade;

  /// What it is made of where that isn't Apple's glass; see [GlassOptics]. Null for Apple's.
  final GlassOptics? optics;

  /// The boxes that words and symbols lie in on it, at rest, in its points: up to six are kept a brightness behind (see [material]).
  final List<ui.Rect> words;

  /// The relative luminance of the ink of the words on it, where all of it is light or all of it dark; null where it doesn't know.
  final double? wordInk;

  /// How thin a layer of its style's material it is as a large pane that words are read on, from 0 (glass as any other) to 1: as light or
  /// dark as the page all over, up to its rim (see GlassPanel and shaders/pane.glsl). Nothing for Apple's glass.
  final double thin;

  /// Whether it is a large pane that words are read on in a style without a tone of its own, above 0 where it is (see GlassPanel).
  final double pane;

  /// How frosted it is (see [GlassOptics.frost]). Glass without a tone of its own that is frosted less than Apple's is as frosted as Apple's
  /// where it is a large pane that words are read on.
  late final double frost;

  /// How much of its own light it has, 0 to 1: its tone, the line and glow at its rim, the shade inside it, its shadow and a film's colours.
  /// Without it, it shows the page only as its lens bends it and its frost blurs it, as glass does that is on its way in or out.
  final double light;

  /// How far the rim moves the page, and over what width.
  late double depth, width;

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

  // What a sheet adds to large glass, light and dark: within half a level of Apple's over seven greys from black to white in the light and ten
  // in the dark (iPhone, iOS 27.2). In the dark it is lightest over a page of 200 and darker again towards white.
  static const _sheet = [
    [-.0121, -.053, -.0018, .0623, -.02, .0, .0, .0],
    [.0, .1455, -.4658, .5474, .045, .0, .0, -.2284],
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
  ///
  /// Clearer glass (see [GlassOptics.clarity]) goes towards the page as it is where no words are read on it, glass that lets less through
  /// towards one even tone: its own over a middle grey.
  List<double> get tone {
    final own = _milky;
    if (light >= 1) return own;
    const page = [0.0, 1, 0, 0, 1, 0, 0, 0];
    return [for (var i = 0; i < 8; i++) page[i] + (own[i] - page[i]) * light];
  }

  List<double> get _milky {
    final own = _tone, milk = optics?.milk ?? 0;
    if (milk == 0 || kind == GlassKind.clear) return _clarified(own);
    // Milky glass goes towards one even tone of its own over that much of the way: a light milk in the light, a dark one in the dark.
    final even = dark ? .3 : .955, t = _clarified(own);
    return [
      for (var i = 0; i < 8; i++) t[i] + ((i == 0 ? even : 0) - t[i]) * milk,
    ];
  }

  List<double> _clarified(List<double> own) {
    final clarity = optics?.clarity ?? 0;
    // Glass that words are read on, its own or a panel's (see thin), keeps Apple's tone, so that it stands apart from the page as Apple's does.
    if (clarity == 0 ||
        kind == GlassKind.clear ||
        words.isNotEmpty ||
        thin > 0 ||
        pane > 0) {
      return own;
    }
    final List<double> to;
    if (clarity > 0) {
      to = const [0, 1, 0, 0, 1, 0, 0, 0];
    } else {
      final y = .5;
      to = [
        own[0] + y * (own[1] + y * (own[2] + y * (own[3] + y * own[7]))),
        0,
        0,
        0,
        0,
        0,
        0,
        0,
      ];
    }
    final k = clarity.abs();
    return [for (var i = 0; i < 8; i++) own[i] + (to[i] - own[i]) * k];
  }

  List<double> get _tone {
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
    final own = _litBy(_lit(_rim(dark))),
        dye = kind != GlassKind.clear && !dark ? tint?.a ?? 0 : 0;
    if (dye == 0) return own;
    final other = _litBy(_lit(_rim(true)));
    return [
      for (var k = 0; k < own.length; k++)
        k < 16 ? own[k] + (other[k] - own[k]) * dye : own[k],
    ];
  }

  // A rim with only [light] of its own: the line's and the glow's strengths, whatever they go by, and the hairline.
  List<double> _litBy(List<double> rim) => light >= 1
      ? rim
      : [
          for (var i = 0; i < rim.length; i++)
            const {0, 1, 2, 4, 5, 6, 17}.contains(i) ? rim[i] * light : rim[i],
        ];

  // A rim with the light of [GlassOptics.rimLight]: the line's and the glow's strengths, whatever they go by. A large pane that words are
  // read on keeps Apple's, [thin] of the way, so that its edge shows no band of its own (our own rule).
  // A soft rim ([GlassOptics.rimSoftness]) gives up the fine line for a wider, softer glow.
  List<double> _lit(List<double> rim) {
    final own = 1 - math.max(thin, pane),
        k = 1 + ((optics?.rimLight ?? 1) - 1) * own,
        soft = (optics?.rimSoftness ?? 0) * own;
    if (k == 1 && soft == 0) return rim;
    return [
      for (var i = 0; i < rim.length; i++)
        switch (i) {
          0 || 1 || 2 => rim[i] * k * (1 - .85 * soft),
          4 || 5 || 6 => rim[i] * k * (1 + .5 * soft),
          7 => rim[i] * (1 + .8 * soft),
          _ => rim[i],
        },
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
  ///
  /// On its way to another colour it goes straight from the one dye to the other: a colour half-way to a grey is still dyed as a colour, and
  /// would jump as the last of its hue went.
  List<double> get dye {
    final own = dyeOf(tint, dark: dark, kind: kind);
    if (fade case (:final to, :final share)?) {
      final other = dyeOf(to, dark: dark, kind: kind);
      return [for (final (k, v) in own.indexed) v + (other[k] - v) * share];
    }
    return own;
  }

  /// [dye] for [tint] on glass of [kind], dark or light.
  static List<double> dyeOf(
    ui.Color? tint, {
    required bool dark,
    required GlassKind kind,
  }) {
    tint = tint?.withValues(colorSpace: ui.ColorSpace.sRGB);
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
  ui.Color get plain =>
      plainOf(kind, dark: dark, dense: dense, contrast: contrast);

  /// The [plain] of such glass.
  static ui.Color plainOf(
    GlassKind kind, {
    required bool dark,
    required bool dense,
    required bool contrast,
  }) => switch ((kind == GlassKind.clear, dark)) {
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

  /// The fill of a part off glass ([glass] false): [plain] made opaque, so that nothing of the page shows through it, and a [column]'s the grey
  /// its glass takes over a white page in the light and over one of 30 in the dark (228 and 38), so that it still stands apart from the page. A
  /// sidebar lays its cool tint over it as over its glass: 228, 233, 237 and 39, 43, 47, as on glass over Stint's page. Ours: Apple's
  /// sidebar has no such face.
  ui.Color get opaque => column
      ? (dark ? const ui.Color(0xFF262626) : const ui.Color(0xFFE4E4E4))
      : plain.withValues(alpha: 1);

  /// How far outside regular glass its rim light comes from; its colour is the page's there, blurred by [aroundBlur].
  double get out => kind == GlassKind.clear || dense || contrast
      ? 0
      : math.max(12, 0.1833 * thickest);

  /// The blur of the page where the rim light comes from.
  double get aroundBlur => 0.4 * out;

  // What regular glass takes up: brighter and darker detail, the colour of its wide surroundings, and how that goes with its own brightness; then
  // the light of brighter and of darker surroundings, and how those go with it. Light glass takes most over a light page, dark glass over a dark one.
  // [of] is the frost it goes by, its own when null.
  (List<double>, List<double>) _surroundings(double amount, {double? of}) {
    final (mix, light) = _ownSurroundings;
    final frost = ((of ?? this.frost) + _frostShift(amount)).clamp(0.0, 2.0);
    if (frost == 1) return (mix, light);
    // Less frost takes up more of the detail under the glass, up to all of it; more takes up less, down to none.
    double take(double m) =>
        frost < 1 ? 1 - (1 - m) * frost : m * math.max(2 - frost, 0);
    return ([take(mix[0]), take(mix[1]), mix[2], mix[3]], light);
  }

  (List<double>, List<double>) get _ownSurroundings {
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
    final amount = (.01685 - (dark ? .002 : .00518) * grown) * light;
    // Large dark glass of more contrast gets darker towards its top.
    final top = dark && contrast && kind == GlassKind.regular
        ? ((thickest - 120) / 160).clamp(0.0, 1.0)
        : 0;
    return [
      5.9395 + (100 - 5.9395) * top,
      1.4137 - (100 + 1.4137) * top,
      16.8307 * (1 - top),
      amount + (.13 * light - amount) * top,
    ];
  }

  /// Amount, blur and drop of the shadow.
  // A Mac's menu, 181 by 141 points, casts one darker, wider and lower than a phone's glass of that size. A column casts none on the page
  // beside it.
  List<double> get shadow => kind == GlassKind.clear || column
      ? const [0, 1, 0]
      : read
      ? [(dark ? .24 : .21) * light, 17, 10]
      : [
          (.011 + ((dark ? .1791 : .1195) - .011) * thick) *
              (optics?.shadow ?? 1) *
              light,
          2.332 + (17.194 - 2.332) * thick,
          8,
        ];

  /// Whether the page's detail shows through it blurred: always through clear glass, and through regular glass once its blur is wider than
  /// the .283 points of small glass, which `pane.glsl` makes itself.
  bool get scatters =>
      !dense && (kind == GlassKind.clear || detailBlur > .2833);

  /// The blur of the wide surroundings that large regular glass picks up, or null when it picks up none.
  double? get far =>
      thick == 0 || dense ? null : 57.67 * math.pow(thickest / 160, .8);

  /// The blur that the glass's tone comes from. Dense clear glass takes a very wide one, regular glass always the same.
  double get softBlur => kind == GlassKind.clear && dense
      ? 110 * math.pow(thickest / 280, .45).toDouble()
      : 16;

  /// [softBlur] with [amount] of tint (see GlassScope.tintAmount): wider towards the tinted end, as Apple's glass frosts the page more
  /// there than its scatter alone does (measured: a tab bar's blur goes from 4 points at the default to 25 in the light and 19 in the dark at the
  /// end).
  double softBlurAt(double amount) =>
      amount <= .4 || kind == GlassKind.clear || dense
      ? softBlur
      : softBlur * (1 + (dark ? .2 : .55) * (amount - .4) / .6);

  // How far [amount] of tint (see GlassScope.tintAmount) takes the glass's tone towards its own, as a share of the way: light glass towards
  // white, dark glass towards its tone over black, and below 0 away from it, towards the page. Measured on iOS 27.2 at five stops of Apple's
  // slider, on a tab bar, buttons, a search field, a menu and a sheet over a photo, white and black: in the light all glass moves alike, in the dark
  // small glass keeps its tone on the clear side and changes its blur alone. Clear glass keeps its tone, and so does glass of less
  // transparency or more contrast.
  double _toneShare(double amount) {
    if (amount == 0 || kind == GlassKind.clear || dense || contrast) return 0;
    if (!dark) return amount * (amount < 0 ? .25 : .375);
    if (kind == GlassKind.sheet) return amount * (amount < 0 ? .08 : .5);
    return amount * (amount < 0 ? .27 * thick : .5 - .1 * thick);
  }

  // [tone] that much of the way towards the glass's own (see _toneShare).
  List<double> _amounted(List<double> tone, double share) {
    if (share == 0) return tone;
    final own = dark ? tone[0] : 1.0;
    return [
      tone[0] + (own - tone[0]) * share,
      for (var i = 1; i < 8; i++) tone[i] * (1 - share),
    ];
  }

  // The take up of brighter and darker detail of [_surroundings] at the very edge, where the bevel squeezes the page beside the glass into
  // its rim: towards the clear end it goes only two fifths of the way the glass inside it goes, so that the words beside a bar read no
  // clearer in its rim than in Apple's at the same Tint Amount (doc/provenance.md). From the default on it is the glass's own.
  List<double> _rimTakes(double amount, {double? of}) {
    final (mix, _) = _surroundings(amount < 0 ? .4 * amount : amount, of: of);
    return [mix[0], mix[1]];
  }

  // How much more frost [amount] of tint gives regular glass, over its style's (see GlassOptics.frost): towards the clear end it takes up
  // more of the page's detail under it, towards the tinted end less, down to none.
  double _frostShift(double amount) =>
      dense || kind == GlassKind.clear ? 0 : amount * (amount < 0 ? .8 : 1);

  // What clear glass shows of the page, as `pane.glsl` takes it, with [amount] of tint (see GlassScope.tintAmount). Towards the tinted end it
  // goes over evenly to its soft colours alone, with none of the page's detail left there; towards the clear end it gets sharper.
  List<double> _clearScatter(double amount) {
    final sharper = .9 * math.max(-amount, 0),
        less = 1 - sharper,
        dip = .49 * (1 - ((thinnest - 100) / 180).clamp(0, 1));
    return [
      1 - (1 - .433) * less,
      .387 * less,
      dip * less,
      math.max(amount, 0),
    ];
  }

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

  /// How far outside its box the glass paints beside it, over it and under it, where its shadow falls.
  ({double beside, double over, double under}) get reach {
    final [amount, blur, drop] = shadow;
    final rim = tail == null ? 2.0 : tailed + 2;
    // The shadow ends where it is a quarter of the least step of a colour (shadowAt in pane.glsl, solved in Newton's steps).
    final faint = math.log(math.max(4 * 255 * amount - 1, 1));
    var z = faint / 1.6;
    for (var i = 0; i < 4; i++) {
      z -= (1.6 * z + .1 * z * z * z - faint) / (1.6 + .3 * z * z);
    }
    double to(double drop) =>
        faint == 0 ? rim : math.max(rim, 2 + z * blur + drop);
    return (beside: to(0), over: to(-drop), under: to(drop));
  }

  /// The box of glass of [size] with all that it paints around it, in whole device pixels of [dpr] to a point.
  ui.Rect painted(ui.Size size, double dpr) {
    final (:beside, :over, :under) = reach;
    double whole(double v) => (v * dpr).ceilToDouble();
    return ui.Rect.fromLTRB(
      -whole(beside),
      -whole(over),
      size.width * dpr + whole(beside),
      size.height * dpr + whole(under),
    );
  }

  /// Writes every uniform of `glass.frag`, in its order. [toPage] maps the glass's device pixels to the page's, and [looks] the page's to the
  /// pictures of it, eight numbers for each of five. Only the outline follows [pose]: the bevel, the tone and the rim stay as they are at rest.
  /// Without [material] it leaves out what [optics] add, for `still.frag`, which has none of it. [amount] is how tinted all glass is (see
  /// GlassScope.tintAmount).
  void write(
    ui.FragmentShader shader, {
    required double dpr,
    required List<double> toPage,
    required List<double> looks,
    GlassPose pose = GlassPose.rest,
    bool material = true,
    double amount = 0,
  }) {
    var i = 0;
    void put(Iterable<double> values) {
      for (final v in values) {
        shader.setFloat(i++, v);
      }
    }

    final clear = kind == GlassKind.clear,
        half = thinnest / 2,
        own = pose.scale * dpr;
    final t = _amounted(tone, _toneShare(amount)),
        m = rim,
        z = shade,
        o = shadow;
    put([
      size.width * own,
      size.height * own,
      for (final r in corners) r * own,
      ...toPage.skip(4),
    ]);
    put(toPage.take(4));
    put(looks);
    put([depth * dpr, width * dpr, lean, out * dpr]);
    final (mix, light) = _surroundings(amount);
    put(mix);
    put(
      dense
          ? [2 * dpr, 0, 0, 0]
          : clear
          ? _clearScatter(amount)
          : [detailBlur * dpr, ...light],
    );
    put(t);
    put([m[0], m[1], m[2], m[3] * dpr]);
    put([m[4], m[5], m[6], m[7] * dpr]);
    put([m[8], m[9], m[10], m[11] * dpr]);
    put(m.getRange(12, 16));
    put([m[17], lightest, dpr, clear && !dense ? 1 : 0]);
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
    // Beside a tail the corners are small because it takes their room.
    final [a, b, c, d] = tail == null ? corners : List.filled(4, radius);
    put([
      ..._rimTakes(amount),
      split(size.width, a, b) * own,
      split(size.width, c, d) * own,
    ]);
    put([
      pose.through,
      split(size.height, a, c) * own,
      split(size.height, b, d) * own,
      0,
    ]);
    if (tail case (final tip, final way)?) {
      final (most, fall) = gathered;
      put([tip.dx * own, tip.dy * own, way.dx, way.dy]);
      put([most, 1 / (fall * own), 0, 0]);
    }
    if (material) put(this.material(own, amount));
  }

  /// Where a [side] passes from the corner of radius [a] at its one end to that of [b] at the other, from its middle: each has as much of it
  /// as it is round, so that beside a small corner a large one eases further into the side, past its middle.
  static double split(double side, double a, double b) =>
      a == b ? 0 : side * (a / (a + b) - .5);

  /// What `silhouette.frag` takes of this glass, whose strokes are as wide as [thinnest], with [amount] of tint (see GlassScope.tintAmount): its
  /// lens, what it takes up of the page, its tone, its rim and its tint. Lengths in points.
  ///
  /// Strokes are all rim. So the larger a shape is, [large] from 0 to 1, the wider and brighter the light along its rim is and the darker its
  /// shadow, and towards the clear end it leaves out some of its own tone, which is there for words that lie on glass (our own rule).
  List<double> shape(double amount, {required double large}) {
    final clear = kind == GlassKind.clear, m = rim;
    return [
      depth, width, out, 1 + .5 * large, //
      ...clear
          ? List.filled(4, 1 - math.max(amount, 0.0))
          : [..._surroundings(amount).$1.take(2), ..._rimTakes(amount)],
      ..._amounted(tone, _toneShare(amount)),
      ...m,
      clear ? 0 : (.07 + .05 * large) * (optics?.shadow ?? 1) * light,
      clear || contrast || amount >= 0 ? 0 : -.33 * amount,
      ...dye,
    ];
  }

  /// How many numbers [write] gives each shader before those that only some of them take.
  static const values = 31 * 4;

  // Where the uniforms of `group.frag` that `glass.frag` doesn't have begin: in the last four of those.
  static const _more = values - 3;

  /// The most pieces that one drawing of `group.frag` takes.
  static const most = 8;

  /// Writes what `group.frag` takes beyond [write]: the rim of dyed glass, and up to [most] pieces of [pieceLength] numbers each.
  void writeGroup(
    ui.FragmentShader shader, {
    required double dpr,
    required double spacing,
    double melt = 0,
    double amount = 0,
    required List<List<double>> pieces,
  }) {
    final m = _lit(_rim(true));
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
    for (final (i, v) in material(dpr, amount).indexed) {
      shader.setFloat(_more + 19 + most * pieceLength + i, v);
    }
  }

  /// What [optics] add, as the shaders take them after all else: [materialLength] numbers, all 0 for Apple's glass. Lengths in device
  /// pixels, of which there are [own] in a point.
  ///
  /// Whether words on it are light, by [wordInk] where it knows; that a touched piece lights up the glass it has flowed into as one body
  /// with it; how many boxes words and symbols lie in; how [thin] a layer of the material it is as a large pane. How strongly a thin film's
  /// colours show along the rim while it is touched, how soft its rim is, how frosted it is, and whether it is [toned]. Then each box, its
  /// middle and half its size: toned glass keeps a brightness its words read well on, dyed all over, other glass over the stretch they take
  /// up, where it frosts too (see shaders/pane.glsl). At last how much Apple's glass takes up of the page's detail, inside and at the very
  /// edge, with this [amount] of tint: glass that isn't toned takes up as much under its words.
  List<double> material(double own, double amount) {
    final o = optics;
    if (o == null) return List.filled(materialLength, 0);
    return [
      switch (wordInk) {
        final y? => y > .5 ? 1 : 0,
        null => dark || kind == GlassKind.clear ? 1 : 0,
      },
      1,
      math.min(words.length, 6).toDouble(),
      thin,
      o.rimFilm * light,
      o.rimSoftness,
      frost,
      toned ? 1 : 0,
      for (var i = 0; i < 6; i++)
        ...i < words.length
            ? [
                words[i].center.dx * own,
                words[i].center.dy * own,
                words[i].width / 2 * own,
                words[i].height / 2 * own,
              ]
            : const [0.0, 0.0, 0.0, 0.0],
      ..._surroundings(amount, of: 1).$1.take(2),
      ..._rimTakes(amount, of: 1),
    ];
  }

  /// How many numbers [material] gives.
  static const materialLength = 36;

  /// See [piece].
  static const pieceLength = 24;

  /// One piece as `group.frag` takes it: an outline of [size] and [radius] around [middle], as [pose] stretches it,
  /// with the light of [pose]. All but [pose] and [dye] in device pixels, of which there are [own] in one of the pose's points. Its
  /// [dye] reaches [thread] further past its outline than usual, along the thread a sticky style draws to glass pulled away from it.
  static List<double> piece({
    required ui.Offset middle,
    required ui.Size size,
    required double radius,
    double reach = 1,
    GlassPose pose = GlassPose.rest,
    double own = 1,
    required List<double> dye,
    double thread = 0,
  }) {
    final r = radius, spread = pose.spread * own;
    return [
      middle.dx, middle.dy, size.width / 2, size.height / 2, //
      r, reach, 1 / (2 * spread * spread), thread,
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
