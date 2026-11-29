// Retro Desktop's tokens: colours, type, motion and the theme. `RetroDesktopTheme.of(context)` is the only way in. Greys
// are the machine, white wells are your content, the highlight means the act and now, and nothing else is coloured.
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'tokens.dart';
import 'fonts.dart';
import 'shapes.dart';
import 'component_themes.dart';
import 'behavior.dart';
import 'internal/parts.dart' show RetroDesktopLastInput;
import 'internal/platform_words.dart';

/// The width where the phone's stack of windows becomes the 12-column tiled desktop.
const double retroDesktopDeskWidth = 1024;

/// The look's colours by role: the machine's greys and bevels, the paper, the text, the highlight, and the inks the
/// period's pictures draw with.
///
/// Which roles are free: the desktop ([desktop] and its threads), the paper ([paper], [paperDim]), the text and the
/// highlight (one hue: the act and now) change without leaving the look, and [RetroDesktopColors.from] derives the rest
/// from one brand colour. The machine's greys ([platinum], [platinumLight], [platinumDark]), the bevel roles
/// ([bevelLight], [bevelDark], [bevelDarker]) and the outlines ([outline], [control], [pixelOutline]) are parts of the
/// bevel, not free colours: each is a step of light on one face, lit from the top start (the top left, or the top right
/// right to left), so retune them together (a
/// lighter or darker machine) or not at all. A bevel lit from below, or a light outline on a light face, reads as a hole
/// or as nothing.
@immutable
class RetroDesktopColors {
  /// Derives the machine, paper and highlight roles from an opaque [primary], over [surface] when given; the
  /// pictures' inks keep the classic preset's.
  factory RetroDesktopColors.from({
    required Color primary,
    required Brightness brightness,
    Color? surface,
  }) => _retroDesktopColorsFrom(
    primary: primary,
    brightness: brightness,
    surface: surface,
  );

  /// Creates a [RetroDesktopColors].
  ///
  /// [tones] is kept as given, not copied: it must not be changed afterwards.
  const RetroDesktopColors({
    required this.brightness,
    required this.desktop,
    required this.desktopThreadLight,
    required this.desktopThreadDark,
    required this.desktopGlow,
    required this.platinum,
    required this.platinumLight,
    required this.platinumDark,
    required this.bevelLight,
    required this.bevelDark,
    required this.bevelDarker,
    required this.outline,
    required this.control,
    required this.controlFace,
    required this.paper,
    required this.paperDim,
    required this.divider,
    required this.text,
    required this.textSecondary,
    required this.textTertiary,
    required this.highlight,
    required this.highlightDark,
    required this.highlightMid,
    required this.highlightContainer,
    required this.onHighlight,
    required this.highlightFaceTop,
    required this.highlightFaceMiddle,
    required this.highlightFaceBottom,
    required this.thumbTop,
    required this.thumbBottom,
    required this.hatch,
    required this.shade,
    required this.glow,
    required this.markLabel,
    required this.iconPage,
    required this.iconFold,
    required this.iconLine,
    required this.titleBoxDark,
    required this.titleBoxLight,
    required this.binderRingLight,
    required this.binderRingDark,
    required this.pixelOutline,
    required this.tones,
    required this.illustration,
  });

  /// Day or night: [Brightness.dark] for the night colours.
  final Brightness brightness;

  /// The desktop's ground.
  final Color desktop;

  /// The light thread of the desktop's weave.
  final Color desktopThreadLight;

  /// The dark thread of the desktop's weave.
  final Color desktopThreadDark;

  /// A lighter ground, for a host that marks a place on the desk (the look's own desk is flat: nothing glows).
  final Color desktopGlow;

  /// The machine's grey for window bodies, named for Mac OS 8's Platinum appearance, whose grey plates these are
  /// (Chisel draws its plates in them too).
  final Color platinum;

  /// The machine's grey for raised faces.
  final Color platinumLight;

  /// The machine's grey for pressed faces.
  final Color platinumDark;

  /// The bevel on the top and the start. A part of the bevel, not a free colour: retuned, it keeps its order of light
  /// against the face, lighter than [bevelDark] and [bevelDarker].
  final Color bevelLight;

  /// The bevel on the bottom and the end. A part of the bevel, not a free colour: retuned, it keeps its order of light
  /// against the face, darker than [bevelLight], lighter than [bevelDarker].
  final Color bevelDark;

  /// The bevel's deeper shade, on ridges and grips. A part of the bevel, not a free colour: retuned, it stays the
  /// darkest of the three.
  final Color bevelDarker;

  /// The line that frames a window.
  final Color outline;

  /// The line round a control: a token of its own, so night can lift it off the graphite.
  final Color control;

  /// The fill of Chisel's checkbox and radio wells: the paper, as a field's, so a well reads as one by night too.
  final Color controlFace;

  /// Your content's ground: wells, fields and the page of a document.
  final Color paper;

  /// A dimmer paper beside [paper].
  final Color paperDim;

  /// The rules between rows.
  final Color divider;

  /// Words and data.
  final Color text;

  /// What reads after [text].
  final Color textSecondary;

  /// What reads after [textSecondary].
  final Color textTertiary;

  /// The highlight, which means one thing: the act and now.
  final Color highlight;

  /// A deeper step of [highlight].
  final Color highlightDark;

  /// A middle step of [highlight].
  final Color highlightMid;

  /// The ground of a selected or lit part, tinted by [highlight]: pale by day, deep by night.
  final Color highlightContainer;

  /// Words and glyphs that stand on [highlight].
  final Color onHighlight;

  /// The default button's face at its top.
  final Color highlightFaceTop;

  /// The default button's face at its middle.
  final Color highlightFaceMiddle;

  /// The default button's face at its bottom.
  final Color highlightFaceBottom;

  /// The scroll thumb's face at its top.
  final Color thumbTop;

  /// The scroll thumb's face at its bottom.
  final Color thumbBottom;

  /// The ink hatch of a data bar.
  final Color hatch;

  /// The colour of window shadows.
  final Color shade;

  /// The lamp's glow at night (nothing by day).
  final Color glow;

  /// The ground under a desktop mark's name.
  final Color markLabel;

  /// A document icon's page.
  final Color iconPage;

  /// A document icon's fold.
  final Color iconFold;

  /// The lines on a document icon.
  final Color iconLine;

  /// A title bar box's face while it is pressed; at rest the face is midway between this and [titleBoxLight].
  final Color titleBoxDark;

  /// The lighter end of a title bar box's face: at rest the box is painted midway between [titleBoxDark] and this.
  final Color titleBoxLight;

  /// The lighter end of a binder ring's face: the ring is painted midway between this and [binderRingDark].
  final Color binderRingLight;

  /// The darker end of a binder ring's face: the ring is painted midway between [binderRingLight] and this.
  final Color binderRingDark;

  /// The ink line round a pixel silhouette.
  final Color pixelOutline;

  /// Flat illustration tones, from dry to wet; [chartTones] supplies data inks.
  /// Not to be changed once given.
  final List<Color> tones;

  /// Five data inks derived from the highlight, readable on plot and panel grounds.
  ///
  /// Five hues a fifth of the wheel apart from the highlight's, each walked in
  /// its own hue (ui_core's `RawPalette.readableTone`) until it reads at 3:1 on
  /// every plot and panel ground; on grounds no tone meets, the tone that
  /// reads best on the one it reads worst on. Matching dash and hatch patterns
  /// also distinguish series without colour.
  List<Color> get chartTones {
    final grounds = [
      paper,
      paperDim,
      platinum,
      platinumLight,
      platinumDark,
      highlightContainer,
    ];
    final hue = HSLColor.fromColor(highlight).hue;
    return List.unmodifiable([
      for (var index = 0; index < 5; index++)
        RawPalette.readableTone(
          HSLColor.fromAHSL(
            1,
            (hue + index * 72) % 360,
            brightness == Brightness.dark ? .65 : .75,
            brightness == Brightness.dark ? .7 : .32,
          ).toColor(),
          on: grounds,
          ratio: 3,
        ),
    ]);
  }

  /// The inks the pixel sky, its weather and what stands under it draw with.
  final RetroDesktopIllustrationColors illustration;

  /// The same palette with named colours replaced; a [tones] given here is copied.
  RetroDesktopColors copyWith({
    Brightness? brightness,
    Color? desktop,
    Color? desktopThreadLight,
    Color? desktopThreadDark,
    Color? desktopGlow,
    Color? platinum,
    Color? platinumLight,
    Color? platinumDark,
    Color? bevelLight,
    Color? bevelDark,
    Color? bevelDarker,
    Color? outline,
    Color? control,
    Color? controlFace,
    Color? paper,
    Color? paperDim,
    Color? divider,
    Color? text,
    Color? textSecondary,
    Color? textTertiary,
    Color? highlight,
    Color? highlightDark,
    Color? highlightMid,
    Color? highlightContainer,
    Color? onHighlight,
    Color? highlightFaceTop,
    Color? highlightFaceMiddle,
    Color? highlightFaceBottom,
    Color? thumbTop,
    Color? thumbBottom,
    Color? hatch,
    Color? shade,
    Color? glow,
    Color? markLabel,
    Color? iconPage,
    Color? iconFold,
    Color? iconLine,
    Color? titleBoxDark,
    Color? titleBoxLight,
    Color? binderRingLight,
    Color? binderRingDark,
    Color? pixelOutline,
    List<Color>? tones,
    RetroDesktopIllustrationColors? illustration,
  }) => RetroDesktopColors(
    brightness: brightness ?? this.brightness,
    desktop: desktop ?? this.desktop,
    desktopThreadLight: desktopThreadLight ?? this.desktopThreadLight,
    desktopThreadDark: desktopThreadDark ?? this.desktopThreadDark,
    desktopGlow: desktopGlow ?? this.desktopGlow,
    platinum: platinum ?? this.platinum,
    platinumLight: platinumLight ?? this.platinumLight,
    platinumDark: platinumDark ?? this.platinumDark,
    bevelLight: bevelLight ?? this.bevelLight,
    bevelDark: bevelDark ?? this.bevelDark,
    bevelDarker: bevelDarker ?? this.bevelDarker,
    outline: outline ?? this.outline,
    control: control ?? this.control,
    controlFace: controlFace ?? this.controlFace,
    paper: paper ?? this.paper,
    paperDim: paperDim ?? this.paperDim,
    divider: divider ?? this.divider,
    text: text ?? this.text,
    textSecondary: textSecondary ?? this.textSecondary,
    textTertiary: textTertiary ?? this.textTertiary,
    highlight: highlight ?? this.highlight,
    highlightDark: highlightDark ?? this.highlightDark,
    highlightMid: highlightMid ?? this.highlightMid,
    highlightContainer: highlightContainer ?? this.highlightContainer,
    onHighlight: onHighlight ?? this.onHighlight,
    highlightFaceTop: highlightFaceTop ?? this.highlightFaceTop,
    highlightFaceMiddle: highlightFaceMiddle ?? this.highlightFaceMiddle,
    highlightFaceBottom: highlightFaceBottom ?? this.highlightFaceBottom,
    thumbTop: thumbTop ?? this.thumbTop,
    thumbBottom: thumbBottom ?? this.thumbBottom,
    hatch: hatch ?? this.hatch,
    shade: shade ?? this.shade,
    glow: glow ?? this.glow,
    markLabel: markLabel ?? this.markLabel,
    iconPage: iconPage ?? this.iconPage,
    iconFold: iconFold ?? this.iconFold,
    iconLine: iconLine ?? this.iconLine,
    titleBoxDark: titleBoxDark ?? this.titleBoxDark,
    titleBoxLight: titleBoxLight ?? this.titleBoxLight,
    binderRingLight: binderRingLight ?? this.binderRingLight,
    binderRingDark: binderRingDark ?? this.binderRingDark,
    pixelOutline: pixelOutline ?? this.pixelOutline,
    tones: tones == null ? this.tones : List.unmodifiable(tones),
    illustration: illustration ?? this.illustration,
  );

