// Retro Desktop's tokens: colours, type, motion and the theme. `RetroDesktopTheme.of(context)` is the only way in.
// Greys are the machine, white wells are your content, the highlight means the act and now, and nothing else is
// coloured.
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
import 'desk.dart';
import 'component_themes.dart';
import 'glyphs.dart';
import 'behavior.dart';
import 'parts/common.dart' show RetroDesktopLastInput;
import 'parts/platform_words.dart';
import 'palette_swatch.dart' show RetroDesktopPaletteSwatch;

/// The width where the phone's stack of windows becomes the 12-column tiled desktop.
const double retroDesktopDeskWidth = 1024;

/// The look's colours by role: the machine's greys and bevels, the paper, the text, the highlight, and the text colours the
/// period's pictures draw with.
///
/// Which roles are free: the desktop ([desktop] and its threads), the paper ([paper], [paperDim]), the text and the
/// highlight (one hue: the act and now) change without leaving the look, and [RetroDesktopColors.from] derives the rest
/// from one brand colour. The machine's greys ([platinum], [platinumLight], [platinumDark]), the bevel roles
/// ([bevelLight], [bevelDark], [bevelDarker]) and the outlines ([outline], [control], [pixelOutline]) are parts of the
/// bevel, not free colours: each is a step of light on one surface, lit from the top start (the top left, or the top right
/// right to left), so retune them together (a lighter or darker machine) or not at all. A bevel lit from below, or a
/// light outline on a light surface, reads as a hole or as nothing.
@immutable
class RetroDesktopColors {
  /// Derives the machine, paper and highlight roles from an opaque [primary], over [surface] when given; the
  /// pictures' text colours keep the classic preset's.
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
  /// [tones] is kept as given, not copied: it must not be changed afterwards. [chartTones], when given, are the data
  /// text colours as given; left out, [chartTones] derives them from the highlight.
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
    Color? controlSurface,
    @Deprecated(
      'Use controlSurface. This was deprecated in retro_desktop_ui 4.1.0.',
    )
    Color? controlFace,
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
    Color? highlightSurfaceTop,
    @Deprecated(
      'Use highlightSurfaceTop. This was deprecated in retro_desktop_ui 4.1.0.',
    )
    Color? highlightFaceTop,
    Color? highlightSurfaceMiddle,
    @Deprecated(
      'Use highlightSurfaceMiddle. This was deprecated in retro_desktop_ui 4.1.0.',
    )
    Color? highlightFaceMiddle,
    Color? highlightSurfaceBottom,
    @Deprecated(
      'Use highlightSurfaceBottom. This was deprecated in retro_desktop_ui 4.1.0.',
    )
    Color? highlightFaceBottom,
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
  }) : assert(
         highlightSurfaceBottom != null || highlightFaceBottom != null,
         'highlightSurfaceBottom is required',
       ),
       highlightSurfaceBottom =
           (highlightSurfaceBottom ?? highlightFaceBottom) as Color,
       assert(
         highlightSurfaceMiddle != null || highlightFaceMiddle != null,
         'highlightSurfaceMiddle is required',
       ),
       highlightSurfaceMiddle =
           (highlightSurfaceMiddle ?? highlightFaceMiddle) as Color,
       assert(
         highlightSurfaceTop != null || highlightFaceTop != null,
         'highlightSurfaceTop is required',
       ),
       highlightSurfaceTop = (highlightSurfaceTop ?? highlightFaceTop) as Color,
       assert(
         controlSurface != null || controlFace != null,
         'controlSurface is required',
       ),
       controlSurface = (controlSurface ?? controlFace) as Color;

  /// Light or dark: [Brightness.dark] for the dark colours.
  final Brightness brightness;

  /// The desktop's background.
  final Color desktop;

  /// The light thread of the desktop's weave.
  final Color desktopThreadLight;

  /// The dark thread of the desktop's weave.
  final Color desktopThreadDark;

  /// A lighter background, for a host that marks a place on the desk (the look's own desk is flat: nothing glows).
  final Color desktopGlow;

  /// The machine's grey for window bodies, named for the late-90s platinum desktop, whose grey plates these are
  /// (Chisel draws its plates in them too).
  final Color platinum;

  /// The machine's grey for raised surfaces.
  final Color platinumLight;

  /// The machine's grey for pressed surfaces.
  final Color platinumDark;

  /// The bevel on the top and the start. A part of the bevel, not a free colour: retuned, it keeps its order of light
  /// against the surface, lighter than [bevelDark] and [bevelDarker].
  final Color bevelLight;

  /// The bevel on the bottom and the end. A part of the bevel, not a free colour: retuned, it keeps its order of light
  /// against the surface, darker than [bevelLight], lighter than [bevelDarker].
  final Color bevelDark;

  /// The bevel's deeper shade, on ridges and grips. A part of the bevel, not a free colour: retuned, it stays the
  /// darkest of the three.
  final Color bevelDarker;

  /// The line that frames a window.
  final Color outline;

  /// The line round a control: a token of its own, so night can lift it off the graphite.
  final Color control;

  /// The fill of Chisel's checkbox and radio wells: the paper, as a field's, so a well reads as one in dark mode too.
  final Color controlSurface;

  /// The fill of Chisel's checkbox and radio wells: the paper, as a field's, so a well reads as one by night too.
  @Deprecated(
    'Use controlSurface. This was deprecated in retro_desktop_ui 4.1.0.',
  )
  Color get controlFace => controlSurface;

  /// Your content's background: wells, fields and the page of a document.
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

  /// The background of a selected or lit part, tinted by [highlight]: pale in light mode, deep in dark mode.
  final Color highlightContainer;

  /// Words and glyphs that stand on [highlight].
  final Color onHighlight;

  /// The default button's surface at its top.
  final Color highlightSurfaceTop;

  /// The same as [highlightSurfaceTop].
  @Deprecated(
    'Use highlightSurfaceTop. This was deprecated in retro_desktop_ui 4.1.0.',
  )
  Color get highlightFaceTop => highlightSurfaceTop;

  /// The default button's surface at its middle.
  final Color highlightSurfaceMiddle;

  /// The same as [highlightSurfaceMiddle].
  @Deprecated(
    'Use highlightSurfaceMiddle. This was deprecated in retro_desktop_ui 4.1.0.',
  )
  Color get highlightFaceMiddle => highlightSurfaceMiddle;

  /// The default button's surface at its bottom.
  final Color highlightSurfaceBottom;

  /// The same as [highlightSurfaceBottom].
  @Deprecated(
    'Use highlightSurfaceBottom. This was deprecated in retro_desktop_ui 4.1.0.',
  )
  Color get highlightFaceBottom => highlightSurfaceBottom;

  /// The scroll thumb's surface at its top.
  final Color thumbTop;

  /// The scroll thumb's surface at its bottom.
  final Color thumbBottom;

  /// The hatch colour of a data bar.
  final Color hatch;

  /// The colour of window shadows.
  final Color shade;

  /// The lamp's glow in dark mode (nothing in light mode).
  final Color glow;

  /// The background under a desktop mark's name.
  final Color markLabel;

  /// A document icon's page.
  final Color iconPage;

  /// A document icon's fold.
  final Color iconFold;

  /// The lines on a document icon.
  final Color iconLine;

  /// A title bar box's surface while it is pressed; at rest the surface is midway between this and [titleBoxLight].
  final Color titleBoxDark;

  /// The lighter end of a title bar box's surface: at rest the box is painted midway between [titleBoxDark] and this.
  final Color titleBoxLight;

  /// The lighter end of a binder ring's surface: the ring is painted midway between this and [binderRingDark].
  final Color binderRingLight;

  /// The darker end of a binder ring's surface: the ring is painted midway between [binderRingLight] and this.
  final Color binderRingDark;

  /// The outline colour round a pixel silhouette.
  final Color pixelOutline;

  /// Flat illustration tones, from dry to wet; [chartTones] supplies data text colours.
  /// Not to be changed once given.
  final List<Color> tones;

  final List<Color>? _chartTones;

  /// Five data text colours: the ones the palette gives, as given; else five hues a fifth of the wheel apart from the
  /// highlight's, all at one tone (CIE L*, ui_core's `RawHct`): dark in light mode, light in dark mode, so each reads as well as
  /// the next on every plot and panel background. Matching dash and hatch patterns also distinguish series without colour.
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

  /// The text colours the pixel sky, its weather and what stands under it draw with.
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
    Color? controlSurface,
    @Deprecated(
      'Use controlSurface. This was deprecated in retro_desktop_ui 4.1.0.',
    )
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
    Color? highlightSurfaceTop,
    @Deprecated(
      'Use highlightSurfaceTop. This was deprecated in retro_desktop_ui 4.1.0.',
    )
    Color? highlightFaceTop,
    Color? highlightSurfaceMiddle,
    @Deprecated(
      'Use highlightSurfaceMiddle. This was deprecated in retro_desktop_ui 4.1.0.',
    )
    Color? highlightFaceMiddle,
    Color? highlightSurfaceBottom,
    @Deprecated(
      'Use highlightSurfaceBottom. This was deprecated in retro_desktop_ui 4.1.0.',
    )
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
    controlSurface: controlSurface ?? controlFace ?? this.controlSurface,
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
    highlightSurfaceTop:
        highlightSurfaceTop ?? highlightFaceTop ?? this.highlightSurfaceTop,
    highlightSurfaceMiddle:
        highlightSurfaceMiddle ??
        highlightFaceMiddle ??
        this.highlightSurfaceMiddle,
    highlightSurfaceBottom:
        highlightSurfaceBottom ??
        highlightFaceBottom ??
        this.highlightSurfaceBottom,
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

