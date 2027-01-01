// Retro Desktop's tokens: colours, type, motion and the theme. `RetroDesktopTheme.of(context)` is the only way in.
// Greys are the machine, white wells are your content, the highlight means the act and now, and nothing else is
// coloured.
import 'dart:math' as math;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'tokens.dart';
import 'fonts.dart';
import 'shapes.dart';
import 'desk.dart';
import 'merge.dart';
import 'component_themes.dart';
import 'glyphs.dart';
import 'behavior.dart';
import 'device.dart';
import 'parts/common.dart' show RetroDesktopLastInput;
import 'palette_swatch.dart' show RetroDesktopPaletteSwatch;

/// The width from which an app has its desktop layout, with the windows beside each other.
const double retroDesktopDeskWidth = 1024;

/// The colours of a theme.
///
/// [RetroDesktopColors.from] makes all of them from one accent colour. If you change them one by one: the desktop,
/// [paper], the text and the accent colour ([highlight]) can be any colour. The greys, the bevels and the outlines
/// belong together, from [bevelLight] to [bevelDarker] ever darker, so change them all or none.
@immutable
class RetroDesktopColors {
  /// Makes the colours from the accent colour [primary] and, if you give it, the colour of the windows, [surface].
  ///
  /// The colours of the pictures stay as they are in [RetroDesktopThemeData.classic].
  factory RetroDesktopColors.from({
    required Color primary,
    required Brightness brightness,
    Color? surface,
  }) => _retroDesktopColorsFrom(
    primary: primary,
    brightness: brightness,
    surface: surface,
  );

  /// The colours one by one. Don't change the list [tones] afterwards. Without [chartTones] the colours of charts are
  /// made from the accent colour.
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
    required this.controlSurface,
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
    required this.highlightSurfaceTop,
    required this.highlightSurfaceMiddle,
    required this.highlightSurfaceBottom,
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
    this._chartTones,
    required this.illustration,
  });

  /// Whether they are for light or for dark mode.
  final Brightness brightness;

  /// The desktop behind the windows.
  final Color desktop;

  /// The lighter colour of a pattern on the desktop.
  final Color desktopThreadLight;

  /// The darker colour of a pattern on the desktop.
  final Color desktopThreadDark;

  /// A lighter colour than the desktop, for an app to mark a place on it.
  final Color desktopGlow;

  /// The grey of windows.
  final Color platinum;

  /// The grey of raised surfaces, such as buttons.
  final Color platinumLight;

  /// The grey of pressed surfaces.
  final Color platinumDark;

  /// The bevel at the top and the start. It must be lighter than [bevelDark].
  final Color bevelLight;

  /// The bevel at the bottom and the end. It must be darker than [bevelLight] and lighter than [bevelDarker].
  final Color bevelDark;

  /// The darkest bevel.
  final Color bevelDarker;

  /// The border of a window.
  final Color outline;

  /// The border of a control.
  final Color control;

  /// The background of a checkbox and a radio button in [RetroDesktopAppearance.chisel].
  final Color controlSurface;

  /// The background of what one reads or types, such as fields, lists and documents.
  final Color paper;

  /// A darker background beside [paper].
  final Color paperDim;

  /// The lines between rows.
  final Color divider;

  /// Text.
  final Color text;

  /// Secondary text.
  final Color textSecondary;

  /// Text that matters less than [textSecondary].
  final Color textTertiary;

  /// The accent colour, for the main button, what is selected, and today.
  final Color highlight;

  /// A darker accent colour.
  final Color highlightDark;

  /// An accent colour between [highlight] and [highlightDark].
  final Color highlightMid;

  /// A light background in the accent colour, for something selected; it is dark in dark mode.
  final Color highlightContainer;

  /// Text and icons on [highlight].
  final Color onHighlight;

  /// The top of the main button's background.
  final Color highlightSurfaceTop;

  /// The middle of the main button's background.
  final Color highlightSurfaceMiddle;

  /// The bottom of the main button's background.
  final Color highlightSurfaceBottom;

  /// The top of a scroll bar's thumb.
  final Color thumbTop;

  /// The bottom of a scroll bar's thumb.
  final Color thumbBottom;

  /// The lines in the bars of a chart.
  final Color hatch;

  /// The shadow of a window.
  final Color shade;

  /// A glow in dark mode; it is transparent in light mode.
  final Color glow;

  /// The background of an icon's name on the desktop.
  final Color markLabel;

  /// The page of a document icon.
  final Color iconPage;

  /// The folded corner of a document icon.
  final Color iconFold;

  /// The lines on a document icon.
  final Color iconLine;

  /// The darker colour of a title bar's button, which it has while it is pressed. Otherwise it is between this and
  /// [titleBoxLight].
  final Color titleBoxDark;

  /// The lighter colour of a title bar's button.
  final Color titleBoxLight;

  /// The lighter colour of a binder ring.
  final Color binderRingLight;

  /// The darker colour of a binder ring.
  final Color binderRingDark;

  /// The outline of pixel pictures.
  final Color pixelOutline;

  /// The colours of pictures. Don't change the list; for charts, use [chartTones].
  final List<Color> tones;

  final List<Color>? _chartTones;

  /// The five colours of a chart's series. If you give none, they are made from the accent colour.
  List<Color> get chartTones {
    final given = _chartTones;
    if (given != null) return given;
    final dark = brightness == Brightness.dark;
    final hue = HSLColor.fromColor(highlight).hue;
    return List.unmodifiable([
      for (var index = 0; index < 5; index++)
        RawHct.fromColor(
          HSLColor.fromAHSL(
            1,
            (hue + index * 72) % 360,
            dark ? .65 : .75,
            dark ? .7 : .32,
          ).toColor(),
        ).withTone(dark ? 75 : 40).toColor(),
    ]);
  }

  /// The colours of the pixel sky, the weather and the warning pictures.
  final RetroDesktopIllustrationColors illustration;

  /// A copy with the given values replaced.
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
    Color? controlSurface,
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
    Color? highlightSurfaceTop,
    Color? highlightSurfaceMiddle,
    Color? highlightSurfaceBottom,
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
    List<Color>? chartTones,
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
    controlSurface: controlSurface ?? this.controlSurface,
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
    highlightSurfaceTop: highlightSurfaceTop ?? this.highlightSurfaceTop,
    highlightSurfaceMiddle:
        highlightSurfaceMiddle ?? this.highlightSurfaceMiddle,
    highlightSurfaceBottom:
        highlightSurfaceBottom ?? this.highlightSurfaceBottom,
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
    chartTones: chartTones == null
        ? _chartTones
        : List.unmodifiable(chartTones),
    illustration: illustration ?? this.illustration,
  );

  /// Between [a] and [b] at [t].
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
      controlSurface: Color.lerp(a.controlSurface, b.controlSurface, t)!,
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
      highlightSurfaceTop: Color.lerp(
        a.highlightSurfaceTop,
        b.highlightSurfaceTop,
        t,
      )!,
      highlightSurfaceMiddle: Color.lerp(
        a.highlightSurfaceMiddle,
        b.highlightSurfaceMiddle,
        t,
      )!,
      highlightSurfaceBottom: Color.lerp(
        a.highlightSurfaceBottom,
        b.highlightSurfaceBottom,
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
      chartTones: a._chartTones == null && b._chartTones == null
          ? null
          : mix(a.chartTones, b.chartTones),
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
          controlSurface == other.controlSurface &&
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
          highlightSurfaceTop == other.highlightSurfaceTop &&
          highlightSurfaceMiddle == other.highlightSurfaceMiddle &&
          highlightSurfaceBottom == other.highlightSurfaceBottom &&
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
          listEquals(_chartTones, other._chartTones) &&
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
    controlSurface,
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
    highlightSurfaceTop,
    highlightSurfaceMiddle,
    highlightSurfaceBottom,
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
    _chartTones == null ? null : Object.hashAll(_chartTones),
    illustration,
  ]);
}

/// The colours of the pixel sky, the weather and the warning pictures.
@immutable
class RetroDesktopIllustrationColors {
  /// The colours one by one. Don't change the list [sky] afterwards.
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

  /// The thirteen colours of the sky, for rain, clouds, sun, sunset and night.
  /// Don't change the list.
  final List<Color> sky;

  /// A dark cloud.
  final Color cloud;

  /// The bottom of a dark cloud.
  final Color cloudLow;

