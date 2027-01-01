// Neumorphism's tokens: one cast material, cool porcelain by default, lit from the top start (the top left, the top right in
// a right-to-left app), and one mineral pigment set into it. `NeumorphicTheme.of(context)` is the only way in. Porcelain is the look's palette; a palette changes the wall
// and the pigment together, and each mode is a seed of its own, decided rather than inverted.
//
// The pigment is not on `NeumorphicColors`. It means one thing, live, and a page reaches it only through a part that says
// so (`NeumorphicLiveText`, `NeumorphicLed`, `NeumorphicButton.filled`, a latched control): `NeumorphicPigment` is hidden from the barrel.

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'component_themes.dart';
import 'device.dart';
import 'knobs.dart';
import 'merge.dart';
import 'shapes.dart';
import 'helpers/page_motion.dart';

import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

/// What a message is about. Each value has its own icon.
enum NeumorphicTone {
  /// Something to know.
  info,

  /// Done or in order.
  success,

  /// Needs attention.
  warning,

  /// Failed, or about to destroy something.
  danger,
}

/// The width of a window from which pages use their layout for a desktop.
const double neumorphicDesktopBreakpoint = 1024;

/// The default of [NeumorphicScaffold.maxWidth]: the largest width of a page, with its margins.
const double neumorphicPageMaxWidth = 1264;

/// The width of a line between rows.
const double neumorphicRuleWidth = 1;

/// The width of an outline, such as with high contrast.
const double neumorphicEdgeWidth = 1.5;

/// The size of a window, by its width. The desktop layout of a page begins at another width,
/// [neumorphicDesktopBreakpoint].
enum NeumorphicWindow {
  /// Below 600, such as a phone.
  compact,

  /// From 600, such as a small tablet.
  medium,

  /// From 840, such as a large tablet.
  expanded,

  /// From 1200, such as a desktop.
  large;

  /// The size for a window that is [width] wide.
  static NeumorphicWindow forWidth(double width) => width < 600
      ? compact
      : width < 840
      ? medium
      : width < 1200
      ? expanded
      : large;
}

/// Neumorphism's default corner radii. In a widget, take the radii of the theme from [NeumorphicThemeData.shapes].
abstract final class NeumorphicRadii {
  /// A card, a menu or a sheet.
  static const double slab = 20;

  /// A recessed surface with text or a chart in it, or a group of buttons.
  static const double well = 14;

  /// A button, a field or a picture.
  static const double control = 12;

  /// A chip, or an event in a day's plan.
  static const double chip = 10;

  /// A segment in its group, or a small mark with a number.
  static const double cap = 8;

  /// The smallest radius.
  static const double least = 6;
}

/// The colours of the lights and the sky in Neumorphism's pictures.
@immutable
class NeumorphicArtColors {
  /// The colours for the pictures of a palette.
  const NeumorphicArtColors({
    required this.lamp,
    required this.moon,
    required this.moonShade,
    required this.star,
  });

  /// The light in a window.
  final Color lamp;

  /// The light side of the moon.
  final Color moon;

  /// The dark side of the moon.
  final Color moonShade;

  /// The stars.
  final Color star;

