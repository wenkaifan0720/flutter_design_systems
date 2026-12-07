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
import 'knobs.dart';
import 'shapes.dart';
import 'helpers/platform_words.dart';
import 'helpers/page_motion.dart';

import 'package:ui_core/ui_core.dart';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:material_ui/material_ui.dart';

/// The meaning of a notice, distinguished by a glyph and its text.
enum NeumorphicTone {
  /// Neutral information or guidance.
  info,

  /// An operation completed successfully.
  success,

  /// Something needs attention before proceeding.
  warning,

  /// An error or destructive consequence.
  danger,
}

/// The width where the phone layout becomes the 12-column desktop layout.
const double neumorphicDesktopBreakpoint = 1024;

/// How wide a page grows by default, its margins included: [NeumorphicScaffold.maxWidth].
const double neumorphicPageMaxWidth = 1264;

/// An engraved rule's width, between rows and inside a part.
const double neumorphicRuleWidth = 1;

/// The fine outline high contrast prints, and the width of an edge a part's style asks for.
const double neumorphicEdgeWidth = 1.5;

/// Window size classes, independent of the look's desktop navigation breakpoint.
enum NeumorphicWindow {
  /// Less than 600 logical pixels.
  compact,

  /// From 600 to 839 logical pixels.
  medium,

  /// From 840 to 1199 logical pixels.
  expanded,

  /// At least 1200 logical pixels.
  large;

  /// Classifies a window's width.
  static NeumorphicWindow forWidth(double width) => width < 600
      ? compact
      : width < 840
      ? medium
      : width < 1200
      ? expanded
      : large;
}

/// The look's own radii, those of [NeumorphicThemeData.defaultShapeScheme]. A box holding text or controls stays on
/// this scale, however soft the look wants to be: softness here is the shadow's job. Only objects keep their own shape:
/// a dial, a knob, a switch's slot, a round push button, a monogram, a check, an LED, an arched window with nothing
/// written in it. A theme's [NeumorphicThemeData.shapeScheme] moves them within the look's bands; a part reads its
/// theme's through [NeumorphicThemeData.shapes].
abstract final class NeumorphicRadii {
  /// A slab: a card on the wall, a tab bar's shoulders. 20, the largest radius on the scale.
  static const double slab = 20;

  /// A well holding text or a chart, a bank of buttons, the day's tray: 14.
  static const double well = 14;

  /// A control you press or type in, a stat's well, a small well, a picture: 12.
  static const double control = 12;

  /// A chip, an event's tile.
  static const double chip = 10;

  /// A latch's cap inside its bank, a small mark holding a figure.
  static const double cap = 8;

  /// The smallest corner the look cuts. A moulded surface has no sharp corner: a surface moved in from its holder keeps at
  /// least this much round, and a pressed row or cell rounds by it where it meets its neighbour.
  static const double least = 6;
}

/// The illustration's colours: what the look's relief (a lit building in dark mode) and its sky draw with. They change with
/// the palette and the night like the rest of the wall, and no part of a page reads them.
@immutable
class NeumorphicArtColors {
  /// The relief's colours, each set by the palette.
  const NeumorphicArtColors({
    required this.lamp,
    required this.moon,
    required this.moonShade,
    required this.star,
  });

  /// Lamplight in a lit window: the one warm thing, secondary to the pigment.
  final Color lamp;

  /// The moon's lit side.
  final Color moon;

  /// The moon's shaded side, the far stop of its gradient.
  final Color moonShade;

  /// The pinprick stars.
  final Color star;