/// The text colours the period's pictures draw with: the thirteen tones of a pixel sky, its weather, what stands under it,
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

  /// The same text colours with the named ones replaced; a [sky] given here is copied.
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

  /// Interpolates every colour, and the sky tone by tone.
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

/// One preset in light or dark mode: what a designer picks. Everything else in [RetroDesktopColors] is worked out from
/// these, in [_Palette._colors], so no colour lives outside a seed.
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

  /// The data text colours 1.0 drew this palette's charts in, kept as they were.
  final List<Color>? chartTones;

  /// The art's tones, turned to this hue and scaled by [saturation]. The classic preset leaves it alone.
  double? get hue => null;
  double get saturation => 1;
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

/// A line height on the whole-pixel grid: Flutter ceils a paragraph's height where Blink keeps fractions.
double _exact(double size, double px) => px / size;

/// An app's own text styles, role by role, merged over the ones the look derives from its colours, its surfaces and the
/// window's width (a style given here keeps the look's for what it leaves null). A role left null is the look's.
///
/// ```dart
/// const RetroDesktopTextStyles(body: TextStyle(fontSize: 15, height: 1.4))
/// ```
@immutable
class RetroDesktopTextStyles with Diagnosticable {
  /// Each role's style over the look's; all null by default.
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

  /// Merged over the look's [RetroDesktopTextTheme.chrome].
  final TextStyle? chrome;