  /// Interpolates all palette channels and artwork colours.
  static RetroDesktopColors lerp(
    RetroDesktopColors a,
    RetroDesktopColors b,
    double t,
  ) {
    if (t == 0) return a;
    if (t == 1) return b;
    List<Color> mix(List<Color> x, List<Color> y) => List.unmodifiable([
      for (var i = 0; i < (x.length > y.length ? x.length : y.length); i++)
        Color.lerp(i < x.length ? x[i] : null, i < y.length ? y[i] : null, t)!,
    ]);
    return RetroDesktopColors(
      brightness: t < .5 ? a.brightness : b.brightness,
      desktop: Color.lerp(a.desktop, b.desktop, t)!,
      desktopThreadLight: Color.lerp(
        a.desktopThreadLight,
        b.desktopThreadLight,
        t,
      )!,
      desktopThreadDark: Color.lerp(
        a.desktopThreadDark,
        b.desktopThreadDark,
        t,
      )!,
      desktopGlow: Color.lerp(a.desktopGlow, b.desktopGlow, t)!,
      platinum: Color.lerp(a.platinum, b.platinum, t)!,
      platinumLight: Color.lerp(a.platinumLight, b.platinumLight, t)!,
      platinumDark: Color.lerp(a.platinumDark, b.platinumDark, t)!,
      bevelLight: Color.lerp(a.bevelLight, b.bevelLight, t)!,
      bevelDark: Color.lerp(a.bevelDark, b.bevelDark, t)!,
      bevelDarker: Color.lerp(a.bevelDarker, b.bevelDarker, t)!,
      outline: Color.lerp(a.outline, b.outline, t)!,
      control: Color.lerp(a.control, b.control, t)!,
      controlFace: Color.lerp(a.controlFace, b.controlFace, t)!,
      paper: Color.lerp(a.paper, b.paper, t)!,
      paperDim: Color.lerp(a.paperDim, b.paperDim, t)!,
      divider: Color.lerp(a.divider, b.divider, t)!,
      text: Color.lerp(a.text, b.text, t)!,
      textSecondary: Color.lerp(a.textSecondary, b.textSecondary, t)!,
      textTertiary: Color.lerp(a.textTertiary, b.textTertiary, t)!,
      highlight: Color.lerp(a.highlight, b.highlight, t)!,
      highlightDark: Color.lerp(a.highlightDark, b.highlightDark, t)!,
      highlightMid: Color.lerp(a.highlightMid, b.highlightMid, t)!,
      highlightContainer: Color.lerp(
        a.highlightContainer,
        b.highlightContainer,
        t,
      )!,
      onHighlight: Color.lerp(a.onHighlight, b.onHighlight, t)!,
      highlightFaceTop: Color.lerp(a.highlightFaceTop, b.highlightFaceTop, t)!,
      highlightFaceMiddle: Color.lerp(
        a.highlightFaceMiddle,
        b.highlightFaceMiddle,
        t,
      )!,
      highlightFaceBottom: Color.lerp(
        a.highlightFaceBottom,
        b.highlightFaceBottom,
        t,
      )!,
      thumbTop: Color.lerp(a.thumbTop, b.thumbTop, t)!,
      thumbBottom: Color.lerp(a.thumbBottom, b.thumbBottom, t)!,
      hatch: Color.lerp(a.hatch, b.hatch, t)!,
      shade: Color.lerp(a.shade, b.shade, t)!,
      glow: Color.lerp(a.glow, b.glow, t)!,
      markLabel: Color.lerp(a.markLabel, b.markLabel, t)!,
      iconPage: Color.lerp(a.iconPage, b.iconPage, t)!,
      iconFold: Color.lerp(a.iconFold, b.iconFold, t)!,
      iconLine: Color.lerp(a.iconLine, b.iconLine, t)!,
      titleBoxDark: Color.lerp(a.titleBoxDark, b.titleBoxDark, t)!,
      titleBoxLight: Color.lerp(a.titleBoxLight, b.titleBoxLight, t)!,
      binderRingLight: Color.lerp(a.binderRingLight, b.binderRingLight, t)!,
      binderRingDark: Color.lerp(a.binderRingDark, b.binderRingDark, t)!,
      pixelOutline: Color.lerp(a.pixelOutline, b.pixelOutline, t)!,
      tones: mix(a.tones, b.tones),
      illustration: RetroDesktopIllustrationColors.lerp(
        a.illustration,
        b.illustration,
        t,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RetroDesktopColors &&
          brightness == other.brightness &&
          desktop == other.desktop &&
          desktopThreadLight == other.desktopThreadLight &&
          desktopThreadDark == other.desktopThreadDark &&
          desktopGlow == other.desktopGlow &&
          platinum == other.platinum &&
          platinumLight == other.platinumLight &&
          platinumDark == other.platinumDark &&
          bevelLight == other.bevelLight &&
          bevelDark == other.bevelDark &&
          bevelDarker == other.bevelDarker &&
          outline == other.outline &&
          control == other.control &&
          controlFace == other.controlFace &&
          paper == other.paper &&
          paperDim == other.paperDim &&
          divider == other.divider &&
          text == other.text &&
          textSecondary == other.textSecondary &&
          textTertiary == other.textTertiary &&
          highlight == other.highlight &&
          highlightDark == other.highlightDark &&
          highlightMid == other.highlightMid &&
          highlightContainer == other.highlightContainer &&
          onHighlight == other.onHighlight &&
          highlightFaceTop == other.highlightFaceTop &&
          highlightFaceMiddle == other.highlightFaceMiddle &&
          highlightFaceBottom == other.highlightFaceBottom &&
          thumbTop == other.thumbTop &&
          thumbBottom == other.thumbBottom &&
          hatch == other.hatch &&
          shade == other.shade &&
          glow == other.glow &&
          markLabel == other.markLabel &&
          iconPage == other.iconPage &&
          iconFold == other.iconFold &&
          iconLine == other.iconLine &&
          titleBoxDark == other.titleBoxDark &&
          titleBoxLight == other.titleBoxLight &&
          binderRingLight == other.binderRingLight &&
          binderRingDark == other.binderRingDark &&
          pixelOutline == other.pixelOutline &&
          listEquals(tones, other.tones) &&
          illustration == other.illustration;

  @override
  int get hashCode => Object.hashAll([
    brightness,
    desktop,
    desktopThreadLight,
    desktopThreadDark,
    desktopGlow,
    platinum,
    platinumLight,
    platinumDark,
    bevelLight,
    bevelDark,
    bevelDarker,
    outline,
    control,
    controlFace,
    paper,
    paperDim,
    divider,
    text,
    textSecondary,
    textTertiary,
    highlight,
    highlightDark,
    highlightMid,
    highlightContainer,
    onHighlight,
    highlightFaceTop,
    highlightFaceMiddle,
    highlightFaceBottom,
    thumbTop,
    thumbBottom,
    hatch,
    shade,
    glow,
    markLabel,
    iconPage,
    iconFold,
    iconLine,
    titleBoxDark,
    titleBoxLight,
    binderRingLight,
    binderRingDark,
    pixelOutline,
    Object.hashAll(tones),
    illustration,
  ]);
}

/// The inks the period's pictures draw with: the thirteen tones of a pixel sky, its weather, what stands under it,
/// and the alert pictures. A preset sets them; [RetroDesktopColors.from] keeps the classic preset's.
@immutable
class RetroDesktopIllustrationColors {
  /// Creates a [RetroDesktopIllustrationColors].
  ///
  /// [sky] is kept as given, not copied: it must not be changed afterwards.
  const RetroDesktopIllustrationColors({
    required this.sky,
    required this.cloud,
    required this.cloudLow,
    required this.cloudLit,
    required this.cloudLitLow,
    required this.cloudNight,
    required this.cloudNightLow,
    required this.sun,
    required this.sunset,
    required this.moon,
    required this.star,
    required this.rain,
    required this.tower,
    required this.skyLine,
    required this.sea,
    this.caution = const Color(0xffffcc33),
    this.stop = const Color(0xffdd2222),
    this.note = const Color(0xff3333aa),
  });

  /// The thirteen tones of a pixel sky, from its top down. Not to be changed
  /// once given.
  final List<Color> sky;

  /// A day cloud.
  final Color cloud;

  /// A day cloud's shaded foot.
  final Color cloudLow;

  /// A sunlit cloud.
  final Color cloudLit;

  /// A sunlit cloud's foot.
  final Color cloudLitLow;

  /// A night cloud.
  final Color cloudNight;

  /// A night cloud's foot.
  final Color cloudNightLow;

  /// The sun.
  final Color sun;

  /// The setting sun.
  final Color sunset;

  /// The moon.
  final Color moon;

  /// A star.
  final Color star;

  /// The rain.
  final Color rain;

  /// The tower on the skyline.
  final Color tower;

  /// The skyline.
  final Color skyLine;

  /// The sea.
  final Color sea;

  /// The caution triangle's yellow, in the alert pictures.
  final Color caution;

  /// The stop sign's red, in the alert pictures.
  final Color stop;

  /// The blue of the note balloon's mark and of the tick, in the alert pictures.
  final Color note;

  /// The same inks with the named ones replaced; a [sky] given here is copied.
  RetroDesktopIllustrationColors copyWith({
    List<Color>? sky,
    Color? cloud,
    Color? cloudLow,
    Color? cloudLit,
    Color? cloudLitLow,
    Color? cloudNight,
    Color? cloudNightLow,
    Color? sun,
    Color? sunset,
    Color? moon,
    Color? star,
    Color? rain,
    Color? tower,
    Color? skyLine,
    Color? sea,
    Color? caution,
    Color? stop,
    Color? note,
  }) => RetroDesktopIllustrationColors(
    sky: sky == null ? this.sky : List.unmodifiable(sky),
    cloud: cloud ?? this.cloud,
    cloudLow: cloudLow ?? this.cloudLow,
    cloudLit: cloudLit ?? this.cloudLit,
    cloudLitLow: cloudLitLow ?? this.cloudLitLow,
    cloudNight: cloudNight ?? this.cloudNight,
    cloudNightLow: cloudNightLow ?? this.cloudNightLow,
    sun: sun ?? this.sun,
    sunset: sunset ?? this.sunset,
    moon: moon ?? this.moon,
    star: star ?? this.star,
    rain: rain ?? this.rain,
    tower: tower ?? this.tower,
    skyLine: skyLine ?? this.skyLine,
    sea: sea ?? this.sea,
    caution: caution ?? this.caution,
    stop: stop ?? this.stop,
    note: note ?? this.note,
  );

  /// Interpolates every ink, and the sky tone by tone.
  static RetroDesktopIllustrationColors lerp(
    RetroDesktopIllustrationColors a,
    RetroDesktopIllustrationColors b,
    double t,
  ) {
    if (t == 0) return a;
    if (t == 1) return b;
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    final n = a.sky.length > b.sky.length ? a.sky.length : b.sky.length;
    return RetroDesktopIllustrationColors(
      sky: List.unmodifiable([
        for (var i = 0; i < n; i++)
          Color.lerp(
            i < a.sky.length ? a.sky[i] : null,
            i < b.sky.length ? b.sky[i] : null,
            t,
          )!,
      ]),
      cloud: mix(a.cloud, b.cloud),
      cloudLow: mix(a.cloudLow, b.cloudLow),
      cloudLit: mix(a.cloudLit, b.cloudLit),
      cloudLitLow: mix(a.cloudLitLow, b.cloudLitLow),
      cloudNight: mix(a.cloudNight, b.cloudNight),
      cloudNightLow: mix(a.cloudNightLow, b.cloudNightLow),
      sun: mix(a.sun, b.sun),
      sunset: mix(a.sunset, b.sunset),
      moon: mix(a.moon, b.moon),
      star: mix(a.star, b.star),
      rain: mix(a.rain, b.rain),
      tower: mix(a.tower, b.tower),
      skyLine: mix(a.skyLine, b.skyLine),
      sea: mix(a.sea, b.sea),
      caution: mix(a.caution, b.caution),
      stop: mix(a.stop, b.stop),
      note: mix(a.note, b.note),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RetroDesktopIllustrationColors &&
          listEquals(sky, other.sky) &&
          cloud == other.cloud &&
          cloudLow == other.cloudLow &&
          cloudLit == other.cloudLit &&
          cloudLitLow == other.cloudLitLow &&
          cloudNight == other.cloudNight &&
          cloudNightLow == other.cloudNightLow &&
          sun == other.sun &&
          sunset == other.sunset &&
          moon == other.moon &&
          star == other.star &&
          rain == other.rain &&
          tower == other.tower &&
          skyLine == other.skyLine &&
          sea == other.sea &&
          caution == other.caution &&
          stop == other.stop &&
          note == other.note;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(sky),
    cloud,
    cloudLow,
    cloudLit,
    cloudLitLow,
    cloudNight,
    cloudNightLow,
    sun,
    sunset,
    moon,
    star,
    rain,
    tower,
    skyLine,
    sea,
    caution,
    stop,
    note,
  );
}

/// One preset by day or by night: what a designer picks. Everything else in [RetroDesktopColors] is worked out from these, in
/// [_Palette._colors], so no colour lives outside a seed.
class _Seed {
  const _Seed({
    required this.desk,
    required this.deskA,
    required this.deskB,
    required this.deskGlow,
    required this.plat,
    required this.plat2,
    required this.plat3,
    required this.hi,
    required this.lo,
    required this.lo2,
    required this.edge,
    required this.ctl,
    required this.ctlFace,
    required this.paper,
    required this.paper2,
    required this.rule,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.hl,
    required this.hlDeep,
    required this.hlMid,
    required this.hlTint,
    required this.hlInk,
    required this.hlFaceTop,
    required this.hlFaceBot,
    required this.thumbTop,
    required this.thumbBot,
    required this.shade,
    required this.markLabel,
    required this.outline,
    this.tones = _dayTones,
    this.sky = _daySky,
    this.art = _dayArt,
    this.hue,
    this.saturation = 1,
  });
  final Color desk, deskA, deskB, deskGlow;
  final Color plat, plat2, plat3, hi, lo, lo2, edge, ctl, ctlFace;
  final Color paper, paper2, rule, ink, ink2, ink3;
  final Color hl, hlDeep, hlMid, hlTint, hlInk, hlFaceTop, hlFaceBot;
  final Color thumbTop, thumbBot, shade, markLabel, outline;
  final List<Color> tones, sky, art;

  /// The art's tones, turned to this hue and scaled by [saturation]. The classic preset leaves it alone.
  final double? hue;
  final double saturation;
}

// The two pixel pictures' inks, by day and by night. A preset turns them to its hue.
const List<Color> _dayTones = [
  Color(0xFFE9E8FB),
  Color(0xFFBDBCE0),
  Color(0xFF8E8DB9),
  Color(0xFF6D69BF),
  Color(0xFF3F3C96),
];
const List<Color> _nightTones = [
  Color(0xFFA5A4D6),
  Color(0xFF7675AE),
  Color(0xFF565587),
  Color(0xFF443F94),
  Color(0xFF2C2A6E),
];
const List<Color> _daySky = [
  Color(0xFF8887B0),
  Color(0xFF807FA9),
  Color(0xFF9594BC),
  Color(0xFFAAA9CF),
  Color(0xFFBDBCE0),
  Color(0xFFD2D1F0),
  Color(0xFFE2E1F8),
  Color(0xFFB4AFE6),
  Color(0xFF6D69BF),
  Color(0xFF44419A),
  Color(0xFF2F2D78),
  Color(0xFF2C2B6C),
  Color(0xFF2E2D66),
];
const List<Color> _nightSky = [
  Color(0xFF3B3A5F),
  Color(0xFF363559),
  Color(0xFF403F67),
  Color(0xFF4C4B78),
  Color(0xFF5A5989),
  Color(0xFF6A699E),
  Color(0xFF7776AE),
  Color(0xFF5F5AA8),
  Color(0xFF3B3786),
  Color(0xFF27255F),
  Color(0xFF1C1B4A),
  Color(0xFF1B1A44),
  Color(0xFF1D1C44),
];
// cloud, its foot; lit cloud, its foot; night cloud, its foot; sun, set, moon, star, rain, tower, sky line, sea.
const List<Color> _dayArt = [
  Color(0xFF6C6B95),
  Color(0xFF55547E),
  Color(0xFFFFFFFF),
  Color(0xFFCFCEE9),
  Color(0xFF4A4982),
  Color(0xFF3A3970),
  Color(0xFFFFFFFF),
  Color(0xFFFFFFFF),
  Color(0xFFF4F3FF),
  Color(0xFFFFFFFF),
  Color(0xFFE6E4FF),
  Color(0xFFF4F3FF),
  Color(0xFF14142A),
  Color(0x9E0D0C2C),
];
const List<Color> _nightArt = [
  Color(0xFF55547E),
  Color(0xFF424167),
  Color(0xFFC9C8E6),
  Color(0xFF9C9BC4),
  Color(0xFF38375F),
  Color(0xFF2B2A4E),
  Color(0xFFF1F0FF),
  Color(0xFFB9B4FF),
  Color(0xFFE9E8FF),
  Color(0xFFD9D8FF),
  Color(0xFFC9C6FF),
  Color(0xFFD6D5EE),
  Color(0xFF14142A),
  Color(0x9E0D0C2C),
];

Color _mix(Color a, Color b, double k) => Color.lerp(a, b, k)!;

// The machine grey's tone bounds a derived palette keeps (RetroDesktopThemeData.from): the period's light platinum by
// day, its graphite by night.
const double _dayMachineTone = 85, _nightMachineTone = 34;

Color _turn(Color c, double? hue, double saturation) {
  if (hue == null) return c;
  final h = HSLColor.fromColor(c);
  return h
      .withHue(hue)
      .withSaturation((h.saturation * saturation).clamp(0.0, 1.0))
      .toColor();
}

/// One preset, designed for day and for night.
class _Palette {
  _Palette(_Seed d, _Seed n)
    : day = _colors(d, false),
      night = _colors(n, true);
  final RetroDesktopColors day, night;

  /// The one place the colour rules live.
  static RetroDesktopColors _colors(_Seed s, bool dark) {
    List<Color> art(List<Color> xs) =>
        List.unmodifiable([for (final x in xs) _turn(x, s.hue, s.saturation)]);
    final a = art(s.art);
    return RetroDesktopColors(
      brightness: dark ? Brightness.dark : Brightness.light,
      desktop: s.desk,
      desktopThreadLight: s.deskA,
      desktopThreadDark: s.deskB,
      desktopGlow: s.deskGlow,
      platinum: s.plat,
      platinumLight: s.plat2,
      platinumDark: s.plat3,
      bevelLight: s.hi,
      bevelDark: s.lo,
      bevelDarker: s.lo2,
      outline: s.edge,
      control: s.ctl,
      controlFace: s.ctlFace,
      paper: s.paper,
      paperDim: s.paper2,
      divider: s.rule,
      text: s.ink,
      textSecondary: s.ink2,
      textTertiary: s.ink3,
      highlight: s.hl,
      highlightDark: s.hlDeep,
      highlightMid: s.hlMid,
      highlightContainer: s.hlTint,
      onHighlight: s.hlInk,
      highlightFaceTop: s.hlFaceTop,
      highlightFaceMiddle: s.hl,
      highlightFaceBottom: s.hlFaceBot,
      thumbTop: s.thumbTop,
      thumbBottom: s.thumbBot,
      hatch: s.ink.withValues(alpha: dark ? .78 : .8),
      shade: s.shade,
      glow: dark ? s.hl.withValues(alpha: .6) : s.hl.withValues(alpha: 0),
      markLabel: s.markLabel,
      iconPage: dark ? _mix(s.plat2, s.hi, .1) : s.paper,
      iconFold: dark ? _mix(s.hi, s.ink3, .1) : s.plat3,
      iconLine: dark ? _mix(s.ink3, s.hi, .3) : s.lo,
      titleBoxDark: dark ? s.plat3 : s.plat3,
      titleBoxLight: dark ? _mix(s.plat2, s.hi, .5) : s.hi,
      binderRingLight: dark ? _mix(s.ink3, s.hi, .3) : s.hi,
      binderRingDark: dark ? _mix(s.hi, s.plat2, .5) : s.lo,
      pixelOutline: s.outline,
      tones: art(s.tones),
      illustration: RetroDesktopIllustrationColors(
        sky: art(s.sky),
        cloud: a[0],
        cloudLow: a[1],
        cloudLit: a[2],
        cloudLitLow: a[3],
        cloudNight: a[4],
        cloudNightLow: a[5],
        sun: a[6],
        sunset: a[7],
        moon: a[8],
        star: a[9],
        rain: a[10],
        tower: a[11],
        skyLine: a[12],
        sea: a[13],
      ),
    );
  }
}

const _plumShade = Color(0xFF0C0A32);
const _black = Color(0xFF000000);

// The classic preset: desktop greys and a confident indigo by day, graphite with the indigo lit as a lamp by night.
final _Palette _classic = _Palette(
  const _Seed(
    desk: Color(0xFF5E62A3),
    deskA: Color(0x16FFFFFF),
    deskB: Color(0x240A082E),
    deskGlow: Color(0x1FFFFFFF),
    plat: Color(0xFFDDDDDD),
    plat2: Color(0xFFE9E9E9),
    plat3: Color(0xFFCBCBCB),
    hi: Color(0xFFFFFFFF),
    lo: Color(0xFF9A9A9A),
    lo2: Color(0xFF6E6E74),
    edge: Color(0xFF262626),
    ctl: Color(0xFF262626),
    ctlFace: Color(0xFFFFFFFF),
    paper: Color(0xFFFFFFFF),
    paper2: Color(0xFFF2F2F5),
    rule: Color(0xFFE3E3E8),
    ink: Color(0xFF141418),
    ink2: Color(0xFF4A4A52),
    ink3: Color(0xFF55555E),
    hl: Color(0xFF4B3FD6),
    hlDeep: Color(0xFF3427A8),
    hlMid: Color(0xFFB7B1FF),
    hlTint: Color(0xFFDCDAFF),
    hlInk: Color(0xFFFFFFFF),
    hlFaceTop: Color(0xFF6458EC),
    hlFaceBot: Color(0xFF4236C8),
    thumbTop: Color(0xFFCFCAFF),
    thumbBot: Color(0xFFA59DFF),
    shade: _plumShade,
    markLabel: Color(0xFFFFFFFF),
    outline: Color(0xFF141418),
  ),
  const _Seed(
    desk: Color(0xFF2C2C5A),
    deskA: Color(0x12A39DFF),
    deskB: Color(0x4D000000),
    deskGlow: Color(0x337C74FF),
    plat: Color(0xFF2E2F36),
    plat2: Color(0xFF393A42),
    plat3: Color(0xFF24252B),
    hi: Color(0xFF50515B),
    lo: Color(0xFF141418),
    lo2: Color(0xFF0D0D10),
    edge: Color(0xFF050507),
    ctl: Color(0xFF84848F),
    ctlFace: Color(0xFF1C1C22),
    paper: Color(0xFF1C1C22),
    paper2: Color(0xFF23232B),
    rule: Color(0xFF2E2E36),
    ink: Color(0xFFEDEDF2),
    ink2: Color(0xFFB9B9C4),
    ink3: Color(0xFFA3A3AF),
    hl: Color(0xFFA39DFF),
    hlDeep: Color(0xFF7067F2),
    hlMid: Color(0xFF4C468F),
    hlTint: Color(0xFF35316B),
    hlInk: Color(0xFF100C33),
    hlFaceTop: Color(0xFFB9B4FF),
    hlFaceBot: Color(0xFF9189FB),
    thumbTop: Color(0xFFA7A1FF),
    thumbBot: Color(0xFF7E75F6),
    shade: _black,
    markLabel: _black,
    outline: Color(0xFFB9B8DE),
    tones: _nightTones,
    sky: _nightSky,
    art: _nightArt,
  ),
);

// Lagoon: a cool grey on a deep teal desktop; at night the lamp is a cyan over black water.
final _Palette _lagoon = _Palette(
  const _Seed(
    desk: Color(0xFF2F7F86),
    deskA: Color(0x16FFFFFF),
    deskB: Color(0x24002A30),
    deskGlow: Color(0x1FFFFFFF),
    plat: Color(0xFFDBDEDF),
    plat2: Color(0xFFE7EAEB),
    plat3: Color(0xFFC8CCCE),
    hi: Color(0xFFFFFFFF),
    lo: Color(0xFF93999B),
    lo2: Color(0xFF666D70),
    edge: Color(0xFF222627),
    ctl: Color(0xFF222627),
    ctlFace: Color(0xFFFFFFFF),
    paper: Color(0xFFFFFFFF),
    paper2: Color(0xFFEFF4F5),
    rule: Color(0xFFDFE6E8),
    ink: Color(0xFF101517),
    ink2: Color(0xFF42494C),
    ink3: Color(0xFF4F575A),
    hl: Color(0xFF00626F),
    hlDeep: Color(0xFF004854),
    hlMid: Color(0xFF8FD3DA),
    hlTint: Color(0xFFCDEBEE),
    hlInk: Color(0xFFFFFFFF),
    hlFaceTop: Color(0xFF0B7C8A),
    hlFaceBot: Color(0xFF005864),
    thumbTop: Color(0xFFBDEAEE),
    thumbBot: Color(0xFF7CCFD8),
    shade: Color(0xFF00232A),
    markLabel: Color(0xFFFFFFFF),
    outline: Color(0xFF101517),
    hue: 186,
    saturation: .9,
  ),
  const _Seed(
    desk: Color(0xFF13353D),
    deskA: Color(0x125FD3E0),
    deskB: Color(0x4D000000),
    deskGlow: Color(0x332AA5B4),
    plat: Color(0xFF2B3235),
    plat2: Color(0xFF363E41),
    plat3: Color(0xFF22282A),
    hi: Color(0xFF4C5558),
    lo: Color(0xFF121618),
    lo2: Color(0xFF0B0E0F),
    edge: Color(0xFF040607),
    ctl: Color(0xFF7F8C90),
    ctlFace: Color(0xFF192023),
    paper: Color(0xFF192023),
    paper2: Color(0xFF202A2D),
    rule: Color(0xFF2A3437),
    ink: Color(0xFFEAF0F1),
    ink2: Color(0xFFB5C2C5),
    ink3: Color(0xFFA0AEB2),
    hl: Color(0xFF5FD3E0),
    hlDeep: Color(0xFF2AA5B4),
    hlMid: Color(0xFF2C6E78),
    hlTint: Color(0xFF1E4A52),
    hlInk: Color(0xFF06262B),
    hlFaceTop: Color(0xFF82E0EA),
    hlFaceBot: Color(0xFF45C2D0),
    thumbTop: Color(0xFF7FDDE8),
    thumbBot: Color(0xFF3BB7C6),
    shade: _black,
    markLabel: _black,
    outline: Color(0xFFA9DCE2),
    tones: _nightTones,
    sky: _nightSky,
    art: _nightArt,
    hue: 186,
    saturation: .9,
  ),
);

// Berry: a warm pink grey on a mulberry desktop; at night a rose lamp over a wine-black desk.
final _Palette _berry = _Palette(
  const _Seed(
    desk: Color(0xFF8C4A6E),
    deskA: Color(0x16FFFFFF),
    deskB: Color(0x242E0018),
    deskGlow: Color(0x1FFFFFFF),
    plat: Color(0xFFDFDADC),
    plat2: Color(0xFFEAE6E8),
    plat3: Color(0xFFCDC7CA),
    hi: Color(0xFFFFFFFF),
    lo: Color(0xFF9B9497),
    lo2: Color(0xFF6F686B),
    edge: Color(0xFF282325),
    ctl: Color(0xFF282325),
    ctlFace: Color(0xFFFFFFFF),
    paper: Color(0xFFFFFFFF),
    paper2: Color(0xFFF6F1F3),
    rule: Color(0xFFE9E2E5),
    ink: Color(0xFF181215),
    ink2: Color(0xFF4E454A),
    ink3: Color(0xFF5A5157),
    hl: Color(0xFFA81C57),
    hlDeep: Color(0xFF7F1241),
    hlMid: Color(0xFFF0A8C6),
    hlTint: Color(0xFFF8D9E6),
    hlInk: Color(0xFFFFFFFF),
    hlFaceTop: Color(0xFFC62F70),
    hlFaceBot: Color(0xFF96164B),
    thumbTop: Color(0xFFF7C3D8),
    thumbBot: Color(0xFFEE93B8),
    shade: Color(0xFF2E0018),
    markLabel: Color(0xFFFFFFFF),
    outline: Color(0xFF181215),
    hue: 332,
    saturation: .85,
  ),
  const _Seed(
    desk: Color(0xFF4D223C),
    deskA: Color(0x12FF8FBC),
    deskB: Color(0x4D000000),
    deskGlow: Color(0x33C62F70),
    plat: Color(0xFF33292F),
    plat2: Color(0xFF3F343A),
    plat3: Color(0xFF281F25),
    hi: Color(0xFF5A4C54),
    lo: Color(0xFF171014),
    lo2: Color(0xFF0E0A0C),
    edge: Color(0xFF060405),
    ctl: Color(0xFF93838C),
    ctlFace: Color(0xFF211A1E),
    paper: Color(0xFF211A1E),
    paper2: Color(0xFF2A2126),
    rule: Color(0xFF362B31),
    ink: Color(0xFFF2ECEF),
    ink2: Color(0xFFC7BAC1),
    ink3: Color(0xFFB7A9B0),
    hl: Color(0xFFFF8FBC),
    hlDeep: Color(0xFFD9528D),
    hlMid: Color(0xFF7A3355),
    hlTint: Color(0xFF4F2238),
    hlInk: Color(0xFF2E0618),
    hlFaceTop: Color(0xFFFFADCF),
    hlFaceBot: Color(0xFFF778A9),
    thumbTop: Color(0xFFFFA8CB),
    thumbBot: Color(0xFFEC6FA2),
    shade: _black,
    markLabel: _black,
    outline: Color(0xFFE2B8CB),
    tones: _nightTones,
    sky: _nightSky,
    art: _nightArt,
    hue: 332,
    saturation: .85,
  ),
);

// Marmalade: a warm stone grey on a burnt amber desktop; at night an amber lamp over a brown-black desk.
final _Palette _marmalade = _Palette(
  const _Seed(
    desk: Color(0xFFA9683A),
    deskA: Color(0x16FFFFFF),
    deskB: Color(0x24301200),
    deskGlow: Color(0x1FFFFFFF),
    plat: Color(0xFFDFDBD3),
    plat2: Color(0xFFEAE7E0),
    plat3: Color(0xFFCCC7BD),
    hi: Color(0xFFFFFFFF),
    lo: Color(0xFF9B968C),
    lo2: Color(0xFF6F6A60),
    edge: Color(0xFF282520),
    ctl: Color(0xFF282520),
    ctlFace: Color(0xFFFFFFFF),
    paper: Color(0xFFFFFFFF),
    paper2: Color(0xFFF6F3EE),
    rule: Color(0xFFE8E3DA),
    ink: Color(0xFF181510),
    ink2: Color(0xFF4D483E),
    ink3: Color(0xFF59534A),
    hl: Color(0xFF9E3B06),
    hlDeep: Color(0xFF7A2C04),
    hlMid: Color(0xFFF5BE8E),
    hlTint: Color(0xFFF8E0CB),
    hlInk: Color(0xFFFFFFFF),
    hlFaceTop: Color(0xFFBC500F),
    hlFaceBot: Color(0xFF8C3404),
    thumbTop: Color(0xFFF9CFA9),
    thumbBot: Color(0xFFF2AC6E),
    shade: Color(0xFF301200),
    markLabel: Color(0xFFFFFFFF),
    outline: Color(0xFF181510),
    hue: 28,
    saturation: .9,
  ),
  const _Seed(
    desk: Color(0xFF462A15),
    deskA: Color(0x12FFB066),
    deskB: Color(0x4D000000),
    deskGlow: Color(0x33BC500F),
    plat: Color(0xFF33302B),
    plat2: Color(0xFF3F3B35),
    plat3: Color(0xFF282520),
    hi: Color(0xFF5A554D),
    lo: Color(0xFF171510),
    lo2: Color(0xFF0E0C0A),
    edge: Color(0xFF060504),
    ctl: Color(0xFF938E84),
    ctlFace: Color(0xFF211E1A),
    paper: Color(0xFF211E1A),
    paper2: Color(0xFF2A2620),
    rule: Color(0xFF36322B),
    ink: Color(0xFFF3EFE8),
    ink2: Color(0xFFC8C2B7),
    ink3: Color(0xFFB7B1A5),
    hl: Color(0xFFFFB066),
    hlDeep: Color(0xFFE08A3A),
    hlMid: Color(0xFF7A4F22),
    hlTint: Color(0xFF4F3319),
    hlInk: Color(0xFF2B1400),
    hlFaceTop: Color(0xFFFFC689),
    hlFaceBot: Color(0xFFF79D4C),
    thumbTop: Color(0xFFFFC28A),
    thumbBot: Color(0xFFEC9548),
    shade: _black,
    markLabel: _black,
    outline: Color(0xFFE6CDB2),
    tones: _nightTones,
    sky: _nightSky,
    art: _nightArt,
    hue: 28,
    saturation: .9,
  ),
);

// Slate: the plainest, a neutral grey with a blue-black highlight on a storm ground; at night a pale steel lamp on charcoal.
final _Palette _slate = _Palette(
  const _Seed(
    desk: Color(0xFF5F6B76),
    deskA: Color(0x16FFFFFF),
    deskB: Color(0x24101820),
    deskGlow: Color(0x1FFFFFFF),
    plat: Color(0xFFDCDDDE),
    plat2: Color(0xFFE8E9EA),
    plat3: Color(0xFFCACBCD),
    hi: Color(0xFFFFFFFF),
    lo: Color(0xFF979A9D),
    lo2: Color(0xFF6A6D70),
    edge: Color(0xFF242628),
    ctl: Color(0xFF242628),
    ctlFace: Color(0xFFFFFFFF),
    paper: Color(0xFFFFFFFF),
    paper2: Color(0xFFF1F2F4),
    rule: Color(0xFFE1E3E6),
    ink: Color(0xFF121416),
    ink2: Color(0xFF45494E),
    ink3: Color(0xFF52565B),
    hl: Color(0xFF37475A),
    hlDeep: Color(0xFF232F3D),
    hlMid: Color(0xFFA9B6C4),
    hlTint: Color(0xFFD6DEE6),
    hlInk: Color(0xFFFFFFFF),
    hlFaceTop: Color(0xFF4A5C72),
    hlFaceBot: Color(0xFF2E3C4D),
    thumbTop: Color(0xFFD0D9E3),
    thumbBot: Color(0xFFA7B5C5),
    shade: Color(0xFF101820),
    markLabel: Color(0xFFFFFFFF),
    outline: Color(0xFF121416),
    hue: 212,
    saturation: .35,
  ),
  const _Seed(
    desk: Color(0xFF2A323C),
    deskA: Color(0x12B4C6DC),
    deskB: Color(0x4D000000),
    deskGlow: Color(0x33546A84),
    plat: Color(0xFF2D2F33),
    plat2: Color(0xFF383A3F),
    plat3: Color(0xFF232528),
    hi: Color(0xFF4F5157),
    lo: Color(0xFF131416),
    lo2: Color(0xFF0C0D0E),
    edge: Color(0xFF040506),
    ctl: Color(0xFF85878E),
    ctlFace: Color(0xFF1B1C1F),
    paper: Color(0xFF1B1C1F),
    paper2: Color(0xFF232529),
    rule: Color(0xFF2D2F33),
    ink: Color(0xFFECEDEF),
    ink2: Color(0xFFB8BAC0),
    ink3: Color(0xFFA4A6AD),
    hl: Color(0xFFB4C6DC),
    hlDeep: Color(0xFF7F97B4),
    hlMid: Color(0xFF46576B),
    hlTint: Color(0xFF33414F),
    hlInk: Color(0xFF10202F),
    hlFaceTop: Color(0xFFCAD8E8),
    hlFaceBot: Color(0xFF9DB2CB),
    thumbTop: Color(0xFFC3D2E3),
    thumbBot: Color(0xFF90A6C0),
    shade: _black,
    markLabel: _black,
    outline: Color(0xFFBCC6D2),
    tones: _nightTones,
    sky: _nightSky,
    art: _nightArt,
    hue: 212,
    saturation: .35,
  ),
);

// Lime: a sage grey on a lime-green desktop with a deep lime highlight; at night a lime lamp over a moss-black desk.
final _Palette _lime = _Palette(
  const _Seed(
    desk: Color(0xFF5F8A1E),
    deskA: Color(0x16FFFFFF),
    deskB: Color(0x240E2400),
    deskGlow: Color(0x1FFFFFFF),
    plat: Color(0xFFDCDED8),
    plat2: Color(0xFFE8EAE4),
    plat3: Color(0xFFC9CCC4),
    hi: Color(0xFFFFFFFF),
    lo: Color(0xFF979B92),
    lo2: Color(0xFF6A6F65),
    edge: Color(0xFF23261F),
    ctl: Color(0xFF23261F),
    ctlFace: Color(0xFFFFFFFF),
    paper: Color(0xFFFFFFFF),
    paper2: Color(0xFFF1F4EC),
    rule: Color(0xFFE1E6DA),
    ink: Color(0xFF12150E),
    ink2: Color(0xFF454B3F),
    ink3: Color(0xFF4E5447),
    hl: Color(0xFF3A6608),
    hlDeep: Color(0xFF2B4C05),
    hlMid: Color(0xFFBFE29B),
    hlTint: Color(0xFFE0F1CC),
    hlInk: Color(0xFFFFFFFF),
    hlFaceTop: Color(0xFF4A7A0E),
    hlFaceBot: Color(0xFF335A07),
    thumbTop: Color(0xFFD4ECB8),
    thumbBot: Color(0xFFABD585),
    shade: Color(0xFF0E2400),
    markLabel: Color(0xFFFFFFFF),
    outline: Color(0xFF12150E),
    hue: 86,
    saturation: .8,
  ),
  const _Seed(
    desk: Color(0xFF203A14),
    deskA: Color(0x12B2DE76),
    deskB: Color(0x4D000000),
    deskGlow: Color(0x3388BE45),
    plat: Color(0xFF2D302A),
    plat2: Color(0xFF383C35),
    plat3: Color(0xFF232620),
    hi: Color(0xFF4E524A),
    lo: Color(0xFF131510),
    lo2: Color(0xFF0C0E0A),
    edge: Color(0xFF040503),
    ctl: Color(0xFF858B7E),
    ctlFace: Color(0xFF1B1E18),
    paper: Color(0xFF1B1E18),
    paper2: Color(0xFF23271F),
    rule: Color(0xFF2D3129),
    ink: Color(0xFFEDF0E9),
    ink2: Color(0xFFBAC0B3),
    ink3: Color(0xFFA5AC9E),
    hl: Color(0xFFB2DE76),
    hlDeep: Color(0xFF88BE45),
    hlMid: Color(0xFF4A6A2A),
    hlTint: Color(0xFF33481E),
    hlInk: Color(0xFF152700),
    hlFaceTop: Color(0xFFC6EA94),
    hlFaceBot: Color(0xFF9CCF5A),
    thumbTop: Color(0xFFBFE38B),
    thumbBot: Color(0xFF8CC24B),
    shade: _black,
    markLabel: _black,
    outline: Color(0xFFC4DBAE),
    tones: _nightTones,
    sky: _nightSky,
    art: _nightArt,
    hue: 96,
    saturation: .8,
  ),
);

/// A line height on the whole-pixel grid: Flutter ceils a paragraph's height where Blink keeps fractions.
double _exact(double size, double px) => px / size;

/// Type. Two families and a mono: Jersey 15 is the system face (chrome, heads, numerals), Atkinson the reading face, Atkinson
/// Mono only where numbers must align. Jersey has one weight: write no `fontWeight` on it, it does nothing.
class RetroDesktopTextTheme {
  RetroDesktopTextTheme._(
    this.colors,
    this.desk, [
    this.typeface = const RetroDesktopTypeface(),
  ]) : chrome = _font(
         _px(20, 22, colors.text),
         typeface.chromeFamily,
         typeface.fallback,
       ),
       small = _font(
         _px(20, 24, colors.text),
         typeface.chromeFamily,
         typeface.fallback,
       ),
       sub = _font(
         _px(24, 28, colors.text),
         typeface.chromeFamily,
         typeface.fallback,
       ),
       head = _font(
         desk ? _px(34, 30, colors.text) : _px(30, 28, colors.text),
         typeface.chromeFamily,
         typeface.fallback,
       ),
       big = _font(
         _px(30, 28, colors.text),
         typeface.chromeFamily,
         typeface.fallback,
       ),
       title = _font(
         desk ? _px(56, 48, colors.text) : _px(40, 36, colors.text),
         typeface.chromeFamily,
         typeface.fallback,
       ),
       body = _font(
         _tx(16, 22, FontWeight.w400, colors.text),
         typeface.bodyFamily,
         typeface.fallback,
       ),
       row = _font(
         _tx(16, 22, FontWeight.w600, colors.text),
         typeface.bodyFamily,
         typeface.fallback,
       ),
       read = _font(
         _tx(17, 28, FontWeight.w400, colors.text),
         typeface.bodyFamily,
         typeface.fallback,
       ),
       note = _font(
         _tx(14, 20, FontWeight.w400, colors.textSecondary),
         typeface.bodyFamily,
         typeface.fallback,
       ),
       caption = _font(
         _tx(14, 20, FontWeight.w600, colors.textSecondary),
         typeface.bodyFamily,
         typeface.fallback,
       ),
       meta = _font(
         _tx(14, 20, FontWeight.w400, colors.textTertiary),
         typeface.bodyFamily,
         typeface.fallback,
       ),
       figure = _font(
         _mo(14, 20, FontWeight.w600, colors.text),
         typeface.monoFamily,
         typeface.fallback,
       );

  /// The color palette used by this scope.
  final RetroDesktopColors colors;

  /// The faces the styles are set in.
  final RetroDesktopTypeface typeface;
  static TextStyle _font(
    TextStyle style,
    String family,
    List<String> fallback,
  ) => style.copyWith(
    fontFamily: retroDesktopFontFamily(family),
    fontFamilyFallback: fallback.isEmpty ? null : fallback,
  );

  /// Whether the styles are a desk's (from 1024 wide up), not a phone's.
  final bool desk;

  /// Jersey 15 at 20, for title bars, buttons, tabs and menus.
  final TextStyle chrome;

  /// Jersey 15 at 20, for section heads.
  final TextStyle small;

  /// Jersey 15 at 24, for section heads.
  final TextStyle sub;

  /// Jersey 15 at 30, for a stat.
  final TextStyle big;

  /// Jersey 15 at 30 to 34, for a page's sentence.
  final TextStyle head;

  /// Jersey 15 at 40 to 56, for a document's title.
  final TextStyle title;

  /// Atkinson at 16.
  final TextStyle body;

  /// Atkinson at 16 semi-bold, for rows.
  final TextStyle row;

  /// Atkinson at 17 on 28, to read.
  final TextStyle read;

  /// Atkinson at 14, for a note.
  final TextStyle note;

  /// Atkinson at 14 semi-bold, for labels.
  final TextStyle caption;

  /// Atkinson at 14, for what is quietest.
  final TextStyle meta;

  /// Atkinson Mono, 14: values that must align.
  final TextStyle figure;

  /// Jersey 15 at any size, for a part's one numeral.
  TextStyle pixel(double size, double lineHeight, {Color? color}) => _font(
    _px(size, lineHeight, color ?? colors.text),
    typeface.chromeFamily,
    typeface.fallback,
  );

  /// Atkinson at any size.
  TextStyle text(
    double size,
    double lineHeight, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    FontStyle? style,
  }) => _font(
    _tx(
      size,
      lineHeight,
      weight,
      color ?? colors.text,
    ).copyWith(fontStyle: style),
    typeface.bodyFamily,
    typeface.fallback,
  );

  /// Atkinson Mono at any size.
  TextStyle mono(
    double size,
    double lineHeight, {
    FontWeight weight = FontWeight.w400,
    Color? color,
  }) => _font(
    _mo(size, lineHeight, weight, color ?? colors.text),
    typeface.monoFamily,
    typeface.fallback,
  );

  // `fontWeight` is pinned: the face has one weight and the engine must never be asked to fake another.
  static TextStyle _px(double size, double lineHeight, Color color) =>
      TextStyle(
        inherit: false,
        fontFamily: 'Jersey15',
        fontSize: size,
        height: _exact(size, lineHeight),
        fontWeight: FontWeight.w400,
        color: color,
        textBaseline: TextBaseline.alphabetic,
        leadingDistribution: TextLeadingDistribution.even,
        decoration: TextDecoration.none,
      );

  static TextStyle _tx(
    double size,
    double lineHeight,
    FontWeight weight,
    Color color,
  ) => TextStyle(
    inherit: false,
    fontFamily: 'AtkinsonNext',
    fontSize: size,
    height: _exact(size, lineHeight),
    fontWeight: weight,
    color: color,
    textBaseline: TextBaseline.alphabetic,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );

  static TextStyle _mo(
    double size,
    double lineHeight,
    FontWeight weight,
    Color color,
  ) => TextStyle(
    inherit: false,
    fontFamily: 'AtkinsonMono',
    fontSize: size,
    height: _exact(size, lineHeight),
    fontWeight: weight,
    color: color,
    textBaseline: TextBaseline.alphabetic,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );
}

/// What `RetroDesktopTheme.of(context)` returns.
@immutable
class RetroDesktopThemeData with Diagnosticable {
  RetroDesktopThemeData._(
    this.id,
    this._palette,
    this.colors,
    this.page,
    this.width, {
    this._components = const RetroDesktopComponentThemes(),
    this.motion = RetroDesktopMotion.still,
    this.appearance = RetroDesktopAppearance.platinum,
    this._density,
    this.typeface = const RetroDesktopTypeface(),
    this._focus,
  }) : textTheme = RetroDesktopTextTheme._(
         colors,
         width >= retroDesktopDeskWidth,
         typeface,
       );

  /// Derives a readable desktop palette from the app's primary colour.
  factory RetroDesktopThemeData.from({
    required Color primary,
    required Brightness brightness,
    Color? surface,
  }) {
    final colors = RetroDesktopColors.from(
      primary: primary,
      brightness: brightness,
      surface: surface,
    );
    return RetroDesktopThemeData._('custom', _classic, colors, colors, 0);
  }

  /// Periwinkle desktop with an indigo highlight, by day and by night.
  factory RetroDesktopThemeData.classic([
    Brightness brightness = Brightness.light,
  ]) => preset('classic', brightness);

  /// Teal desktop and highlight, by day and by night.
  factory RetroDesktopThemeData.lagoon([
    Brightness brightness = Brightness.light,
  ]) => preset('lagoon', brightness);

  /// Plum desktop with a raspberry highlight, by day and by night.
  factory RetroDesktopThemeData.berry([
    Brightness brightness = Brightness.light,
  ]) => preset('berry', brightness);

  /// Amber desktop with a burnt-orange highlight, by day and by night.
  factory RetroDesktopThemeData.marmalade([
    Brightness brightness = Brightness.light,
  ]) => preset('marmalade', brightness);

  /// A quieter blue-grey desktop, by day and by night.
  factory RetroDesktopThemeData.slate([
    Brightness brightness = Brightness.light,
  ]) => preset('slate', brightness);

  /// Lime-green desktop with a deep lime highlight, a lime lamp by night.
  factory RetroDesktopThemeData.lime([
    Brightness brightness = Brightness.light,
  ]) => preset('lime', brightness);

  /// Which preset this is (`classic`, `lagoon`, ...).
  final String id;
  final _Palette _palette;

  /// Current colours: on a highlighted surface, its own.
  final RetroDesktopColors colors;

  /// The page's colours, even on a highlighted surface.
  final RetroDesktopColors page;

  /// The resolved text styles for this theme.
  final RetroDesktopTextTheme textTheme;

  /// The width in logical pixels.
  final double width;

  /// The preset ids, the default first. Each is designed in light and dark.
  static const List<String> presets = <String>[
    'classic',
    'lagoon',
    'berry',
    'marmalade',
    'slate',
    'lime',
  ];

  /// The six presets as ui_core's [RawNamedPalette]s, for an app's palette picker: each one's id is its preset's (one
  /// of [presets]), its label the preset's name, its swatches the desk, the highlight and the platinum, by day and by
  /// night. [RetroDesktopThemeData.preset] with the id gives its theme, and `RetroDesktopHost` takes one as its
  /// `palette`.
  ///
  /// ```dart
  /// RetroDesktopThemeData.preset(RetroDesktopThemeData.palettes[2].id, Brightness.dark)
  /// ```
  static final List<RawNamedPalette> palettes = [
    for (final id in presets)
      RawNamedPalette(
        id: id,
        label: '${id[0].toUpperCase()}${id.substring(1)}',
        swatches: _swatches(_palettes[id]!.day),
        darkSwatches: _swatches(_palettes[id]!.night),
      ),
  ];

  static List<Color> _swatches(RetroDesktopColors c) => [
    c.desktop,
    c.highlight,
    c.platinum,
  ];

  static final Map<String, _Palette> _palettes = {
    'classic': _classic,
    'lagoon': _lagoon,
    'berry': _berry,
    'marmalade': _marmalade,
    'slate': _slate,
    'lime': _lime,
  };
  static final Map<(String, Brightness), RetroDesktopThemeData> _cache = {};

  /// The theme for preset [id] in [brightness]; an unknown id throws. The theme file's call.
  static RetroDesktopThemeData preset(String id, Brightness brightness) {
    final palette = _palettes[id];
    if (palette == null) {
      throw ArgumentError.value(
        id,
        'id',
        'not a Retro Desktop preset (${presets.join(', ')})',
      );
    }
    return _cache[(id, brightness)] ??= () {
      final c = brightness == Brightness.dark ? palette.night : palette.day;
      return RetroDesktopThemeData._(id, palette, c, c, 0);
    }();
  }

  /// The same theme, its type set for [width].
  RetroDesktopThemeData atWidth(double width) => width == this.width
      ? this
      : RetroDesktopThemeData._(
          id,
          _palette,
          colors,
          page,
          width,
          components: _components,
          motion: motion,
          focus: _focus,
          appearance: appearance,
          density: _density,
          typeface: typeface,
        );

  /// The stubs' page title and body text.
  TextStyle get h1 => textTheme.head;

  /// The main content shown beneath the heading.
  TextStyle get body => textTheme.body;

  /// True from 1024 wide up: the tiled desktop.
  bool get desk => width >= retroDesktopDeskWidth;

  /// Day or night, as its [colors] are.
  Brightness get brightness => colors.brightness;

  /// The palette for what stands on the highlight: a selected row, the default button, today.
  RetroDesktopThemeData get onHighlight {
    final c = page;
    final on = c.onHighlight;
    return RetroDesktopThemeData._(
      id,
      _palette,
      RetroDesktopColors(
        brightness: c.brightness,
        desktop: c.desktop,
        desktopThreadLight: c.desktopThreadLight,
        desktopThreadDark: c.desktopThreadDark,
        desktopGlow: c.desktopGlow,
        platinum: c.highlight,
        platinumLight: c.highlight,
        platinumDark: c.highlightDark,
        bevelLight: c.bevelLight,
        bevelDark: c.highlightDark,
        bevelDarker: on,
        outline: c.outline,
        control: on,
        controlFace: c.controlFace,
        paper: c.highlight,
        paperDim: c.highlight,
        divider: on.withValues(alpha: .35),
        text: on,
        textSecondary: on,
        textTertiary: on,
        highlight: on,
        highlightDark: on,
        highlightMid: c.highlightMid,
        highlightContainer: c.highlightContainer,
        onHighlight: c.highlight,
        highlightFaceTop: c.highlightFaceTop,
        highlightFaceMiddle: c.highlightFaceMiddle,
        highlightFaceBottom: c.highlightFaceBottom,
        thumbTop: c.thumbTop,
        thumbBottom: c.thumbBottom,
        hatch: on,
        shade: c.shade,
        glow: c.glow,
        markLabel: c.markLabel,
        iconPage: c.iconPage,
        iconFold: c.iconFold,
        iconLine: c.iconLine,
        titleBoxDark: c.titleBoxDark,
        titleBoxLight: c.titleBoxLight,
        binderRingLight: c.binderRingLight,
        binderRingDark: c.binderRingDark,
        pixelOutline: on,
        tones: c.tones,
        illustration: c.illustration,
      ),
      c,
      width,
      components: _components,
      motion: motion,
      focus: _focus,
      appearance: appearance,
      density: _density,
      typeface: typeface,
    );
  }

  /// Which desktop the parts draw: Chisel (the 95-era PC) or Platinum (the
  /// late-90s Mac, the default). It sets the corners ([shapes]), the edges,
  /// the pressed face and the focus ring.
  final RetroDesktopAppearance appearance;

  /// Whether the parts draw the Chisel appearance.
  bool get chisel => appearance == RetroDesktopAppearance.chisel;

  /// The [appearance]'s outlines by role, for a part drawn in the look's hand. A
  /// component theme still sets one part's own shape.
  ///
  /// The shapes are the period's: [RetroDesktopBorder]s, drawn on the pixel grid,
  /// square or rounded by a few pixels as the appearance says. A component
  /// theme's or a `style:`'s shape is bound to them too: any other
  /// [OutlinedBorder] (a stadium, a large radius) is drawn smooth and off the
  /// pixel grid, and no longer looks like this look.
  ///
  /// Retro Desktop opens none of ui_core's `RawShapeScheme`: every value is
  /// fixed by the pixel law, and [appearance] is the choice it offers.
  ///
  /// | Value | Retro Desktop's | Why it is fixed |
  /// |---|---|---|
  /// | Corner steps | Platinum: buttons 4, the rest square; Chisel: square | The period drew a corner as a whole-pixel stair or not at all; the appearance, not a radius, says which. |
  /// | Corner style | a pixel stair (Platinum's buttons), square elsewhere | A 1-bit-era raster draws a stair; a round, a bevel or a concave corner is drawn smooth, off the grid. |
  /// | full | a circle (the radio) | Exclusive choice is a circle in both appearances. |
  /// | stroke | 1 (2 for a default button's ring and Platinum's focus) | Whole pixels only: a 1.5 px rule anti-aliases into a grey the look never shows. |
  /// | depth | the appearance's 1 to 2 px bevels, a 2 px window shadow | The bevel is pixel art per appearance; a multiplier blurs it, and the two appearances are its whole-pixel choices. |
  /// | A part's own corners | fixed: a style's `corners` are not taken | Corners are each appearance's pixel art (Platinum's stair, Chisel's square); a corner of one part's own would break the bevel's light. |
  RetroDesktopShapes get shapes => RetroDesktopShapes.forAppearance(appearance);

  /// The look's line widths, for a part drawn in its hand: whole pixels, fixed by the pixel law (see [shapes]).
  RetroDesktopStrokes get strokes => RetroDesktopStrokes.standard;

  final RetroDesktopDensity? _density;

  /// How much room the parts give their contents; unless the app chose one,
  /// the platform's ([RetroDesktopDensity.adaptivePlatformDensity]). Touch
  /// targets keep their floor.
  RetroDesktopDensity get density =>
      _density ?? RetroDesktopDensity.adaptivePlatformDensity;

  /// The faces the type is set in. The sizes are the look's; the reader's
  /// text scale applies on top.
  final RetroDesktopTypeface typeface;

  // Every part's component theme, set through the flat `…Theme:` arguments of [copyWith].
  final RetroDesktopComponentThemes _components;

  /// The look's timings: instant ([RetroDesktopMotion.still]), as the period's desktops were. Part of the look, not a
  /// setting; Reduce Motion is honoured wherever anything moves.
  final RetroDesktopMotion motion;

  // The page change of the Material theme the look builds: [retroDesktopPageTransitions], or a fade in place where a
  // motion with a travel stands (the look's own tests set one).
  Map<TargetPlatform, PageTransitionsBuilder> get _pageTransitions =>
      motion == RetroDesktopMotion.still
      ? retroDesktopPageTransitions
      : rawSwipeBack({
          for (final platform in TargetPlatform.values)
            platform: _RetroDesktopPageTransitions(motion),
        });

  /// The keyboard focus outline in the current surface's ink.
  final RetroDesktopFocusRing? _focus;

  /// The keyboard focus ring tokens: Platinum's accent ring outside the part,
  /// as wide as the heavy stroke, or Chisel's dotted rectangle inside its face.
  RetroDesktopFocusRing get focus =>
      _focus ??
      switch (appearance) {
        RetroDesktopAppearance.platinum => RetroDesktopFocusRing(
          color: colors.highlight,
          width: strokes.heavy,
          gap: 1,
        ),
        RetroDesktopAppearance.chisel => RetroDesktopFocusRing(
          color: colors.text,
          width: 1,
          gap: 3,
          inside: true,
          dotted: true,
        ),
      };

  /// The class of the available window width, ui_core's (Material's breakpoints: compact under 600, medium to 840,
  /// expanded to 1200, large to 1600, extra large beyond).
  RawWindowSizeClass get window => RawWindowSizeClass.fromWidth(width);

  /// Returns a theme with the requested values replaced.
  RetroDesktopThemeData copyWith({
    RetroDesktopColors? colors,
    RetroDesktopColors? page,
    RetroDesktopFocusRing? focus,
    RetroDesktopAppearance? appearance,
    RetroDesktopDensity? density,
    RetroDesktopTypeface? typeface,
    RetroDesktopStyle? defaultButtonTheme,
    RetroDesktopStyle? buttonTheme,
    RetroDesktopStyle? textButtonTheme,
    RetroDesktopStyle? iconButtonTheme,
    RetroDesktopStyle? checkboxTheme,
    RetroDesktopStyle? radioTheme,
    RetroDesktopStyle? switchTheme,
    RetroDesktopStyle? textFieldTheme,
    RetroDesktopStyle? chipTheme,
    RetroDesktopStyle? sliderTheme,
    RetroDesktopStyle? segmentedButtonTheme,
    RetroDesktopStyle? cardTheme,
    RetroDesktopStyle? dialogTheme,
    RetroDesktopStyle? sheetTheme,
    RetroDesktopStyle? menuTheme,
    RetroDesktopStyle? snackBarTheme,
    RetroDesktopStyle? tooltipTheme,
    RetroDesktopStyle? badgeTheme,
    RetroDesktopStyle? avatarTheme,
    RetroDesktopStyle? optionTheme,
    RetroDesktopStyle? stepperTheme,
    RetroDesktopStyle? datePickerTheme,
    RetroDesktopStyle? timePickerTheme,
    RetroDesktopStyle? appBarTheme,
    RetroDesktopStyle? navigationBarTheme,
    RetroDesktopStyle? tabBarTheme,
    RetroDesktopStyle? listTileTheme,
    RetroDesktopStyle? disclosureTheme,
    RetroDesktopStyle? progressTheme,
    RetroDesktopStyle? noticeTheme,
    RetroDesktopStyle? dividerTheme,
    RetroDesktopStyle? chartTheme,
    RetroDesktopStyle? toolbarTheme,
    RetroDesktopStyle? wellTheme,
    RetroDesktopStyle? windowTheme,
  }) => RetroDesktopThemeData._(
    id,
    _palette,
    colors ?? this.colors,
    page ?? colors ?? this.page,
    width,
    components: _components.copyWith(
      defaultButton: defaultButtonTheme,
      button: buttonTheme,
      textButton: textButtonTheme,
      iconButton: iconButtonTheme,
      checkbox: checkboxTheme,
      radio: radioTheme,
      switchTheme: switchTheme,
      textField: textFieldTheme,
      chip: chipTheme,
      slider: sliderTheme,
      segmentedButton: segmentedButtonTheme,
      card: cardTheme,
      dialog: dialogTheme,
      sheet: sheetTheme,
      menu: menuTheme,
      snackBar: snackBarTheme,
      tooltip: tooltipTheme,
      badge: badgeTheme,
      avatar: avatarTheme,
      option: optionTheme,
      stepper: stepperTheme,
      datePicker: datePickerTheme,
      timePicker: timePickerTheme,
      appBar: appBarTheme,
      navigationBar: navigationBarTheme,
      tabBar: tabBarTheme,
      listTile: listTileTheme,
      disclosure: disclosureTheme,
      progress: progressTheme,
      notice: noticeTheme,
      divider: dividerTheme,
      chart: chartTheme,
      window: windowTheme,
      well: wellTheme,
      toolbar: toolbarTheme,
    ),
    motion: motion,
    focus: focus ?? _focus,
    appearance: appearance ?? this.appearance,
    density: density ?? _density,
    typeface: typeface ?? this.typeface,
  );

  /// Blends palettes, size and every component style.
  RetroDesktopThemeData lerp(RetroDesktopThemeData? other, double t) {
    if (other == null || t == 0) return this;
    if (t == 1) return other;
    return RetroDesktopThemeData._(
      t < .5 ? id : other.id,
      t < .5 ? _palette : other._palette,
      RetroDesktopColors.lerp(colors, other.colors, t),
      RetroDesktopColors.lerp(page, other.page, t),
      lerpDouble(width, other.width, t)!,
      components: RetroDesktopComponentThemes.lerp(
        _components,
        other._components,
        t,
      ),
      motion: RetroDesktopMotion.lerp(motion, other.motion, t),
      focus: _focus == null && other._focus == null
          ? null
          : RetroDesktopFocusRing.lerp(focus, other.focus, t),
      appearance: t < .5 ? appearance : other.appearance,
      density: t < .5 ? _density : other._density,
      typeface: t < .5 ? typeface : other.typeface,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RetroDesktopThemeData &&
          id == other.id &&
          colors == other.colors &&
          page == other.page &&
          width == other.width &&
          _components == other._components &&
          motion == other.motion &&
          focus == other.focus &&
          appearance == other.appearance &&
          _density == other._density &&
          typeface == other.typeface;
  @override
  int get hashCode => Object.hash(
    id,
    colors,
    page,
    width,
    _components,
    motion,
    focus,
    appearance,
    _density,
    typeface,
  );
  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('id', id));
    properties.add(
      EnumProperty<RetroDesktopAppearance>('appearance', appearance),
    );
    properties.add(DoubleProperty('width', width));
    properties.add(DiagnosticsProperty<RetroDesktopColors>('colors', colors));
    properties.add(DiagnosticsProperty<RetroDesktopMotion>('motion', motion));
  }

  /// Appearance of the appBar component.
  RetroDesktopStyle get appBarTheme => _components.appBar;

  /// Appearance of the navigationBar component.
  RetroDesktopStyle get navigationBarTheme => _components.navigationBar;

  /// Appearance of the tabBar component.
  RetroDesktopStyle get tabBarTheme => _components.tabBar;

  /// Appearance of the listTile component.
  RetroDesktopStyle get listTileTheme => _components.listTile;

  /// Appearance of the disclosure component.
  RetroDesktopStyle get disclosureTheme => _components.disclosure;

  /// Appearance of the progress component.
  RetroDesktopStyle get progressTheme => _components.progress;

  /// Appearance of the notice component.
  RetroDesktopStyle get noticeTheme => _components.notice;

  /// Appearance of the divider component.
  RetroDesktopStyle get dividerTheme => _components.divider;

  /// Appearance of the chart component.
  RetroDesktopStyle get chartTheme => _components.chart;

  /// The toolbar appearance.
  RetroDesktopStyle get toolbarTheme => _components.toolbar;

  /// The well appearance.
  RetroDesktopStyle get wellTheme => _components.well;

  /// The window appearance.
  RetroDesktopStyle get windowTheme => _components.window;

  /// Appearance of the actButton component.
  RetroDesktopStyle get defaultButtonTheme => _components.defaultButton;

  /// Appearance of the lineButton component.
  RetroDesktopStyle get buttonTheme => _components.button;

  /// Appearance of the quietButton component.
  RetroDesktopStyle get textButtonTheme => _components.textButton;

  /// Appearance of the iconButton component.
  RetroDesktopStyle get iconButtonTheme => _components.iconButton;

  /// Appearance of the checkbox component.
  RetroDesktopStyle get checkboxTheme => _components.checkbox;

  /// Appearance of the radio component.
  RetroDesktopStyle get radioTheme => _components.radio;

  /// Appearance of the switchTheme component.
  RetroDesktopStyle get switchTheme => _components.switchTheme;

  /// Appearance of the textField component.
  RetroDesktopStyle get textFieldTheme => _components.textField;

  /// Appearance of the chip component.
  RetroDesktopStyle get chipTheme => _components.chip;

  /// Appearance of the slider component.
  RetroDesktopStyle get sliderTheme => _components.slider;

  /// Appearance of the segmentedButton component.
  RetroDesktopStyle get segmentedButtonTheme => _components.segmentedButton;

  /// Appearance of the card component.
  RetroDesktopStyle get cardTheme => _components.card;

  /// Appearance of the dialog component.
  RetroDesktopStyle get dialogTheme => _components.dialog;

  /// Appearance of the sheet component.
  RetroDesktopStyle get sheetTheme => _components.sheet;

  /// Appearance of the menu component.
  RetroDesktopStyle get menuTheme => _components.menu;

  /// Appearance of the snackBar component.
  RetroDesktopStyle get snackBarTheme => _components.snackBar;

  /// Appearance of the tooltip component.
  RetroDesktopStyle get tooltipTheme => _components.tooltip;

  /// Appearance of the badge component.
  RetroDesktopStyle get badgeTheme => _components.badge;

  /// Appearance of the avatar component.
  RetroDesktopStyle get avatarTheme => _components.avatar;

  /// Appearance of the option component.
  RetroDesktopStyle get optionTheme => _components.option;

  /// Appearance of the stepper component.
  RetroDesktopStyle get stepperTheme => _components.stepper;

  /// Appearance of the datePicker component.
  RetroDesktopStyle get datePickerTheme => _components.datePicker;

  /// Appearance of the timePicker component.
  RetroDesktopStyle get timePickerTheme => _components.timePicker;
}

/// [theme] with [motion]: Retro Desktop's own tests time its parts in motions an app does not set (the look is
/// instant). Not exported.
@visibleForTesting
RetroDesktopThemeData retroDesktopThemeWith(
  RetroDesktopThemeData theme, {
  required RetroDesktopMotion motion,
}) => RetroDesktopThemeData._(
  theme.id,
  theme._palette,
  theme.colors,
  theme.page,
  theme.width,
  components: theme._components,
  motion: motion,
  focus: theme._focus,
  appearance: theme.appearance,
  density: theme._density,
  typeface: theme.typeface,
);

class _RetroDesktopScope extends InheritedTheme {
  const _RetroDesktopScope({required this.data, required super.child});
  final RetroDesktopThemeData data;
  @override
  Widget wrap(BuildContext context, Widget child) =>
      _RetroDesktopScope(data: data, child: child);
  @override
  bool updateShouldNotify(_RetroDesktopScope old) => old.data != data;
}

/// Installs Retro Desktop under MaterialApp, CupertinoApp or WidgetsApp.
/// Captured inherited themes preserve nested palettes across overlays and routes.
///
/// ```dart
/// RetroDesktopTheme(data: RetroDesktopThemeData.classic(), child: page)
/// ```
class RetroDesktopTheme extends StatelessWidget {
  /// Styles [child] with [data].
  const RetroDesktopTheme({super.key, required this.data, required this.child});

  /// The palette and component themes.
  final RetroDesktopThemeData data;

  /// The subtree to style.
  final Widget child;

  /// The nearest installed theme, or null.
  static RetroDesktopThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RetroDesktopScope>()?.data;

  /// The nearest installed theme, else the look's default (classic, by day) at the screen's width, as `Theme.of`
  /// falls back: a part built above the theme (a text field's selection handles in the root overlay, when the theme
  /// sits under the app's home rather than in its builder) still draws. [maybeOf] gives null there.
  static RetroDesktopThemeData of(BuildContext context) {
    final installed = maybeOf(context);
    if (installed != null) return installed;
    final width = MediaQuery.maybeSizeOf(context)?.width;
    return width == null ? _default : _default.atWidth(width);
  }

  static final RetroDesktopThemeData _default = RetroDesktopThemeData.classic();

  /// Preset constructor used by the catalog's emitted app theme file.
  static RetroDesktopThemeData preset(String id, Brightness brightness) =>
      RetroDesktopThemeData.preset(id, brightness);
  @override
  Widget build(BuildContext context) {
    // A menu lights the keyboard's row only when the last input was a key: follow the input from the start, so the
    // key that opens an app's first menu (Down on the bar's title, Space on a select) already counts. Followed only
    // once a menu asked, that key went by unseen and the menu opened with nothing lit.
    RetroDesktopLastInput.listen();
    Widget under = child;
    // The Material and Cupertino words the app gives none of come from the look (internal/platform_words.dart),
    // whatever its locale: a missing set never throws.
    final missing = <LocalizationsDelegate<Object>>[
      if (Localizations.of<MaterialLocalizations>(
            context,
            MaterialLocalizations,
          ) ==
          null)
        retroDesktopMaterialWords,
      if (Localizations.of<CupertinoLocalizations>(
            context,
            CupertinoLocalizations,
          ) ==
          null)
        retroDesktopCupertinoWords,
    ];
    if (missing.isNotEmpty) {
      // A Localizations sets the locale's reading direction below it; the
      // app's own Directionality (right to left under an English locale, say)
      // is kept.
      final direction = Directionality.maybeOf(context);
      final kept = direction == null
          ? under
          : Directionality(textDirection: direction, child: under);
      under = Localizations.maybeLocaleOf(context) == null
          ? Localizations(
              locale: const Locale('en'),
              delegates: [...missing, DefaultWidgetsLocalizations.delegate],
              child: kept,
            )
          : Localizations.override(
              context: context,
              delegates: missing,
              child: kept,
            );
    }
    // The look stands on ui_core's floors (40 square under a finger, 24 under a pointer) and declares them, as it
    // declares its spacing grid, so what reads the scope reads the look's. An app's own scope above stands.
    if (RawTapTargets.maybeOf(context) == null) {
      under = RawTapTargetScope(targets: RawTapTargets.fallback, child: under);
    }
    final scoped = data.atWidth(MediaQuery.sizeOf(context).width);
    return _RetroDesktopScope(
      data: scoped,
      child: Theme(
        // The host can use SDK Material, Cupertino, or WidgetsApp while an
        // emitted package uses a separate Material implementation internally.
        // ScrollBehavior crosses that boundary and retains host overrides.
        data: _material(
          scoped,
          ScrollConfiguration.of(context).getPlatform(context),
        ),
        child: ScrollConfiguration(
          behavior: _RetroDesktopScrollBehavior(
            ScrollConfiguration.of(context),
            scoped.page,
            scoped.shapes,
            scoped.chisel,
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: scoped.colors.text),
            child: DefaultTextStyle.merge(
              style: scoped.textTheme.body,
              // The look's spacing steps stand on a 2-pixel grid (RetroDesktopSpacing), which ui_core's spacing
              // check reads from here.
              child: RawSpacingScope(
                spacing: const RawSpacing(grid: 2),
                child: under,
              ),
            ),
          ),
        ),
      ),
    );
  }

  static ThemeData _material(
    RetroDesktopThemeData theme,
    TargetPlatform platform,
  ) {
    final c = theme.page;
    return ThemeData(
      useMaterial3: true,
      platform: platform,
      brightness: c.brightness,
      visualDensity: VisualDensity.standard,
      fontFamily: retroDesktopFontFamily(theme.typeface.bodyFamily),
      fontFamilyFallback: theme.typeface.fallback.isEmpty
          ? null
          : theme.typeface.fallback,
      scaffoldBackgroundColor: c.desktop,
      canvasColor: c.platinum,
      colorScheme: ColorScheme(
        brightness: c.brightness,
        primary: c.highlight,
        onPrimary: c.onHighlight,
        secondary: c.highlightDark,
        onSecondary: c.onHighlight,
        error: c.text,
        onError: c.paper,
        surface: c.platinum,
        onSurface: c.text,
      ),
      // A Material page route under the look changes as RetroDesktopPageRoute does, in place, on every platform: left
      // to the platform it slid in from the side or zoomed.
      pageTransitionsTheme: PageTransitionsTheme(
        builders: theme._pageTransitions,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      focusColor: Colors.transparent,
      splashColor: Colors.transparent,
      scrollbarTheme: ScrollbarThemeData(
        radius: theme.shapes.scrollbarTrackRadius,
        thickness: const WidgetStatePropertyAll(6),
        thumbColor: WidgetStatePropertyAll(c.highlight),
        trackColor: WidgetStatePropertyAll(c.platinum),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.text,
        selectionColor: c.highlightContainer,
        selectionHandleColor: c.highlight,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<RetroDesktopThemeData>('data', data));
  }
}

// Keep the app's input policy, but give every host the same desktop decoration.
class _RetroDesktopScrollBehavior extends ScrollBehavior {
  const _RetroDesktopScrollBehavior(
    this.delegate,
    this.colors,
    this.shapes,
    this.chisel,
  );
  final ScrollBehavior delegate;
  final RetroDesktopColors colors;
  final RetroDesktopShapes shapes;
  final bool chisel;

  @override
  TargetPlatform getPlatform(BuildContext context) =>
      delegate.getPlatform(context);
  @override
  Set<PointerDeviceKind> get dragDevices => delegate.dragDevices;
  @override
  Set<LogicalKeyboardKey> get pointerAxisModifiers =>
      delegate.pointerAxisModifiers;
  @override
  MultitouchDragStrategy getMultitouchDragStrategy(BuildContext context) =>
      delegate.getMultitouchDragStrategy(context);
  @override
  GestureVelocityTrackerBuilder velocityTrackerBuilder(BuildContext context) =>
      delegate.velocityTrackerBuilder(context);
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      delegate.getScrollPhysics(context);
  @override
  ScrollViewKeyboardDismissBehavior getKeyboardDismissBehavior(
    BuildContext context,
  ) => delegate.getKeyboardDismissBehavior(context);
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    // Calling the delegate preserves explicit scrollbars:false and platform visibility.
    final decorated = delegate.buildScrollbar(context, child, details);
    if (identical(decorated, child)) return child;
    final motion = RetroDesktopMotion.of(context);
    // A slim overlay in both appearances: a classic bar with arrow buttons would
    // take its width out of every scrollable. Platinum's thumb is the accent;
    // Chisel's is a grey square outlined in ink.
    return RawScrollbar(
      controller: details.controller,
      shape: chisel
          ? shapes.full.copyWith(side: BorderSide(color: colors.outline))
          : shapes.full,
      trackRadius: shapes.scrollbarTrackRadius,
      thickness: chisel ? 8 : 6,
      thumbColor: chisel ? colors.platinumDark : colors.highlight,
      trackColor: colors.platinum,
      trackBorderColor: colors.control,
      fadeDuration: motion.state,
      pressDuration: motion.press,
      child: child,
    );
  }

  @override
  bool shouldNotify(_RetroDesktopScrollBehavior oldDelegate) =>
      colors != oldDelegate.colors ||
      shapes != oldDelegate.shapes ||
      chisel != oldDelegate.chisel ||
      delegate != oldDelegate.delegate ||
      delegate.shouldNotify(oldDelegate.delegate);
}

/// Transitions between themes, with instant changes by default.
///
/// ```dart
/// AnimatedRetroDesktopTheme(data: RetroDesktopThemeData.berry(), child: page)
/// ```
class AnimatedRetroDesktopTheme extends StatelessWidget {
  /// Interpolates the theme for [child].
  const AnimatedRetroDesktopTheme({
    super.key,
    required this.data,
    required this.child,
    this.duration = Duration.zero,
    this.curve = Curves.linear,
    this.onEnd,
  });

  /// Target theme.
  final RetroDesktopThemeData data;

  /// Styled subtree.
  final Widget child;

  /// Transition duration; ignored under Reduce Motion.
  final Duration duration;

  /// Transition curve.
  final Curve curve;

  /// Called when the transition finishes.
  final VoidCallback? onEnd;
  @override
  Widget build(BuildContext context) =>
      TweenAnimationBuilder<RetroDesktopThemeData>(
        tween: RetroDesktopThemeDataTween(end: data),
        duration: RetroDesktopMotion.durationOf(context, duration),
        curve: curve,
        onEnd: onEnd,
        builder: (context, value, child) =>
            RetroDesktopTheme(data: value, child: child!),
        child: child,
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RetroDesktopThemeData>('data', data))
      ..add(
        DiagnosticsProperty<Duration>(
          'duration',
          duration,
          defaultValue: Duration.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<Curve>('curve', curve, defaultValue: Curves.linear),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onEnd', onEnd));
  }
}

/// A value tween for a complete Retro Desktop theme.
class RetroDesktopThemeDataTween extends Tween<RetroDesktopThemeData> {
  /// Interpolates from [begin] to [end].
  RetroDesktopThemeDataTween({super.begin, super.end});
  @override
  RetroDesktopThemeData lerp(double t) => (begin ?? end!).lerp(end, t);
}

/// Re-scopes everything under it to the highlight's palette: a selected row does this, so what stands in it reads.
///
/// ```dart
/// RetroDesktopOnHighlight(child: const Text('Selected item'))
/// ```
class RetroDesktopOnHighlight extends StatelessWidget {
  /// Creates a [RetroDesktopOnHighlight].
  const RetroDesktopOnHighlight({super.key, required this.child});

  /// The widget displayed inside this part.
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context).onHighlight;
    return _RetroDesktopScope(
      data: t,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: t.colors.text),
        child: IconTheme.merge(
          data: IconThemeData(color: t.colors.text),
          child: child,
        ),
      ),
    );
  }
}