  /// Between [a] and [b] at [t].
  static NeumorphicArtColors lerp(
    NeumorphicArtColors a,
    NeumorphicArtColors b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return NeumorphicArtColors(
      lamp: Color.lerp(a.lamp, b.lamp, t)!,
      moon: Color.lerp(a.moon, b.moon, t)!,
      moonShade: Color.lerp(a.moonShade, b.moonShade, t)!,
      star: Color.lerp(a.star, b.star, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NeumorphicArtColors &&
      other.lamp == lamp &&
      other.moon == moon &&
      other.moonShade == moonShade &&
      other.star == star;

  @override
  int get hashCode => Object.hash(lamp, moon, moonShade, star);
}

/// Neumorphism's colours. [accent] is for the main button and for what is chosen, and [background] for the page and all
/// surfaces on it.
///
/// [NeumorphicThemeData.from] makes a whole palette from two colours. To change single ones, use [copyWith].
@immutable
class NeumorphicColors {
  const NeumorphicColors._({
    required this.dark,
    required this.background,
    required this.surfaceStart,
    required this.surfaceEnd,
    required this.wellStart,
    required this.wellEnd,
    required this.highlight,
    required this.highlightSoft,
    required this.shadow,
    required this.shadowDeep,
    required this.shadowInset,
    required this.innerHighlight,
    required this.crease,
    required this.text,
    required this.textSecondary,
    required this.textTertiary,
    required this.quiet,
    required this.edge,
    required this.danger,
    required this.barStart,
    required this.barEnd,
    required this.domeLight,
    required this.domeMid,
    required this.domeDark,
    required this.fluteHighlight,
    required this.fluteShadow,
    required this.art,
    required this.toneLight,
    required this.toneMid,
    required this.toneDark,
    required this.toneDetail,
    required this._pigment,
    required this._pigmentHi,
    required this._pigmentDk,
    required this._pigmentInk,
    required this._pigmentInkLit,
    required this._onPigment,
    this._pigmentMark,
    this._light = Alignment.topLeft,
  });

  /// Whether they are for dark mode.
  final bool dark;

  /// The background of a page, which is also the colour of its surfaces.
  final Color background;

  /// The two ends of the gradient on a raised surface.
  final Color surfaceStart, surfaceEnd;

  /// The two ends of the gradient on a recessed or pressed surface.
  final Color wellStart, wellEnd;

  /// The light and the dark shadows that make the relief, in several strengths. [shadowInset] is the one inside a
  /// recessed surface.
  final Color highlight, highlightSoft, shadow, shadowDeep, shadowInset;

  /// The thin light line and the thin dark line at an edge.
  final Color innerHighlight, crease;

  /// Text: normal, less important, and least important, such as a caption.
  final Color text, textSecondary, textTertiary;

  /// Marks without text, such as the small lines of a scale. Don't use it for text.
  final Color quiet;

  /// The outline of a component that has one, such as with high contrast.
  final Color edge;

  /// The text and the icon of an error, and of an action that destroys something.
  final Color danger;

  /// The bars of a chart, from top to bottom.
  final Color barStart, barEnd;

  /// The gradient on a round surface, such as a dial or a knob.
  final Color domeLight, domeMid, domeDark;

  /// The light and the dark lines round a dial.
  final Color fluteHighlight, fluteShadow;

  /// The colours of Neumorphism's own pictures.
  final NeumorphicArtColors art;

  /// Greys from light to dark, for a drawing of your own.
  final Color toneLight, toneMid, toneDark, toneDetail;

  final Color _pigment,
      _pigmentHi,
      _pigmentDk,
      _pigmentInk,
      _pigmentInkLit,
      _onPigment;

  /// The [accentMark] that was set; null if there is none.
  final Color? _pigmentMark;

  /// Where the light comes from.
  final Alignment _light;

  /// These colours with the light from [light].
  NeumorphicColors _towards(Alignment light) => light == _light
      ? this
      : NeumorphicColors._(
          dark: dark,
          background: background,
          surfaceStart: surfaceStart,
          surfaceEnd: surfaceEnd,
          wellStart: wellStart,
          wellEnd: wellEnd,
          highlight: highlight,
          highlightSoft: highlightSoft,
          shadow: shadow,
          shadowDeep: shadowDeep,
          shadowInset: shadowInset,
          innerHighlight: innerHighlight,
          crease: crease,
          text: text,
          textSecondary: textSecondary,
          textTertiary: textTertiary,
          quiet: quiet,
          edge: edge,
          danger: danger,
          barStart: barStart,
          barEnd: barEnd,
          domeLight: domeLight,
          domeMid: domeMid,
          domeDark: domeDark,
          fluteHighlight: fluteHighlight,
          fluteShadow: fluteShadow,
          art: art,
          toneLight: toneLight,
          toneMid: toneMid,
          toneDark: toneDark,
          toneDetail: toneDetail,
          pigment: _pigment,
          pigmentHi: _pigmentHi,
          pigmentDk: _pigmentDk,
          pigmentInk: _pigmentInk,
          pigmentInkLit: _pigmentInkLit,
          onPigment: _onPigment,
          pigmentMark: _pigmentMark,
          light: light,
        );

  /// A copy with the given colours replaced. Those of the accent have other names here: [pigment] sets the [accent],
  /// [onPigment] the [onAccent], [pigmentText] the [accentText] and [pigmentMark] the [accentMark]. [pigmentHi] and
  /// [pigmentDk] are the light and the dark end of its gradient, and [pigmentTextOnTint] is accent text on a tint of
  /// the accent.
  ///
  /// Replace them together, so that text in and on the accent colour stays easy to read.
  NeumorphicColors copyWith({
    bool? dark,
    Color? background,
    Color? surfaceStart,
    Color? surfaceEnd,
    Color? wellStart,
    Color? wellEnd,
    Color? highlight,
    Color? highlightSoft,
    Color? shadow,
    Color? shadowDeep,
    Color? shadowInset,
    Color? innerHighlight,
    Color? crease,
    Color? text,
    Color? textSecondary,
    Color? textTertiary,
    Color? quiet,
    Color? edge,
    Color? danger,
    Color? barStart,
    Color? barEnd,
    Color? domeLight,
    Color? domeMid,
    Color? domeDark,
    Color? fluteHighlight,
    Color? fluteShadow,
    NeumorphicArtColors? art,
    Color? toneLight,
    Color? toneMid,
    Color? toneDark,
    Color? toneDetail,
    Color? pigment,
    Color? pigmentHi,
    Color? pigmentDk,
    Color? pigmentText,
    Color? pigmentTextOnTint,
    Color? onPigment,
    Color? pigmentMark,
  }) => NeumorphicColors._(
    dark: dark ?? this.dark,
    background: background ?? this.background,
    surfaceStart: surfaceStart ?? this.surfaceStart,
    surfaceEnd: surfaceEnd ?? this.surfaceEnd,
    wellStart: wellStart ?? this.wellStart,
    wellEnd: wellEnd ?? this.wellEnd,
    highlight: highlight ?? this.highlight,
    highlightSoft: highlightSoft ?? this.highlightSoft,
    shadow: shadow ?? this.shadow,
    shadowDeep: shadowDeep ?? this.shadowDeep,
    shadowInset: shadowInset ?? this.shadowInset,
    innerHighlight: innerHighlight ?? this.innerHighlight,
    crease: crease ?? this.crease,
    text: text ?? this.text,
    textSecondary: textSecondary ?? this.textSecondary,
    textTertiary: textTertiary ?? this.textTertiary,
    quiet: quiet ?? this.quiet,
    edge: edge ?? this.edge,
    danger: danger ?? this.danger,
    barStart: barStart ?? this.barStart,
    barEnd: barEnd ?? this.barEnd,
    domeLight: domeLight ?? this.domeLight,
    domeMid: domeMid ?? this.domeMid,
    domeDark: domeDark ?? this.domeDark,
    fluteHighlight: fluteHighlight ?? this.fluteHighlight,
    fluteShadow: fluteShadow ?? this.fluteShadow,
    art: art ?? this.art,
    toneLight: toneLight ?? this.toneLight,
    toneMid: toneMid ?? this.toneMid,
    toneDark: toneDark ?? this.toneDark,
    toneDetail: toneDetail ?? this.toneDetail,
    pigment: pigment ?? _pigment,
    pigmentHi: pigmentHi ?? _pigmentHi,
    pigmentDk: pigmentDk ?? _pigmentDk,
    pigmentInk: pigmentText ?? _pigmentInk,
    pigmentInkLit: pigmentTextOnTint ?? _pigmentInkLit,
    onPigment: onPigment ?? _onPigment,
    pigmentMark: pigmentMark ?? (pigment == null ? _pigmentMark : null),
    light: _light,
  );

  /// The colours at [t] between [a] and [b]. [dark] changes in the middle.
  static NeumorphicColors lerp(
    NeumorphicColors a,
    NeumorphicColors b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return NeumorphicColors._(
      dark: t < .5 ? a.dark : b.dark,
      background: Color.lerp(a.background, b.background, t)!,
      surfaceStart: Color.lerp(a.surfaceStart, b.surfaceStart, t)!,
      surfaceEnd: Color.lerp(a.surfaceEnd, b.surfaceEnd, t)!,
      wellStart: Color.lerp(a.wellStart, b.wellStart, t)!,
      wellEnd: Color.lerp(a.wellEnd, b.wellEnd, t)!,
      highlight: Color.lerp(a.highlight, b.highlight, t)!,
      highlightSoft: Color.lerp(a.highlightSoft, b.highlightSoft, t)!,
      shadow: Color.lerp(a.shadow, b.shadow, t)!,
      shadowDeep: Color.lerp(a.shadowDeep, b.shadowDeep, t)!,
      shadowInset: Color.lerp(a.shadowInset, b.shadowInset, t)!,
      innerHighlight: Color.lerp(a.innerHighlight, b.innerHighlight, t)!,
      crease: Color.lerp(a.crease, b.crease, t)!,
      text: Color.lerp(a.text, b.text, t)!,
      textSecondary: Color.lerp(a.textSecondary, b.textSecondary, t)!,
      textTertiary: Color.lerp(a.textTertiary, b.textTertiary, t)!,
      quiet: Color.lerp(a.quiet, b.quiet, t)!,
      edge: Color.lerp(a.edge, b.edge, t)!,
      danger: Color.lerp(a.danger, b.danger, t)!,
      barStart: Color.lerp(a.barStart, b.barStart, t)!,
      barEnd: Color.lerp(a.barEnd, b.barEnd, t)!,
      domeLight: Color.lerp(a.domeLight, b.domeLight, t)!,
      domeMid: Color.lerp(a.domeMid, b.domeMid, t)!,
      domeDark: Color.lerp(a.domeDark, b.domeDark, t)!,
      fluteHighlight: Color.lerp(a.fluteHighlight, b.fluteHighlight, t)!,
      fluteShadow: Color.lerp(a.fluteShadow, b.fluteShadow, t)!,
      art: NeumorphicArtColors.lerp(a.art, b.art, t),
      toneLight: Color.lerp(a.toneLight, b.toneLight, t)!,
      toneMid: Color.lerp(a.toneMid, b.toneMid, t)!,
      toneDark: Color.lerp(a.toneDark, b.toneDark, t)!,
      toneDetail: Color.lerp(a.toneDetail, b.toneDetail, t)!,
      pigment: Color.lerp(a._pigment, b._pigment, t)!,
      pigmentHi: Color.lerp(a._pigmentHi, b._pigmentHi, t)!,
      pigmentDk: Color.lerp(a._pigmentDk, b._pigmentDk, t)!,
      pigmentInk: Color.lerp(a._pigmentInk, b._pigmentInk, t)!,
      pigmentInkLit: Color.lerp(a._pigmentInkLit, b._pigmentInkLit, t)!,
      onPigment: Color.lerp(a._onPigment, b._onPigment, t)!,
      pigmentMark: a._pigmentMark == null && b._pigmentMark == null
          ? null
          : Color.lerp(a.accentMark, b.accentMark, t),
      light: Alignment.lerp(a._light, b._light, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NeumorphicColors &&
          other.dark == dark &&
          other.background == background &&
          other.surfaceStart == surfaceStart &&
          other.surfaceEnd == surfaceEnd &&
          other.wellStart == wellStart &&
          other.wellEnd == wellEnd &&
          other.highlight == highlight &&
          other.highlightSoft == highlightSoft &&
          other.shadow == shadow &&
          other.shadowDeep == shadowDeep &&
          other.shadowInset == shadowInset &&
          other.innerHighlight == innerHighlight &&
          other.crease == crease &&
          other.text == text &&
          other.textSecondary == textSecondary &&
          other.textTertiary == textTertiary &&
          other.quiet == quiet &&
          other.edge == edge &&
          other.danger == danger &&
          other.barStart == barStart &&
          other.barEnd == barEnd &&
          other.domeLight == domeLight &&
          other.domeMid == domeMid &&
          other.domeDark == domeDark &&
          other.fluteHighlight == fluteHighlight &&
          other.fluteShadow == fluteShadow &&
          other.art == art &&
          other.toneLight == toneLight &&
          other.toneMid == toneMid &&
          other.toneDark == toneDark &&
          other.toneDetail == toneDetail &&
          other._pigment == _pigment &&
          other._pigmentHi == _pigmentHi &&
          other._pigmentDk == _pigmentDk &&
          other._pigmentInk == _pigmentInk &&
          other._pigmentInkLit == _pigmentInkLit &&
          other._onPigment == _onPigment &&
          other._pigmentMark == _pigmentMark &&
          other._light == _light;

  @override
  int get hashCode => Object.hashAll([
    dark,
    background,
    surfaceStart,
    surfaceEnd,
    wellStart,
    wellEnd,
    highlight,
    highlightSoft,
    shadow,
    shadowDeep,
    shadowInset,
    innerHighlight,
    crease,
    text,
    textSecondary,
    textTertiary,
    quiet,
    edge,
    danger,
    barStart,
    barEnd,
    domeLight,
    domeMid,
    domeDark,
    fluteHighlight,
    fluteShadow,
    art,
    toneLight,
    toneMid,
    toneDark,
    toneDetail,
    _pigment,
    _pigmentHi,
    _pigmentDk,
    _pigmentInk,
    _pigmentInkLit,
    _onPigment,
    _pigmentMark,
    _light,
  ]);

  /// The accent colour: the main button and what is chosen.
  Color get accent => _pigment;

  /// Text and icons on [accent].
  Color get onAccent => _onPigment;

  /// Text in the accent colour on the [background].
  Color get accentText => _pigmentInk;

  /// The accent colour for marks without text on them, such as a chosen icon, a slider, a progress bar or a line in a
  /// chart. It is [accent] unless you set `pigmentMark` in [copyWith], such as for an accent that is hard to see on the
  /// [background].
  Color get accentMark => _pigmentMark ?? _pigment;

  /// The surface below the line of a chart.
  Color get area => textSecondary.withValues(alpha: dark ? .14 : .18);
}

/// The accent's colours, for the components. Not exported; use [NeumorphicColors.accent].
extension NeumorphicPigment on NeumorphicColors {
  /// The accent colour.
  Color get pigment => _pigment;

  /// The light end of the accent's gradient.
  Color get pigmentHi => _pigmentHi;

  /// The dark end of the accent's gradient.
  Color get pigmentDk => _pigmentDk;

  /// Text in the accent colour.
  Color get pigmentText => _pigmentInk;

  /// Text in the accent colour on a tint of it.
  Color get pigmentTextOnTint => _pigmentInkLit;

  /// Text on the accent colour.
  Color get onPigment => _onPigment;

  /// The accent colour for a mark without text on it.
  Color get mark => accentMark;

  /// The light end of the gradient of a [mark].
  Color get markHi => _pigmentMark == null
      ? _pigmentHi
      : Color.lerp(_pigmentMark, const Color(0xFFFFFFFF), .2)!;

  /// The dark end of the gradient of a [mark].
  Color get markDk => _pigmentMark == null
      ? _pigmentDk
      : Color.lerp(_pigmentMark, const Color(0xFF000000), .12)!;

  /// The tint of the accent colour on a pressed surface.
  Color get wash => _pigment.withValues(alpha: dark ? .10 : .13);

  /// The light round an LED.
  Color get ledGlow => _pigment.withValues(alpha: dark ? .25 : .18);
}

/// Where the light comes from, for the components. Not exported; set it in [NeumorphicReliefStyle.light].
extension NeumorphicLightPlacement on NeumorphicColors {
  /// The direction of the light: from the top left, or from the top right in a right-to-left language.
  Alignment get light => _light;

  /// The [offset], given for light from the top left, turned to the direction of the light.
  Offset lit(Offset offset) =>
      Offset(offset.dx * -_light.x, offset.dy * -_light.y);

  /// The angle of a gradient, given for light from the top left, turned to the direction of the light.
  double litAngle(double degrees) {
    final r = degrees * math.pi / 180;
    final turned = math.atan2(-_light.x * math.sin(r), -_light.y * math.cos(r));
    return (turned * 180 / math.pi) % 360;
  }

  /// A place across a box, from 0 to 1, given for light from the top left, turned to the direction of the light.
  double litAcross(double share) => .5 + (share - .5) * -_light.x;

  /// A place down a box, from 0 to 1, given for light from the top left, turned to the direction of the light.
  double litDown(double share) => .5 + (share - .5) * -_light.y;
}

/// The few colours that a palette is made from.
class _Seed {
  const _Seed({
    required this.dark,
    required this.ground,
    required this.faceStart,
    required this.faceEnd,
    required this.wellStart,
    required this.wellEnd,
    required this.highlight,
    required this.shadow,
    required this.shadowDeep,
    required this.shadowInset,
    required this.rim,
    required this.crease,
    required this.ink,
    required this.inkSecondary,
    required this.inkTertiary,
    required this.quiet,
    required this.barStart,
    required this.barEnd,
    required this.domeLight,
    required this.domeMid,
    required this.domeDark,
    required this.lamp,
    required this.moon1,
    required this.moon2,
    required this.pigment,
    required this.pigmentHi,
    required this.pigmentDk,
    required this.pigmentInk,
    required this.pigmentInkLit,
    required this.onPigment,
    this.danger = const Color(0xFFB3261E),
  });
  final bool dark;
  final Color ground,
      faceStart,
      faceEnd,
      wellStart,
      wellEnd,
      highlight,
      shadow,
      shadowDeep,
      shadowInset,
      rim,
      crease,
      ink,
      inkSecondary,
      inkTertiary,
      quiet,
      barStart,
      barEnd,
      domeLight,
      domeMid,
      domeDark,
      lamp,
      moon1,
      moon2,
      pigment,
      pigmentHi,
      pigmentDk,
      pigmentInk,
      pigmentInkLit,
      onPigment;

  /// The colour of errors. It differs from an accent colour that is red.
  final Color danger;

  NeumorphicColors get colors => NeumorphicColors._(
    dark: dark,
    background: ground,
    surfaceStart: faceStart,
    surfaceEnd: faceEnd,
    wellStart: wellStart,
    wellEnd: wellEnd,
    // In dark mode the light side is a faint rim: the ground lifted a little toward the seed's light, never a glow. The
    // dark side carries the depth.
    highlight: dark
        ? Color.lerp(ground, highlight.withValues(alpha: 1), .15)!
        : highlight,
    highlightSoft: dark
        ? Color.lerp(ground, highlight.withValues(alpha: 1), .1)!
        : highlight.withValues(alpha: highlight.a * .74),
    shadow: shadow,
    shadowDeep: shadowDeep,
    shadowInset: shadowInset,
    innerHighlight: rim,
    crease: crease,
    text: ink,
    textSecondary: inkSecondary,
    textTertiary: inkTertiary,
    quiet: quiet,
    edge: Color.lerp(quiet, inkTertiary, .45)!,
    // The palette's red as designed: a failure and a destructive act.
    danger: danger,
    barStart: barStart,
    barEnd: barEnd,
    domeLight: domeLight,
    domeMid: domeMid,
    domeDark: domeDark,
    fluteHighlight: highlight.withValues(alpha: dark ? .13 : .95),
    fluteShadow: shadow.withValues(alpha: dark ? .55 : .75),
    art: NeumorphicArtColors(
      lamp: lamp,
      moon: moon1,
      moonShade: moon2,
      star: dark
          ? moon1.withValues(alpha: .55)
          : shadowDeep.withValues(alpha: shadowDeep.a * .96),
    ),
    toneLight: dark
        ? Color.lerp(faceStart, inkTertiary, .22)!
        : Color.lerp(faceStart, inkTertiary, .02)!,
    toneMid: dark
        ? Color.lerp(wellStart, inkTertiary, .04)!
        : Color.lerp(wellStart, inkTertiary, .18)!,
    toneDark: dark
        ? Color.lerp(faceStart, inkTertiary, .36)!
        : Color.lerp(wellStart, inkTertiary, .32)!,
    toneDetail: inkSecondary,
    pigment: pigment,
    pigmentHi: pigmentHi,
    pigmentDk: pigmentDk,
    pigmentInk: pigmentInk,
    pigmentInkLit: pigmentInkLit,
    onPigment: onPigment,
  );
}

/// A palette in light and dark.
class _Palette {
  const _Palette(this.day, this.night);
  final _Seed day, night;
}

_Seed _brandSeed(Color ground, Color pigment, Brightness brightness) {
  const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
  final dark = brightness == Brightness.dark;
  final paper = dark ? black : white, ink = dark ? white : black;
  // The wall stays in a soft material's band whatever neutral it is given, in that neutral's own hue: a pale plaster in
  // light mode (tone 85 to 93), a deep one in dark mode (tone 10 to 20). Its light and shadow need that room either
  // side; a black named in light mode made a muddy mid-grey slab, a white in dark mode a grey one.
  final neutral = RawNeutralTones.of(Color.alphaBlend(ground, paper));
  final base = neutral.tone(
    dark
        ? neutral.ownTone.clamp(10.0, 20.0)
        : neutral.ownTone.clamp(85.0, 93.0),
  );
  Color mix(Color a, Color b, double amount) => Color.lerp(a, b, amount)!;
  final faceStart = mix(base, white, dark ? .035 : .07);
  final faceEnd = mix(base, black, dark ? .16 : .035);
  final wellStart = mix(base, black, dark ? .23 : .05);
  final wellEnd = mix(base, white, dark ? .012 : .025);
  // Words are the wall's own hue at the look's tones: dark in light mode, pale in dark mode.
  Color word(double day, double night) => neutral.tone(dark ? night : day);
  // The pigment is the fill as given. Its words are white or the wall's near-black, whichever reads better on it.
  final act = Color.alphaBlend(pigment, paper);
  final onAct = RawPalette.mostReadable([white, neutral.tone(6)], on: [act]);
  final actDeep = mix(act, ink, .12);
  // The pigment's words on the wall: its own hue at the look's tone for accent words.
  final pigmentInk = RawHct.fromColor(act).withTone(dark ? 80 : 40).toColor();
  return _Seed(
    dark: dark,
    ground: base,
    faceStart: faceStart,
    faceEnd: faceEnd,
    wellStart: wellStart,
    wellEnd: wellEnd,
    highlight: white.withValues(alpha: dark ? .08 : .95),
    shadow: black.withValues(alpha: dark ? .75 : .25),
    shadowDeep: black.withValues(alpha: dark ? .62 : .32),
    shadowInset: black.withValues(alpha: dark ? .6 : .27),
    rim: white.withValues(alpha: dark ? .1 : .85),
    crease: black.withValues(alpha: dark ? .35 : .12),
    ink: word(10, 93),
    inkSecondary: word(28, 80),
    inkTertiary: word(38, 70),
    quiet: word(50, 58),
    barStart: word(42, 64),
    barEnd: word(28, 80),
    domeLight: mix(base, white, dark ? .1 : .55),
    domeMid: base,
    domeDark: mix(base, black, dark ? .15 : .08),
    lamp: mix(act, white, .35),
    moon1: mix(base, white, .6),
    moon2: mix(base, white, .15),
    pigment: act,
    pigmentHi: mix(act, white, .2),
    pigmentDk: actDeep,
    pigmentInk: pigmentInk,
    pigmentInkLit: pigmentInk,
    onPigment: onAct,
    danger: dark ? const Color(0xFFFF6252) : const Color(0xFFB3261E),
  );
}

/// Neumorphism's default colours.
const _plaster = _Palette(
  _Seed(
    dark: false,
    ground: Color(0xFFE4E8EE),
    faceStart: Color(0xFFEDF0F5),
    faceEnd: Color(0xFFD8DDE5),
    wellStart: Color(0xFFD5DAE2),
    wellEnd: Color(0xFFE7EBF0),
    highlight: Color(0xF2FFFFFF),
    shadow: Color(0x66606E8C),
    shadowDeep: Color(0x7A52607E),
    shadowInset: Color(0x70606E8C),
    rim: Color(0xD9FFFFFF),
    crease: Color(0x1F3C4A68),
    ink: Color(0xFF121826),
    inkSecondary: Color(0xFF3A4356),
    inkTertiary: Color(0xFF485264),
    quiet: Color(0xFF6E7889),
    barStart: Color(0xFF4C566B),
    barEnd: Color(0xFF2F3849),
    domeLight: Color(0xFFFBFCFE),
    domeMid: Color(0xFFE4E8EE),
    domeDark: Color(0xFFCDD3DD),
    lamp: Color(0xFFFFAA60),
    moon1: Color(0xFFFBFCFE),
    moon2: Color(0xFFE4E8EE),
    pigment: Color(0xFF2E46D0),
    pigmentHi: Color(0xFF5E78F2),
    pigmentDk: Color(0xFF2337B0),
    pigmentInk: Color(0xFF2E46D0),
    pigmentInkLit: Color(0xFF2337B0),
    onPigment: Color(0xFFFFFFFF),
    danger: Color(0xFFB3261E),
  ),
  _Seed(
    dark: true,
    ground: Color(0xFF1E2431),
    faceStart: Color(0xFF272E3C),
    faceEnd: Color(0xFF181D28),
    wellStart: Color(0xFF151A24),
    wellEnd: Color(0xFF232A37),
    highlight: Color(0x12B4C8FF),
    shadow: Color(0x8C03060E),
    shadowDeep: Color(0x9E03060E),
    shadowInset: Color(0x9903060E),
    rim: Color(0x1AC8D7FF),
    crease: Color(0x59000000),
    ink: Color(0xFFEEF1F7),
    inkSecondary: Color(0xFFC3CAD8),
    inkTertiary: Color(0xFF98A1B3),
    quiet: Color(0xFF7C869A),
    barStart: Color(0xFFD3D9E5),
    barEnd: Color(0xFFAEB7C8),
    domeLight: Color(0xFF343C4C),
    domeMid: Color(0xFF262D3A),
    domeDark: Color(0xFF191E29),
    lamp: Color(0xFFFF9A4E),
    moon1: Color(0xFFE2E9FA),
    moon2: Color(0xFF94A2C4),
    pigment: Color(0xFF7896FF),
    pigmentHi: Color(0xFFA3B8FF),
    pigmentDk: Color(0xFF6584F5),
    pigmentInk: Color(0xFF93ABFF),
    pigmentInkLit: Color(0xFF93ABFF),
    onPigment: Color(0xFF121826),
    danger: Color(0xFFFF6252),
  ),
);

/// The line height for [px] at a font size of [size], a little smaller so that Flutter doesn't round it up.
double _lh(double size, double px) => (px - .01) / size;

/// Neumorphism's text styles, all in one font, Manrope. In a theme they fit the width of the window: [page] is larger
/// on a desktop.
@immutable
class NeumorphicTextTheme {
  const NeumorphicTextTheme._(this.colors, this.desk, this.typeface);

  /// The colours of the text.
  final NeumorphicColors colors;

  /// Whether they are for a window of 1024 or wider.
  final bool desk;

  /// The font, and how large the text is.
  final NeumorphicTypeface typeface;

  /// The smallest text, such as the labels of a chart.
  TextStyle get micro => _t(12, 16, FontWeight.w600, colors.textTertiary);

  /// A caption, or a text that explains something.
  TextStyle get caption => _t(14, 20, FontWeight.w500, colors.textTertiary);

  /// The title of a card or a dialog.
  TextStyle get title => _t(16, 22, FontWeight.w700, colors.text);

  /// Text to read.
  TextStyle get body => _t(16, 22, FontWeight.w500, colors.text);

  /// A number in a card.
  TextStyle get value => _t(20, 26, FontWeight.w600, colors.text, -.01, true);

  /// The title of a page.
  TextStyle get page => desk
      ? _t(48, 52, FontWeight.w300, colors.text, -.03, true)
      : _t(30, 36, FontWeight.w600, colors.text, -.02, true);

  /// A very large number.
  TextStyle get figure => _t(48, 52, FontWeight.w300, colors.text, -.03, true);

  /// A copy with the given values replaced.
  NeumorphicTextTheme copyWith({
    NeumorphicColors? colors,
    bool? desk,
    NeumorphicTypeface? typeface,
  }) => NeumorphicTextTheme._(
    colors ?? this.colors,
    desk ?? this.desk,
    typeface ?? this.typeface,
  );

  /// The text styles at [t] between [a] and [b]. The sizes for a desktop change in the middle.
  static NeumorphicTextTheme lerp(
    NeumorphicTextTheme a,
    NeumorphicTextTheme b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return NeumorphicTextTheme._(
      NeumorphicColors.lerp(a.colors, b.colors, t),
      t < .5 ? a.desk : b.desk,
      NeumorphicTypeface.lerp(a.typeface, b.typeface, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NeumorphicTextTheme &&
          other.colors == colors &&
          other.desk == desk &&
          other.typeface == typeface;

  @override
  int get hashCode => Object.hash(colors, desk, typeface);

  /// A style with a size and a weight of your own, in the same font.
  TextStyle text(
    double size,
    double lineHeight, {
    FontWeight weight = FontWeight.w500,
    Color? color,
    double tracking = 0,
  }) => _t(size, lineHeight, weight, color ?? colors.text, tracking);

  TextStyle _t(
    double size,
    double px,
    FontWeight weight,
    Color color, [
    double tracking = 0,
    bool display = false,
  ]) => TextStyle(
    inherit: false,
    // The family named with its package here, not through `package:`, which would also prefix the fallback faces (the
    // app's own) with the package's path.
    fontFamily: _family(
      display ? typeface.display : typeface.text,
      display ? typeface.displayPackage : typeface.textPackage,
    ),
    fontFamilyFallback: rawWithKeySigns(
      typeface.fallback.isEmpty ? null : typeface.fallback,
    ),
    fontSize: size,
    height: _lh(size, px),
    letterSpacing: size * tracking,
    fontWeight: weight,
    color: color,
    textBaseline: TextBaseline.alphabetic,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );
}

/// The name of the font [family] in a text style; it has the [package] in front if a package brings the font.
String _family(String family, String? package) =>
    package == null ? family : 'packages/$package/$family';

/// Short ways to change a text style.
extension NeumorphicTextStyle on TextStyle {
  /// With digits that all have the same width, so that numbers line up in a column.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

/// How long the changes of Neumorphism's components take, and their curves, for [NeumorphicThemeData.motion].
///
/// Read it with [NeumorphicMotion.of]: if the user asks for less motion, every duration there is zero.
///
/// ```dart
/// theme.copyWith(motion: const NeumorphicMotion(raise: Duration(milliseconds: 260)))
/// ```
@immutable
class NeumorphicMotion {
  /// Neumorphism's motion, unless you give another.
  const NeumorphicMotion({
    this.press = const Duration(milliseconds: 150),
    this.state = const Duration(milliseconds: 140),
    this.move = const Duration(milliseconds: 180),
    this.raise = const Duration(milliseconds: 220),
    this.travel = const Duration(milliseconds: 280),
    this.leave = const Duration(milliseconds: 120),
    this.enter = Curves.easeOutCubic,
    this.exit = Curves.easeInCubic,
    this.standard = Curves.easeInOutCubic,
  });

  /// A press on a button.
  final Duration press;

  /// A change of state, such as of a switch or a checkbox.
  final Duration state;

  /// Something that moves within a component, such as the mark of a tab bar.
  final Duration move;

  /// A sheet, a menu or a dialog that opens.
  final Duration raise;

  /// A page that opens.
  final Duration travel;

  /// Something that closes.
  final Duration leave;

  /// The curves for what appears, what goes and what moves.
  final Curve enter, exit, standard;

  /// Neumorphism's default motion.
  static const NeumorphicMotion look = NeumorphicMotion();

  /// No motion: every change happens at once.
  static const NeumorphicMotion off = NeumorphicMotion(
    press: Duration.zero,
    state: Duration.zero,
    move: Duration.zero,
    raise: Duration.zero,
    travel: Duration.zero,
    leave: Duration.zero,
  );

  /// This motion if the user asks for less: none.
  NeumorphicMotion get still => off;

  /// The motion of the theme at [context], or none if the user asks for less motion.
  static NeumorphicMotion of(BuildContext context) {
    final motion = NeumorphicTheme.of(context).motion;
    return rawReduceMotionOf(context) ? motion.still : motion;
  }

  @override
  bool operator ==(Object other) =>
      other is NeumorphicMotion &&
      other.press == press &&
      other.state == state &&
      other.move == move &&
      other.raise == raise &&
      other.travel == travel &&
      other.leave == leave &&
      other.enter == enter &&
      other.exit == exit &&
      other.standard == standard;

  @override
  int get hashCode => Object.hash(
    press,
    state,
    move,
    raise,
    travel,
    leave,
    enter,
    exit,
    standard,
  );
}

/// How a surface is curved, shown by the light and the dark on it. Set it in a [NeumorphicReliefStyle].
enum NeumorphicForm {
  /// Not curved, in one colour.
  flat,

  /// Curved inwards, like a bowl.
  concave,

  /// Curved outwards.
  convex,

  /// Round, like the top of a knob.
  dome,
}

/// The light and the shadow that make Neumorphism's surfaces look raised or pressed in. Set it for the whole app in
/// [NeumorphicThemeData.relief], or for one component with [asStyle].
///
/// A value that is null comes from the theme, and then from Neumorphism's default.
///
/// ```dart
/// NeumorphicThemeData.porcelain().copyWith(relief: const NeumorphicReliefStyle(form: NeumorphicForm.convex, intensity: 1.2, light: AlignmentDirectional.topEnd))
/// ```
@immutable
class NeumorphicReliefStyle with Diagnosticable {
  /// A relief with the given values.
  const NeumorphicReliefStyle({
    this.form,
    this.distance,
    this.intensity,
    this.blur,
    this.light,
    this.focusLift,
  });

  /// Neumorphism's default relief.
  static const NeumorphicReliefStyle standard = NeumorphicReliefStyle(
    intensity: 1,
    blur: 1,
    light: AlignmentDirectional.topStart,
  );

  /// The key for a relief in the `slots` of a [NeumorphicStyle]. Use it for a relief that differs by state; for one
  /// that doesn't, [asStyle] is shorter. The [light] doesn't count here, only in the theme.
  ///
  /// ```dart
  /// NeumorphicStyle(slots: {NeumorphicReliefStyle.slot: WidgetStatePropertyAll(NeumorphicReliefStyle(form: NeumorphicForm.dome))})
  /// ```
  static const RawStyleSlot<NeumorphicReliefStyle> slot =
      RawStyleSlot<NeumorphicReliefStyle>('neumorphism.relief', lerp: lerp);

  /// How the surface is curved; null uses that of the component.
  final NeumorphicForm? form;

  /// How far the light and the shadow reach: 1 is the default, and 0 is flat. Null uses `depth` of
  /// [NeumorphicThemeData.shapeScheme].
  final double? distance;

  /// How strong the light and the shadow are: 1 is the default, and 0 shows none.
  final double? intensity;

  /// How soft the light and the shadow are; 1 is the default.
  final double? blur;

  /// Where the light comes from, for the whole app; it counts only in the theme. Null is the top at the start, so the
  /// top left, or the top right in a right-to-left language.
  final AlignmentGeometry? light;

  /// How far a component is raised while it has the keyboard focus: 1 is the default. With 0 the focus can't be seen,
  /// so don't use it without another mark.
  final double? focusLift;

  /// This relief as a style, for the `style` of a component or for one of the styles in the theme.
  ///
  /// ```dart
  /// NeumorphicButton(style: const NeumorphicReliefStyle(form: NeumorphicForm.convex).asStyle(), onPressed: () {}, child: Text('Play'))
  /// ```
  NeumorphicStyle asStyle() => NeumorphicStyle(
    slots: {slot: WidgetStatePropertyAll<NeumorphicReliefStyle>(this)},
  );

  /// This relief with the values that [other] sets.
  NeumorphicReliefStyle merge(NeumorphicReliefStyle? other) => other == null
      ? this
      : NeumorphicReliefStyle(
          form: other.form ?? form,
          distance: other.distance ?? distance,
          intensity: other.intensity ?? intensity,
          blur: other.blur ?? blur,
          light: other.light ?? light,
          focusLift: other.focusLift ?? focusLift,
        );

  /// A copy with the given values replaced.
  NeumorphicReliefStyle copyWith({
    NeumorphicForm? form,
    double? distance,
    double? intensity,
    double? blur,
    AlignmentGeometry? light,
    double? focusLift,
  }) => NeumorphicReliefStyle(
    form: form ?? this.form,
    distance: distance ?? this.distance,
    intensity: intensity ?? this.intensity,
    blur: blur ?? this.blur,
    light: light ?? this.light,
    focusLift: focusLift ?? this.focusLift,
  );

  /// The relief at [t] between [a] and [b]. The [form] changes in the middle.
  static NeumorphicReliefStyle lerp(
    NeumorphicReliefStyle a,
    NeumorphicReliefStyle b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return NeumorphicReliefStyle(
      form: t < .5 ? a.form : b.form,
      distance: lerpDouble(a.distance, b.distance, t),
      intensity: lerpDouble(a.intensity, b.intensity, t),
      blur: lerpDouble(a.blur, b.blur, t),
      light: AlignmentGeometry.lerp(a.light, b.light, t),
      focusLift: lerpDouble(a.focusLift, b.focusLift, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NeumorphicReliefStyle &&
      other.form == form &&
      other.distance == distance &&
      other.intensity == intensity &&
      other.blur == blur &&
      other.light == light &&
      other.focusLift == focusLift;

  @override
  int get hashCode =>
      Object.hash(form, distance, intensity, blur, light, focusLift);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<NeumorphicForm>('form', form, defaultValue: null))
      ..add(DoubleProperty('distance', distance, defaultValue: null))
      ..add(DoubleProperty('intensity', intensity, defaultValue: null))
      ..add(DoubleProperty('blur', blur, defaultValue: null))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'light',
          light,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('focusLift', focusLift, defaultValue: null));
  }
}

/// The relief in the styles of a component.
extension NeumorphicStyleOfRelief on RawStyleOf {
  /// The relief in all these styles together; null if none has one.
  NeumorphicReliefStyle? get relief {
    NeumorphicReliefStyle? out;
    for (final layer in layers.reversed) {
      final given = layer?.slots[NeumorphicReliefStyle.slot]?.resolve(states);
      if (given is NeumorphicReliefStyle) out = out?.merge(given) ?? given;
    }
    return out;
  }
}

/// Neumorphism's page transition for each platform, for the `ThemeData` of a `MaterialApp`. Without it, a
/// `MaterialPageRoute` uses Material's transitions. On iOS a swipe from the edge still goes back.
///
/// ```dart
/// MaterialApp(theme: ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: neumorphicPageTransitions)), home: home)
/// ```
const Map<TargetPlatform, PageTransitionsBuilder> neumorphicPageTransitions = {
  TargetPlatform.android: NeumorphicPageMotion(),
  TargetPlatform.fuchsia: NeumorphicPageMotion(),
  // iOS's swipe back from the screen's edge, round the look's change.
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(NeumorphicPageMotion()),
  TargetPlatform.linux: NeumorphicPageMotion(),
  TargetPlatform.macOS: NeumorphicPageMotion(),
  TargetPlatform.windows: NeumorphicPageMotion(),
};

/// Neumorphism's theme: the colours, the text styles, the relief, the corners, the density, and a style for each
/// component.
///
/// [NeumorphicThemeData.light] and [NeumorphicThemeData.dark] are Neumorphism's own. [NeumorphicThemeData.from] uses
/// your own background and accent colours.
@immutable
class NeumorphicThemeData with Diagnosticable {
  /// A theme with the given [colors]. What isn't given is Neumorphism's own; without [density] and [highContrast], the
  /// platform decides them.
  ///
  /// ```dart
  /// NeumorphicThemeData(colors: NeumorphicThemeData.porcelain().colors, relief: const NeumorphicReliefStyle(form: NeumorphicForm.convex))
  /// ```
  const NeumorphicThemeData({
    this.id = 'custom',
    required this.colors,
    this._highContrast,
    this._density,
    this.device,
    this.typeface = NeumorphicTypeface.look,
    this.motion = NeumorphicMotion.look,
    this.shapeScheme = defaultShapeScheme,
    this.relief = NeumorphicReliefStyle.standard,
    this.glyphs = lucide,
    this.extensions = RawThemeExtensions.empty,
    this.merges = const NeumorphicMerges(),
    this.buttonStyle,
    this.filledButtonStyle,
    this.textButtonStyle,
    this.iconButtonStyle,
    this.textFieldStyle,
    this.chipStyle,
    this.segmentedButtonStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.sliderStyle,
    this.cardStyle,
    this.dialogStyle,
    this.sheetStyle,
    this.menuStyle,
    this.snackBarStyle,
    this.tooltipStyle,
    this.badgeStyle,
    this.avatarStyle,
    this.optionStyle,
    this.stepperStyle,
    this.datePickerStyle,
    this.timePickerStyle,
    this.appBarStyle,
    this.scaffoldStyle,
    this.railStyle,
    this.listTileStyle,
    this.swapStyle,
    this.animatedRowsStyle,
    this.counterStyle,
    this.arrivingTextStyle,
    this.followEndStyle,
    this.workMarkStyle,
    this.codeBlockStyle,
    this.soundBarsStyle,
    this.confirmStyle,
    this.mentionsStyle,
    this.imageViewerStyle,
    this.boardStyle,
    this.dividerStyle,
    this.progressIndicatorStyle,
    this.skeletonStyle,
    this.dataTableStyle,
    this.treeViewStyle,
    this.scrollbarStyle,
    this.resizableStyle,
    this.swipeActionsStyle,
    this.disclosureStyle,
    this.paginationStyle,
    this.carouselStyle,
    this.breadcrumbStyle,
    this.ratingStyle,
    this.fileUploadStyle,
    this.colorPickerStyle,
    this.formFieldStyle,
    this.commandStyle,
    this.menuBarStyle,
    this.headingStyle,
    this.labelStyle,
    this.chartStyle,
    this.dialStyle,
    this.heroStyle,
    this.stateViewStyle,
    this.markStyle,
    this.mediaStyle,
    this.swatchStyle,
  }) : width = 0,
       _platformHighContrast = false;

  // Every value, the window's too: what [copyWith], [lerp] and a window's copy build.
  NeumorphicThemeData._all({
    required this.id,
    required this.colors,
    required this._highContrast,
    required this._density,
    required this.device,
    required this.typeface,
    required this.motion,
    required this.shapeScheme,
    required this.relief,
    required this.glyphs,
    required this.extensions,
    required this.merges,
    required this.width,
    required this._platformHighContrast,
    required this.buttonStyle,
    required this.filledButtonStyle,
    required this.textButtonStyle,
    required this.iconButtonStyle,
    required this.textFieldStyle,
    required this.chipStyle,
    required this.segmentedButtonStyle,
    required this.checkboxStyle,
    required this.radioStyle,
    required this.switchStyle,
    required this.sliderStyle,
    required this.cardStyle,
    required this.dialogStyle,
    required this.sheetStyle,
    required this.menuStyle,
    required this.snackBarStyle,
    required this.tooltipStyle,
    required this.badgeStyle,
    required this.avatarStyle,
    required this.optionStyle,
    required this.stepperStyle,
    required this.datePickerStyle,
    required this.timePickerStyle,
    required this.appBarStyle,
    required this.scaffoldStyle,
    required this.railStyle,
    required this.listTileStyle,
    required this.swapStyle,
    required this.animatedRowsStyle,
    required this.counterStyle,
    required this.arrivingTextStyle,
    required this.followEndStyle,
    required this.workMarkStyle,
    required this.codeBlockStyle,
    required this.soundBarsStyle,
    required this.confirmStyle,
    required this.mentionsStyle,
    required this.imageViewerStyle,
    required this.boardStyle,
    required this.dividerStyle,
    required this.progressIndicatorStyle,
    required this.skeletonStyle,
    required this.dataTableStyle,
    required this.treeViewStyle,
    required this.scrollbarStyle,
    required this.resizableStyle,
    required this.swipeActionsStyle,
    required this.disclosureStyle,
    required this.paginationStyle,
    required this.carouselStyle,
    required this.breadcrumbStyle,
    required this.ratingStyle,
    required this.fileUploadStyle,
    required this.colorPickerStyle,
    required this.formFieldStyle,
    required this.commandStyle,
    required this.menuBarStyle,
    required this.headingStyle,
    required this.labelStyle,
    required this.chartStyle,
    required this.dialStyle,
    required this.heroStyle,
    required this.stateViewStyle,
    required this.markStyle,
    required this.mediaStyle,
    required this.swatchStyle,
  });

  /// The name of the palette: `porcelain` for Neumorphism's own, and `custom` for one of your own.
  final String id;

  /// The colours.
  final NeumorphicColors colors;

  /// The text styles, which follow the [colors], the [typeface] and the [width].
  NeumorphicTextTheme get textTheme =>
      _textThemes[this] ??= NeumorphicTextTheme._(colors, desk, typeface);
  static final Expando<NeumorphicTextTheme> _textThemes = Expando();

  /// The width of the window that the text sizes are for. [NeumorphicTheme] sets it, but not at each pixel of a resize:
  /// for the exact width, use `MediaQuery.widthOf`.
  final double width;

  /// Whether components have a thin outline, for users who can't see the relief well. Without a value in the theme, the
  /// platform decides it.
  bool get highContrast => _highContrast ?? _platformHighContrast;
  final bool? _highContrast;
  final bool _platformHighContrast;

  /// How long the changes of the components take. Read it with [NeumorphicMotion.of], which also follows the user's
  /// setting for less motion.
  final NeumorphicMotion motion;

  /// The shapes of the components, with the corners of the [shapeScheme].
  NeumorphicShapes get shapes => NeumorphicShapes(shapeScheme.corners);

  /// The corner radii of all components, and how far the relief reaches (`depth`); [defaultShapeScheme] by default.
  /// Each step is for a group of components:
  ///
  /// - `small`: segments in a group
  /// - `medium`: buttons, fields, chips and recessed surfaces
  /// - `large`: cards, menus and sheets
  ///
  /// ```dart
  /// NeumorphicThemeData.porcelain().copyWith(shapeScheme: NeumorphicThemeData.defaultShapeScheme.copyWith(corners: NeumorphicThemeData.defaultShapeScheme.corners.copyWith(medium: 16), depth: .75))
  /// ```
  final RawShapeScheme shapeScheme;

  /// Neumorphism's default corners, with radii of 6, 8, 12 and 20, and the default depth of the relief, 1.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: NeumorphicRadii.least,
      small: NeumorphicRadii.cap,
      medium: NeumorphicRadii.control,
      large: NeumorphicRadii.slab,
      extraLarge: NeumorphicRadii.slab,
      fullMaxRadius: 24,
    ),
    depth: 1,
  );

  /// The values that suit Neumorphism, as a help for tests and editors. A [shapeScheme] outside of them is still drawn
  /// as given.
  ///
  /// ```dart
  /// NeumorphicThemeData.shapeRanges.contains(NeumorphicThemeData.defaultShapeScheme)
  /// ```
  static const RawShapeRanges shapeRanges = RawShapeRanges(
    extraSmall: RawBand.fixed(NeumorphicRadii.least),
    small: RawBand(6, 10),
    medium: RawBand(8, 16),
    large: RawBand(14, 28),
    extraLarge: RawBand(14, 28),
    fullMaxRadius: RawBand.fixed(24),
    depth: RawBand(.5, 1.5),
  );

  /// How much space the controls take. By default they are smaller on a desktop than on a phone.
  NeumorphicDensity get density =>
      _density ?? device?.density ?? NeumorphicDensity.adaptivePlatformDensity;
  final NeumorphicDensity? _density;

  /// The device that the components are made for: [NeumorphicDevice.desktop] or
  /// [NeumorphicDevice.mobile]. When null, it is the one that the app runs on.
  final NeumorphicDevice? device;

  /// The font, and how large the text is.
  final NeumorphicTypeface typeface;

  /// The light and the shadow on all surfaces. A component can have its own; see [NeumorphicReliefStyle.asStyle].
  final NeumorphicReliefStyle relief;

  /// The icons in the components, such as the close button or a check; [lucide] by default. Use `glyphs.merge` to
  /// replace some of them.
  ///
  /// ```dart
  /// NeumorphicThemeData.porcelain().copyWith(glyphs: NeumorphicThemeData.lucide.merge(const RawGlyphs.icons({RawGlyph.more: NeumorphicGlyphs.ellipsisVertical})))
  /// ```
  final RawGlyphs glyphs;

  /// Values of your own in the theme; read them with [extension].
  final RawThemeExtensions extensions;

  /// How a surface on another one is drawn, such as a button on a card: by default as one piece with it. A
  /// [NeumorphicMergeScope] changes it for some of them.
  ///
  /// ```dart
  /// NeumorphicThemeData.porcelain().copyWith(
  ///   merges: const NeumorphicMerges(
  ///     byLevel: {NeumorphicSurfaceLevel.well: NeumorphicMerge.separate},
  ///   ),
  /// )
  /// ```
  final NeumorphicMerges merges;

  /// The extension of type [T], or null.
  T? extension<T>() => extensions.get<T>();

  /// Neumorphism's default icons, from Lucide.
  static const RawGlyphs lucide = RawGlyphs.icons({
    RawGlyph.back: LucideIcons.chevronLeft,
    RawGlyph.forward: LucideIcons.chevronRight,
    RawGlyph.close: LucideIcons.x,
    RawGlyph.menu: LucideIcons.menu,
    RawGlyph.more: LucideIcons.ellipsis,
    RawGlyph.expand: LucideIcons.chevronDown,
    RawGlyph.collapse: LucideIcons.chevronUp,
    RawGlyph.dropdown: LucideIcons.chevronDown,
    RawGlyph.chevronStart: LucideIcons.chevronLeft,
    RawGlyph.chevronEnd: LucideIcons.chevronRight,
    RawGlyph.check: LucideIcons.check,
    RawGlyph.indeterminate: LucideIcons.minus,
    RawGlyph.search: LucideIcons.search,
    RawGlyph.clear: LucideIcons.x,
    RawGlyph.calendar: LucideIcons.calendarDays,
    RawGlyph.clock: LucideIcons.clock,
    RawGlyph.reveal: LucideIcons.eye,
    RawGlyph.conceal: LucideIcons.eyeOff,
    RawGlyph.sortAscending: LucideIcons.arrowUp,
    RawGlyph.sortDescending: LucideIcons.arrowDown,
    RawGlyph.sortable: LucideIcons.chevronsUpDown,
    RawGlyph.dragHandle: LucideIcons.gripVertical,
    RawGlyph.add: LucideIcons.plus,
    RawGlyph.remove: LucideIcons.minus,
    RawGlyph.upload: LucideIcons.upload,
    RawGlyph.busy: LucideIcons.loaderCircle,
    RawGlyph.info: LucideIcons.info,
    RawGlyph.success: LucideIcons.circleCheck,
    RawGlyph.warning: LucideIcons.triangleAlert,
    RawGlyph.error: LucideIcons.circleAlert,
  });

  /// The style of every [NeumorphicButton]. [NeumorphicSplitButton] and [NeumorphicLink] use it too.
  ///
  /// Its `backgroundColor` also replaces the accent colour of [NeumorphicButton.filled], unless [filledButtonStyle]
  /// sets one.
  final NeumorphicStyle? buttonStyle;

  /// The style of [NeumorphicButton.filled] and of a filled [NeumorphicSplitButton]; it overrides [buttonStyle]. With a
  /// `backgroundColor` but no `foregroundColor`, the text gets a colour that can be read on it.
  final NeumorphicStyle? filledButtonStyle;

  /// The style of [NeumorphicButton.text] and [NeumorphicLink]; it overrides [buttonStyle].
  final NeumorphicStyle? textButtonStyle;

  /// The style of every [NeumorphicIconButton], [NeumorphicRoundButton], [NeumorphicSendButton] and
  /// [NeumorphicBackButton].
  final NeumorphicStyle? iconButtonStyle;

  /// The style of every [NeumorphicTextField], and of all other components with a field, such as [NeumorphicSelect] or
  /// [NeumorphicDateField].
  final NeumorphicStyle? textFieldStyle;

  /// The style of every [NeumorphicChip], [NeumorphicTag] and [NeumorphicKbd].
  final NeumorphicStyle? chipStyle;

  /// The style of every [NeumorphicSegmentedButton], of button groups and tabs, and of the entries in a
  /// [NeumorphicNavigationRail], a [NeumorphicNavigationBar] and a [NeumorphicNavigationDrawer].
  final NeumorphicStyle? segmentedButtonStyle;

  /// The style of every [NeumorphicCheckbox] and [NeumorphicCheckRow].
  final NeumorphicStyle? checkboxStyle;

  /// The style of the radio buttons in every [NeumorphicRadioGroup].
  final NeumorphicStyle? radioStyle;

  /// The style of every [NeumorphicSwitch] and [NeumorphicSwitchRow].
  final NeumorphicStyle? switchStyle;

  /// The style of every [NeumorphicSlider] and [NeumorphicRangeSlider].
  final NeumorphicStyle? sliderStyle;

  /// The style of every [NeumorphicCard], [NeumorphicSlab] and [NeumorphicWell], and of what has such a surface, such
  /// as a [NeumorphicTable], a [NeumorphicBanner] or a chart.
  final NeumorphicStyle? cardStyle;

  /// The style of every [NeumorphicDialog].
  final NeumorphicStyle? dialogStyle;

  /// The style of every [NeumorphicSheet] and [NeumorphicBottomSheet].
  final NeumorphicStyle? sheetStyle;

  /// The style of every menu and of other panels that open, such as [NeumorphicMenu], [NeumorphicContextMenu],
  /// [NeumorphicPopover] or the list of a [NeumorphicSelect].
  final NeumorphicStyle? menuStyle;

  /// The style of every [NeumorphicSnackBar].
  final NeumorphicStyle? snackBarStyle;

  /// The style of every [NeumorphicTooltip], and of the values that a chart shows for a picked point.
  final NeumorphicStyle? tooltipStyle;

  /// The style of every [NeumorphicBadge].
  final NeumorphicStyle? badgeStyle;

  /// The style of every [NeumorphicAvatar], [NeumorphicAvatarGroup] and [NeumorphicMonogram].
  final NeumorphicStyle? avatarStyle;

  /// The style of the options in every [NeumorphicChoices], and of every [NeumorphicChoiceBox].
  final NeumorphicStyle? optionStyle;

  /// The style of every [NeumorphicNumberField].
  final NeumorphicStyle? stepperStyle;

  /// The style of every calendar, also in a [NeumorphicDatePicker] or a [NeumorphicDateRangePicker].
  final NeumorphicStyle? datePickerStyle;

  /// The style of every [NeumorphicTimePicker].
  final NeumorphicStyle? timePickerStyle;

  /// The style of every [NeumorphicAppBar].
  final NeumorphicStyle? appBarStyle;

  /// The style of every [NeumorphicScaffold].
  final NeumorphicStyle? scaffoldStyle;

  /// The style of every [NeumorphicRailSet] and [NeumorphicBrandRow].
  final NeumorphicStyle? railStyle;

  /// The style of every [NeumorphicListTile] and of the other rows, such as [NeumorphicKvRow], [NeumorphicTodoRow],
  /// [NeumorphicTimeline] or [NeumorphicDescriptionList].
  final NeumorphicStyle? listTileStyle;

  /// The style of every [NeumorphicSwap].
  final NeumorphicStyle? swapStyle;

  /// The style of every [NeumorphicAnimatedRows].
  final NeumorphicStyle? animatedRowsStyle;

  /// The style of every [NeumorphicCounter].
  final NeumorphicStyle? counterStyle;

  /// The style of every [NeumorphicArrivingText].
  final NeumorphicStyle? arrivingTextStyle;

  /// The style of every [NeumorphicFollowEnd].
  final NeumorphicStyle? followEndStyle;

  /// The style of every [NeumorphicWorkMark].
  final NeumorphicStyle? workMarkStyle;

  /// The style of every [NeumorphicCodeBlock].
  final NeumorphicStyle? codeBlockStyle;

  /// The style of every [NeumorphicSoundBars].
  final NeumorphicStyle? soundBarsStyle;

  /// The style of every [NeumorphicSlideToConfirm] and [NeumorphicHoldToConfirm].
  final NeumorphicStyle? confirmStyle;

  /// The style of the list in every [NeumorphicMentions]; it overrides [menuStyle].
  final NeumorphicStyle? mentionsStyle;

  /// The style of the image viewer that [showNeumorphicImageViewer] opens.
  final NeumorphicStyle? imageViewerStyle;

  /// The style of the cards in every [NeumorphicBoard].
  final NeumorphicStyle? boardStyle;

  /// The style of every [NeumorphicDivider] and [NeumorphicRuled].
  final NeumorphicStyle? dividerStyle;

  /// The style of every progress bar, such as [NeumorphicLinearProgressIndicator],
  /// [NeumorphicCircularProgressIndicator] or [NeumorphicStepProgress], and of every [NeumorphicMeter].
  final NeumorphicStyle? progressIndicatorStyle;

  /// The style of every [NeumorphicSkeleton].
  final NeumorphicStyle? skeletonStyle;

  /// The style of every [NeumorphicDataTable].
  final NeumorphicStyle? dataTableStyle;

  /// The style of every [NeumorphicTreeView].
  final NeumorphicStyle? treeViewStyle;

  /// The style of the scroll bar in every [NeumorphicScrollArea].
  final NeumorphicStyle? scrollbarStyle;

  /// The style of the divider in every [NeumorphicResizable].
  final NeumorphicStyle? resizableStyle;

  /// The style of the actions in every [NeumorphicSwipeActions].
  final NeumorphicStyle? swipeActionsStyle;

  /// The style of every [NeumorphicDisclosure].
  final NeumorphicStyle? disclosureStyle;

  /// The style of every [NeumorphicPagination] and [NeumorphicPageDots].
  final NeumorphicStyle? paginationStyle;

  /// The style of every [NeumorphicCarouselView].
  final NeumorphicStyle? carouselStyle;

  /// The style of every [NeumorphicBreadcrumb].
  final NeumorphicStyle? breadcrumbStyle;

  /// The style of every [NeumorphicRating].
  final NeumorphicStyle? ratingStyle;

  /// The style of every [NeumorphicFileUpload].
  final NeumorphicStyle? fileUploadStyle;

  /// The style of every [NeumorphicColorPicker].
  final NeumorphicStyle? colorPickerStyle;

  /// The style of every [NeumorphicFormField] and [NeumorphicFormGroup].
  final NeumorphicStyle? formFieldStyle;

  /// The style of every [NeumorphicCommand].
  final NeumorphicStyle? commandStyle;

  /// The style of every [NeumorphicMenuBar].
  final NeumorphicStyle? menuBarStyle;

  /// The style of every title: [NeumorphicPageHead], [NeumorphicSectionHeader], [NeumorphicSubHead] and
  /// [NeumorphicWallSet].
  final NeumorphicStyle? headingStyle;

  /// The style of every small text: [NeumorphicLabel], [NeumorphicEyebrow], [NeumorphicStatus] and
  /// [NeumorphicLiveText].
  final NeumorphicStyle? labelStyle;

  /// The style of the charts with values that Neumorphism draws in relief, such as [NeumorphicTwoWayBars] or
  /// [NeumorphicStepLine], and of every [NeumorphicSparkline], [NeumorphicLegend] and [NeumorphicFigure].
  /// [NeumorphicLineChart], [NeumorphicBarChart] and the like use [cardStyle].
  final NeumorphicStyle? chartStyle;

  /// The style of every dial and knob, such as [NeumorphicDial], [NeumorphicGauge] or [NeumorphicKnob].
  final NeumorphicStyle? dialStyle;

  /// The style of every [NeumorphicRelief] and [NeumorphicHeroBand].
  final NeumorphicStyle? heroStyle;

  /// The style of every [NeumorphicStatusView], [NeumorphicLoadingState], [NeumorphicErrorState] and
  /// [NeumorphicSuccessState].
  final NeumorphicStyle? stateViewStyle;

  /// The style of every [NeumorphicLed], [NeumorphicShapeMark] and [NeumorphicBrandMark].
  final NeumorphicStyle? markStyle;

  /// The style of every [NeumorphicMedia] and [NeumorphicThumbnail].
  final NeumorphicStyle? mediaStyle;

  /// The style of every [NeumorphicPaletteSwatch].
  final NeumorphicStyle? swatchStyle;

  /// The theme at [context], as [NeumorphicTheme.of]. `context.neumorphicTheme` is the same.
  static NeumorphicThemeData of(BuildContext context) =>
      NeumorphicTheme.of(context);

  static final Map<(String, Brightness), NeumorphicThemeData> _cache = {};

  /// Neumorphism's default theme in light or dark mode, also called [NeumorphicThemeData.light] and
  /// [NeumorphicThemeData.dark]. For your own colours, use [NeumorphicThemeData.from].
  factory NeumorphicThemeData.porcelain([
    Brightness brightness = Brightness.light,
  ]) => _cache[('porcelain', brightness)] ??= NeumorphicThemeData(
    id: 'porcelain',
    colors:
        (brightness == Brightness.dark ? _plaster.night : _plaster.day).colors,
  );

  /// Neumorphism's theme for light mode.
  factory NeumorphicThemeData.light() => NeumorphicThemeData.porcelain();

  /// Neumorphism's theme for dark mode.
  factory NeumorphicThemeData.dark() =>
      NeumorphicThemeData.porcelain(Brightness.dark);

  /// Neumorphism with your own [background] and accent colour, [pigment]. All other colours come from these two. The
  /// background keeps its hue, but not its lightness: it is always pale in light mode and dark in dark mode.
  ///
  /// ```dart
  /// final theme = NeumorphicThemeData.from(
  ///   background: const Color(0xFFE8E3ED),
  ///   pigment: const Color(0xFF7542A3),
  /// );
  /// ```
  factory NeumorphicThemeData.from({
    required Color background,
    required Color pigment,
    Brightness brightness = Brightness.light,
  }) => NeumorphicThemeData(
    id: 'custom',
    colors: _brandSeed(background, pigment, brightness).colors,
  );

  /// A copy with the given values replaced. A [highContrast] or a [density] set here counts before that of the
  /// platform.
  NeumorphicThemeData copyWith({
    String? id,
    NeumorphicColors? colors,
    bool? highContrast,
    NeumorphicDensity? density,
    NeumorphicDevice? device,
    NeumorphicTypeface? typeface,
    NeumorphicMotion? motion,
    RawShapeScheme? shapeScheme,
    NeumorphicReliefStyle? relief,
    RawGlyphs? glyphs,
    RawThemeExtensions? extensions,
    NeumorphicMerges? merges,
    NeumorphicStyle? buttonStyle,
    NeumorphicStyle? filledButtonStyle,
    NeumorphicStyle? textButtonStyle,
    NeumorphicStyle? iconButtonStyle,
    NeumorphicStyle? textFieldStyle,
    NeumorphicStyle? chipStyle,
    NeumorphicStyle? segmentedButtonStyle,
    NeumorphicStyle? checkboxStyle,
    NeumorphicStyle? radioStyle,
    NeumorphicStyle? switchStyle,
    NeumorphicStyle? sliderStyle,
    NeumorphicStyle? cardStyle,
    NeumorphicStyle? dialogStyle,
    NeumorphicStyle? sheetStyle,
    NeumorphicStyle? menuStyle,
    NeumorphicStyle? snackBarStyle,
    NeumorphicStyle? tooltipStyle,
    NeumorphicStyle? badgeStyle,
    NeumorphicStyle? avatarStyle,
    NeumorphicStyle? optionStyle,
    NeumorphicStyle? stepperStyle,
    NeumorphicStyle? datePickerStyle,
    NeumorphicStyle? timePickerStyle,
    NeumorphicStyle? appBarStyle,
    NeumorphicStyle? scaffoldStyle,
    NeumorphicStyle? railStyle,
    NeumorphicStyle? listTileStyle,
    NeumorphicStyle? swapStyle,
    NeumorphicStyle? animatedRowsStyle,
    NeumorphicStyle? counterStyle,
    NeumorphicStyle? arrivingTextStyle,
    NeumorphicStyle? followEndStyle,
    NeumorphicStyle? workMarkStyle,
    NeumorphicStyle? codeBlockStyle,
    NeumorphicStyle? soundBarsStyle,
    NeumorphicStyle? confirmStyle,
    NeumorphicStyle? mentionsStyle,
    NeumorphicStyle? imageViewerStyle,
    NeumorphicStyle? boardStyle,
    NeumorphicStyle? dividerStyle,
    NeumorphicStyle? progressIndicatorStyle,
    NeumorphicStyle? skeletonStyle,
    NeumorphicStyle? dataTableStyle,
    NeumorphicStyle? treeViewStyle,
    NeumorphicStyle? scrollbarStyle,
    NeumorphicStyle? resizableStyle,
    NeumorphicStyle? swipeActionsStyle,
    NeumorphicStyle? disclosureStyle,
    NeumorphicStyle? paginationStyle,
    NeumorphicStyle? carouselStyle,
    NeumorphicStyle? breadcrumbStyle,
    NeumorphicStyle? ratingStyle,
    NeumorphicStyle? fileUploadStyle,
    NeumorphicStyle? colorPickerStyle,
    NeumorphicStyle? formFieldStyle,
    NeumorphicStyle? commandStyle,
    NeumorphicStyle? menuBarStyle,
    NeumorphicStyle? headingStyle,
    NeumorphicStyle? labelStyle,
    NeumorphicStyle? chartStyle,
    NeumorphicStyle? dialStyle,
    NeumorphicStyle? heroStyle,
    NeumorphicStyle? stateViewStyle,
    NeumorphicStyle? markStyle,
    NeumorphicStyle? mediaStyle,
    NeumorphicStyle? swatchStyle,
  }) => _copy(
    id: id,
    colors: colors,
    highContrast: highContrast,
    density: density,
    device: device,
    typeface: typeface,
    motion: motion,
    shapeScheme: shapeScheme,
    relief: relief,
    glyphs: glyphs,
    extensions: extensions,
    merges: merges,
    buttonStyle: buttonStyle,
    filledButtonStyle: filledButtonStyle,
    textButtonStyle: textButtonStyle,
    iconButtonStyle: iconButtonStyle,
    textFieldStyle: textFieldStyle,
    chipStyle: chipStyle,
    segmentedButtonStyle: segmentedButtonStyle,
    checkboxStyle: checkboxStyle,
    radioStyle: radioStyle,
    switchStyle: switchStyle,
    sliderStyle: sliderStyle,
    cardStyle: cardStyle,
    dialogStyle: dialogStyle,
    sheetStyle: sheetStyle,
    menuStyle: menuStyle,
    snackBarStyle: snackBarStyle,
    tooltipStyle: tooltipStyle,
    badgeStyle: badgeStyle,
    avatarStyle: avatarStyle,
    optionStyle: optionStyle,
    stepperStyle: stepperStyle,
    datePickerStyle: datePickerStyle,
    timePickerStyle: timePickerStyle,
    appBarStyle: appBarStyle,
    scaffoldStyle: scaffoldStyle,
    railStyle: railStyle,
    listTileStyle: listTileStyle,
    swapStyle: swapStyle,
    animatedRowsStyle: animatedRowsStyle,
    counterStyle: counterStyle,
    arrivingTextStyle: arrivingTextStyle,
    followEndStyle: followEndStyle,
    workMarkStyle: workMarkStyle,
    codeBlockStyle: codeBlockStyle,
    soundBarsStyle: soundBarsStyle,
    confirmStyle: confirmStyle,
    mentionsStyle: mentionsStyle,
    imageViewerStyle: imageViewerStyle,
    boardStyle: boardStyle,
    dividerStyle: dividerStyle,
    progressIndicatorStyle: progressIndicatorStyle,
    skeletonStyle: skeletonStyle,
    dataTableStyle: dataTableStyle,
    treeViewStyle: treeViewStyle,
    scrollbarStyle: scrollbarStyle,
    resizableStyle: resizableStyle,
    swipeActionsStyle: swipeActionsStyle,
    disclosureStyle: disclosureStyle,
    paginationStyle: paginationStyle,
    carouselStyle: carouselStyle,
    breadcrumbStyle: breadcrumbStyle,
    ratingStyle: ratingStyle,
    fileUploadStyle: fileUploadStyle,
    colorPickerStyle: colorPickerStyle,
    formFieldStyle: formFieldStyle,
    commandStyle: commandStyle,
    menuBarStyle: menuBarStyle,
    headingStyle: headingStyle,
    labelStyle: labelStyle,
    chartStyle: chartStyle,
    dialStyle: dialStyle,
    heroStyle: heroStyle,
    stateViewStyle: stateViewStyle,
    markStyle: markStyle,
    mediaStyle: mediaStyle,
    swatchStyle: swatchStyle,
  );

  NeumorphicThemeData _copy({
    String? id,
    NeumorphicColors? colors,
    bool? highContrast,
    NeumorphicDensity? density,
    NeumorphicDevice? device,
    NeumorphicTypeface? typeface,
    NeumorphicMotion? motion,
    RawShapeScheme? shapeScheme,
    NeumorphicReliefStyle? relief,
    RawGlyphs? glyphs,
    RawThemeExtensions? extensions,
    NeumorphicMerges? merges,
    NeumorphicStyle? buttonStyle,
    NeumorphicStyle? filledButtonStyle,
    NeumorphicStyle? textButtonStyle,
    NeumorphicStyle? iconButtonStyle,
    NeumorphicStyle? textFieldStyle,
    NeumorphicStyle? chipStyle,
    NeumorphicStyle? segmentedButtonStyle,
    NeumorphicStyle? checkboxStyle,
    NeumorphicStyle? radioStyle,
    NeumorphicStyle? switchStyle,
    NeumorphicStyle? sliderStyle,
    NeumorphicStyle? cardStyle,
    NeumorphicStyle? dialogStyle,
    NeumorphicStyle? sheetStyle,
    NeumorphicStyle? menuStyle,
    NeumorphicStyle? snackBarStyle,
    NeumorphicStyle? tooltipStyle,
    NeumorphicStyle? badgeStyle,
    NeumorphicStyle? avatarStyle,
    NeumorphicStyle? optionStyle,
    NeumorphicStyle? stepperStyle,
    NeumorphicStyle? datePickerStyle,
    NeumorphicStyle? timePickerStyle,
    NeumorphicStyle? appBarStyle,
    NeumorphicStyle? scaffoldStyle,
    NeumorphicStyle? railStyle,
    NeumorphicStyle? listTileStyle,
    NeumorphicStyle? swapStyle,
    NeumorphicStyle? animatedRowsStyle,
    NeumorphicStyle? counterStyle,
    NeumorphicStyle? arrivingTextStyle,
    NeumorphicStyle? followEndStyle,
    NeumorphicStyle? workMarkStyle,
    NeumorphicStyle? codeBlockStyle,
    NeumorphicStyle? soundBarsStyle,
    NeumorphicStyle? confirmStyle,
    NeumorphicStyle? mentionsStyle,
    NeumorphicStyle? imageViewerStyle,
    NeumorphicStyle? boardStyle,
    NeumorphicStyle? dividerStyle,
    NeumorphicStyle? progressIndicatorStyle,
    NeumorphicStyle? skeletonStyle,
    NeumorphicStyle? dataTableStyle,
    NeumorphicStyle? treeViewStyle,
    NeumorphicStyle? scrollbarStyle,
    NeumorphicStyle? resizableStyle,
    NeumorphicStyle? swipeActionsStyle,
    NeumorphicStyle? disclosureStyle,
    NeumorphicStyle? paginationStyle,
    NeumorphicStyle? carouselStyle,
    NeumorphicStyle? breadcrumbStyle,
    NeumorphicStyle? ratingStyle,
    NeumorphicStyle? fileUploadStyle,
    NeumorphicStyle? colorPickerStyle,
    NeumorphicStyle? formFieldStyle,
    NeumorphicStyle? commandStyle,
    NeumorphicStyle? menuBarStyle,
    NeumorphicStyle? headingStyle,
    NeumorphicStyle? labelStyle,
    NeumorphicStyle? chartStyle,
    NeumorphicStyle? dialStyle,
    NeumorphicStyle? heroStyle,
    NeumorphicStyle? stateViewStyle,
    NeumorphicStyle? markStyle,
    NeumorphicStyle? mediaStyle,
    NeumorphicStyle? swatchStyle,
    double? width,
    bool? platformHighContrast,
  }) => NeumorphicThemeData._all(
    id: id ?? this.id,
    colors: colors ?? this.colors,
    highContrast: highContrast ?? _highContrast,
    density: density ?? _density,
    device: device ?? this.device,
    typeface: typeface ?? this.typeface,
    motion: motion ?? this.motion,
    shapeScheme: shapeScheme ?? this.shapeScheme,
    relief: relief ?? this.relief,
    glyphs: glyphs ?? this.glyphs,
    extensions: extensions ?? this.extensions,
    merges: merges ?? this.merges,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    filledButtonStyle: filledButtonStyle ?? this.filledButtonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    segmentedButtonStyle: segmentedButtonStyle ?? this.segmentedButtonStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    snackBarStyle: snackBarStyle ?? this.snackBarStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    optionStyle: optionStyle ?? this.optionStyle,
    stepperStyle: stepperStyle ?? this.stepperStyle,
    datePickerStyle: datePickerStyle ?? this.datePickerStyle,
    timePickerStyle: timePickerStyle ?? this.timePickerStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    scaffoldStyle: scaffoldStyle ?? this.scaffoldStyle,
    railStyle: railStyle ?? this.railStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    swapStyle: swapStyle ?? this.swapStyle,
    animatedRowsStyle: animatedRowsStyle ?? this.animatedRowsStyle,
    counterStyle: counterStyle ?? this.counterStyle,
    arrivingTextStyle: arrivingTextStyle ?? this.arrivingTextStyle,
    followEndStyle: followEndStyle ?? this.followEndStyle,
    workMarkStyle: workMarkStyle ?? this.workMarkStyle,
    codeBlockStyle: codeBlockStyle ?? this.codeBlockStyle,
    soundBarsStyle: soundBarsStyle ?? this.soundBarsStyle,
    confirmStyle: confirmStyle ?? this.confirmStyle,
    mentionsStyle: mentionsStyle ?? this.mentionsStyle,
    imageViewerStyle: imageViewerStyle ?? this.imageViewerStyle,
    boardStyle: boardStyle ?? this.boardStyle,
    dividerStyle: dividerStyle ?? this.dividerStyle,
    progressIndicatorStyle:
        progressIndicatorStyle ?? this.progressIndicatorStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
    dataTableStyle: dataTableStyle ?? this.dataTableStyle,
    treeViewStyle: treeViewStyle ?? this.treeViewStyle,
    scrollbarStyle: scrollbarStyle ?? this.scrollbarStyle,
    resizableStyle: resizableStyle ?? this.resizableStyle,
    swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
    fileUploadStyle: fileUploadStyle ?? this.fileUploadStyle,
    colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
    formFieldStyle: formFieldStyle ?? this.formFieldStyle,
    commandStyle: commandStyle ?? this.commandStyle,
    menuBarStyle: menuBarStyle ?? this.menuBarStyle,
    headingStyle: headingStyle ?? this.headingStyle,
    labelStyle: labelStyle ?? this.labelStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    dialStyle: dialStyle ?? this.dialStyle,
    heroStyle: heroStyle ?? this.heroStyle,
    stateViewStyle: stateViewStyle ?? this.stateViewStyle,
    markStyle: markStyle ?? this.markStyle,
    mediaStyle: mediaStyle ?? this.mediaStyle,
    swatchStyle: swatchStyle ?? this.swatchStyle,
    width: width ?? this.width,
    platformHighContrast: platformHighContrast ?? _platformHighContrast,
  );

  /// The theme at [t] between [a] and [b]. The motion and the icons change in the middle.
  static NeumorphicThemeData lerp(
    NeumorphicThemeData a,
    NeumorphicThemeData b,
    double t,
  ) {
    if (a == b || t == 0) return a;
    if (t == 1) return b;
    return NeumorphicThemeData._all(
      id: t < .5 ? a.id : b.id,
      colors: NeumorphicColors.lerp(a.colors, b.colors, t),
      highContrast: t < .5 ? a._highContrast : b._highContrast,
      density: a._density == null && b._density == null
          ? null
          : NeumorphicDensity.lerp(a.density, b.density, t),
      device: t < .5 ? a.device : b.device,
      typeface: NeumorphicTypeface.lerp(a.typeface, b.typeface, t),
      motion: t < .5 ? a.motion : b.motion,
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      relief: NeumorphicReliefStyle.lerp(a.relief, b.relief, t),
      glyphs: t < .5 ? a.glyphs : b.glyphs,
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
      merges: t < .5 ? a.merges : b.merges,
      width: a.width + (b.width - a.width) * t,
      platformHighContrast: t < .5
          ? a._platformHighContrast
          : b._platformHighContrast,
      buttonStyle: NeumorphicStyle.lerp(a.buttonStyle, b.buttonStyle, t),
      filledButtonStyle: NeumorphicStyle.lerp(
        a.filledButtonStyle,
        b.filledButtonStyle,
        t,
      ),
      textButtonStyle: NeumorphicStyle.lerp(
        a.textButtonStyle,
        b.textButtonStyle,
        t,
      ),
      iconButtonStyle: NeumorphicStyle.lerp(
        a.iconButtonStyle,
        b.iconButtonStyle,
        t,
      ),
      textFieldStyle: NeumorphicStyle.lerp(
        a.textFieldStyle,
        b.textFieldStyle,
        t,
      ),
      chipStyle: NeumorphicStyle.lerp(a.chipStyle, b.chipStyle, t),
      segmentedButtonStyle: NeumorphicStyle.lerp(
        a.segmentedButtonStyle,
        b.segmentedButtonStyle,
        t,
      ),
      checkboxStyle: NeumorphicStyle.lerp(a.checkboxStyle, b.checkboxStyle, t),
      radioStyle: NeumorphicStyle.lerp(a.radioStyle, b.radioStyle, t),
      switchStyle: NeumorphicStyle.lerp(a.switchStyle, b.switchStyle, t),
      sliderStyle: NeumorphicStyle.lerp(a.sliderStyle, b.sliderStyle, t),
      cardStyle: NeumorphicStyle.lerp(a.cardStyle, b.cardStyle, t),
      dialogStyle: NeumorphicStyle.lerp(a.dialogStyle, b.dialogStyle, t),
      sheetStyle: NeumorphicStyle.lerp(a.sheetStyle, b.sheetStyle, t),
      menuStyle: NeumorphicStyle.lerp(a.menuStyle, b.menuStyle, t),
      snackBarStyle: NeumorphicStyle.lerp(a.snackBarStyle, b.snackBarStyle, t),
      tooltipStyle: NeumorphicStyle.lerp(a.tooltipStyle, b.tooltipStyle, t),
      badgeStyle: NeumorphicStyle.lerp(a.badgeStyle, b.badgeStyle, t),
      avatarStyle: NeumorphicStyle.lerp(a.avatarStyle, b.avatarStyle, t),
      optionStyle: NeumorphicStyle.lerp(a.optionStyle, b.optionStyle, t),
      stepperStyle: NeumorphicStyle.lerp(a.stepperStyle, b.stepperStyle, t),
      datePickerStyle: NeumorphicStyle.lerp(
        a.datePickerStyle,
        b.datePickerStyle,
        t,
      ),
      timePickerStyle: NeumorphicStyle.lerp(
        a.timePickerStyle,
        b.timePickerStyle,
        t,
      ),
      appBarStyle: NeumorphicStyle.lerp(a.appBarStyle, b.appBarStyle, t),
      scaffoldStyle: NeumorphicStyle.lerp(a.scaffoldStyle, b.scaffoldStyle, t),
      railStyle: NeumorphicStyle.lerp(a.railStyle, b.railStyle, t),
      listTileStyle: NeumorphicStyle.lerp(a.listTileStyle, b.listTileStyle, t),
      swapStyle: NeumorphicStyle.lerp(a.swapStyle, b.swapStyle, t),
      animatedRowsStyle: NeumorphicStyle.lerp(
        a.animatedRowsStyle,
        b.animatedRowsStyle,
        t,
      ),
      counterStyle: NeumorphicStyle.lerp(a.counterStyle, b.counterStyle, t),
      arrivingTextStyle: NeumorphicStyle.lerp(
        a.arrivingTextStyle,
        b.arrivingTextStyle,
        t,
      ),
      followEndStyle: NeumorphicStyle.lerp(
        a.followEndStyle,
        b.followEndStyle,
        t,
      ),
      workMarkStyle: NeumorphicStyle.lerp(a.workMarkStyle, b.workMarkStyle, t),
      codeBlockStyle: NeumorphicStyle.lerp(
        a.codeBlockStyle,
        b.codeBlockStyle,
        t,
      ),
      soundBarsStyle: NeumorphicStyle.lerp(
        a.soundBarsStyle,
        b.soundBarsStyle,
        t,
      ),
      confirmStyle: NeumorphicStyle.lerp(a.confirmStyle, b.confirmStyle, t),
      mentionsStyle: NeumorphicStyle.lerp(a.mentionsStyle, b.mentionsStyle, t),
      imageViewerStyle: NeumorphicStyle.lerp(
        a.imageViewerStyle,
        b.imageViewerStyle,
        t,
      ),
      boardStyle: NeumorphicStyle.lerp(a.boardStyle, b.boardStyle, t),
      dividerStyle: NeumorphicStyle.lerp(a.dividerStyle, b.dividerStyle, t),
      progressIndicatorStyle: NeumorphicStyle.lerp(
        a.progressIndicatorStyle,
        b.progressIndicatorStyle,
        t,
      ),
      skeletonStyle: NeumorphicStyle.lerp(a.skeletonStyle, b.skeletonStyle, t),
      dataTableStyle: NeumorphicStyle.lerp(
        a.dataTableStyle,
        b.dataTableStyle,
        t,
      ),
      treeViewStyle: NeumorphicStyle.lerp(a.treeViewStyle, b.treeViewStyle, t),
      scrollbarStyle: NeumorphicStyle.lerp(
        a.scrollbarStyle,
        b.scrollbarStyle,
        t,
      ),
      resizableStyle: NeumorphicStyle.lerp(
        a.resizableStyle,
        b.resizableStyle,
        t,
      ),
      swipeActionsStyle: NeumorphicStyle.lerp(
        a.swipeActionsStyle,
        b.swipeActionsStyle,
        t,
      ),
      disclosureStyle: NeumorphicStyle.lerp(
        a.disclosureStyle,
        b.disclosureStyle,
        t,
      ),
      paginationStyle: NeumorphicStyle.lerp(
        a.paginationStyle,
        b.paginationStyle,
        t,
      ),
      carouselStyle: NeumorphicStyle.lerp(a.carouselStyle, b.carouselStyle, t),
      breadcrumbStyle: NeumorphicStyle.lerp(
        a.breadcrumbStyle,
        b.breadcrumbStyle,
        t,
      ),
      ratingStyle: NeumorphicStyle.lerp(a.ratingStyle, b.ratingStyle, t),
      fileUploadStyle: NeumorphicStyle.lerp(
        a.fileUploadStyle,
        b.fileUploadStyle,
        t,
      ),
      colorPickerStyle: NeumorphicStyle.lerp(
        a.colorPickerStyle,
        b.colorPickerStyle,
        t,
      ),
      formFieldStyle: NeumorphicStyle.lerp(
        a.formFieldStyle,
        b.formFieldStyle,
        t,
      ),
      commandStyle: NeumorphicStyle.lerp(a.commandStyle, b.commandStyle, t),
      menuBarStyle: NeumorphicStyle.lerp(a.menuBarStyle, b.menuBarStyle, t),
      headingStyle: NeumorphicStyle.lerp(a.headingStyle, b.headingStyle, t),
      labelStyle: NeumorphicStyle.lerp(a.labelStyle, b.labelStyle, t),
      chartStyle: NeumorphicStyle.lerp(a.chartStyle, b.chartStyle, t),
      dialStyle: NeumorphicStyle.lerp(a.dialStyle, b.dialStyle, t),
      heroStyle: NeumorphicStyle.lerp(a.heroStyle, b.heroStyle, t),
      stateViewStyle: NeumorphicStyle.lerp(
        a.stateViewStyle,
        b.stateViewStyle,
        t,
      ),
      markStyle: NeumorphicStyle.lerp(a.markStyle, b.markStyle, t),
      mediaStyle: NeumorphicStyle.lerp(a.mediaStyle, b.mediaStyle, t),
      swatchStyle: NeumorphicStyle.lerp(a.swatchStyle, b.swatchStyle, t),
    );
  }

  // A window's copies of a theme ([_atWindow]), kept beside it: a theme is const, so it holds no cache of its own.
  static final Expando<Map<(double, bool, Alignment), NeumorphicThemeData>>
  _windowCache = Expando();

  /// This theme for a window [width] wide.
  NeumorphicThemeData atWidth(double width) =>
      _atWindow(width, _platformHighContrast, colors._light);

  NeumorphicThemeData _atWindow(
    double width,
    bool platformHighContrast,
    Alignment light,
  ) {
    if (width == this.width &&
        platformHighContrast == _platformHighContrast &&
        light == colors._light) {
      return this;
    }
    final windows = _windowCache[this] ??= {};
    if (windows.length > 8) windows.clear();
    return windows[(width, platformHighContrast, light)] ??= _copy(
      width: width,
      platformHighContrast: platformHighContrast,
      colors: colors._towards(light),
    );
  }

  /// The style of a page's title.
  TextStyle get h1 => textTheme.page;

  /// The style of text.
  TextStyle get body => textTheme.body;

  /// Whether the window is 1024 or wider, so that pages use their layout for a desktop.
  bool get desk => width >= neumorphicDesktopBreakpoint;

  /// Neumorphism's page transition for each platform with this theme's [motion], for a `PageTransitionsTheme`. With the
  /// default motion, [neumorphicPageTransitions] is enough. Neumorphism's own pages have it already.
  ///
  /// ```dart
  /// MaterialApp(theme: ThemeData(pageTransitionsTheme: PageTransitionsTheme(builders: NeumorphicThemeData.porcelain().pageTransitionBuilders)), home: home)
  /// ```
  Map<TargetPlatform, PageTransitionsBuilder> get pageTransitionBuilders =>
      neumorphicPageTransitionBuilders(
        travel: motion.travel,
        leave: motion.leave,
      );

  /// The size of the window, from compact to large.
  NeumorphicWindow get window => NeumorphicWindow.forWidth(width);

  /// Whether it is a theme for dark mode.
  bool get dark => colors.dark;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NeumorphicThemeData &&
          other.id == id &&
          other.colors == colors &&
          other._highContrast == _highContrast &&
          other._density == _density &&
          other.device == device &&
          other.typeface == typeface &&
          other.motion == motion &&
          other.shapeScheme == shapeScheme &&
          other.relief == relief &&
          other.glyphs == glyphs &&
          other.extensions == extensions &&
          other.merges == merges &&
          other.width == width &&
          other._platformHighContrast == _platformHighContrast &&
          other.buttonStyle == buttonStyle &&
          other.filledButtonStyle == filledButtonStyle &&
          other.textButtonStyle == textButtonStyle &&
          other.iconButtonStyle == iconButtonStyle &&
          other.textFieldStyle == textFieldStyle &&
          other.chipStyle == chipStyle &&
          other.segmentedButtonStyle == segmentedButtonStyle &&
          other.checkboxStyle == checkboxStyle &&
          other.radioStyle == radioStyle &&
          other.switchStyle == switchStyle &&
          other.sliderStyle == sliderStyle &&
          other.cardStyle == cardStyle &&
          other.dialogStyle == dialogStyle &&
          other.sheetStyle == sheetStyle &&
          other.menuStyle == menuStyle &&
          other.snackBarStyle == snackBarStyle &&
          other.tooltipStyle == tooltipStyle &&
          other.badgeStyle == badgeStyle &&
          other.avatarStyle == avatarStyle &&
          other.optionStyle == optionStyle &&
          other.stepperStyle == stepperStyle &&
          other.datePickerStyle == datePickerStyle &&
          other.timePickerStyle == timePickerStyle &&
          other.appBarStyle == appBarStyle &&
          other.scaffoldStyle == scaffoldStyle &&
          other.railStyle == railStyle &&
          other.listTileStyle == listTileStyle &&
          other.swapStyle == swapStyle &&
          other.animatedRowsStyle == animatedRowsStyle &&
          other.counterStyle == counterStyle &&
          other.arrivingTextStyle == arrivingTextStyle &&
          other.followEndStyle == followEndStyle &&
          other.workMarkStyle == workMarkStyle &&
          other.codeBlockStyle == codeBlockStyle &&
          other.soundBarsStyle == soundBarsStyle &&
          other.confirmStyle == confirmStyle &&
          other.mentionsStyle == mentionsStyle &&
          other.imageViewerStyle == imageViewerStyle &&
          other.boardStyle == boardStyle &&
          other.dividerStyle == dividerStyle &&
          other.progressIndicatorStyle == progressIndicatorStyle &&
          other.skeletonStyle == skeletonStyle &&
          other.dataTableStyle == dataTableStyle &&
          other.treeViewStyle == treeViewStyle &&
          other.scrollbarStyle == scrollbarStyle &&
          other.resizableStyle == resizableStyle &&
          other.swipeActionsStyle == swipeActionsStyle &&
          other.disclosureStyle == disclosureStyle &&
          other.paginationStyle == paginationStyle &&
          other.carouselStyle == carouselStyle &&
          other.breadcrumbStyle == breadcrumbStyle &&
          other.ratingStyle == ratingStyle &&
          other.fileUploadStyle == fileUploadStyle &&
          other.colorPickerStyle == colorPickerStyle &&
          other.formFieldStyle == formFieldStyle &&
          other.commandStyle == commandStyle &&
          other.menuBarStyle == menuBarStyle &&
          other.headingStyle == headingStyle &&
          other.labelStyle == labelStyle &&
          other.chartStyle == chartStyle &&
          other.dialStyle == dialStyle &&
          other.heroStyle == heroStyle &&
          other.stateViewStyle == stateViewStyle &&
          other.markStyle == markStyle &&
          other.mediaStyle == mediaStyle &&
          other.swatchStyle == swatchStyle;

  @override
  int get hashCode => Object.hashAll([
    id,
    colors,
    _highContrast,
    _density,
    device,
    typeface,
    motion,
    shapeScheme,
    relief,
    glyphs,
    extensions,
    merges,
    width,
    _platformHighContrast,
    buttonStyle,
    filledButtonStyle,
    textButtonStyle,
    iconButtonStyle,
    textFieldStyle,
    chipStyle,
    segmentedButtonStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    sliderStyle,
    cardStyle,
    dialogStyle,
    sheetStyle,
    menuStyle,
    snackBarStyle,
    tooltipStyle,
    badgeStyle,
    avatarStyle,
    optionStyle,
    stepperStyle,
    datePickerStyle,
    timePickerStyle,
    appBarStyle,
    scaffoldStyle,
    railStyle,
    listTileStyle,
    swapStyle,
    animatedRowsStyle,
    counterStyle,
    arrivingTextStyle,
    followEndStyle,
    workMarkStyle,
    codeBlockStyle,
    soundBarsStyle,
    confirmStyle,
    mentionsStyle,
    imageViewerStyle,
    boardStyle,
    dividerStyle,
    progressIndicatorStyle,
    skeletonStyle,
    dataTableStyle,
    treeViewStyle,
    scrollbarStyle,
    resizableStyle,
    swipeActionsStyle,
    disclosureStyle,
    paginationStyle,
    carouselStyle,
    breadcrumbStyle,
    ratingStyle,
    fileUploadStyle,
    colorPickerStyle,
    formFieldStyle,
    commandStyle,
    menuBarStyle,
    headingStyle,
    labelStyle,
    chartStyle,
    dialStyle,
    heroStyle,
    stateViewStyle,
    markStyle,
    mediaStyle,
    swatchStyle,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('dark', dark))
      ..add(DoubleProperty('width', width))
      ..add(StringProperty('id', id))
      ..add(ColorProperty('ground', colors.background))
      ..add(ColorProperty('ink', colors.text))
      ..add(
        DiagnosticsProperty<bool>(
          'highContrast',
          _highContrast,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<NeumorphicDevice>('device', device, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<NeumorphicDensity>(
          'density',
          _density,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicTypeface>(
          'typeface',
          typeface,
          defaultValue: NeumorphicTypeface.look,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicMotion>(
          'motion',
          motion,
          defaultValue: NeumorphicMotion.look,
        ),
      )
      ..add(
        DiagnosticsProperty<RawShapeScheme>(
          'shapeScheme',
          shapeScheme,
          defaultValue: defaultShapeScheme,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicReliefStyle>(
          'relief',
          relief,
          defaultValue: NeumorphicReliefStyle.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicMerges>(
          'merges',
          merges,
          defaultValue: const NeumorphicMerges(),
        ),
      )
      ..add(
        DiagnosticsProperty<RawGlyphs>('glyphs', glyphs, defaultValue: lucide),
      )
      ..add(
        DiagnosticsProperty<RawThemeExtensions>(
          'extensions',
          extensions,
          defaultValue: RawThemeExtensions.empty,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'buttonStyle',
          buttonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'filledButtonStyle',
          filledButtonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'textButtonStyle',
          textButtonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'iconButtonStyle',
          iconButtonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'textFieldStyle',
          textFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'chipStyle',
          chipStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'segmentedButtonStyle',
          segmentedButtonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'checkboxStyle',
          checkboxStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'radioStyle',
          radioStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'switchStyle',
          switchStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'sliderStyle',
          sliderStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'cardStyle',
          cardStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'dialogStyle',
          dialogStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'sheetStyle',
          sheetStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'menuStyle',
          menuStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'snackBarStyle',
          snackBarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'tooltipStyle',
          tooltipStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'badgeStyle',
          badgeStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'avatarStyle',
          avatarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'optionStyle',
          optionStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'stepperStyle',
          stepperStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'datePickerStyle',
          datePickerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'timePickerStyle',
          timePickerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'appBarStyle',
          appBarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'scaffoldStyle',
          scaffoldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'railStyle',
          railStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'listTileStyle',
          listTileStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'swapStyle',
          swapStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'animatedRowsStyle',
          animatedRowsStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'counterStyle',
          counterStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'arrivingTextStyle',
          arrivingTextStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'followEndStyle',
          followEndStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'workMarkStyle',
          workMarkStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'codeBlockStyle',
          codeBlockStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'soundBarsStyle',
          soundBarsStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'confirmStyle',
          confirmStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'mentionsStyle',
          mentionsStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'imageViewerStyle',
          imageViewerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'boardStyle',
          boardStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'dividerStyle',
          dividerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'progressIndicatorStyle',
          progressIndicatorStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'skeletonStyle',
          skeletonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'dataTableStyle',
          dataTableStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'treeViewStyle',
          treeViewStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'scrollbarStyle',
          scrollbarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'resizableStyle',
          resizableStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'swipeActionsStyle',
          swipeActionsStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'disclosureStyle',
          disclosureStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'paginationStyle',
          paginationStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'carouselStyle',
          carouselStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'breadcrumbStyle',
          breadcrumbStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'ratingStyle',
          ratingStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'fileUploadStyle',
          fileUploadStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'colorPickerStyle',
          colorPickerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'formFieldStyle',
          formFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'commandStyle',
          commandStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'menuBarStyle',
          menuBarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'headingStyle',
          headingStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'labelStyle',
          labelStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'chartStyle',
          chartStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'dialStyle',
          dialStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'heroStyle',
          heroStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'stateViewStyle',
          stateViewStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'markStyle',
          markStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'mediaStyle',
          mediaStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'swatchStyle',
          swatchStyle,
          defaultValue: null,
        ),
      );
  }
}

/// Gives Neumorphism's theme to [child], with its text, icons and selection colours. Put it once in the `builder` of
/// the app.
///
/// ```dart
/// NeumorphicTheme(data: NeumorphicThemeData.porcelain(), child: home)
/// ```
class NeumorphicTheme extends StatelessWidget {
  /// Gives [data] to [child].
  const NeumorphicTheme({super.key, required this.data, required this.child});

  /// The theme.
  final NeumorphicThemeData data;

  /// The widgets that use the theme.
  final Widget child;

  /// The theme above [context]; Neumorphism's light theme when there is none.
  static NeumorphicThemeData of(BuildContext context) =>
      maybeOf(context) ??
      _fallback._atWindow(
        MediaQuery.maybeWidthOf(context) ?? _fallback.width,
        MediaQuery.maybeHighContrastOf(context) ?? false,
        _lightAt(context, _fallback),
      );

  /// Where the light of [data] comes from at [context], for the direction of the language there.
  static Alignment _lightAt(BuildContext context, NeumorphicThemeData data) =>
      (data.relief.light ?? AlignmentDirectional.topStart).resolve(
        Directionality.maybeOf(context) ?? TextDirection.ltr,
      );

  /// The theme that [of] returns when there is none.
  static final NeumorphicThemeData _fallback = NeumorphicThemeData.porcelain();

  /// The theme above [context], or null.
  static NeumorphicThemeData? maybeOf(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_InheritedNeumorphicTheme>();
    if (scope == null) return null;
    // Set for the window where the theme stands ([build]); only the light follows the reading direction here.
    final data = scope.windowed;
    return data._atWindow(
      data.width,
      data._platformHighContrast,
      _lightAt(context, scope.theme.data),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget under = _Dressing(data: data, child: child);
    // The look stands on ui_core's floors (40 square under a finger, every control laid out at it on every platform)
    // and declares them, as it declares its light, so what reads the scope reads the look's. An app's own scope above
    // stands.
    // What is made for a finger is as large to press with a mouse.
    final targets = RawTapTargets.maybeOf(context);
    final tall = data.device == NeumorphicDevice.mobile;
    if (targets == null || tall) {
      final own = targets ?? RawTapTargets.fallback;
      under = RawTapTargetScope(
        targets: tall ? own.copyWith(pointer: own.touch) : own,
        child: under,
      );
    }
    // The theme set for the window's width, resolved here once: the parts under it read only the theme, and hear of a
    // resize when the window class changes, not at every pixel.
    final windowed = data._atWindow(
      MediaQuery.maybeWidthOf(context) ?? data.width,
      MediaQuery.maybeHighContrastOf(context) ?? false,
      _lightAt(context, data),
    );
    return _InheritedNeumorphicTheme(
      theme: this,
      windowed: windowed,
      child: under,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<NeumorphicThemeData>('data', data));
  }
}

/// Gives the theme to the widgets below, and to a route that opens from them.
class _InheritedNeumorphicTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _InheritedNeumorphicTheme({
    required this.theme,
    required this.windowed,
    required super.child,
  });

  final NeumorphicTheme theme;

  // [theme]'s data set for the window it stands in.
  final NeumorphicThemeData windowed;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      NeumorphicTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedNeumorphicTheme oldWidget) {
    final old = oldWidget.windowed;
    if (identical(windowed, old)) return false;
    // A resize inside one window class tells no part: the type and the layout follow the class, and a part that follows
    // every pixel reads MediaQuery, as under Material's Theme.
    return windowed.window != old.window ||
        windowed.desk != old.desk ||
        windowed._atWindow(
              old.width,
              old._platformHighContrast,
              old.colors._light,
            ) !=
            old;
  }
}

/// A theme that changes to a new [data] slowly, as `AnimatedTheme` does.
class AnimatedNeumorphicTheme extends ImplicitlyAnimatedWidget {
  /// Gives [data] to [child], and takes [duration] for a change.
  const AnimatedNeumorphicTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// The theme.
  final NeumorphicThemeData data;

  /// The widgets that use the theme.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedNeumorphicTheme> createState() =>
      _AnimatedNeumorphicThemeState();
}

class _AnimatedNeumorphicThemeState
    extends AnimatedWidgetBaseState<AnimatedNeumorphicTheme> {
  _ThemeTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (dynamic value) => _ThemeTween(begin: value as NeumorphicThemeData),
    ) as _ThemeTween?;
  }

  @override
  Widget build(BuildContext context) =>
      NeumorphicTheme(data: _data!.evaluate(animation), child: widget.child);
}

class _ThemeTween extends Tween<NeumorphicThemeData> {
  _ThemeTween({super.begin});

  @override
  NeumorphicThemeData lerp(double t) =>
      NeumorphicThemeData.lerp(begin!, end!, t);
}

/// Neumorphism's text style, icon size, cursor and selection colours for [child].
class _Dressing extends StatelessWidget {
  const _Dressing({required this.data, required this.child});
  final NeumorphicThemeData data;
  final Widget child;

  @override
  Widget build(BuildContext context) => DefaultSelectionStyle(
    cursorColor: data.colors.text,
    selectionColor: data.colors.quiet.withValues(alpha: .45),
    child: DefaultTextStyle(
      style: data.textTheme.body,
      child: IconTheme(
        data: IconThemeData(color: data.colors.text),
        child: child,
      ),
    ),
  );
}

/// Neumorphism's theme from a [BuildContext].
extension NeumorphicThemeContext on BuildContext {
  /// The theme at this context, as [NeumorphicTheme.of].
  NeumorphicThemeData get neumorphicTheme => NeumorphicTheme.of(this);
}