  /// Merged over the look's [RetroDesktopTextTheme.small].
  final TextStyle? small;

  /// Merged over the look's [RetroDesktopTextTheme.sub].
  final TextStyle? sub;

  /// Merged over the look's [RetroDesktopTextTheme.head].
  final TextStyle? head;

  /// Merged over the look's [RetroDesktopTextTheme.big].
  final TextStyle? big;

  /// Merged over the look's [RetroDesktopTextTheme.title].
  final TextStyle? title;

  /// Merged over the look's [RetroDesktopTextTheme.body].
  final TextStyle? body;

  /// Merged over the look's [RetroDesktopTextTheme.row].
  final TextStyle? row;

  /// Merged over the look's [RetroDesktopTextTheme.read].
  final TextStyle? read;

  /// Merged over the look's [RetroDesktopTextTheme.note].
  final TextStyle? note;

  /// Merged over the look's [RetroDesktopTextTheme.caption].
  final TextStyle? caption;

  /// Merged over the look's [RetroDesktopTextTheme.meta].
  final TextStyle? meta;

  /// Merged over the look's [RetroDesktopTextTheme.figure].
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

  /// This with the named roles changed.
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

  /// Between [a] and [b], role by role.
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

/// Type. Two families and a mono: Jersey 15 is the system typeface (chrome, heads, numerals), Atkinson the reading typeface,
/// Atkinson Mono only where numbers must align. Jersey has one weight: write no `fontWeight` on it, it does nothing.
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