/// Internal, not exported: [child] back in [data], the theme from outside a lit row, so a control in a chosen row keeps
/// its own face (on the highlight's theme a task's checkbox lost its paper and read as a hollow outline).
class RetroDesktopOffHighlight extends StatelessWidget {
  /// Puts [child] back in [data].
  const RetroDesktopOffHighlight({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme from outside the lit row.
  final RetroDesktopThemeData data;

  /// The control.
  final Widget child;
  @override
  Widget build(BuildContext context) => _RetroDesktopScope(
    data: data,
    child: DefaultTextStyle.merge(
      style: TextStyle(color: data.colors.text),
      child: IconTheme.merge(
        data: IconThemeData(color: data.colors.text),
        child: child,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<RetroDesktopThemeData>('data', data));
  }
}

/// Reads the Retro Desktop theme in scope from a context: `context.retroDesktopTheme`.
extension RetroDesktopThemeContext on BuildContext {
  /// Reads the current Retro Desktop theme.
  RetroDesktopThemeData get retroDesktopTheme => RetroDesktopTheme.of(this);
}

RetroDesktopColors _retroDesktopColorsFrom({
  required Color primary,
  required Brightness brightness,
  Color? surface,
}) {
  final base = RetroDesktopThemeData.classic(brightness).colors;
  final dark = brightness == Brightness.dark;
  final supplied = Color.alphaBlend(
    surface ?? base.platinum,
    dark ? const Color(0xff202020) : const Color(0xffdddddd),
  );
  // The machine's grey in the supplied colour's own hue, at the period's
  // lightness: by day no darker than tone 85, by night no lighter than 34.
  final own = RawHct.fromColor(supplied);
  final machine = dark
      ? (own.tone > _nightMachineTone
            ? own.withTone(_nightMachineTone).toColor()
            : supplied)
      : (own.tone < _dayMachineTone
            ? own.withTone(_dayMachineTone).toColor()
            : supplied);
  final paper = Color.lerp(
    machine,
    dark ? const Color(0xff000000) : const Color(0xffffffff),
    dark ? .5 : .9,
  )!;
  final ink = dark ? const Color(0xfffafafa) : const Color(0xff111111);
  final plat2 = Color.lerp(machine, paper, .3)!;
  final plat3 = Color.lerp(machine, ink, .12)!;
  final paper2 = Color.lerp(paper, machine, .35)!;
  // What is drawn on the machine's grounds reads on every one of them,
  // walked in its own hue (ui_core's palette maths).
  final grounds = [machine, plat2, plat3, paper, paper2];
  Color readable(Color value, {double ratio = 4.5}) =>
      RawPalette.readableTone(value, on: grounds, ratio: ratio);

  // The highlight reads as words on the grounds and carries black or white
  // words of its own: white by day, black by night.
  final lit = RawPalette.accentFill(
    readable(Color.alphaBlend(primary, machine)),
    brightness: brightness,
    darkInk: const Color(0xff000000),
  );
  final accent = lit.fill;
  Color mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

  final edge = readable(mix(ink, machine, .2), ratio: 3);
  return base.copyWith(
    desktop: mix(machine, accent, .16),
    desktopThreadLight: mix(machine, accent, .18),
    desktopThreadDark: mix(machine, accent, .10),
    desktopGlow: mix(machine, accent, .28),
    platinum: machine,
    platinumLight: plat2,
    platinumDark: plat3,
    bevelLight: mix(machine, const Color(0xffffffff), .75),
    bevelDark: mix(machine, const Color(0xff000000), .35),
    bevelDarker: mix(machine, const Color(0xff000000), .55),
    outline: edge,
    control: edge,
    controlFace: paper,
    paper: paper,
    paperDim: paper2,
    divider: mix(ink, paper, .7),
    text: ink,
    textSecondary: readable(mix(ink, paper, .15)),
    textTertiary: readable(mix(ink, paper, .3)),
    highlight: accent,
    highlightDark: accent,
    highlightMid: mix(accent, paper, .4),
    highlightContainer: mix(accent, paper, .85),
    onHighlight: lit.ink,
    highlightFaceTop: accent,
    highlightFaceMiddle: accent,
    highlightFaceBottom: accent,
    thumbTop: mix(machine, paper, .5),
    thumbBottom: machine,
    hatch: accent,
    glow: accent.withValues(alpha: .18),
    markLabel: machine,
    iconPage: paper,
    iconFold: machine,
    iconLine: mix(ink, paper, .35),
    titleBoxDark: mix(machine, paper, .5),
    titleBoxLight: mix(machine, ink, .2),
    binderRingLight: mix(machine, paper, .7),
    binderRingDark: mix(machine, ink, .45),
    pixelOutline: edge,
    tones: List.unmodifiable([
      for (final tone in base.tones) readable(tone, ratio: 3),
    ]),
  );
}

/// The look's page change on every platform, for your app's `ThemeData.pageTransitionsTheme`, Flutter's `MaterialApp`
/// or material_ui's: a `MaterialPageRoute` then changes as a [RetroDesktopPageRoute] does, in place and at once, where
/// the platform's slid in from the side or zoomed (on a Mac, the Cupertino slide). The look's own pages and raised
/// windows change this way already, and the Material theme the look builds carries it. On iOS the swipe back from
/// the screen's edge still pops a page (ui_core's [SwipeBackPageTransitionsBuilder] round the look's change):
/// the page follows the finger while it swipes, and stands in place otherwise.
///
/// ```dart
/// PageTransitionsTheme(builders: retroDesktopPageTransitions)
/// ```
const Map<TargetPlatform, PageTransitionsBuilder>
retroDesktopPageTransitions = {
  TargetPlatform.android: _RetroDesktopPageTransitions(
    RetroDesktopMotion.still,
  ),
  TargetPlatform.fuchsia: _RetroDesktopPageTransitions(
    RetroDesktopMotion.still,
  ),
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
    _RetroDesktopPageTransitions(RetroDesktopMotion.still),
  ),
  TargetPlatform.linux: _RetroDesktopPageTransitions(RetroDesktopMotion.still),
  TargetPlatform.macOS: _RetroDesktopPageTransitions(RetroDesktopMotion.still),
  TargetPlatform.windows: _RetroDesktopPageTransitions(
    RetroDesktopMotion.still,
  ),
};

// The look's page change for a Material page route: in place, at once by default; with a motion's travel, a fade over
// it, still in place. Equal for an equal motion, so the theme it stands in is the same from one build to the next.
class _RetroDesktopPageTransitions extends PageTransitionsBuilder {
  const _RetroDesktopPageTransitions(this.motion);

  final RetroDesktopMotion motion;

  @override
  Duration get transitionDuration => motion.travel;

  @override
  Duration get reverseTransitionDuration => motion.leave;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final still =
        (motion.travel == Duration.zero && motion.leave == Duration.zero) ||
        rawReduceMotionOf(context);
    return still
        ? child
        : FadeTransition(
            opacity: animation.drive(CurveTween(curve: motion.enter)),
            child: child,
          );
  }

  @override
  bool operator ==(Object other) =>
      other is _RetroDesktopPageTransitions && other.motion == motion;

  @override
  int get hashCode => motion.hashCode;
}