  /// A cloud in the sun.
  final Color cloudLit;

  /// The bottom of a cloud in the sun.
  final Color cloudLitLow;

  /// A cloud in the dark.
  final Color cloudNight;

  /// The bottom of a cloud in the dark.
  final Color cloudNightLow;

  /// The sun.
  final Color sun;

  /// The sun when it sets.
  final Color sunset;

  /// The moon.
  final Color moon;

  /// A star.
  final Color star;

  /// Rain.
  final Color rain;

  /// A tower in front of the sky.
  final Color tower;

  /// The houses in front of the sky.
  final Color skyLine;

  /// The sea.
  final Color sea;

  /// The yellow of the warning triangle.
  final Color caution;

  /// The red of the stop sign.
  final Color stop;

  /// The blue of the note and of the check mark.
  final Color note;

  /// A copy with the given values replaced.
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

  /// Between [a] and [b] at [t].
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

/// The few colours that a palette is made from.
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
    this.chartTones,
  });
  final Color desk, deskA, deskB, deskGlow;
  final Color plat, plat2, plat3, hi, lo, lo2, edge, ctl, ctlFace;
  final Color paper, paper2, rule, ink, ink2, ink3;
  final Color hl, hlDeep, hlMid, hlTint, hlInk, hlFaceTop, hlFaceBot;
  final Color thumbTop, thumbBot, shade, markLabel, outline;
  final List<Color> tones, sky, art;

  /// The colours of the charts, for a palette that has its own.
  final List<Color>? chartTones;

  /// The hue the pictures are turned to; null leaves them as they are.
  double? get hue => null;
  double get saturation => 1;
}

// The two pixel pictures' inks, in light and dark mode. A preset turns them to its hue.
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

// The machine grey's tone bounds a derived palette keeps (RetroDesktopThemeData.from): the period's light platinum in
// light mode, its graphite in dark mode.

Color _turn(Color c, double? hue, double saturation) {
  if (hue == null) return c;
  final h = HSLColor.fromColor(c);
  return h
      .withHue(hue)
      .withSaturation((h.saturation * saturation).clamp(0.0, 1.0))
      .toColor();
}

/// A palette in light and dark.
class _Palette {
  _Palette(_Seed d, _Seed n)
    : day = _colors(d, false),
      night = _colors(n, true);
  final RetroDesktopColors day, night;

  /// Makes all colours of a palette.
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
      controlSurface: s.ctlFace,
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
      highlightSurfaceTop: s.hlFaceTop,
      highlightSurfaceMiddle: s.hl,
      highlightSurfaceBottom: s.hlFaceBot,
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
      chartTones: s.chartTones,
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

// The classic preset: desktop greys and a confident indigo in light mode, graphite with the indigo lit as a lamp in
// dark mode.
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
    chartTones: [
      Color(0xFF1E148F),
      Color(0xFF8F146D),
      Color(0xFF8F4F14),
      Color(0xFF2F8201),
      Color(0xFF007F72),
    ],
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
    chartTones: [
      Color(0xFF8781E4),
      Color(0xFFE481CA),
      Color(0xFFE4AF81),
      Color(0xFFA2E481),
      Color(0xFF81E4D6),
    ],
    tones: _nightTones,
    sky: _nightSky,
    art: _nightArt,
  ),
);

/// A line height that gives whole pixels.
double _exact(double size, double px) => px / size;

/// Text styles of your own, each over the theme's. What a style leaves out, and a style that is null, stays as it is in
/// the theme.
///
/// ```dart
/// const RetroDesktopTextStyles(body: TextStyle(fontSize: 15, height: 1.4))
/// ```
@immutable
class RetroDesktopTextStyles with Diagnosticable {
  /// The given styles; the others are null.
  const RetroDesktopTextStyles({
    this.chrome,
    this.small,
    this.sub,
    this.head,
    this.big,
    this.title,
    this.body,
    this.row,
    this.read,
    this.note,
    this.caption,
    this.meta,
    this.figure,
  });

  /// Over [RetroDesktopTextTheme.chrome].
  final TextStyle? chrome;

  /// Over [RetroDesktopTextTheme.small].
  final TextStyle? small;

  /// Over [RetroDesktopTextTheme.sub].
  final TextStyle? sub;

  /// Over [RetroDesktopTextTheme.head].
  final TextStyle? head;

  /// Over [RetroDesktopTextTheme.big].
  final TextStyle? big;

  /// Over [RetroDesktopTextTheme.title].
  final TextStyle? title;

  /// Over [RetroDesktopTextTheme.body].
  final TextStyle? body;

  /// Over [RetroDesktopTextTheme.row].
  final TextStyle? row;

  /// Over [RetroDesktopTextTheme.read].
  final TextStyle? read;

  /// Over [RetroDesktopTextTheme.note].
  final TextStyle? note;

  /// Over [RetroDesktopTextTheme.caption].
  final TextStyle? caption;

  /// Over [RetroDesktopTextTheme.meta].
  final TextStyle? meta;

  /// Over [RetroDesktopTextTheme.figure].
  final TextStyle? figure;

  List<TextStyle?> get _all => [
    chrome,
    small,
    sub,
    head,
    big,
    title,
    body,
    row,
    read,
    note,
    caption,
    meta,
    figure,
  ];

  /// A copy with the given styles replaced.
  RetroDesktopTextStyles copyWith({
    TextStyle? chrome,
    TextStyle? small,
    TextStyle? sub,
    TextStyle? head,
    TextStyle? big,
    TextStyle? title,
    TextStyle? body,
    TextStyle? row,
    TextStyle? read,
    TextStyle? note,
    TextStyle? caption,
    TextStyle? meta,
    TextStyle? figure,
  }) => RetroDesktopTextStyles(
    chrome: chrome ?? this.chrome,
    small: small ?? this.small,
    sub: sub ?? this.sub,
    head: head ?? this.head,
    big: big ?? this.big,
    title: title ?? this.title,
    body: body ?? this.body,
    row: row ?? this.row,
    read: read ?? this.read,
    note: note ?? this.note,
    caption: caption ?? this.caption,
    meta: meta ?? this.meta,
    figure: figure ?? this.figure,
  );