  /// The color palette used by this scope.
  final RetroDesktopColors colors;

  /// The faces the styles are set in.
  final RetroDesktopTypeface typeface;

  /// An app's own styles, merged over the derived ones.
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
      fontFamilyFallback: behind.isEmpty ? null : behind,
    );
  }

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

/// What `RetroDesktopTheme.of(context)` returns.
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

  // The settings beside the colours: the appearance and each choice an app made over it.
  final _Options _o;

  /// A theme on [colors], an app's own: every colour Retro Desktop draws with, in light or dark mode as
  /// [RetroDesktopColors.brightness] says. Start from the default's (`RetroDesktopThemeData.classic().colors`) and
  /// `copyWith` what the app changes, or give each one; [RetroDesktopThemeData.from] derives them from one colour.
  ///
  /// Each other setting is the [appearance]'s when left null: [shapes], [bevel], [focus], [titleBar], [busy] and
  /// [scrollArrows]; [strokes] the look's 1 and 2, [desktop] the flat `colors.desktop`, [motion] instant
  /// ([RetroDesktopMotion.still]), [tapTargets] ui_core's minimums (40 under a finger), [components] every part's own.
  ///
  /// ```dart
  /// RetroDesktopThemeData(colors: RetroDesktopThemeData.classic().colors.copyWith(desktop: const Color(0xFF2F7F86)))
  /// ```
  factory RetroDesktopThemeData({
    required RetroDesktopColors colors,
    RetroDesktopAppearance appearance = RetroDesktopAppearance.platinum,
    RetroDesktopDensity? density,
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
      extensions: RawThemeExtensions(extensions),
      components: components,
      textStyles: textStyles,
    ),
  );

  /// Retro Desktop's own palette, the default: a periwinkle desktop with an indigo highlight in light mode, graphite with the
  /// indigo lit as a lamp in dark mode.
  factory RetroDesktopThemeData.classic([
    Brightness brightness = Brightness.light,
  ]) => _cache[('classic', brightness)] ??= _built(
    'classic',
    _classic,
    brightness,
  );

  /// The theme of [palette] at [brightness]: [defaultPalette] gives the default ([RetroDesktopThemeData.classic]); an
  /// app's own gives [RetroDesktopThemeData.from] its second swatch at [brightness] as the highlight and its third,
  /// when it has one, as the machine's grey (a palette's swatches are the desk, the highlight and the platinum, as
  /// [defaultPalette]'s are; the desk follows the highlight). For a palette whose every colour is the app's, build its
  /// [RetroDesktopColors] and give the app `RetroDesktopThemeData(colors:)` instead.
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

  /// Where the colours come from: `classic` for [RetroDesktopThemeData.classic], `custom` for an app's own
  /// ([RetroDesktopThemeData.new], [RetroDesktopThemeData.from]).
  final String id;
  final _Palette _palette;

  /// Current colours: on a highlighted surface, its own.
  final RetroDesktopColors colors;

  /// The page's colours, even on a highlighted surface.
  final RetroDesktopColors page;

  /// The resolved text styles for this theme.
  final RetroDesktopTextTheme textTheme;

  /// The window width this theme is set for, in logical pixels: the type and the window class follow it.
  /// [RetroDesktopTheme] sets it from the window and tells the parts under it when the window class changes, not at
  /// every pixel of a resize; a part that follows the window's every pixel reads `MediaQuery.widthOf`.
  final double width;

  /// Retro Desktop's own palette, the default, for an app's palette menu: its id (`classic`), its name, and its
  /// swatches in light and dark mode, the desk, the highlight and the platinum (what [RetroDesktopPaletteSwatch] draws).
  /// An app's own palettes go beside it as [RawNamedPalette]s; [RetroDesktopThemeData.fromPalette] turns any of them
  /// into a theme, and `RetroDesktopApp(palette:)` and `RetroDesktopHost(palette:)` take the stored choice.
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

  /// The same theme, its type set for [width].
  RetroDesktopThemeData atWidth(double width) => width == this.width
      ? this
      : RetroDesktopThemeData._(id, _palette, colors, page, width, _o);

  /// The stubs' page title and body text.
  TextStyle get h1 => textTheme.head;

  /// The main content shown beneath the heading.
  TextStyle get body => textTheme.body;

  /// True from 1024 wide up: the tiled desktop.
  bool get desk => width >= retroDesktopDeskWidth;

  /// Light or dark, as its [colors] are.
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

  /// Which desktop the parts draw: a bundle of the period's choices ([RetroDesktopAppearance.platinum], the late-90s
  /// desktop and the default, or [RetroDesktopAppearance.chisel], the mid-90s PC, or an app's own). Each choice it
  /// makes, the theme can override: [shapes], [bevel], [focus], [titleBar], [busy], [scrollArrows].
  RetroDesktopAppearance get appearance => _o.appearance;

  /// Whether the parts draw in the hard two-step hand (the mid-90s PC's): [bevel]'s `hard`. Flat surfaces, sunken fields
  /// and chosen segments, a pressed surface turned inside out.
  bool get chisel => bevel.hard;

  /// The outlines by role, for a part drawn in the look's hand: the app's ([RetroDesktopThemeData.new]'s `shapes`),
  /// else the [appearance]'s. A component theme or a part's `style:` sets one part's own, any [OutlinedBorder] as
  /// given.
  RetroDesktopShapes get shapes => _o.shapes ?? appearance.shapes;

  /// The look's line widths: the app's, else 1 and 2 as the period drew them.
  RetroDesktopStrokes get strokes => _o.strokes ?? RetroDesktopStrokes.standard;

  /// How raised and sunken surfaces are bevelled: the app's, else the [appearance]'s.
  RetroDesktopBevel get bevel => _o.bevel ?? appearance.bevel;

  /// A window's title bar: the app's, else the [appearance]'s.
  RetroDesktopTitleBar get titleBar => _o.titleBar ?? appearance.titleBar;

  /// The busy pointer: the app's, else the [appearance]'s.
  RetroDesktopBusyMark get busy => _o.busy ?? appearance.busy;

  /// Where a scroll bar's arrows stand: the app's, else the [appearance]'s.
  RetroDesktopScrollArrows get scrollArrows =>
      _o.scrollArrows ?? appearance.scrollArrows;

  /// What the desk under the windows is drawn with: the app's, else one flat `colors.desktop`.
  RetroDesktopPattern get desktop =>
      _o.desktop ?? const RetroDesktopPattern.solid();

  /// The tap targets the parts stand on, when the app set them here: a [RawTapTargetScope] of them stands under
  /// [RetroDesktopTheme]. Null keeps an app's scope above, else ui_core's minimums (40 square under a finger).
  RawTapTargets? get tapTargets => _o.tapTargets;

  /// How much space the parts give their contents; unless the app chose one,
  /// the platform's ([RetroDesktopDensity.adaptivePlatformDensity]). Touch
  /// targets keep their minimum.
  RetroDesktopDensity get density =>
      _o.density ?? RetroDesktopDensity.adaptivePlatformDensity;

  /// The faces the type is set in. The sizes are the look's; the reader's
  /// text scale applies on top.
  RetroDesktopTypeface get typeface => _o.typeface;

  // Every part's component theme, set through the flat `…Theme:` arguments of [copyWith].
  RetroDesktopComponentThemes get _components => _o.components;

  /// The look's timings: instant ([RetroDesktopMotion.still]) unless the app gives its own, as the period's desktops
  /// were. Reduce Motion is honoured wherever anything moves.
  RetroDesktopMotion get motion => _o.motion;

  /// The glyph each role is drawn in ([RawGlyph]: a close, a chevron, a check): the look's Lucide set
  /// ([RetroDesktopGlyphs.roles]) with the roles an app gave over it. Parts draw them by role ([RetroDesktopGlyph]).
  RawGlyphs get glyphs => _o.glyphs;

  /// An app's own tokens, kept on the theme by type and lerped with it ([RawThemeExtension]).
  RawThemeExtensions get extensions => _o.extensions;

  /// The extension of type [T] in [extensions], or null.
  T? extension<T>() => _o.extensions.get<T>();

  // The page change of the Material theme the look builds: [retroDesktopPageTransitions], or a fade in place where a
  // motion with a travel stands.
  Map<TargetPlatform, PageTransitionsBuilder> get _pageTransitions =>
      motion == RetroDesktopMotion.still
      ? retroDesktopPageTransitions
      : rawSwipeBack({
          for (final platform in TargetPlatform.values)
            platform: _RetroDesktopPageTransitions(motion),
        });

  /// The keyboard focus ring: the app's ([RetroDesktopThemeData.new]'s `focus`), else the [appearance]'s (Platinum's
  /// accent ring outside the part, Chisel's dotted rectangle inside its surface). A ring that gives no colour takes the
  /// highlight outside a part and the text's colour inside one; any colour, width and gap draw as given.
  RetroDesktopFocusRing get focus {
    final ring = _o.focus ?? appearance.focus;
    return ring.color != null
        ? ring
        : ring.copyWith(color: ring.inside ? colors.text : colors.highlight);
  }

  /// The class of the available window width, ui_core's (Material's breakpoints: compact under 600, medium to 840,
  /// expanded to 1200, large to 1600, extra large beyond).
  RawWindowSizeClass get window => RawWindowSizeClass.fromWidth(width);

  /// Returns a theme with the requested values replaced.
  RetroDesktopThemeData copyWith({
    RetroDesktopColors? colors,
    RetroDesktopColors? page,
    RetroDesktopAppearance? appearance,
    RetroDesktopDensity? density,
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
  }) => RetroDesktopThemeData._(
    id,
    _palette,
    colors ?? this.colors,
    page ?? colors ?? this.page,
    width,
    _o.copyWith(
      appearance: appearance,
      density: density,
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
      ),
    ),
  );

  /// Blends palettes, size, the settings that blend (outlines, widths, bevel depth, focus ring, motion) and every
  /// component style; the rest switch halfway.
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
      DiagnosticsProperty<RawTapTargets>(
        'tapTargets',
        tapTargets,
        defaultValue: null,
      ),
    );
  }

  /// Every part's component theme at once, as `ThemeData` holds Material's.
  RetroDesktopComponentThemes get components => _components;

  /// The app's own text styles, merged over the look's in [textTheme].
  RetroDesktopTextStyles get textStyles => _o.textStyles;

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

  /// A tag's and a flag's appearance.
  RetroDesktopStyle get tagTheme => _components.tag;

  /// A breadcrumb's appearance.
  RetroDesktopStyle get breadcrumbTheme => _components.breadcrumb;

  /// A table's, a data table's and a static one's appearance.
  RetroDesktopStyle get tableTheme => _components.table;

  /// A tree view's appearance.
  RetroDesktopStyle get treeTheme => _components.tree;

  /// A timeline's appearance.
  RetroDesktopStyle get timelineTheme => _components.timeline;

  /// A calendar's and a date range picker's appearance.
  RetroDesktopStyle get calendarTheme => _components.calendar;

  /// A popover's appearance.
  RetroDesktopStyle get popoverTheme => _components.popover;

  /// A menu bar's appearance.
  RetroDesktopStyle get menuBarTheme => _components.menuBar;

  /// A scroll area's track appearance.
  RetroDesktopStyle get scrollTrackTheme => _components.scrollTrack;

  /// A scroll area's thumb appearance.
  RetroDesktopStyle get scrollThumbTheme => _components.scrollThumb;

  /// A scroll area's arrow buttons appearance.
  RetroDesktopStyle get scrollArrowTheme => _components.scrollArrow;

  /// The states' (empty, loading, success, error, status view) appearance.
  RetroDesktopStyle get statusTheme => _components.status;

  /// A group box's appearance.
  RetroDesktopStyle get groupBoxTheme => _components.groupBox;

  /// A window shade's appearance.
  RetroDesktopStyle get windowShadeTheme => _components.windowShade;

  /// A rating's appearance.
  RetroDesktopStyle get ratingTheme => _components.rating;

  /// A pagination's appearance.
  RetroDesktopStyle get paginationTheme => _components.pagination;

  /// A colour picker's appearance.
  RetroDesktopStyle get colorPickerTheme => _components.colorPicker;

  /// The desktop's background appearance.
  RetroDesktopStyle get desktopTheme => _components.desktop;
}