  /// The colours [t] of the way from [a] to [b].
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

/// The look's colours: what a page may read. Porcelain designs them for light and dark; [NeumorphicThemeData.from]
/// works them out from a background and a pigment, and [copyWith] sets them one by one.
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
    this._light = Alignment.topLeft,
  });

  /// Whether these colours were designed for a dark appearance.
  final bool dark;

  /// The wall: the page's background, every surface's base.
  final Color background;

  /// A raised surface's two ends, on a 145 degree gradient from the light at the top start (the light's side lit), convex.
  final Color surfaceStart, surfaceEnd;

  /// A pressed surface's two ends, the same gradient reversed: concave.
  final Color wellStart, wellEnd;

  /// The light shadow, thrown toward the light, its softer form, and the dark shadow, thrown away from it: cards, cast
  /// objects, insets.
  final Color highlight, highlightSoft, shadow, shadowDeep, shadowInset;

  /// The 1 px inner catch-light and inner crease: in dark mode these do most of the edge's work.
  final Color innerHighlight, crease;

  /// Words: titles, secondary, captions. All three read on every surface and well.
  final Color text, textSecondary, textTertiary;

  /// A mark with no text: a scale's small ticks, an empty slot. Seen on every surface and well, and never text.
  final Color quiet;

  /// An optional high-contrast outline, clear on every surface and well.
  /// Ordinary controls use relief; this text colour is reserved for explicit boundaries.
  final Color edge;

  /// A failure's text and its glyph, and a destructive action's: a red that reads on the wall and on every surface
  /// and well, in light and dark mode. Never on the material: a failure or a destructive action is said as text and a
  /// glyph, so it never rests on colour alone.
  final Color danger;

  /// A chart's data bars, top to foot.
  final Color barStart, barEnd;

  /// A glossy dome's three stops: dial, knobs, beads.
  final Color domeLight, domeMid, domeDark;

  /// A flute's two strokes, on the collar.
  final Color fluteHighlight, fluteShadow;

  /// The illustration's own colours: the relief's lamplight, moon and stars. A page never reads them.
  final NeumorphicArtColors art;

  /// The wall's own greys, for a drawing with no picture: light to dark, then the darkest detail.
  final Color toneLight, toneMid, toneDark, toneDetail;

  final Color _pigment,
      _pigmentHi,
      _pigmentDk,
      _pigmentInk,
      _pigmentInkLit,
      _onPigment;

  /// Where the light stands ([NeumorphicLightPlacement.light]).
  final Alignment _light;

  /// These colours lit from [light]: the same colours, with the light stood where the reading direction puts it.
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
          light: light,
        );

  /// A copy with the given colours replaced. The pigment's six colours go by the names [NeumorphicThemeData.from]
  /// takes its pigment by. [pigment] is the [accent]. [onPigment] is the [onAccent]. [pigmentInk] is the [accentText].
  /// [pigmentHi] is the lit end of the pigment's gradient. [pigmentDk] is its deep end. [pigmentInkLit] is the
  /// pigment's text over a tint. Replace them together, so the pigment's text keeps its contrast.
  NeumorphicColors copyWith({
    bool? dark,
    Color? background,
    @Deprecated('Use background. This was deprecated in neumorphism_ui 4.1.0.')
    Color? ground,
    Color? surfaceStart,
    @Deprecated(
      'Use surfaceStart. This was deprecated in neumorphism_ui 4.1.0.',
    )
    Color? faceStart,
    Color? surfaceEnd,
    @Deprecated('Use surfaceEnd. This was deprecated in neumorphism_ui 4.1.0.')
    Color? faceEnd,
    Color? wellStart,
    Color? wellEnd,
    Color? highlight,
    Color? highlightSoft,
    Color? shadow,
    Color? shadowDeep,
    Color? shadowInset,
    Color? innerHighlight,
    @Deprecated(
      'Use innerHighlight. This was deprecated in neumorphism_ui 4.1.0.',
    )
    Color? rim,
    Color? crease,
    Color? text,
    @Deprecated('Use text. This was deprecated in neumorphism_ui 4.1.0.')
    Color? ink,
    Color? textSecondary,
    @Deprecated(
      'Use textSecondary. This was deprecated in neumorphism_ui 4.1.0.',
    )
    Color? inkSecondary,
    Color? textTertiary,
    @Deprecated(
      'Use textTertiary. This was deprecated in neumorphism_ui 4.1.0.',
    )
    Color? inkTertiary,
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
    @Deprecated('Use pigmentText. This was deprecated in neumorphism_ui 4.1.0.')
    Color? pigmentInk,
    Color? pigmentTextOnTint,
    @Deprecated(
      'Use pigmentTextOnTint. This was deprecated in neumorphism_ui 4.1.0.',
    )
    Color? pigmentInkLit,
    Color? onPigment,
  }) => NeumorphicColors._(
    dark: dark ?? this.dark,
    background: background ?? ground ?? this.background,
    surfaceStart: surfaceStart ?? faceStart ?? this.surfaceStart,
    surfaceEnd: surfaceEnd ?? faceEnd ?? this.surfaceEnd,
    wellStart: wellStart ?? this.wellStart,
    wellEnd: wellEnd ?? this.wellEnd,
    highlight: highlight ?? this.highlight,
    highlightSoft: highlightSoft ?? this.highlightSoft,
    shadow: shadow ?? this.shadow,
    shadowDeep: shadowDeep ?? this.shadowDeep,
    shadowInset: shadowInset ?? this.shadowInset,
    innerHighlight: innerHighlight ?? rim ?? this.innerHighlight,
    crease: crease ?? this.crease,
    text: text ?? ink ?? this.text,
    textSecondary: textSecondary ?? inkSecondary ?? this.textSecondary,
    textTertiary: textTertiary ?? inkTertiary ?? this.textTertiary,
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
    pigmentInk: pigmentText ?? pigmentInk ?? _pigmentInk,
    pigmentInkLit: pigmentTextOnTint ?? pigmentInkLit ?? _pigmentInkLit,
    onPigment: onPigment ?? _onPigment,
    light: _light,
  );

  /// The colours [t] of the way from [a] to [b]. Whether it is a dark palette snaps at the middle.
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
    _light,
  ]);

  /// The accent fill for primary actions and app-defined controls.
  Color get accent => _pigment;

  /// Words and glyphs on [accent].
  Color get onAccent => _onPigment;

  /// Accent text on the material's unfilled surfaces.
  Color get accentText => _pigmentInk;

  /// The same as [accentText].
  @Deprecated('Use accentText. This was deprecated in neumorphism_ui 4.1.0.')
  Color get accentInk => accentText;

  /// A light tint on a line chart's area.
  Color get area => textSecondary.withValues(alpha: dark ? .14 : .18);

  /// The same as [background].
  @Deprecated('Use background. This was deprecated in neumorphism_ui 4.1.0.')
  Color get ground => background;

  /// The same as [surfaceStart].
  @Deprecated('Use surfaceStart. This was deprecated in neumorphism_ui 4.1.0.')
  Color get faceStart => surfaceStart;

  /// The same as [surfaceEnd].
  @Deprecated('Use surfaceEnd. This was deprecated in neumorphism_ui 4.1.0.')
  Color get faceEnd => surfaceEnd;

  /// The same as [innerHighlight].
  @Deprecated(
    'Use innerHighlight. This was deprecated in neumorphism_ui 4.1.0.',
  )
  Color get rim => innerHighlight;

  /// The same as [text].
  @Deprecated('Use text. This was deprecated in neumorphism_ui 4.1.0.')
  Color get ink => text;

  /// The same as [textSecondary].
  @Deprecated('Use textSecondary. This was deprecated in neumorphism_ui 4.1.0.')
  Color get inkSecondary => textSecondary;

  /// The same as [textTertiary].
  @Deprecated('Use textTertiary. This was deprecated in neumorphism_ui 4.1.0.')
  Color get inkTertiary => textTertiary;
}

/// The pigment. Hidden from the barrel on purpose: a page that wants it asks a part, so it can't spread by accident.
extension NeumorphicPigment on NeumorphicColors {
  /// The fill: a switch's slot, a dial's arc, the action, a live series.
  Color get pigment => _pigment;

  /// The lit and deep ends of its gradients.
  Color get pigmentHi => _pigmentHi;

  /// The deep end of a pigment gradient.
  Color get pigmentDk => _pigmentDk;

  /// Text in the pigment.
  Color get pigmentText => _pigmentInk;

  /// The same as [pigmentText].
  @Deprecated('Use pigmentText. This was deprecated in neumorphism_ui 4.1.0.')
  Color get pigmentInk => pigmentText;

  /// Text in the pigment over a tint.
  Color get pigmentTextOnTint => _pigmentInkLit;

  /// The same as [pigmentTextOnTint].
  @Deprecated(
    'Use pigmentTextOnTint. This was deprecated in neumorphism_ui 4.1.0.',
  )
  Color get pigmentInkLit => pigmentTextOnTint;

  /// Letters on a filled pigment.
  Color get onPigment => _onPigment;

  /// The pigment tinted into a pressed surface: one even tint over the whole shape. In dark mode .10, so the pigment's own
  /// text and glyphs keep reading on it everywhere (a radial tint at .16 faded before the glyph; an even one does not).
  Color get wash => _pigment.withValues(alpha: dark ? .10 : .13);

  /// The ring around an LED.
  Color get ledGlow => _pigment.withValues(alpha: dark ? .25 : .18);
}

/// Where the light stands, for the parts' own drawing. Hidden from the barrel: a page never places the light. The
/// look's light stands at the top start of the reading direction: [NeumorphicTheme.of] stands it there for the
/// direction where it is read, so a raised or pressed part in a right-to-left app is lit from its top right.
extension NeumorphicLightPlacement on NeumorphicColors {
  /// Where the light stands: [Alignment.topLeft] from [NeumorphicTheme.of] in a left-to-right app, [Alignment.topRight]
  /// in a right-to-left one.
  Alignment get light => _light;