  /// Between [a] and [b] at [t].
  static RetroDesktopTextStyles lerp(
    RetroDesktopTextStyles a,
    RetroDesktopTextStyles b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return RetroDesktopTextStyles(
      chrome: TextStyle.lerp(a.chrome, b.chrome, t),
      small: TextStyle.lerp(a.small, b.small, t),
      sub: TextStyle.lerp(a.sub, b.sub, t),
      head: TextStyle.lerp(a.head, b.head, t),
      big: TextStyle.lerp(a.big, b.big, t),
      title: TextStyle.lerp(a.title, b.title, t),
      body: TextStyle.lerp(a.body, b.body, t),
      row: TextStyle.lerp(a.row, b.row, t),
      read: TextStyle.lerp(a.read, b.read, t),
      note: TextStyle.lerp(a.note, b.note, t),
      caption: TextStyle.lerp(a.caption, b.caption, t),
      meta: TextStyle.lerp(a.meta, b.meta, t),
      figure: TextStyle.lerp(a.figure, b.figure, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RetroDesktopTextStyles && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<TextStyle>('chrome', chrome, defaultValue: null),
    );
    properties.add(
      DiagnosticsProperty<TextStyle>('small', small, defaultValue: null),
    );
    properties.add(
      DiagnosticsProperty<TextStyle>('sub', sub, defaultValue: null),
    );
    properties.add(
      DiagnosticsProperty<TextStyle>('head', head, defaultValue: null),
    );
    properties.add(
      DiagnosticsProperty<TextStyle>('big', big, defaultValue: null),
    );
    properties.add(
      DiagnosticsProperty<TextStyle>('title', title, defaultValue: null),
    );
    properties.add(
      DiagnosticsProperty<TextStyle>('body', body, defaultValue: null),
    );
    properties.add(
      DiagnosticsProperty<TextStyle>('row', row, defaultValue: null),
    );
    properties.add(
      DiagnosticsProperty<TextStyle>('read', read, defaultValue: null),
    );
    properties.add(
      DiagnosticsProperty<TextStyle>('note', note, defaultValue: null),
    );
    properties.add(
      DiagnosticsProperty<TextStyle>('caption', caption, defaultValue: null),
    );
    properties.add(
      DiagnosticsProperty<TextStyle>('meta', meta, defaultValue: null),
    );
    properties.add(
      DiagnosticsProperty<TextStyle>('figure', figure, defaultValue: null),
    );
  }
}

/// The text styles of a theme.
///
/// They use three fonts: Jersey 15, a pixel font, for titles, buttons and large numbers; Atkinson Hyperlegible for
/// reading; and its monospaced font for numbers in columns. Jersey 15 has only one weight, so a `fontWeight` does
/// nothing on it.
class RetroDesktopTextTheme {
  RetroDesktopTextTheme._(
    this.colors,
    this.desk, [
    this.typeface = const RetroDesktopTypeface(),
    this.styles = const RetroDesktopTextStyles(),
  ]) : chrome = _over(
         _font(_px(20, 22, colors.text), typeface.chrome, typeface.fallback),
         styles.chrome,
       ),
       small = _over(
         _font(_px(20, 24, colors.text), typeface.chrome, typeface.fallback),
         styles.small,
       ),
       sub = _over(
         _font(_px(24, 28, colors.text), typeface.chrome, typeface.fallback),
         styles.sub,
       ),
       head = _over(
         _font(
           desk ? _px(34, 30, colors.text) : _px(30, 28, colors.text),
           typeface.chrome,
           typeface.fallback,
         ),
         styles.head,
       ),
       big = _over(
         _font(_px(30, 28, colors.text), typeface.chrome, typeface.fallback),
         styles.big,
       ),
       title = _over(
         _font(
           desk ? _px(56, 48, colors.text) : _px(40, 36, colors.text),
           typeface.chrome,
           typeface.fallback,
         ),
         styles.title,
       ),
       body = _over(
         _font(
           _tx(16, 22, FontWeight.w400, colors.text),
           typeface.body,
           typeface.fallback,
         ),
         styles.body,
       ),
       row = _over(
         _font(
           _tx(16, 22, FontWeight.w600, colors.text),
           typeface.body,
           typeface.fallback,
         ),
         styles.row,
       ),
       read = _over(
         _font(
           _tx(17, 28, FontWeight.w400, colors.text),
           typeface.body,
           typeface.fallback,
         ),
         styles.read,
       ),
       note = _over(
         _font(
           _tx(14, 20, FontWeight.w400, colors.textSecondary),
           typeface.body,
           typeface.fallback,
         ),
         styles.note,
       ),
       caption = _over(
         _font(
           _tx(14, 20, FontWeight.w600, colors.textSecondary),
           typeface.body,
           typeface.fallback,
         ),
         styles.caption,
       ),
       meta = _over(
         _font(
           _tx(14, 20, FontWeight.w400, colors.textTertiary),
           typeface.body,
           typeface.fallback,
         ),
         styles.meta,
       ),
       figure = _over(
         _font(
           _mo(14, 20, FontWeight.w600, colors.text),
           typeface.mono,
           typeface.fallback,
         ),
         styles.figure,
       );

  /// The colours.
  final RetroDesktopColors colors;

  /// The fonts.
  final RetroDesktopTypeface typeface;

  /// The app's own styles, which are over these.
  final RetroDesktopTextStyles styles;

  static TextStyle _over(TextStyle base, TextStyle? over) =>
      over == null ? base : base.merge(over);
  // [style] in [face], falling back on the face's own fallbacks, then the typeface's.
  static TextStyle _font(
    TextStyle style,
    RawTypeface face,
    List<String> fallback,
  ) {
    final behind = [...face.fallback, ...fallback];
    return style.copyWith(
      fontFamily: face.fontFamily,
      fontFamilyFallback: rawWithKeySigns(behind.isEmpty ? null : behind),
    );
  }

  /// Whether they are for a window of 1024 or wider.
  final bool desk;

  /// Jersey 15 at 20, for title bars, buttons, tabs and menus.
  final TextStyle chrome;

  /// Jersey 15 at 20, for small section headings.
  final TextStyle small;

  /// Jersey 15 at 24, for section headings.
  final TextStyle sub;

  /// Jersey 15 at 30, for a large number.
  final TextStyle big;

  /// Jersey 15 at 30 to 34, for the sentence at the top of a page.
  final TextStyle head;

  /// Jersey 15 at 40 to 56, for the title of a document.
  final TextStyle title;

  /// Atkinson at 16, for text.
  final TextStyle body;

  /// Atkinson at 16, semi-bold, for the title of a row.
  final TextStyle row;

  /// Atkinson at 17, for longer text.
  final TextStyle read;

  /// Atkinson at 14, for notes.
  final TextStyle note;

  /// Atkinson at 14, semi-bold, for labels.
  final TextStyle caption;

  /// Atkinson at 14, for secondary text.
  final TextStyle meta;

  /// Atkinson Mono at 14, for numbers in columns.
  final TextStyle figure;

  /// Jersey 15 at any size.
  TextStyle pixel(double size, double lineHeight, {Color? color}) => _font(
    _px(size, lineHeight, color ?? colors.text),
    typeface.chrome,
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
    typeface.body,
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
    typeface.mono,
    typeface.fallback,
  );

  // `fontWeight` is pinned: the face has one weight and the engine must never be asked to fake another.
  static TextStyle _px(double size, double lineHeight, Color color) =>
      TextStyle(
        inherit: false,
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
    fontSize: size,
    height: _exact(size, lineHeight),
    fontWeight: weight,
    color: color,
    textBaseline: TextBaseline.alphabetic,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );
}

/// The theme: the colours, the text styles, the shapes and the style of each component.
///
/// [RetroDesktopThemeData.classic] is the default, [RetroDesktopThemeData.from] makes one from an accent colour.
/// [RetroDesktopTheme.of] gives the one in use.
@immutable
class RetroDesktopThemeData with Diagnosticable {
  RetroDesktopThemeData._(
    this.id,
    this._palette,
    this.colors,
    this.page,
    this.width, [
    this._o = const _Options(),
  ]) : textTheme = RetroDesktopTextTheme._(
         colors,
         width >= retroDesktopDeskWidth,
         _o.typeface,
         _o.textStyles,
       );

  /// A theme from the accent colour [primary].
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

  // The settings beside the colours: the appearance and each choice an app made over it.
  final _Options _o;

  /// A theme with the given [colors], light or dark as these are.
  ///
  /// What you leave out is taken from the [appearance], which is how the computers of a certain time drew windows and
  /// controls. Without a [motion] nothing is animated.
  ///
  /// ```dart
  /// RetroDesktopThemeData(colors: RetroDesktopThemeData.classic().colors.copyWith(desktop: const Color(0xFF2F7F86)))
  /// ```
  factory RetroDesktopThemeData({
    required RetroDesktopColors colors,
    RetroDesktopAppearance appearance = RetroDesktopAppearance.platinum,
    RetroDesktopDensity? density,
    RetroDesktopDevice? device,
    RetroDesktopTypeface typeface = const RetroDesktopTypeface(),
    RetroDesktopShapes? shapes,
    RetroDesktopStrokes? strokes,
    RetroDesktopBevel? bevel,
    RetroDesktopFocusRing? focus,
    RetroDesktopPattern? desktop,
    RetroDesktopTitleBar? titleBar,
    RetroDesktopBusyMark? busy,
    RetroDesktopScrollArrows? scrollArrows,
    RetroDesktopMotion motion = RetroDesktopMotion.still,
    RetroDesktopMerges merges = const RetroDesktopMerges(),
    RawTapTargets? tapTargets,
    RawGlyphs? glyphs,
    Iterable<RawThemeExtension<dynamic>> extensions = const [],
    RetroDesktopComponentThemes components =
        const RetroDesktopComponentThemes(),
    RetroDesktopTextStyles textStyles = const RetroDesktopTextStyles(),
  }) => RetroDesktopThemeData._(
    'custom',
    _classic,
    colors,
    colors,
    0,
    _Options(
      appearance: appearance,
      density: density,
      device: device,
      typeface: typeface,
      shapes: shapes,
      strokes: strokes,
      bevel: bevel,
      focus: focus,
      desktop: desktop,
      titleBar: titleBar,
      busy: busy,
      scrollArrows: scrollArrows,
      motion: motion,
      tapTargets: tapTargets,
      glyphs: RetroDesktopGlyphs.roles.merge(glyphs),
      merges: merges,
      extensions: RawThemeExtensions(extensions),
      components: components,
      textStyles: textStyles,
    ),
  );