/// [theme] with [motion]: Retro Desktop's own tests time its parts in motions an app does not set (the look is
/// instant). Not exported.
@visibleForTesting
RetroDesktopThemeData retroDesktopThemeWith(
  RetroDesktopThemeData theme, {
  required RetroDesktopMotion motion,
}) => theme.copyWith(motion: motion);

class _RetroDesktopScope extends InheritedTheme {
  const _RetroDesktopScope({required this.data, required super.child});
  final RetroDesktopThemeData data;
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

  /// The nearest installed theme, else the look's default (classic, in light mode) at the screen's width, as `Theme.of`
  /// falls back: a part built above the theme (a text field's selection handles in the root overlay, when the theme
  /// sits under the app's home rather than in its builder) still draws. [maybeOf] gives null there.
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
    // The Material and Cupertino words the app gives none of come from the look (parts/platform_words.dart),
    // whatever its locale: a missing set never throws.
    final missing = <LocalizationsDelegate<Object?>>[
      if (Localizations.of<MaterialLocalizations>(
            context,
            MaterialLocalizations,
          ) ==
          null)
        // ignore: deprecated_member_use_from_same_package
        retroDesktopMaterialWords,
      if (Localizations.of<CupertinoLocalizations>(
            context,
            CupertinoLocalizations,
          ) ==
          null)
        // ignore: deprecated_member_use_from_same_package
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
    // declares its spacing grid, so what reads the scope reads the look's. An app's own scope above stands, unless
    // the theme gives its own (`RetroDesktopThemeData(tapTargets:)`).
    final targets = data.tapTargets;
    if (targets != null) {
      under = RawTapTargetScope(targets: targets, child: under);
    } else if (RawTapTargets.maybeOf(context) == null) {
      under = RawTapTargetScope(targets: RawTapTargets.fallback, child: under);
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
      fontFamily: theme.typeface.body.fontFamily,
      fontFamilyFallback: switch ([
        ...theme.typeface.body.fallback,
        ...theme.typeface.fallback,
      ]) {
        final List<String> none when none.isEmpty => null,
        final behind => behind,
      },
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
/// AnimatedRetroDesktopTheme(data: RetroDesktopThemeData.classic(Brightness.dark), child: page)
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
/// its own surface (on the highlight's theme a task's checkbox lost its paper and read as a hollow outline).
class RetroDesktopOffHighlight extends StatelessWidget {
  /// Puts [child] back in [data].
  const RetroDesktopOffHighlight({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme from outside the highlighted row.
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

/// The look's page change on every platform, for your app's `ThemeData.pageTransitionsTheme`, Flutter's `MaterialApp`
/// or material_ui's: a `MaterialPageRoute` then changes as a [RetroDesktopPageRoute] does, in place and at once, where
/// the platform's slid in from the side or zoomed (on macOS, the Cupertino slide). The look's own pages and raised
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
    this.tapTargets,
    this.glyphs = RetroDesktopGlyphs.roles,
    this.extensions = RawThemeExtensions.empty,
    this.components = const RetroDesktopComponentThemes(),
    this.textStyles = const RetroDesktopTextStyles(),
  });

  final RetroDesktopAppearance appearance;
  final RetroDesktopDensity? density;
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
  final RawTapTargets? tapTargets;
  final RawGlyphs glyphs;
  final RawThemeExtensions extensions;
  final RetroDesktopComponentThemes components;
  final RetroDesktopTextStyles textStyles;

  _Options copyWith({
    RetroDesktopAppearance? appearance,
    RetroDesktopDensity? density,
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
    RawTapTargets? tapTargets,
    RawGlyphs? glyphs,
    RawThemeExtensions? extensions,
    RetroDesktopComponentThemes? components,
    RetroDesktopTextStyles? textStyles,
  }) => _Options(
    appearance: appearance ?? this.appearance,
    density: density ?? this.density,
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
          other.tapTargets == tapTargets &&
          other.glyphs == glyphs &&
          other.extensions == extensions &&
          other.components == components &&
          other.textStyles == textStyles;

  @override
  int get hashCode => Object.hash(
    appearance,
    density,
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