  /// [offset], drawn for the light at the top left, turned to where the light stands: a throw toward the light or away
  /// from it, a catch-light or a crease on its side of an edge. Each axis scales by how far the light stands along it,
  /// so a light at the top centre throws straight down and one at the bottom left throws up.
  Offset lit(Offset offset) =>
      Offset(offset.dx * -_light.x, offset.dy * -_light.y);

  /// A CSS gradient angle, clockwise from 12 o'clock, drawn for the light at the top left, turned to where the light
  /// stands: 145 is 215 under a light at the top right, and 180 (straight down) under one at the top centre.
  double litAngle(double degrees) {
    final r = degrees * math.pi / 180;
    final turned = math.atan2(-_light.x * math.sin(r), -_light.y * math.cos(r));
    return (turned * 180 / math.pi) % 360;
  }

  /// A point across a box, as a share of its width from its left, drawn for the light at the top left, turned to where
  /// the light stands: a dome's lit spot.
  double litAcross(double share) => .5 + (share - .5) * -_light.x;

  /// A point down a box, as a share of its height from its top, drawn for the light at the top left, turned to where
  /// the light stands: a dome's lit spot.
  double litDown(double share) => .5 + (share - .5) * -_light.y;
}

/// One appearance of a preset, by what a designer picks. Everything else is worked out in [_Seed.colors].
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

  /// The red a failure and a destructive action are said in: Material's error red, or a crimson where the pigment is
  /// that red, so the action and the danger never share one red.
  final Color danger;

  NeumorphicColors get colors => NeumorphicColors._(
    dark: dark,
    background: ground,
    surfaceStart: faceStart,
    surfaceEnd: faceEnd,
    wellStart: wellStart,
    wellEnd: wellEnd,
    // By night the light side is a faint rim: the ground lifted a little toward the seed's light, never a glow. The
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

/// One preset, designed in both modes.
class _Palette {
  const _Palette(this.day, this.night);
  final _Seed day, night;
}

_Seed _brandSeed(Color ground, Color pigment, Brightness brightness) {
  const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
  final dark = brightness == Brightness.dark;
  final paper = dark ? black : white, ink = dark ? white : black;
  // The wall stays in a soft material's band whatever neutral it is given, in that neutral's own hue: a pale plaster
  // by day (tone 85 to 93), a deep one at night (tone 10 to 20). Its light and shadow need that room either side; a
  // black named by day made a muddy mid-grey slab, a white at night a grey one.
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
  // Words are the wall's own hue at the look's tones: dark by day, pale at night.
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

/// A porcelain wall and ultramarine, the default preset: the fresco blue on a cool grey-blue lime, lit to a clear
/// cobalt on a moonlit blue-slate in dark mode.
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

/// Line height in whole pixels. Flutter rounds a paragraph's height up, Blink keeps the fraction; asking for a hair
/// under the nearest whole pixel keeps a stack of text from drifting and keeps rules on whole pixels.
double _lh(double size, double px) => (px - .01) / size;

/// The type scale, Manrope alone. Every style is already right for the current width: `page` is 30 on a phone, 48 at 300
/// on a desktop. Sentence case everywhere; no tracked caps.
@immutable
class NeumorphicTextTheme {
  const NeumorphicTextTheme._(this.colors, this.desk, this.typeface);

  /// The text colours used by the scale.
  final NeumorphicColors colors;

  /// Whether the display scale uses its desktop sizes.
  final bool desk;

  /// Families and scale shared by every text style.
  final NeumorphicTypeface typeface;

  /// Labels and axes, 12/16 at the default scale.
  TextStyle get micro => _t(12, 16, FontWeight.w600, colors.textTertiary);

  /// Supporting text, 14/20.
  TextStyle get caption => _t(14, 20, FontWeight.w500, colors.textTertiary);

  /// Component headings, 16/22 bold.
  TextStyle get title => _t(16, 22, FontWeight.w700, colors.text);

  /// Reading text, 16/22.
  TextStyle get body => _t(16, 22, FontWeight.w500, colors.text);

  /// A number in a card, 20/26.
  TextStyle get value => _t(20, 26, FontWeight.w600, colors.text, -.01, true);

  /// The responsive page heading.
  TextStyle get page => desk
      ? _t(48, 52, FontWeight.w300, colors.text, -.03, true)
      : _t(30, 36, FontWeight.w600, colors.text, -.02, true);

  /// A prominent number, 48/52.
  TextStyle get figure => _t(48, 52, FontWeight.w300, colors.text, -.03, true);

  /// A copy with the given fields replaced.
  NeumorphicTextTheme copyWith({
    NeumorphicColors? colors,
    bool? desk,
    NeumorphicTypeface? typeface,
  }) => NeumorphicTextTheme._(
    colors ?? this.colors,
    desk ?? this.desk,
    typeface ?? this.typeface,
  );

  /// The text theme [t] of the way from [a] to [b]: the text colours and the typeface blend, and the desktop sizes snap at
  /// the middle.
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

  /// Text at a component's own size, using the same family and scale.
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
    fontFamilyFallback: typeface.fallback.isEmpty ? null : typeface.fallback,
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

/// [family] as a text style names it: under `packages/[package]/` when a package bundles it.
String _family(String family, String? package) =>
    package == null ? family : 'packages/$package/$family';

/// Number-setting helpers shared by the design system's text styles.
extension NeumorphicTextStyle on TextStyle {
  /// Tabular figures: every number that aligns in a column. A figure standing alone stays proportional: Manrope's tabular
  /// 1 opens a gap.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

/// The look's timing: how long each kind of change takes, and the curves it eases on. A theme carries one
/// ([NeumorphicThemeData.motion], set with `copyWith(motion:)`); read it through [NeumorphicMotion.of], which gives
/// every duration as zero when the platform asks for reduced motion.
///
/// ```dart
/// theme.copyWith(motion: const NeumorphicMotion(raise: Duration(milliseconds: 260)))
/// ```
@immutable
class NeumorphicMotion {
  /// Creates a [NeumorphicMotion].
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

  /// A press going in or out.
  final Duration press;

  /// A state change: a switch's thumb, a check, a selected latch.
  final Duration state;

  /// Something moving within its part: a selection, a tab's crown.
  final Duration move;

  /// A surface rising: a sheet, a menu, a dialog.
  final Duration raise;

  /// A route's travel.
  final Duration travel;

  /// A surface leaving.
  final Duration leave;

  /// The curve of something arriving, leaving and moving.
  final Curve enter, exit, standard;

  /// Neumorphism's own timing.
  static const NeumorphicMotion look = NeumorphicMotion();

  /// No motion: every duration zero, so each part lands at once.
  static const NeumorphicMotion off = NeumorphicMotion(
    press: Duration.zero,
    state: Duration.zero,
    move: Duration.zero,
    raise: Duration.zero,
    travel: Duration.zero,
    leave: Duration.zero,
  );

  /// Every duration zero: what Reduce Motion gets.
  NeumorphicMotion get still => off;

  /// The motion in scope at [context]: all cuts under Reduce Motion ([rawReduceMotionOf]: Android's Remove
  /// animations, the web's prefers-reduced-motion, or iOS's Reduce Motion).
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

/// The form of a surface: how its surface takes the light. Every form keeps the material's soft extrusion (round, cast by
/// the one light); the form changes only the surface itself, in its own colour's tones (the background's on a plain surface, a
/// fill's on a coloured one).
enum NeumorphicForm {
  /// One tone: the surface its colour alone, its shadows alone raising it.
  flat,

  /// Dished: darker toward the light and lighter away from it, as a bowl pressed into the surface.
  concave,

  /// Bulged: lighter toward the light and darker away from it.
  convex,

  /// A dome: a lit spot toward the light on a round falloff, as a dial's knob.
  dome,
}

/// Neumorphism's signature: how a raised or pressed surface stands off the wall. Its [form], how far its light and shadow
/// throw ([distance]), how strong they are ([intensity]) and how wide they blur ([blur]), and where the one light
/// stands ([light]).
///
/// A theme holds one ([NeumorphicThemeData.relief]); a part's `style` or part style gives its own in [slot]
/// (`asStyle` builds one), over the theme's: a value left null is the next layer's, then the theme's, then the look's
/// own. Every value is drawn as given.
///
/// ```dart
/// NeumorphicThemeData.porcelain().copyWith(relief: const NeumorphicReliefStyle(form: NeumorphicForm.convex, intensity: 1.2, light: AlignmentDirectional.topEnd))
/// ```
@immutable
class NeumorphicReliefStyle with Diagnosticable {
  /// A relief; a value left null is the next layer's.
  const NeumorphicReliefStyle({
    this.form,
    this.distance,
    this.intensity,
    this.blur,
    this.light,
    this.focusLift,
  });

  /// Neumorphism's own: each part's own surface, at the theme's depth ([RawShapeScheme.depth]), full strength and blur,
  /// lit from the top start (the top left, the top right in a right-to-left app).
  static const NeumorphicReliefStyle standard = NeumorphicReliefStyle(
    intensity: 1,
    blur: 1,
    light: AlignmentDirectional.topStart,
  );

  /// The key a [NeumorphicStyle] gives a part's own relief under ([RawStyle.slots]), per state, so a press can change
  /// the form. A part's own relief takes [form], [distance], [intensity], [blur] and [focusLift]; [light] is the theme's alone, one
  /// light for the whole screen as Neumorphism's material has.
  ///
  /// ```dart
  /// NeumorphicStyle(slots: {NeumorphicReliefStyle.slot: WidgetStatePropertyAll(NeumorphicReliefStyle(form: NeumorphicForm.dome))})
  /// ```
  static const RawStyleSlot<NeumorphicReliefStyle> slot =
      RawStyleSlot<NeumorphicReliefStyle>('neumorphism.relief', lerp: lerp);

  /// How the surface takes the light; null: each part's own (most faces one tone, a filled key's lit toward the light, a
  /// knob domed).
  final NeumorphicForm? form;

  /// How far the light and the shadow stand off the surface, 1 as the look was designed, 0 flat; null: the theme's
  /// [RawShapeScheme.depth].
  final double? distance;

  /// How strong the light and the shadow are, 1 as the look was designed, 0 none; null: 1.
  final double? intensity;

  /// How wide the light and the shadow blur, as a multiple of the look's own at this [distance]; null: 1.
  final double? blur;

  /// Where the light stands, resolved by the reading direction; null: the top start. Read from the theme's relief only:
  /// one light falls on every part.
  final AlignmentGeometry? light;

  /// How far a part rises for keyboard focus, as a multiple of the look's own lift, 0 none; null: 1. The look's lift
  /// keeps a least throw of its own under a low [distance], so focus still shows; this scales that least throw too.
  final double? focusLift;

  /// This as a part's style: [slot] set to this in every state.
  ///
  /// ```dart
  /// NeumorphicButton(style: const NeumorphicReliefStyle(form: NeumorphicForm.convex).asStyle(), onPressed: () {}, child: Text('Play'))
  /// ```
  NeumorphicStyle asStyle() => NeumorphicStyle(
    slots: {slot: WidgetStatePropertyAll<NeumorphicReliefStyle>(this)},
  );

  /// This with [other]'s values over it where [other] gives them.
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

  /// This with the given values changed.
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

  /// Between [a] and [b]: the numbers and the light blend; the form changes at the middle.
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

/// A part's relief from its style layers: each layer's [NeumorphicReliefStyle.slot] at the part's states, the higher
/// over the lower, a value left null falling through.
extension NeumorphicStyleOfRelief on RawStyleOf {
  /// The layers' relief merged, or null when none gives one.
  NeumorphicReliefStyle? get relief {
    NeumorphicReliefStyle? out;
    for (final layer in layers.reversed) {
      final given = layer?.slots[NeumorphicReliefStyle.slot]?.resolve(states);
      if (given is NeumorphicReliefStyle) out = out?.merge(given) ?? given;
    }
    return out;
  }
}

/// The look's page change for every platform, for the `ThemeData` of an app on Flutter's own `MaterialApp`: a page
/// pushed over another fades up with a 16 px step from the reading end while the page under it holds still, a pop runs
/// it back, and Reduce Motion keeps it still. Flutter's `MaterialPageRoute` reads only the app's own theme, so without
/// this a Mac plays the Cupertino slide. iOS keeps its swipe back from the screen's leading edge, round the look's
/// change (ui_core's `SwipeBackPageTransitionsBuilder`). Widgets-level builders, so the one map serves either
/// Material.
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

/// What `NeumorphicTheme.of(context)` returns: a palette in one appearance, its type set for a width, and its motion.
/// Immutable, with [copyWith], [lerp], `==` and `debugFillProperties`, as Flutter's own theme data.
@immutable
class NeumorphicThemeData with Diagnosticable {
  /// A theme of [colors] (Neumorphism's own: [NeumorphicThemeData.porcelain]'s, or [NeumorphicThemeData.from]'s for a
  /// brand), every other value Neumorphism's own unless given: [relief] (the surface's form, the shadows' distance, intensity
  /// and blur, and where the light stands), [shapeScheme], [typeface], [motion], [glyphs], [density] (the platform's when
  /// null) and [highContrast] (the platform's when null), an app's own [extensions], and one part style per part, each
  /// read under that part's own `style:`. Every value is drawn as given.
  ///
  /// ```dart
  /// NeumorphicThemeData(colors: NeumorphicThemeData.porcelain().colors, relief: const NeumorphicReliefStyle(form: NeumorphicForm.convex))
  /// ```
  const NeumorphicThemeData({
    this.id = 'custom',
    required this.colors,
    this._highContrast,
    this._density,
    this.typeface = NeumorphicTypeface.look,
    this.motion = NeumorphicMotion.look,
    this.shapeScheme = defaultShapeScheme,
    this.relief = NeumorphicReliefStyle.standard,
    this.glyphs = lucide,
    this.extensions = RawThemeExtensions.empty,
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
    required this.typeface,
    required this.motion,
    required this.shapeScheme,
    required this.relief,
    required this.glyphs,
    required this.extensions,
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

  /// Its palette's name: `porcelain` for Neumorphism's own, `custom` for one
  /// [NeumorphicThemeData.from] draws, or what an app's [copyWith] calls it.
  final String id;

  /// The colours a page may read.
  final NeumorphicColors colors;

  /// The text styles, set for [width] in [typeface] and [colors].
  NeumorphicTextTheme get textTheme =>
      _textThemes[this] ??= NeumorphicTextTheme._(colors, desk, typeface);
  static final Expando<NeumorphicTextTheme> _textThemes = Expando();

  /// The window width the type is set for: 0 before a window says. [NeumorphicTheme] sets it from the window and tells
  /// the parts under it when the window class changes, not at every pixel of a resize; a part that follows the window's
  /// every pixel reads `MediaQuery.widthOf`.
  final double width;

  /// Whether parts print a fine outline for people who need explicit boundaries: the app's setting when it gives one,
  /// otherwise the platform's (`MediaQuery.highContrastOf`). Without it the relief alone draws every edge.
  bool get highContrast => _highContrast ?? _platformHighContrast;
  final bool? _highContrast;
  final bool _platformHighContrast;

  /// The look's timing: how long a press, a state change, a rising surface and a page's travel take, and their curves.
  /// [NeumorphicMotion.of] gives it with the platform's reduced motion applied; [copyWith] sets another.
  final NeumorphicMotion motion;

  /// The look's corners in this theme's [shapeScheme]: what every part is cut from.
  NeumorphicShapes get shapes => NeumorphicShapes(shapeScheme.corners);

  /// The corners and the relief an app can change, drawn as given ([shapeRanges] names the look's own). Each of Neumorphism's radii follows its
  /// step: the least corner (6) [RawCorner.extraSmall]; a latch's cap and a small mark holding a figure (8)
  /// [RawCorner.small]; a control you press or type in (12) [RawCorner.medium], a chip (2 less) and a well (2 more)
  /// moving with it, so a control stays concentric in its well; a slab, a card on the wall, the menu and a sheet (20)
  /// [RawCorner.large]. A one-line capsule (a chip, a switch's track, a badge) stays a capsule, its end capped at 24 for
  /// enlarged text, and a radio's, a dome's and a dial's round is the part's geometry. [RawShapeScheme.depth] is the
  /// relief's: how far the light and the shadow stand off every cast and pressed surface and how wide they blur, 1 as
  /// the look was designed. Neumorphism draws no stroke: its edge is the relief.
  ///
  /// ```dart
  /// NeumorphicThemeData.porcelain().copyWith(shapeScheme: NeumorphicThemeData.defaultShapeScheme.copyWith(corners: NeumorphicThemeData.defaultShapeScheme.corners.copyWith(medium: 16), depth: .75))
  /// ```
  final RawShapeScheme shapeScheme;

  /// Neumorphism's own corners and relief: round, of 6, 8, 12 and 20 ([NeumorphicRadii]; extra large as large), a
  /// capsule's end capped at 24, the relief at depth 1.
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

  /// The ranges Neumorphism's own corners and relief are designed in, for docs, presets and an editor's reset: nothing
  /// applies them, and a theme draws any [shapeScheme] as given. Round corners (a soft extrusion has a smooth tangent;
  /// a bevel casts a hard facet in the light); the least corner at 6, the minimum its concentric insets stop at; a cap
  /// from 6 to 10; a control from 8 to 16 (past 16 a field turns pill-like); a slab from 14 to 28, and
  /// [RawCorner.extraLarge] with it; a capsule's end at 24; the relief's depth from 0.5 (shallower reads as flat
  /// print) to 1.5 (deeper reads as a skeuomorphic object). Its corners are symmetric by design: the presets keep one
  /// step on every corner ([RawCorners.all]), as the one light reads a slab whose corners differ as tilted. An app's
  /// own corners, square or each its own, are drawn as given.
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

  /// How compact the controls stand: the app's density when it gives one, otherwise [NeumorphicDensity.adaptivePlatformDensity]:
  /// compact where a pointer drives the app, standard on touch. The touch target never shrinks.
  NeumorphicDensity get density =>
      _density ?? NeumorphicDensity.adaptivePlatformDensity;
  final NeumorphicDensity? _density;

  /// The theme-wide typeface settings.
  final NeumorphicTypeface typeface;

  /// Neumorphism's signature: the surfaces' form, how far and how strong their light and shadow throw, how wide they
  /// blur, and where the light stands ([NeumorphicReliefStyle]). A part's own (its `style`'s or part style's
  /// [NeumorphicReliefStyle.slot]) stands over it.
  final NeumorphicReliefStyle relief;

  /// The glyphs the parts draw by role: a back arrow, a close cross, a chevron, a check ([RawGlyph]); [lucide] by
  /// default. Swap the set, or merge a few roles over it, to change every part's glyphs at once.
  ///
  /// ```dart
  /// NeumorphicThemeData.porcelain().copyWith(glyphs: NeumorphicThemeData.lucide.merge(const RawGlyphs.icons({RawGlyph.more: NeumorphicGlyphs.ellipsisVertical})))
  /// ```
  final RawGlyphs glyphs;

  /// An app's own values on the theme, found by type ([extension]) and lerped with it.
  final RawThemeExtensions extensions;

  /// The app's extension of type [T] on this theme, or null.
  T? extension<T>() => extensions.get<T>();

  /// Neumorphism's glyphs: Lucide's, by role.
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

  /// State-resolved styling for every button, and the ordinary [NeumorphicButton]'s own.
  ///
  /// A `fill` given here fills the action too, its text and glyph in the text colour that reads on that surface; give
  /// [filledButtonStyle] a fill of its own to keep the action's accent.
  final NeumorphicStyle? buttonStyle;

  /// State-resolved styling for [NeumorphicButton.filled] and the round action, over [buttonStyle].
  ///
  /// A `fill` with no `foreground` keeps the action readable: its text and glyph take the accent's colour on the accent,
  /// the wall's colour on the wall, and on any other colour whichever of the two reads better.
  final NeumorphicStyle? filledButtonStyle;

  /// State-resolved styling for [NeumorphicButton.text] and [NeumorphicLink], over [buttonStyle].
  final NeumorphicStyle? textButtonStyle;

  /// The part style every iconButton part reads under its own `style`.
  final NeumorphicStyle? iconButtonStyle;

  /// The part style every textField part reads under its own `style`.
  final NeumorphicStyle? textFieldStyle;

  /// The part style every chip part reads under its own `style`.
  final NeumorphicStyle? chipStyle;

  /// The part style every segmentedButton part reads under its own `style`.
  final NeumorphicStyle? segmentedButtonStyle;

  /// The part style every checkbox part reads under its own `style`.
  final NeumorphicStyle? checkboxStyle;

  /// The part style every radio part reads under its own `style`.
  final NeumorphicStyle? radioStyle;

  /// The part style every switch part reads under its own `style`.
  final NeumorphicStyle? switchStyle;

  /// The part style every slider part reads under its own `style`.
  final NeumorphicStyle? sliderStyle;

  /// The part style every card part reads under its own `style`.
  final NeumorphicStyle? cardStyle;

  /// The part style every dialog part reads under its own `style`.
  final NeumorphicStyle? dialogStyle;

  /// The part style every sheet part reads under its own `style`.
  final NeumorphicStyle? sheetStyle;

  /// The part style every menu part reads under its own `style`.
  final NeumorphicStyle? menuStyle;

  /// The part style every snackBar part reads under its own `style`.
  final NeumorphicStyle? snackBarStyle;

  /// The part style every tooltip part reads under its own `style`.
  final NeumorphicStyle? tooltipStyle;

  /// The part style every badge part reads under its own `style`.
  final NeumorphicStyle? badgeStyle;

  /// The part style every avatar part reads under its own `style`.
  final NeumorphicStyle? avatarStyle;

  /// The part style every option part reads under its own `style`.
  final NeumorphicStyle? optionStyle;

  /// The part style every stepper part reads under its own `style`.
  final NeumorphicStyle? stepperStyle;

  /// The part style every datePicker part reads under its own `style`.
  final NeumorphicStyle? datePickerStyle;

  /// The part style every timePicker part reads under its own `style`.
  final NeumorphicStyle? timePickerStyle;

  /// The page head's style ([NeumorphicAppBar]): its title's type and text colour, its space and height.
  final NeumorphicStyle? appBarStyle;

  /// The page's style ([NeumorphicScaffold]): the wall's fill and the page's
  /// margins.
  final NeumorphicStyle? scaffoldStyle;

  /// The sidebar's sections and brand ([NeumorphicRailSet], [NeumorphicBrandRow]): their text and space.
  final NeumorphicStyle? railStyle;

  /// The rows' style ([NeumorphicListTile], [NeumorphicKvRow], [NeumorphicTotalRow], [NeumorphicStepRow],
  /// [NeumorphicWhoRow], [NeumorphicTodoRow], [NeumorphicLevelRow], [NeumorphicDescriptionList], [NeumorphicTimeline],
  /// [NeumorphicReorderableListView]): their text, space and height.
  final NeumorphicStyle? listTileStyle;

  /// The engraved line's style ([NeumorphicDivider], [NeumorphicEngraved], [NeumorphicRuled]): its crease's colour and
  /// width, and the space round it.
  final NeumorphicStyle? dividerStyle;

  /// The progress parts' style ([NeumorphicLinearProgressIndicator], [NeumorphicCircularProgressIndicator],
  /// [NeumorphicProgress], [NeumorphicStepProgress], [NeumorphicMeter]): the fill, the groove, its size and text.
  final NeumorphicStyle? progressIndicatorStyle;

  /// The loading wells' style ([NeumorphicSkeleton]): their floor, corners and relief.
  final NeumorphicStyle? skeletonStyle;

  /// The data table's style ([NeumorphicDataTable]): its cells' text, space and height.
  final NeumorphicStyle? dataTableStyle;

  /// The tree's style ([NeumorphicTreeView]): its rows' text, space and height.
  final NeumorphicStyle? treeViewStyle;

  /// The scroll bar's style ([NeumorphicScrollArea]): its thumb's fill, width and shape.
  final NeumorphicStyle? scrollbarStyle;

  /// The split's style ([NeumorphicResizable]): its groove and its knob.
  final NeumorphicStyle? resizableStyle;

  /// The swipe actions' style ([NeumorphicSwipeActions]): the actions' surfaces, text and space.
  final NeumorphicStyle? swipeActionsStyle;

  /// The disclosure's style ([NeumorphicDisclosure]): its heading's text, space and chevron.
  final NeumorphicStyle? disclosureStyle;

  /// The page marks' style ([NeumorphicPagination], [NeumorphicPageDots]): the cells' and dots' surfaces, size and text.
  final NeumorphicStyle? paginationStyle;

  /// The carousel's style ([NeumorphicCarouselView]): its frame's space and its steps.
  final NeumorphicStyle? carouselStyle;

  /// The trail's style ([NeumorphicBreadcrumb]): its links' text and space.
  final NeumorphicStyle? breadcrumbStyle;

  /// The rating's style ([NeumorphicRating]): its stars' fill, size and space.
  final NeumorphicStyle? ratingStyle;

  /// The drop well's style ([NeumorphicFileUpload]): its well, text and space.
  final NeumorphicStyle? fileUploadStyle;

  /// The colour picker's style ([NeumorphicColorPicker]): its field's and strips' corners and space.
  final NeumorphicStyle? colorPickerStyle;

  /// A form row's style ([NeumorphicFormField], [NeumorphicFormGroup]): its label's and help's text and the space
  /// between.
  final NeumorphicStyle? formFieldStyle;

  /// The command palette's style ([NeumorphicCommand]): its panel and its rows.
  final NeumorphicStyle? commandStyle;

  /// The menu bar's style ([NeumorphicMenuBar]): its titles' surfaces, text and space.
  final NeumorphicStyle? menuBarStyle;

  /// The heads' style ([NeumorphicPageHead], [NeumorphicSubHead], [NeumorphicWallSet]): their text and space.
  final NeumorphicStyle? headingStyle;

  /// The small text's style ([NeumorphicLabel], [NeumorphicEyebrow], [NeumorphicStatus], [NeumorphicLiveText]): their
  /// type and text colour.
  final NeumorphicStyle? labelStyle;

  /// The charts' style ([NeumorphicSparkline], [NeumorphicLegend], [NeumorphicTwoWayBars], [NeumorphicColumnBars],
  /// [NeumorphicStepLine], [NeumorphicShareBars], [NeumorphicFigure]): their text colour, text and space.
  final NeumorphicStyle? chartStyle;

  /// The dials' style ([NeumorphicDial], [NeumorphicSpanDial], [NeumorphicMiniDial], [NeumorphicGauge],
  /// [NeumorphicKnob], [NeumorphicKnobRow]): the arc's fill, the dial's size and its text.
  final NeumorphicStyle? dialStyle;

  /// The heroes' style ([NeumorphicRelief], [NeumorphicHeroBand]): their casting's relief, text and space.
  final NeumorphicStyle? heroStyle;

  /// The page states' style ([NeumorphicStatusView], [NeumorphicLoadingState], [NeumorphicErrorState],
  /// [NeumorphicSuccessState]): their mark, text and space.
  final NeumorphicStyle? stateViewStyle;

  /// The marks' style ([NeumorphicMark], [NeumorphicBrandMark], [NeumorphicShapeMark], [NeumorphicLed]): their fill,
  /// size and relief.
  final NeumorphicStyle? markStyle;

  /// The pictures' style ([NeumorphicMedia] and the art an app sets on its wall): their corners, size and the wall they
  /// wait on.
  final NeumorphicStyle? mediaStyle;

  /// The palette swatch's style ([NeumorphicPaletteSwatch]): its well, its size and its corners.
  final NeumorphicStyle? swatchStyle;

  /// What's in scope at [context]; `context.neumorphicTheme` is the same.
  static NeumorphicThemeData of(BuildContext context) =>
      NeumorphicTheme.of(context);

  static final Map<(String, Brightness), NeumorphicThemeData> _cache = {};

  /// Neumorphism's own palette, in light or dark mode: ultramarine on a cool
  /// porcelain wall, lit to a clear cobalt on a moonlit blue-slate in dark mode.
  /// It is the theme an app gets when it names none, and the same brightness
  /// always returns the same instance, so a rebuild that asks again notifies
  /// nothing. An app's own colours: [NeumorphicThemeData.from] draws every
  /// role from a wall colour and an accent, and [NeumorphicColors.copyWith]
  /// sets them one by one.
  factory NeumorphicThemeData.porcelain([
    Brightness brightness = Brightness.light,
  ]) => _cache[('porcelain', brightness)] ??= NeumorphicThemeData(
    id: 'porcelain',
    colors:
        (brightness == Brightness.dark ? _plaster.night : _plaster.day).colors,
  );

  /// Neumorphism in light mode: [NeumorphicThemeData.porcelain] in its light appearance.
  factory NeumorphicThemeData.light() => NeumorphicThemeData.porcelain();

  /// Neumorphism in dark mode: [NeumorphicThemeData.porcelain] in its dark appearance.
  factory NeumorphicThemeData.dark() =>
      NeumorphicThemeData.porcelain(Brightness.dark);

  /// Derives the material from an app's background and pigment. The wall keeps the
  /// background's hue in a soft material's band, pale in light mode and deep in dark mode,
  /// whatever its lightness, and its text is that hue at the look's tones. The
  /// pigment is the fill as given; its text is white or the wall's near-black,
  /// whichever reads better on it, and its accent text is its own hue at the
  /// look's tone. Porcelain is designed, not derived.
  ///
  /// ```dart
  /// final theme = NeumorphicThemeData.from(
  ///   background: const Color(0xFFE8E3ED),
  ///   pigment: const Color(0xFF7542A3),
  /// );
  /// ```
  factory NeumorphicThemeData.from({
    Color? background,
    @Deprecated('Use background. This was deprecated in neumorphism_ui 4.1.0.')
    Color? ground,
    required Color pigment,
    Brightness brightness = Brightness.light,
  }) => NeumorphicThemeData(
    id: 'custom',
    colors: _brandSeed((background ?? ground)!, pigment, brightness).colors,
  );

  /// A copy with the given values replaced. [highContrast] and [density] set here win over the platform's.
  NeumorphicThemeData copyWith({
    String? id,
    NeumorphicColors? colors,
    bool? highContrast,
    NeumorphicDensity? density,
    NeumorphicTypeface? typeface,
    NeumorphicMotion? motion,
    RawShapeScheme? shapeScheme,
    NeumorphicReliefStyle? relief,
    RawGlyphs? glyphs,
    RawThemeExtensions? extensions,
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
    typeface: typeface,
    motion: motion,
    shapeScheme: shapeScheme,
    relief: relief,
    glyphs: glyphs,
    extensions: extensions,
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
    NeumorphicTypeface? typeface,
    NeumorphicMotion? motion,
    RawShapeScheme? shapeScheme,
    NeumorphicReliefStyle? relief,
    RawGlyphs? glyphs,
    RawThemeExtensions? extensions,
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
    typeface: typeface ?? this.typeface,
    motion: motion ?? this.motion,
    shapeScheme: shapeScheme ?? this.shapeScheme,
    relief: relief ?? this.relief,
    glyphs: glyphs ?? this.glyphs,
    extensions: extensions ?? this.extensions,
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

  /// Between [a] and [b]: colours, corners, relief, type and every part style blend; the id, the motion and the glyphs
  /// change at the middle.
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
      typeface: NeumorphicTypeface.lerp(a.typeface, b.typeface, t),
      motion: t < .5 ? a.motion : b.motion,
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      relief: NeumorphicReliefStyle.lerp(a.relief, b.relief, t),
      glyphs: t < .5 ? a.glyphs : b.glyphs,
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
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

  /// The same theme, including component overrides, set for [width].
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

  /// A page's title: the same as [NeumorphicTextTheme.page].
  TextStyle get h1 => textTheme.page;

  /// The default body text for content under this theme.
  TextStyle get body => textTheme.body;

  /// True from 1024 wide up: the 12-column layout.
  bool get desk => width >= neumorphicDesktopBreakpoint;

  /// The look's page change for each platform, at this theme's [motion]: a page pushed over another fades up with a
  /// 16 px step from the reading end, the page under it still; a pop runs it back; nothing moves under Reduce Motion.
  /// On iOS a page keeps the swipe back from the screen's leading edge. The look's own routes (a router's
  /// [NeumorphicPage], a sheet) change this way already; an app's own routes take
  /// [neumorphicPageTransitions] in its `ThemeData`, or these where the theme's [motion] is not the default.
  ///
  /// ```dart
  /// MaterialApp(theme: ThemeData(pageTransitionsTheme: PageTransitionsTheme(builders: NeumorphicThemeData.porcelain().pageTransitionBuilders)), home: home)
  /// ```
  Map<TargetPlatform, PageTransitionsBuilder> get pageTransitionBuilders =>
      neumorphicPageTransitionBuilders(
        travel: motion.travel,
        leave: motion.leave,
      );

  /// The responsive size class at this width.
  NeumorphicWindow get window => NeumorphicWindow.forWidth(width);

  /// Whether the current palette uses the dark appearance.
  bool get dark => colors.dark;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NeumorphicThemeData &&
          other.id == id &&
          other.colors == colors &&
          other._highContrast == _highContrast &&
          other._density == _density &&
          other.typeface == typeface &&
          other.motion == motion &&
          other.shapeScheme == shapeScheme &&
          other.relief == relief &&
          other.glyphs == glyphs &&
          other.extensions == extensions &&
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
    typeface,
    motion,
    shapeScheme,
    relief,
    glyphs,
    extensions,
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

/// Puts Neumorphism in scope: the one root widget, set in any app's `builder:`, under `MaterialApp`, `CupertinoApp` or
/// `WidgetsApp`. A nested one restyles a subtree. Everything below reads [of]; what the look builds on from Flutter's
/// widgets (a text field, a scroll bar) is dressed here and none of it shows.
///
/// ```dart
/// NeumorphicTheme(data: NeumorphicThemeData.porcelain(), child: home)
/// ```
class NeumorphicTheme extends StatelessWidget {
  /// Creates a [NeumorphicTheme].
  const NeumorphicTheme({super.key, required this.data, required this.child});

  /// The theme in scope below.
  final NeumorphicThemeData data;

  /// What stands under it.
  final Widget child;

  /// The theme in scope at [context], its type set for the window's width and its light stood at the top start of the
  /// reading direction there ([Directionality]): the top left, or the top right in a right-to-left app. With none in
  /// scope it is the default, porcelain in light mode, as `Theme.of` gives Material's fallback: a part shown outside the
  /// look's root still draws.
  static NeumorphicThemeData of(BuildContext context) =>
      maybeOf(context) ??
      _fallback._atWindow(
        MediaQuery.maybeWidthOf(context) ?? _fallback.width,
        MediaQuery.maybeHighContrastOf(context) ?? false,
        _lightAt(context, _fallback),
      );

  /// Where [data]'s light stands at [context] ([NeumorphicReliefStyle.light], the top start of the reading direction by
  /// default), resolved for the reading direction there.
  static Alignment _lightAt(BuildContext context, NeumorphicThemeData data) =>
      (data.relief.light ?? AlignmentDirectional.topStart).resolve(
        Directionality.maybeOf(context) ?? TextDirection.ltr,
      );

  /// The default [of] gives with no theme in scope, made once.
  static final NeumorphicThemeData _fallback = NeumorphicThemeData.porcelain();

  /// The theme in scope at [context], or null.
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
    if (RawTapTargets.maybeOf(context) == null) {
      under = RawTapTargetScope(targets: RawTapTargets.fallback, child: under);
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

/// The theme's data in scope, carried into a route pushed elsewhere ([InheritedTheme.capture]), as Material's
/// `_InheritedTheme` carries `Theme`'s.
class _InheritedNeumorphicTheme extends InheritedTheme {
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

/// A theme that eases to a new [data] over [duration], as `AnimatedTheme` does.
class AnimatedNeumorphicTheme extends ImplicitlyAnimatedWidget {
  /// Creates an [AnimatedNeumorphicTheme].
  const AnimatedNeumorphicTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// The theme to ease to.
  final NeumorphicThemeData data;

  /// What stands under it.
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

/// What Neumorphism builds on from Flutter's widgets, dressed in its tokens: the text cursor and selection, no text colour, no
/// splash. It is private; nothing of it is in the look's API.
class _Dressing extends StatelessWidget {
  const _Dressing({required this.data, required this.child});
  final NeumorphicThemeData data;
  final Widget child;

  static (
    NeumorphicColors,
    TargetPlatform,
    NeumorphicTypeface,
    NeumorphicMotion,
    ThemeData,
  )?
  _last;

  static ThemeData _bridge(NeumorphicThemeData data) {
    final c = data.colors;
    final last = _last;
    final platform = defaultTargetPlatform;
    if (last != null &&
        last.$1 == c &&
        last.$2 == platform &&
        last.$3 == data.typeface &&
        last.$4 == data.motion) {
      return last.$5;
    }
    final theme = ThemeData(
      platform: platform,
      useMaterial3: true,
      brightness: c.dark ? Brightness.dark : Brightness.light,
      // Pinned, as the look's own parts are: Flutter's defaults are compact and shrink-wrapped on desktops and the web
      // opened there, which would move the Material pieces the look builds on (the editable, a scrollbar).
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      fontFamily: _family(data.typeface.text, data.typeface.textPackage),
      fontFamilyFallback: data.typeface.fallback.isEmpty
          ? null
          : data.typeface.fallback,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      colorScheme: ColorScheme(
        brightness: c.dark ? Brightness.dark : Brightness.light,
        primary: c.pigment,
        onPrimary: c.onPigment,
        secondary: c.textSecondary,
        onSecondary: c.background,
        error: c.pigment,
        onError: c.onPigment,
        surface: c.surfaceStart,
        onSurface: c.text,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.text,
        selectionColor: c.quiet.withValues(alpha: .45),
      ),
      // A route pushed under the theme on the same Material (a MaterialPageRoute) changes page in the look's way on
      // every platform, never the platform's own slide or zoom.
      pageTransitionsTheme: PageTransitionsTheme(
        builders: data.pageTransitionBuilders,
      ),
    );
    _last = (c, platform, data.typeface, data.motion, theme);
    return theme;
  }

  @override
  Widget build(BuildContext context) {
    Widget under = child;
    final material =
        Localizations.of<MaterialLocalizations>(
          context,
          MaterialLocalizations,
        ) ==
        null;
    final cupertino =
        Localizations.of<CupertinoLocalizations>(
          context,
          CupertinoLocalizations,
        ) ==
        null;
    if (Localizations.maybeLocaleOf(context) != null &&
        (material || cupertino)) {
      // The Material machinery under the look (the editable, a route) needs Material's words, and on iOS the
      // editable reads Cupertino's (its menu, its magnifier). Where the app gives none, the look gives its own
      // (platform_words.dart): under an app in Arabic or German that gave only Flutter's, a field threw for want of
      // them.
      // A Localizations sets the reading direction from its locale's words: the app's own direction (an RTL app, a
      // gallery set right to left) is put back under it, or every page below reads left to right.
      final direction = Directionality.maybeOf(context);
      under = Localizations.override(
        context: context,
        delegates: [
          // ignore: deprecated_member_use_from_same_package
          if (material) neumorphicMaterialWords,
          // ignore: deprecated_member_use_from_same_package
          if (cupertino) neumorphicCupertinoWords,
        ],
        child: direction == null
            ? under
            : Directionality(textDirection: direction, child: under),
      );
    }
    return Theme(
      data: _bridge(data),
      child: DefaultTextStyle(
        style: data.textTheme.body,
        child: IconTheme(
          data: IconThemeData(color: data.colors.text),
          child: under,
        ),
      ),
    );
  }
}

/// The theme in scope, read from a build context: `context.neumorphicTheme`.
extension NeumorphicThemeContext on BuildContext {
  /// The nearest inherited Neumorphic theme.
  NeumorphicThemeData get neumorphicTheme => NeumorphicTheme.of(this);
}