  /// Retro Desktop's own theme, the default: a violet desktop with grey windows, or dark grey ones in dark mode.
  factory RetroDesktopThemeData.classic([
    Brightness brightness = Brightness.light,
  ]) => _cache[('classic', brightness)] ??= _built(
    'classic',
    _classic,
    brightness,
  );

  /// The theme of a palette, such as [defaultPalette].
  ///
  /// The colours of a palette are the desktop, the accent colour and, if there is a third, the grey of windows. The
  /// desktop of a palette of your own is made from its accent colour. To choose every colour, make [RetroDesktopColors]
  /// and give them to `RetroDesktopThemeData(colors:)`.
  ///
  /// ```dart
  /// RetroDesktopThemeData.fromPalette(RetroDesktopThemeData.defaultPalette, Brightness.dark)
  /// ```
  factory RetroDesktopThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness,
  ) {
    if (palette == defaultPalette) {
      return RetroDesktopThemeData.classic(brightness);
    }
    final swatches = palette.swatchesFor(brightness);
    return RetroDesktopThemeData.from(
      primary: swatches.length > 1 ? swatches[1] : swatches.first,
      surface: swatches.length > 2 ? swatches[2] : null,
      brightness: brightness,
    );
  }

  /// `classic` for [RetroDesktopThemeData.classic], `custom` for a theme of your own.
  final String id;
  final _Palette _palette;

  /// The colours here: on something in the accent colour, those that can be read there.
  final RetroDesktopColors colors;

  /// The colours of the page, also on something in the accent colour.
  final RetroDesktopColors page;

  /// The text styles.
  final RetroDesktopTextTheme textTheme;

  /// The width of the window, which decides the text sizes and the layout.
  ///
  /// [RetroDesktopTheme] sets it, but not at each pixel of a resize: for the exact width, use `MediaQuery.widthOf`.
  final double width;

  /// Retro Desktop's own palette, for a list to choose from. Put [RawNamedPalette]s of your own beside it, and show each
  /// with a [RetroDesktopPaletteSwatch].
  ///
  /// ```dart
  /// RetroDesktopApp(palette: RetroDesktopThemeData.defaultPalette, home: const Text('Shelf'))
  /// ```
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'classic',
    label: 'Classic',
    swatches: [Color(0xFF5E62A3), Color(0xFF4B3FD6), Color(0xFFDDDDDD)],
    darkSwatches: [Color(0xFF2C2C5A), Color(0xFFA39DFF), Color(0xFF2E2F36)],
  );

  static final Map<(String, Brightness), RetroDesktopThemeData> _cache = {};

  static RetroDesktopThemeData _built(
    String id,
    _Palette palette,
    Brightness brightness,
  ) {
    final c = brightness == Brightness.dark ? palette.night : palette.day;
    return RetroDesktopThemeData._(id, palette, c, c, 0);
  }

  /// This theme for a window [width] wide.
  RetroDesktopThemeData atWidth(double width) => width == this.width
      ? this
      : RetroDesktopThemeData._(id, _palette, colors, page, width, _o);

  /// The style of a page's title.
  TextStyle get h1 => textTheme.head;

  /// The style of text.
  TextStyle get body => textTheme.body;

  /// Whether the window is 1024 or wider, so that windows are beside each other.
  bool get desk => width >= retroDesktopDeskWidth;

  /// Whether it is a light or a dark theme.
  Brightness get brightness => colors.brightness;

  /// The theme for what is on the accent colour, such as a selected row.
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
        controlSurface: c.controlSurface,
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
        highlightSurfaceTop: c.highlightSurfaceTop,
        highlightSurfaceMiddle: c.highlightSurfaceMiddle,
        highlightSurfaceBottom: c.highlightSurfaceBottom,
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
      _o,
    );
  }

  // The inks of what is written straight on the desk, in [ink].
  RetroDesktopThemeData _onDesk(Color ink) {
    final c = colors;
    Color tone(double toDesk) => RawPalette.readableTone(
      Color.lerp(ink, c.desktop, toDesk)!,
      on: [c.desktop],
      ratio: 4.5,
    );
    return RetroDesktopThemeData._(
      id,
      _palette,
      c.copyWith(
        text: ink,
        textSecondary: tone(.12),
        textTertiary: tone(.12),
        divider: ink.withValues(alpha: .35),
      ),
      page,
      width,
      _o,
    );
  }

  /// Which time's desktop it looks like: [RetroDesktopAppearance.platinum], the default, or
  /// [RetroDesktopAppearance.chisel]. It sets [shapes], [bevel], [focus], [titleBar], [busy] and [scrollArrows], and
  /// the theme can change each of them.
  RetroDesktopAppearance get appearance => _o.appearance;

  /// Whether it has the hard bevels of the mid-1990s, as [bevel] says.
  bool get chisel => bevel.hard;

  /// The outlines of the components.
  RetroDesktopShapes get shapes => _o.shapes ?? appearance.shapes;

  /// The widths of lines, 1 and 2 by default.
  RetroDesktopStrokes get strokes => _o.strokes ?? RetroDesktopStrokes.standard;

  /// The bevels of raised and sunken surfaces.
  RetroDesktopBevel get bevel => _o.bevel ?? appearance.bevel;

  /// How the title bar of a window is drawn.
  RetroDesktopTitleBar get titleBar => _o.titleBar ?? appearance.titleBar;

  /// The loading mark.
  RetroDesktopBusyMark get busy => _o.busy ?? appearance.busy;

  /// Where the arrows of a scroll bar are.
  RetroDesktopScrollArrows get scrollArrows =>
      _o.scrollArrows ?? appearance.scrollArrows;

  /// The desktop behind the windows; a single colour by default.
  RetroDesktopPattern get desktop =>
      _o.desktop ?? const RetroDesktopPattern.solid();

  /// The least size of what can be pressed; null takes ui_core's, 40 for a finger.
  RawTapTargets? get tapTargets => _o.tapTargets;

  /// How much space there is in and between components; it follows the device by default. What can be pressed keeps its
  /// least size.
  RetroDesktopDensity get density =>
      _o.density ??
      device?.density ??
      RetroDesktopDensity.adaptivePlatformDensity;

  /// The device that the components are made for: [RetroDesktopDevice.desktop] or
  /// [RetroDesktopDevice.mobile]. When null, it is the one that the app runs on.
  RetroDesktopDevice? get device => _o.device;

  /// The fonts.
  RetroDesktopTypeface get typeface => _o.typeface;

  // Every part's component theme, set through the flat `…Theme:` arguments of [copyWith].
  RetroDesktopComponentThemes get _components => _o.components;

  /// The animations. By default nothing is animated.
  RetroDesktopMotion get motion => _o.motion;

  /// How a component is drawn inside another, such as a list in a window.
  ///
  /// A [RetroDesktopMergeScope] changes it for some of them.
  ///
  /// ```dart
  /// RetroDesktopThemeData.classic().copyWith(
  ///   merges: const RetroDesktopMerges(byKind: {RetroDesktopWindow: RetroDesktopMerge.separate}),
  /// )
  /// ```
  RetroDesktopMerges get merges => _o.merges;

  /// The icons that the components use, such as the arrow of a select.
  RawGlyphs get glyphs => _o.glyphs;

  /// Values of your own that are kept in the theme.
  RawThemeExtensions get extensions => _o.extensions;

  /// The value of type [T] in [extensions]; null if there is none.
  T? extension<T>() => _o.extensions.get<T>();

  /// The focus ring. Without a colour of its own it has the accent colour outside a component and the text colour
  /// inside one.
  RetroDesktopFocusRing get focus {
    final ring = _o.focus ?? appearance.focus;
    return ring.color != null
        ? ring
        : ring.copyWith(color: ring.inside ? colors.text : colors.highlight);
  }

  /// The size class of the window, from compact below 600 to extra large above 1600.
  RawWindowSizeClass get window => RawWindowSizeClass.fromWidth(width);

  /// A copy with the given values replaced.
  RetroDesktopThemeData copyWith({
    RetroDesktopColors? colors,
    RetroDesktopColors? page,
    RetroDesktopAppearance? appearance,
    RetroDesktopDensity? density,
    RetroDesktopDevice? device,
    RetroDesktopTypeface? typeface,
    RetroDesktopTextStyles? textStyles,
    RetroDesktopShapes? shapes,
    RetroDesktopStrokes? strokes,
    RetroDesktopBevel? bevel,
    RetroDesktopFocusRing? focus,
    RetroDesktopPattern? desktop,
    RetroDesktopTitleBar? titleBar,
    RetroDesktopBusyMark? busy,
    RetroDesktopScrollArrows? scrollArrows,
    RetroDesktopMotion? motion,
    RetroDesktopMerges? merges,
    RawTapTargets? tapTargets,
    RawGlyphs? glyphs,
    Iterable<RawThemeExtension<dynamic>>? extensions,
    RetroDesktopComponentThemes? components,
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
    RetroDesktopStyle? tagTheme,
    RetroDesktopStyle? breadcrumbTheme,
    RetroDesktopStyle? tableTheme,
    RetroDesktopStyle? treeTheme,
    RetroDesktopStyle? timelineTheme,
    RetroDesktopStyle? calendarTheme,
    RetroDesktopStyle? popoverTheme,
    RetroDesktopStyle? menuBarTheme,
    RetroDesktopStyle? scrollTrackTheme,
    RetroDesktopStyle? scrollThumbTheme,
    RetroDesktopStyle? scrollArrowTheme,
    RetroDesktopStyle? statusTheme,
    RetroDesktopStyle? groupBoxTheme,
    RetroDesktopStyle? windowShadeTheme,
    RetroDesktopStyle? ratingTheme,
    RetroDesktopStyle? paginationTheme,
    RetroDesktopStyle? colorPickerTheme,
    RetroDesktopStyle? desktopTheme,
    RetroDesktopStyle? animatedRowsTheme,
    RetroDesktopStyle? arrivingTextTheme,
    RetroDesktopStyle? codeBlockTheme,
    RetroDesktopStyle? counterTheme,
    RetroDesktopStyle? followEndTheme,
    RetroDesktopStyle? soundBarsTheme,
    RetroDesktopStyle? swapTheme,
    RetroDesktopStyle? workMarkTheme,
    RetroDesktopStyle? confirmTheme,
    RetroDesktopStyle? mentionsTheme,
    RetroDesktopStyle? imageViewerTheme,
    RetroDesktopStyle? boardTheme,
  }) => RetroDesktopThemeData._(
    id,
    _palette,
    colors ?? this.colors,
    page ?? colors ?? this.page,
    width,
    _o.copyWith(
      appearance: appearance,
      density: density,
      device: device,
      typeface: typeface,
      textStyles: textStyles,
      shapes: shapes,
      strokes: strokes,
      bevel: bevel,
      focus: focus,
      desktop: desktop,
      titleBar: titleBar,
      busy: busy,
      scrollArrows: scrollArrows,
      motion: motion,
      tapTargets: tapTargets,
      glyphs: glyphs,
      merges: merges,
      extensions: extensions == null ? null : RawThemeExtensions(extensions),
      components: (components ?? _components).copyWith(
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
        toolbar: toolbarTheme,
        well: wellTheme,
        window: windowTheme,
        tag: tagTheme,
        breadcrumb: breadcrumbTheme,
        table: tableTheme,
        tree: treeTheme,
        timeline: timelineTheme,
        calendar: calendarTheme,
        popover: popoverTheme,
        menuBar: menuBarTheme,
        scrollTrack: scrollTrackTheme,
        scrollThumb: scrollThumbTheme,
        scrollArrow: scrollArrowTheme,
        status: statusTheme,
        groupBox: groupBoxTheme,
        windowShade: windowShadeTheme,
        rating: ratingTheme,
        pagination: paginationTheme,
        colorPicker: colorPickerTheme,
        desktop: desktopTheme,
        animatedRows: animatedRowsTheme,
        arrivingText: arrivingTextTheme,
        codeBlock: codeBlockTheme,
        counter: counterTheme,
        followEnd: followEndTheme,
        soundBars: soundBarsTheme,
        swap: swapTheme,
        workMark: workMarkTheme,
        confirm: confirmTheme,
        mentions: mentionsTheme,
        imageViewer: imageViewerTheme,
        board: boardTheme,
      ),
    ),
  );

  /// Between this theme and [other] at [t].
  RetroDesktopThemeData lerp(RetroDesktopThemeData? other, double t) {
    if (other == null || t == 0) return this;
    if (t == 1) return other;
    return RetroDesktopThemeData._(
      t < .5 ? id : other.id,
      t < .5 ? _palette : other._palette,
      RetroDesktopColors.lerp(colors, other.colors, t),
      RetroDesktopColors.lerp(page, other.page, t),
      lerpDouble(width, other.width, t)!,
      _Options.lerp(_o, other._o, t),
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
          _o == other._o;
  @override
  int get hashCode => Object.hash(id, colors, page, width, _o);
  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('id', id));
    properties.add(
      DiagnosticsProperty<RetroDesktopAppearance>('appearance', appearance),
    );
    properties.add(DoubleProperty('width', width));
    properties.add(DiagnosticsProperty<RetroDesktopColors>('colors', colors));
    properties.add(DiagnosticsProperty<RetroDesktopShapes>('shapes', shapes));
    properties.add(
      DiagnosticsProperty<RetroDesktopStrokes>('strokes', strokes),
    );
    properties.add(DiagnosticsProperty<RetroDesktopBevel>('bevel', bevel));
    properties.add(DiagnosticsProperty<RetroDesktopFocusRing>('focus', focus));
    properties.add(
      DiagnosticsProperty<RetroDesktopTitleBar>('titleBar', titleBar),
    );
    properties.add(EnumProperty<RetroDesktopBusyMark>('busy', busy));
    properties.add(
      EnumProperty<RetroDesktopScrollArrows>('scrollArrows', scrollArrows),
    );
    properties.add(
      DiagnosticsProperty<RetroDesktopPattern>('desktop', desktop),
    );
    properties.add(DiagnosticsProperty<RetroDesktopMotion>('motion', motion));
    properties.add(
      DiagnosticsProperty<RetroDesktopMerges>(
        'merges',
        merges,
        defaultValue: const RetroDesktopMerges(),
      ),
    );
    properties.add(
      DiagnosticsProperty<RawTapTargets>(
        'tapTargets',
        tapTargets,
        defaultValue: null,
      ),
    );
  }

  /// The styles of all components.
  RetroDesktopComponentThemes get components => _components;

  /// The app's own text styles, which are over those of [textTheme].
  RetroDesktopTextStyles get textStyles => _o.textStyles;

  /// The style of every [RetroDesktopAppBar].
  RetroDesktopStyle get appBarTheme => _components.appBar;

  /// The style of every navigation bar.
  RetroDesktopStyle get navigationBarTheme => _components.navigationBar;

  /// The style of every [RetroDesktopTabBar].
  RetroDesktopStyle get tabBarTheme => _components.tabBar;

  /// The style of every row, such as [RetroDesktopListTile].
  RetroDesktopStyle get listTileTheme => _components.listTile;

  /// The style of every [RetroDesktopDisclosure].
  RetroDesktopStyle get disclosureTheme => _components.disclosure;

  /// The style of every progress bar, [RetroDesktopMeter], [RetroDesktopStepProgress] and [RetroDesktopSkeleton].
  RetroDesktopStyle get progressTheme => _components.progress;

  /// The style of every [RetroDesktopAlert].
  RetroDesktopStyle get noticeTheme => _components.notice;

  /// The style of every [RetroDesktopDivider].
  RetroDesktopStyle get dividerTheme => _components.divider;

  /// The style of every chart.
  RetroDesktopStyle get chartTheme => _components.chart;

  /// The style of every [RetroDesktopToolbar] and [RetroDesktopDeskStrip].
  RetroDesktopStyle get toolbarTheme => _components.toolbar;

  /// The style of every [RetroDesktopWell].
  RetroDesktopStyle get wellTheme => _components.well;

  /// The style of every [RetroDesktopWindow].
  RetroDesktopStyle get windowTheme => _components.window;

  /// The style of every main button ([RetroDesktopButton.isDefaultAction]).
  RetroDesktopStyle get defaultButtonTheme => _components.defaultButton;

  /// The style of every grey [RetroDesktopButton].
  RetroDesktopStyle get buttonTheme => _components.button;

  /// The style of every [RetroDesktopButton.text].
  RetroDesktopStyle get textButtonTheme => _components.textButton;

  /// The style of every [RetroDesktopIconButton].
  RetroDesktopStyle get iconButtonTheme => _components.iconButton;

  /// The style of every [RetroDesktopCheckbox].
  RetroDesktopStyle get checkboxTheme => _components.checkbox;

  /// The style of every [RetroDesktopRadio].
  RetroDesktopStyle get radioTheme => _components.radio;

  /// The style of every [RetroDesktopSwitch].
  RetroDesktopStyle get switchTheme => _components.switchTheme;

  /// The style of every text field, and of what is built on one.
  RetroDesktopStyle get textFieldTheme => _components.textField;

  /// The style of every [RetroDesktopChip].
  RetroDesktopStyle get chipTheme => _components.chip;

  /// The style of every [RetroDesktopSlider].
  RetroDesktopStyle get sliderTheme => _components.slider;

  /// The style of every [RetroDesktopSegmentedButton] and [RetroDesktopChoice].
  RetroDesktopStyle get segmentedButtonTheme => _components.segmentedButton;

  /// The style of every [RetroDesktopSurface] and [RetroDesktopCard].
  RetroDesktopStyle get cardTheme => _components.card;

  /// The style of every dialog.
  RetroDesktopStyle get dialogTheme => _components.dialog;

  /// The style of every bottom sheet.
  RetroDesktopStyle get sheetTheme => _components.sheet;

  /// The style of every menu.
  RetroDesktopStyle get menuTheme => _components.menu;

  /// The style of every toast.
  RetroDesktopStyle get snackBarTheme => _components.snackBar;

  /// The style of every tooltip.
  RetroDesktopStyle get tooltipTheme => _components.tooltip;

  /// The style of every [RetroDesktopBadge].
  RetroDesktopStyle get badgeTheme => _components.badge;

  /// The style of every [RetroDesktopAvatar] and [RetroDesktopMonogram].
  RetroDesktopStyle get avatarTheme => _components.avatar;

  /// The style of every [RetroDesktopChoiceBox], and of the options of a [RetroDesktopSelect].
  RetroDesktopStyle get optionTheme => _components.option;

  /// The style of every [RetroDesktopNumberField].
  RetroDesktopStyle get stepperTheme => _components.stepper;

  /// The style of every [RetroDesktopDatePicker].
  RetroDesktopStyle get datePickerTheme => _components.datePicker;

  /// The style of every [RetroDesktopTimePicker].
  RetroDesktopStyle get timePickerTheme => _components.timePicker;

  /// The style of every [RetroDesktopTag] and [RetroDesktopFlag].
  RetroDesktopStyle get tagTheme => _components.tag;

  /// The style of every [RetroDesktopBreadcrumb].
  RetroDesktopStyle get breadcrumbTheme => _components.breadcrumb;

  /// The style of every [RetroDesktopTable] and [RetroDesktopDataTable].
  RetroDesktopStyle get tableTheme => _components.table;

  /// The style of every [RetroDesktopTreeView].
  RetroDesktopStyle get treeTheme => _components.tree;

  /// The style of every [RetroDesktopTimeline].
  RetroDesktopStyle get timelineTheme => _components.timeline;

  /// The style of every [RetroDesktopCalendar] and [RetroDesktopDateRangePicker].
  RetroDesktopStyle get calendarTheme => _components.calendar;

  /// The style of every [RetroDesktopPopover].
  RetroDesktopStyle get popoverTheme => _components.popover;

  /// The style of every [RetroDesktopMenuBar].
  RetroDesktopStyle get menuBarTheme => _components.menuBar;

  /// The style of the track in every [RetroDesktopScrollArea].
  RetroDesktopStyle get scrollTrackTheme => _components.scrollTrack;

  /// The style of the thumb in every [RetroDesktopScrollArea].
  RetroDesktopStyle get scrollThumbTheme => _components.scrollThumb;

  /// The style of the arrow buttons in every [RetroDesktopScrollArea].
  RetroDesktopStyle get scrollArrowTheme => _components.scrollArrow;

  /// The style of every empty, loading, success and error state.
  RetroDesktopStyle get statusTheme => _components.status;

  /// The style of every [RetroDesktopGroupBox].
  RetroDesktopStyle get groupBoxTheme => _components.groupBox;

  /// The style of every [RetroDesktopWindowShade].
  RetroDesktopStyle get windowShadeTheme => _components.windowShade;

  /// The style of every [RetroDesktopRating].
  RetroDesktopStyle get ratingTheme => _components.rating;

  /// The style of every [RetroDesktopPagination].
  RetroDesktopStyle get paginationTheme => _components.pagination;

  /// The style of every [RetroDesktopColorPicker].
  RetroDesktopStyle get colorPickerTheme => _components.colorPicker;

  /// The style of the desktop behind the windows.
  RetroDesktopStyle get desktopTheme => _components.desktop;

  /// The style of every [RetroDesktopAnimatedRows].
  RetroDesktopStyle get animatedRowsTheme => _components.animatedRows;

  /// The style of every [RetroDesktopArrivingText].
  RetroDesktopStyle get arrivingTextTheme => _components.arrivingText;

  /// The style of every [RetroDesktopCodeBlock].
  RetroDesktopStyle get codeBlockTheme => _components.codeBlock;

  /// The style of every [RetroDesktopCounter].
  RetroDesktopStyle get counterTheme => _components.counter;

  /// The style of every [RetroDesktopFollowEnd].
  RetroDesktopStyle get followEndTheme => _components.followEnd;

  /// The style of every [RetroDesktopSoundBars].
  RetroDesktopStyle get soundBarsTheme => _components.soundBars;

  /// The style of every [RetroDesktopSwap].
  RetroDesktopStyle get swapTheme => _components.swap;

  /// The style of every [RetroDesktopWorkMark].
  RetroDesktopStyle get workMarkTheme => _components.workMark;

  /// The style of every [RetroDesktopSlideToConfirm] and [RetroDesktopHoldToConfirm].
  RetroDesktopStyle get confirmTheme => _components.confirm;

  /// The style of the list of every [RetroDesktopMentions], over [menuTheme].
  RetroDesktopStyle get mentionsTheme => _components.mentions;

  /// The style of every image viewer.
  RetroDesktopStyle get imageViewerTheme => _components.imageViewer;

  /// The style of the cards on every [RetroDesktopBoard], over [cardTheme].
  RetroDesktopStyle get boardTheme => _components.board;
}

/// [theme] with [motion], for Retro Desktop's own tests.
@visibleForTesting
RetroDesktopThemeData retroDesktopThemeWith(
  RetroDesktopThemeData theme, {
  required RetroDesktopMotion motion,
}) => theme.copyWith(motion: motion);

/// The context whose theme a route takes that is opened from [context].
BuildContext retroDesktopThemesFrom(BuildContext context) {
  var from = context;
  context.visitAncestorElements((element) {
    final scope = element.widget;
    if (scope is! _RetroDesktopScope) return true;
    if (scope.ofPart) from = element;
    return scope.ofPart;
  });
  return from;
}

class _RetroDesktopScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _RetroDesktopScope({
    required this.data,
    this.ofPart = false,
    required super.child,
  });
  final RetroDesktopThemeData data;

  // Whether a part put it round what stands on it.
  final bool ofPart;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      _RetroDesktopScope(data: data, child: child);
  @override
  bool updateShouldNotify(_RetroDesktopScope old) {
    if (identical(data, old.data)) return false;
    // A resize inside one window class tells no part: the type and the layout follow the class, and a part that follows
    // every pixel reads MediaQuery, as under Material's Theme.
    return data.window != old.data.window ||
        data.desk != old.data.desk ||
        data.atWidth(old.data.width) != old.data;
  }
}

/// Gives the widgets below it a theme.
///
/// ```dart
/// RetroDesktopTheme(data: RetroDesktopThemeData.classic(), child: page)
/// ```
class RetroDesktopTheme extends StatelessWidget {
  /// Gives [child] the theme [data].
  const RetroDesktopTheme({super.key, required this.data, required this.child});

  /// The theme.
  final RetroDesktopThemeData data;

  /// What has the theme.
  final Widget child;

  /// The theme at [context]; null if there is none.
  static RetroDesktopThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RetroDesktopScope>()?.data;

  /// The theme at [context]; the light default one if there is none.
  static RetroDesktopThemeData of(BuildContext context) {
    final installed = maybeOf(context);
    if (installed != null) return installed;
    final width = MediaQuery.maybeWidthOf(context);
    return width == null ? _default : _default.atWidth(width);
  }

  static final RetroDesktopThemeData _default = RetroDesktopThemeData.classic();

  @override
  Widget build(BuildContext context) {
    // A menu lights the keyboard's row only when the last input was a key: follow the input from the start, so the
    // key that opens an app's first menu (Down on the bar's title, Space on a select) already counts. Followed only
    // once a menu asked, that key went by unseen and the menu opened with nothing lit.
    RetroDesktopLastInput.listen();
    Widget under = child;
    // The look stands on ui_core's floors (40 square under a finger, 24 under a pointer) and declares them, as it
    // declares its spacing grid, so what reads the scope reads the look's. An app's own scope above stands, unless
    // the theme gives its own (`RetroDesktopThemeData(tapTargets:)`).
    final above = RawTapTargets.maybeOf(context);
    final tall = data.device == RetroDesktopDevice.mobile;
    if (data.tapTargets != null || above == null || tall) {
      final targets = data.tapTargets ?? above ?? RawTapTargets.fallback;
      under = RawTapTargetScope(
        // What is made for a finger is as large to press with a mouse.
        targets: tall ? targets.copyWith(pointer: targets.touch) : targets,
        child: under,
      );
    }
    // The faces in use, so a label in any of them centres by its own capitals; an app's own faces above stay below
    // them.
    under = RawTypefaceScope.merge(
      typefaces: data.typeface.typefaces,
      child: under,
    );
    // The theme set for the window's width, resolved here once: the parts under it read only the theme.
    final scoped = data.atWidth(MediaQuery.widthOf(context));
    return _RetroDesktopScope(
      data: scoped,
      // A field's caret is the text colour, its selection the highlight's wash.
      child: DefaultSelectionStyle(
        cursorColor: scoped.page.text,
        selectionColor: scoped.page.highlightContainer,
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

/// A [RetroDesktopTheme] that can animate the change to another theme. By default the change is immediate.
///
/// ```dart
/// AnimatedRetroDesktopTheme(data: RetroDesktopThemeData.classic(Brightness.dark), child: page)
/// ```
class AnimatedRetroDesktopTheme extends StatelessWidget {
  /// Gives [child] the theme [data], with an animation.
  const AnimatedRetroDesktopTheme({
    super.key,
    required this.data,
    required this.child,
    this.duration = Duration.zero,
    this.curve = Curves.linear,
    this.onEnd,
  });

  /// The theme.
  final RetroDesktopThemeData data;

  /// What has the theme.
  final Widget child;

  /// How long the change takes. It is immediate if the device asks for less motion.
  final Duration duration;

  /// The curve of the change.
  final Curve curve;

  /// Called when the change is complete.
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

/// Animates between two themes.
class RetroDesktopThemeDataTween extends Tween<RetroDesktopThemeData> {
  /// Animates from [begin] to [end].
  RetroDesktopThemeDataTween({super.begin, super.end});
  @override
  RetroDesktopThemeData lerp(double t) => (begin ?? end!).lerp(end, t);
}

/// Gives [child] the colours that can be read on the accent colour, as in a selected row.
///
/// ```dart
/// RetroDesktopOnHighlight(child: const Text('Selected item'))
/// ```
class RetroDesktopOnHighlight extends StatelessWidget {
  /// Gives [child] these colours.
  const RetroDesktopOnHighlight({super.key, required this.child});

  /// What is on the accent colour.
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      RetroDesktopLitRow(lit: true, child: child);
}

/// A [RetroDesktopOnHighlight] that can be turned on and off, for a row that can be selected.
class RetroDesktopLitRow extends StatelessWidget {
  /// Gives [child] the colours for the accent colour while [lit].
  const RetroDesktopLitRow({super.key, required this.lit, required this.child});

  /// Whether the row is selected.
  final bool lit;

  /// What is in the row.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final here = RetroDesktopTheme.of(context);
    final t = lit ? here.onHighlight : here;
    final ink = lit ? t.colors.text : null;
    return _RetroDesktopScope(
      ofPart: true,
      data: t,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: ink),
        child: IconTheme.merge(
          data: IconThemeData(color: ink),
          child: child,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('lit', value: lit, ifTrue: 'lit'));
  }
}

/// The theme for a component without a background: directly on the desktop its text has the colour that can be read
/// there.
RetroDesktopThemeData retroDesktopThemeHere(BuildContext context) {
  final t = RetroDesktopTheme.of(context);
  final c = t.colors;
  final desk = retroDesktopDeskInk(c);
  return desk == c.text || DefaultTextStyle.of(context).style.color != desk
      ? t
      : t._onDesk(desk);
}

/// The colour of text directly on the desktop.
Color retroDesktopDeskInk(RetroDesktopColors c) {
  double ratio(Color a, Color b) {
    final x = a.computeLuminance(), y = b.computeLuminance();
    return (math.max(x, y) + .05) / (math.min(x, y) + .05);
  }

  return ratio(c.text, c.desktop) >= ratio(c.paper, c.desktop)
      ? c.text
      : c.paper;
}

/// Gives a control in a selected row the colours it has in any other row.
class RetroDesktopOffHighlight extends StatelessWidget {
  /// Gives [child] the theme [data].
  const RetroDesktopOffHighlight({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme outside the selected row.
  final RetroDesktopThemeData data;

  /// The control.
  final Widget child;
  @override
  Widget build(BuildContext context) => _RetroDesktopScope(
    ofPart: true,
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

/// Gives a [BuildContext] the theme, as `context.retroDesktopTheme`.
extension RetroDesktopThemeContext on BuildContext {
  /// The theme at this context.
  RetroDesktopThemeData get retroDesktopTheme => RetroDesktopTheme.of(this);
}

RetroDesktopColors _retroDesktopColorsFrom({
  required Color primary,
  required Brightness brightness,
  Color? surface,
}) {
  final base = _withoutChartTones(
    RetroDesktopThemeData.classic(brightness).colors,
  );
  final dark = brightness == Brightness.dark;
  // The machine's grey: the app's [surface] as given, else the default's.
  final machine = Color.alphaBlend(
    surface ?? base.platinum,
    dark ? const Color(0xff202020) : const Color(0xffdddddd),
  );
  final paper = Color.lerp(
    machine,
    dark ? const Color(0xff000000) : const Color(0xffffffff),
    dark ? .5 : .9,
  )!;
  final ink = dark ? const Color(0xfffafafa) : const Color(0xff111111);
  final plat2 = Color.lerp(machine, paper, .3)!;
  final plat3 = Color.lerp(machine, ink, .12)!;
  final paper2 = Color.lerp(paper, machine, .35)!;

  // The highlight is the app's [primary] as given (laid over the machine where it is translucent); the words on it
  // take whichever of black and white stands further from it.
  final accent = Color.alphaBlend(primary, machine);
  final onAccent =
      RawPalette.contrastRatio(const Color(0xffffffff), accent) >=
          RawPalette.contrastRatio(const Color(0xff000000), accent)
      ? const Color(0xffffffff)
      : const Color(0xff000000);
  Color mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

  final edge = mix(ink, machine, .2);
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
    controlSurface: paper,
    paper: paper,
    paperDim: paper2,
    divider: mix(ink, paper, .7),
    text: ink,
    textSecondary: mix(ink, paper, .15),
    textTertiary: mix(ink, paper, .3),
    highlight: accent,
    highlightDark: accent,
    highlightMid: mix(accent, paper, .4),
    highlightContainer: mix(accent, paper, .85),
    onHighlight: onAccent,
    highlightSurfaceTop: accent,
    highlightSurfaceMiddle: accent,
    highlightSurfaceBottom: accent,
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
  );
}

/// Retro Desktop's page transitions for each platform, for the `PageTransitionsTheme` of a `MaterialApp`.
///
/// A new page is there at once. On iOS one can also swipe back.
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
  Duration get transitionDuration => motion.timings.travel;

  @override
  Duration get reverseTransitionDuration => motion.timings.leave;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final timings = motion.timings;
    final still =
        (timings.travel == Duration.zero && timings.leave == Duration.zero) ||
        rawReduceMotionOf(context);
    return still
        ? child
        : FadeTransition(
            opacity: animation.drive(CurveTween(curve: timings.travelCurve)),
            child: child,
          );
  }

  @override
  bool operator ==(Object other) =>
      other is _RetroDesktopPageTransitions && other.motion == motion;

  @override
  int get hashCode => motion.hashCode;
}

// The settings a theme carries beside its colours: the appearance and each choice an app made over it (null: the
// appearance's, or the look's).
@immutable
class _Options {
  const _Options({
    this.appearance = RetroDesktopAppearance.platinum,
    this.density,
    this.device,
    this.typeface = const RetroDesktopTypeface(),
    this.shapes,
    this.strokes,
    this.bevel,
    this.focus,
    this.desktop,
    this.titleBar,
    this.busy,
    this.scrollArrows,
    this.motion = RetroDesktopMotion.still,
    this.merges = const RetroDesktopMerges(),
    this.tapTargets,
    this.glyphs = RetroDesktopGlyphs.roles,
    this.extensions = RawThemeExtensions.empty,
    this.components = const RetroDesktopComponentThemes(),
    this.textStyles = const RetroDesktopTextStyles(),
  });

  final RetroDesktopAppearance appearance;
  final RetroDesktopDensity? density;
  final RetroDesktopDevice? device;
  final RetroDesktopTypeface typeface;
  final RetroDesktopShapes? shapes;
  final RetroDesktopStrokes? strokes;
  final RetroDesktopBevel? bevel;
  final RetroDesktopFocusRing? focus;
  final RetroDesktopPattern? desktop;
  final RetroDesktopTitleBar? titleBar;
  final RetroDesktopBusyMark? busy;
  final RetroDesktopScrollArrows? scrollArrows;
  final RetroDesktopMotion motion;
  final RetroDesktopMerges merges;
  final RawTapTargets? tapTargets;
  final RawGlyphs glyphs;
  final RawThemeExtensions extensions;
  final RetroDesktopComponentThemes components;
  final RetroDesktopTextStyles textStyles;

  _Options copyWith({
    RetroDesktopAppearance? appearance,
    RetroDesktopDensity? density,
    RetroDesktopDevice? device,
    RetroDesktopTypeface? typeface,
    RetroDesktopShapes? shapes,
    RetroDesktopStrokes? strokes,
    RetroDesktopBevel? bevel,
    RetroDesktopFocusRing? focus,
    RetroDesktopPattern? desktop,
    RetroDesktopTitleBar? titleBar,
    RetroDesktopBusyMark? busy,
    RetroDesktopScrollArrows? scrollArrows,
    RetroDesktopMotion? motion,
    RetroDesktopMerges? merges,
    RawTapTargets? tapTargets,
    RawGlyphs? glyphs,
    RawThemeExtensions? extensions,
    RetroDesktopComponentThemes? components,
    RetroDesktopTextStyles? textStyles,
  }) => _Options(
    appearance: appearance ?? this.appearance,
    density: density ?? this.density,
    device: device ?? this.device,
    typeface: typeface ?? this.typeface,
    shapes: shapes ?? this.shapes,
    strokes: strokes ?? this.strokes,
    bevel: bevel ?? this.bevel,
    focus: focus ?? this.focus,
    desktop: desktop ?? this.desktop,
    titleBar: titleBar ?? this.titleBar,
    busy: busy ?? this.busy,
    scrollArrows: scrollArrows ?? this.scrollArrows,
    motion: motion ?? this.motion,
    merges: merges ?? this.merges,
    tapTargets: tapTargets ?? this.tapTargets,
    // The roles and extensions given go over the ones held, as `ThemeData`'s extensions do.
    glyphs: this.glyphs.merge(glyphs),
    extensions: this.extensions.merge(extensions),
    components: components ?? this.components,
    textStyles: textStyles ?? this.textStyles,
  );

  static _Options lerp(_Options a, _Options b, double t) {
    if (identical(a, b)) return a;
    T? pick<T>(T? x, T? y) => t < .5 ? x : y;
    // A value set on one side only blends from the appearance's.
    RetroDesktopShapes? shapes() => a.shapes == null && b.shapes == null
        ? null
        : RetroDesktopShapes.lerp(
            a.shapes ?? a.appearance.shapes,
            b.shapes ?? b.appearance.shapes,
            t,
          );
    RetroDesktopStrokes? strokes() => a.strokes == null && b.strokes == null
        ? null
        : RetroDesktopStrokes.lerp(
            a.strokes ?? RetroDesktopStrokes.standard,
            b.strokes ?? RetroDesktopStrokes.standard,
            t,
          );
    RetroDesktopBevel? bevel() => a.bevel == null && b.bevel == null
        ? null
        : RetroDesktopBevel.lerp(
            a.bevel ?? a.appearance.bevel,
            b.bevel ?? b.appearance.bevel,
            t,
          );
    RetroDesktopFocusRing? focus() => a.focus == null && b.focus == null
        ? null
        : RetroDesktopFocusRing.lerp(
            a.focus ?? a.appearance.focus,
            b.focus ?? b.appearance.focus,
            t,
          );
    return _Options(
      appearance: t < .5 ? a.appearance : b.appearance,
      density: pick(a.density, b.density),
      device: pick(a.device, b.device),
      typeface: t < .5 ? a.typeface : b.typeface,
      shapes: shapes(),
      strokes: strokes(),
      bevel: bevel(),
      focus: focus(),
      desktop: pick(a.desktop, b.desktop),
      titleBar: pick(a.titleBar, b.titleBar),
      busy: pick(a.busy, b.busy),
      scrollArrows: pick(a.scrollArrows, b.scrollArrows),
      motion: RetroDesktopMotion.lerp(a.motion, b.motion, t),
      merges: t < .5 ? a.merges : b.merges,
      tapTargets: pick(a.tapTargets, b.tapTargets),
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
      components: RetroDesktopComponentThemes.lerp(
        a.components,
        b.components,
        t,
      ),
      textStyles: RetroDesktopTextStyles.lerp(a.textStyles, b.textStyles, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _Options &&
          other.appearance == appearance &&
          other.density == density &&
          other.device == device &&
          other.typeface == typeface &&
          other.shapes == shapes &&
          other.strokes == strokes &&
          other.bevel == bevel &&
          other.focus == focus &&
          other.desktop == desktop &&
          other.titleBar == titleBar &&
          other.busy == busy &&
          other.scrollArrows == scrollArrows &&
          other.motion == motion &&
          other.merges == merges &&
          other.tapTargets == tapTargets &&
          other.glyphs == glyphs &&
          other.extensions == extensions &&
          other.components == components &&
          other.textStyles == textStyles;

  @override
  int get hashCode => Object.hash(
    appearance,
    density,
    device,
    typeface,
    shapes,
    strokes,
    bevel,
    focus,
    desktop,
    titleBar,
    busy,
    scrollArrows,
    motion,
    merges,
    tapTargets,
    glyphs,
    extensions,
    components,
    textStyles,
  );
}

// [c] with its data inks left to [RetroDesktopColors.chartTones] to derive, as an app's own colours have them.
RetroDesktopColors _withoutChartTones(RetroDesktopColors c) =>
    RetroDesktopColors(
      brightness: c.brightness,
      desktop: c.desktop,
      desktopThreadLight: c.desktopThreadLight,
      desktopThreadDark: c.desktopThreadDark,
      desktopGlow: c.desktopGlow,
      platinum: c.platinum,
      platinumLight: c.platinumLight,
      platinumDark: c.platinumDark,
      bevelLight: c.bevelLight,
      bevelDark: c.bevelDark,
      bevelDarker: c.bevelDarker,
      outline: c.outline,
      control: c.control,
      controlSurface: c.controlSurface,
      paper: c.paper,
      paperDim: c.paperDim,
      divider: c.divider,
      text: c.text,
      textSecondary: c.textSecondary,
      textTertiary: c.textTertiary,
      highlight: c.highlight,
      highlightDark: c.highlightDark,
      highlightMid: c.highlightMid,
      highlightContainer: c.highlightContainer,
      onHighlight: c.onHighlight,
      highlightSurfaceTop: c.highlightSurfaceTop,
      highlightSurfaceMiddle: c.highlightSurfaceMiddle,
      highlightSurfaceBottom: c.highlightSurfaceBottom,
      thumbTop: c.thumbTop,
      thumbBottom: c.thumbBottom,
      hatch: c.hatch,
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
      pixelOutline: c.pixelOutline,
      tones: c.tones,
      illustration: c.illustration,
    );
