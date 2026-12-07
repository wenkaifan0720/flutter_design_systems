/// Studio's signature options: what the gear is made of and how it reads. Each is a value on [StudioThemeData] (its
/// `panel`, `display`, `knob`, `key`, `legend` and `lamp`), with named forms to start from and every field open.
/// The defaults draw the look as it always was: brushed aluminium, glass readouts, a ridged knob, hard key caps, printed
/// legends and round lamps.
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// The grain on a panel's metal or plastic.
enum StudioGrain {
  /// No grain: a smooth surface.
  none,

  /// Fine streaks along the surface, as a brush leaves on aluminium (the look's).
  brushed,

  /// A fine even stipple, as bead blasting or powder coat leaves.
  stipple,
}

/// What the panels are made of: the grain on their surfaces, how much their top edges catch the light, and wood cheeks at
/// a panel's ends.
///
/// ```dart
/// StudioPanelMaterial.powderCoat.copyWith(cheeks: StudioPanelMaterial.walnut)
/// ```
@immutable
class StudioPanelMaterial with Diagnosticable {
  /// A material of your own.
  const StudioPanelMaterial({
    this.grain = StudioGrain.brushed,
    this.grainStrength = 1,
    this.sheen = 1,
    this.cheeks,
    this.cheekWidth = 16,
  });

  /// Brushed aluminium: the look's.
  static const brushed = StudioPanelMaterial();

  /// Anodised metal: a faint satin grain, its edges crisp.
  static const anodised = StudioPanelMaterial(grainStrength: 0.35, sheen: 1.6);

  /// Bead-blasted metal: a fine satin stipple, soft edges.
  static const beadBlasted = StudioPanelMaterial(
    grain: StudioGrain.stipple,
    grainStrength: 0.8,
    sheen: 0.7,
  );

  /// Matte plastic: no grain, edges that barely catch the light.
  static const mattePlastic = StudioPanelMaterial(
    grain: StudioGrain.none,
    sheen: 0.35,
  );

  /// Powder coat: a coarser stipple, a soft sheen.
  static const powderCoat = StudioPanelMaterial(
    grain: StudioGrain.stipple,
    grainStrength: 1.5,
    sheen: 0.55,
  );

  /// Walnut, for [cheeks].
  static const Color walnut = Color(0xFF5C3A22);

  /// Teak, for [cheeks].
  static const Color teak = Color(0xFF8A5A33);

  /// The grain on the surfaces.
  final StudioGrain grain;

  /// How strongly the grain shows, over the theme's `textureStrength`: 1 the material's own.
  final double grainStrength;

  /// How much a panel's top edge catches the light: 1 the look's, 0 none.
  final double sheen;

  /// Wood cheeks at a panel's two ends, in this colour; none when null.
  final Color? cheeks;

  /// How wide each cheek is.
  final double cheekWidth;

  /// A copy with the given fields replaced.
  StudioPanelMaterial copyWith({
    StudioGrain? grain,
    double? grainStrength,
    double? sheen,
    Color? cheeks,
    double? cheekWidth,
  }) => StudioPanelMaterial(
    grain: grain ?? this.grain,
    grainStrength: grainStrength ?? this.grainStrength,
    sheen: sheen ?? this.sheen,
    cheeks: cheeks ?? this.cheeks,
    cheekWidth: cheekWidth ?? this.cheekWidth,
  );

  /// Between [a] and [b] at [t]: the grain and the cheeks switch half way, the numbers blend.
  static StudioPanelMaterial lerp(
    StudioPanelMaterial a,
    StudioPanelMaterial b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return StudioPanelMaterial(
      grain: t < 0.5 ? a.grain : b.grain,
      grainStrength: lerpDouble(a.grainStrength, b.grainStrength, t)!,
      sheen: lerpDouble(a.sheen, b.sheen, t)!,
      cheeks: t < 0.5 ? a.cheeks : b.cheeks,
      cheekWidth: lerpDouble(a.cheekWidth, b.cheekWidth, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StudioPanelMaterial &&
      other.grain == grain &&
      other.grainStrength == grainStrength &&
      other.sheen == sheen &&
      other.cheeks == cheeks &&
      other.cheekWidth == cheekWidth;

  @override
  int get hashCode =>
      Object.hash(grain, grainStrength, sheen, cheeks, cheekWidth);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<StudioGrain>('grain', grain))
      ..add(DoubleProperty('grainStrength', grainStrength, defaultValue: 1))
      ..add(DoubleProperty('sheen', sheen, defaultValue: 1))
      ..add(ColorProperty('cheeks', cheeks, defaultValue: null));
  }
}

/// How a readout draws its figures.
enum StudioFigures {
  /// In the readout surface (the look's tabular figures).
  face,

  /// As seven-segment digits, the unlit segments faintly showing; characters a segment display has no form for are
  /// set in the readout surface.
  segments,
}

/// The technology behind the readout windows (a readout, a meter, a lit tag, a tooltip's glass): its glass, its
/// figures' light and how they glow. Fields left null keep the theme's colours.
///
/// ```dart
/// StudioDisplayTech.vfd.copyWith(color: const Color(0xFFFFB347))
/// ```
@immutable
class StudioDisplayTech with Diagnosticable {
  /// A display of your own.
  const StudioDisplayTech({
    this.glassTone,
    this.glassLow,
    Color? color,
    @Deprecated('Use color. This was deprecated in studio_ui 4.1.0.')
    Color? ink,
    Color? unlitColor,
    @Deprecated('Use unlitColor. This was deprecated in studio_ui 4.1.0.')
    Color? unlitInk,
    this.glow = 1,
    this.figures = StudioFigures.face,
  }) : unlitColor = unlitColor ?? unlitInk,
       color = color ?? ink;

  /// The look's glass: dark in dark mode, lit from behind in light mode, in the theme's colours.
  static const glass = StudioDisplayTech();

  /// A reflective liquid-crystal display: grey-green glass, dark figures, no glow.
  static const lcd = StudioDisplayTech(
    glassTone: Color(0xFFB4BE9F),
    glassLow: Color(0xFF9DA888),
    color: Color(0xFF1E2519),
    unlitColor: Color(0x161E2519),
    glow: 0,
    figures: StudioFigures.segments,
  );

  /// A vacuum fluorescent display: near-black glass, cyan figures that glow.
  static const vfd = StudioDisplayTech(
    glassTone: Color(0xFF0A1012),
    glassLow: Color(0xFF040708),
    color: Color(0xFF72F2DF),
    unlitColor: Color(0x1472F2DF),
    glow: 1.5,
  );

  /// LED seven-segment digits: dark red glass, red segments that glow.
  static const ledSegment = StudioDisplayTech(
    glassTone: Color(0xFF1C0705),
    glassLow: Color(0xFF0F0302),
    color: Color(0xFFFF4130),
    unlitColor: Color(0x22FF4130),
    glow: 1.2,
    figures: StudioFigures.segments,
  );

  /// An OLED panel: true black, crisp white figures, no glow.
  static const oled = StudioDisplayTech(
    glassTone: Color(0xFF000000),
    glassLow: Color(0xFF000000),
    color: Color(0xFFF2F2F2),
    unlitColor: Color(0x00000000),
    glow: 0,
  );

  /// The glass's tone (its lower tone in [glassLow]); the theme's readout glass when null.
  final Color? glassTone;

  /// The glass's lower tone; [glassTone] when null.
  final Color? glassLow;

  /// The figures' light; the theme's lit readout colour when null.
  final Color? color;

  /// The same as [color].
  @Deprecated('Use color. This was deprecated in studio_ui 4.1.0.')
  Color? get ink => color;

  /// The unlit segments of [StudioFigures.segments] (and a meter's unlit cells); a faint [color] when null.
  final Color? unlitColor;

  /// The same as [unlitColor].
  @Deprecated('Use unlitColor. This was deprecated in studio_ui 4.1.0.')
  Color? get unlitInk => unlitColor;

  /// How strongly lit figures glow on dark glass: 1 the look's, 0 crisp.
  final double glow;

  /// How the figures are drawn.
  final StudioFigures figures;

  /// The unlit segments' colour on [colors]' glass.
  Color unlitOn(StudioColors colors) =>
      unlitColor ?? colors.readoutLit.withValues(alpha: 0.1);

  /// A copy with the given fields replaced.
  StudioDisplayTech copyWith({
    Color? glassTone,
    Color? glassLow,
    Color? color,
    @Deprecated('Use color. This was deprecated in studio_ui 4.1.0.')
    Color? ink,
    Color? unlitColor,
    @Deprecated('Use unlitColor. This was deprecated in studio_ui 4.1.0.')
    Color? unlitInk,
    double? glow,
    StudioFigures? figures,
  }) => StudioDisplayTech(
    glassTone: glassTone ?? this.glassTone,
    glassLow: glassLow ?? this.glassLow,
    color: color ?? ink ?? this.color,
    unlitColor: unlitColor ?? unlitInk ?? this.unlitColor,
    glow: glow ?? this.glow,
    figures: figures ?? this.figures,
  );

  /// Between [a] and [b] at [t].
  static StudioDisplayTech lerp(
    StudioDisplayTech a,
    StudioDisplayTech b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return StudioDisplayTech(
      glassTone: Color.lerp(a.glassTone, b.glassTone, t),
      glassLow: Color.lerp(a.glassLow, b.glassLow, t),
      color: Color.lerp(a.color, b.color, t),
      unlitColor: Color.lerp(a.unlitColor, b.unlitColor, t),
      glow: lerpDouble(a.glow, b.glow, t)!,
      figures: t < 0.5 ? a.figures : b.figures,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StudioDisplayTech &&
      other.glassTone == glassTone &&
      other.glassLow == glassLow &&
      other.color == color &&
      other.unlitColor == unlitColor &&
      other.glow == glow &&
      other.figures == figures;

  @override
  int get hashCode =>
      Object.hash(glassTone, glassLow, color, unlitColor, glow, figures);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('glassTone', glassTone, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DoubleProperty('glow', glow, defaultValue: 1))
      ..add(EnumProperty<StudioFigures>('figures', figures));
  }
}

/// How a knob shows where it points.
enum StudioKnobPointer {
  /// A lit line from near the middle to the edge (the look's).
  line,

  /// A lit dot near the edge.
  dot,

  /// A short lit notch at the edge.
  notch,
}

/// A knob's form: its grip, its outline, its pointer and its skirt.
///
/// ```dart
/// StudioKnobForm.knurled.copyWith(pointer: StudioKnobPointer.dot)
/// ```
@immutable
class StudioKnobForm with Diagnosticable {
  /// A knob of your own.
  const StudioKnobForm({
    this.ridges = 36,
    this.ridgeDepth = 3,
    this.flutes = 0,
    this.pointer = StudioKnobPointer.line,
    this.skirt = false,
    this.bar = false,
    this.capInset = 5,
  });

  /// A ring of fine ridges round a smooth lit cap, a line pointer: the look's.
  static const standard = StudioKnobForm();

  /// A smooth cap, no grip.
  static const smooth = StudioKnobForm(ridges: 0, capInset: 2);

  /// Deep knurling all round a small cap.
  static const knurled = StudioKnobForm(ridges: 60, ridgeDepth: 6, capInset: 8);

  /// A fluted body, its scallops under the fingers.
  static const fluted = StudioKnobForm(ridges: 0, flutes: 9, capInset: 6);

  /// A pointer-shaped bar over a round base, as a valve amp's selector.
  static const chickenHead = StudioKnobForm(ridges: 0, bar: true);

  /// A wide skirt with a scale under a ridged cap, a notch pointer on the skirt.
  static const skirted = StudioKnobForm(
    ridges: 24,
    ridgeDepth: 2,
    skirt: true,
    pointer: StudioKnobPointer.notch,
  );

  /// A low encoder cap with a lit dot.
  static const encoder = StudioKnobForm(
    ridges: 0,
    pointer: StudioKnobPointer.dot,
    capInset: 3,
  );

  /// How many grip ridges run round the edge; 0 none.
  final int ridges;

  /// How deep the ridges reach in from the edge.
  final double ridgeDepth;

  /// How many scallops the body's outline has; 0 a round body.
  final int flutes;

  /// How the knob shows where it points.
  final StudioKnobPointer pointer;

  /// Whether a wide skirt with a scale stands under the cap.
  final bool skirt;

  /// Whether the cap is a pointer-shaped bar over a round base (a chicken-head).
  final bool bar;

  /// How far in from the edge the lit cap stands.
  final double capInset;

  /// A copy with the given fields replaced.
  StudioKnobForm copyWith({
    int? ridges,
    double? ridgeDepth,
    int? flutes,
    StudioKnobPointer? pointer,
    bool? skirt,
    bool? bar,
    double? capInset,
  }) => StudioKnobForm(
    ridges: ridges ?? this.ridges,
    ridgeDepth: ridgeDepth ?? this.ridgeDepth,
    flutes: flutes ?? this.flutes,
    pointer: pointer ?? this.pointer,
    skirt: skirt ?? this.skirt,
    bar: bar ?? this.bar,
    capInset: capInset ?? this.capInset,
  );

  /// [a] or [b], switching half way: a knob's form doesn't blend.
  static StudioKnobForm lerp(StudioKnobForm a, StudioKnobForm b, double t) =>
      t < 0.5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is StudioKnobForm &&
      other.ridges == ridges &&
      other.ridgeDepth == ridgeDepth &&
      other.flutes == flutes &&
      other.pointer == pointer &&
      other.skirt == skirt &&
      other.bar == bar &&
      other.capInset == capInset;

  @override
  int get hashCode =>
      Object.hash(ridges, ridgeDepth, flutes, pointer, skirt, bar, capInset);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('ridges', ridges))
      ..add(IntProperty('flutes', flutes, defaultValue: 0))
      ..add(EnumProperty<StudioKnobPointer>('pointer', pointer))
      ..add(FlagProperty('skirt', value: skirt, ifTrue: 'skirt'))
      ..add(FlagProperty('bar', value: bar, ifTrue: 'chicken-head bar'));
  }
}

/// A key's form: how far it travels, how its cap catches the light, its finish and its skirt. Every raised key reads
/// it (buttons, a bank's keys, a segment, a floating key).
///
/// ```dart
/// StudioKeyForm.mechanical.copyWith(travel: 1.5)
/// ```
@immutable
class StudioKeyForm with Diagnosticable {
  /// A key of your own.
  const StudioKeyForm({
    this.travel = 1,
    this.height = 1,
    this.sheen = 1,
    this.skirt = 0,
    this.matte = false,
    this.dome = 0,
    this.printed = false,
  });

  /// A hard cap: the look's.
  static const cap = StudioKeyForm();

  /// A rubber pad: deep travel, a soft matte dome that barely catches the light.
  static const rubberPad = StudioKeyForm(
    travel: 1.6,
    height: 1.2,
    sheen: 0.3,
    matte: true,
    dome: 1,
  );

  /// A membrane key: flush with the panel, a short travel, a matte surface in a printed frame.
  static const membrane = StudioKeyForm(
    travel: 0.3,
    height: 0.3,
    sheen: 0.5,
    matte: true,
    printed: true,
  );

  /// A mechanical cap: a long travel, a dished top set in from sloping sides.
  static const mechanical = StudioKeyForm(
    travel: 1.3,
    height: 1.2,
    sheen: 1.3,
    skirt: 4,
  );

  /// How far a press sinks it, as a multiple of the look's.
  final double travel;

  /// How far it stands (its shadow's reach), as a multiple of the look's.
  final double height;

  /// How much its top edge catches the light: 1 the look's.
  final double sheen;

  /// How far its sides slope out from its top, as a mechanical cap's do: its top is a dished surface set in by this
  /// much on each side; 0 a cap with no sides showing.
  final double skirt;

  /// Whether its surface is matte: an even tone, no gloss gradient.
  final bool matte;

  /// How much its surface swells into a dome, lit at its crown, as a rubber pad's: 0 flat, 1 a full dome.
  final double dome;

  /// Whether a frame is printed round its surface, as on a membrane keypad.
  final bool printed;

  /// A copy with the given fields replaced.
  StudioKeyForm copyWith({
    double? travel,
    double? height,
    double? sheen,
    double? skirt,
    bool? matte,
    double? dome,
    bool? printed,
  }) => StudioKeyForm(
    travel: travel ?? this.travel,
    height: height ?? this.height,
    sheen: sheen ?? this.sheen,
    skirt: skirt ?? this.skirt,
    matte: matte ?? this.matte,
    dome: dome ?? this.dome,
    printed: printed ?? this.printed,
  );

  /// Between [a] and [b] at [t]: the finish switches half way, the numbers blend.
  static StudioKeyForm lerp(StudioKeyForm a, StudioKeyForm b, double t) {
    if (identical(a, b)) return a;
    return StudioKeyForm(
      travel: lerpDouble(a.travel, b.travel, t)!,
      height: lerpDouble(a.height, b.height, t)!,
      sheen: lerpDouble(a.sheen, b.sheen, t)!,
      skirt: lerpDouble(a.skirt, b.skirt, t)!,
      matte: t < 0.5 ? a.matte : b.matte,
      dome: lerpDouble(a.dome, b.dome, t)!,
      printed: t < 0.5 ? a.printed : b.printed,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StudioKeyForm &&
      other.travel == travel &&
      other.height == height &&
      other.sheen == sheen &&
      other.skirt == skirt &&
      other.matte == matte &&
      other.dome == dome &&
      other.printed == printed;

  @override
  int get hashCode =>
      Object.hash(travel, height, sheen, skirt, matte, dome, printed);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('travel', travel, defaultValue: 1))
      ..add(DoubleProperty('height', height, defaultValue: 1))
      ..add(DoubleProperty('sheen', sheen, defaultValue: 1))
      ..add(DoubleProperty('skirt', skirt, defaultValue: 0))
      ..add(FlagProperty('matte', value: matte, ifTrue: 'matte'))
      ..add(DoubleProperty('dome', dome, defaultValue: 0))
      ..add(FlagProperty('printed', value: printed, ifTrue: 'printed'));
  }
}

/// How legends are put on the gear: on the keys and on the panels.
enum StudioLegendPrint {
  /// Printed on the surface (the look's).
  printed,

  /// Engraved and filled: a light lip under each stroke, a shadow in its top.
  engraved,

  /// Lit from behind: each light stroke glows in its own colour. A dark legend on a light key is lit by daylight, not
  /// from behind, and reads as printed.
  backlit;

  /// The shadows that draw this print for text in [color] on [colors]' metal; none for [printed].
  List<Shadow>? shadows(StudioColors colors, Color color) => switch (this) {
    printed => null,
    engraved => [
      Shadow(
        color: colors.edgeLight.withValues(alpha: colors.edgeLight.a * 0.9),
        offset: const Offset(0, 1),
      ),
      Shadow(
        color: colors.shadow.withValues(alpha: 0.35),
        offset: const Offset(0, -0.5),
      ),
    ],
    backlit when color.computeLuminance() < 0.25 => null,
    backlit => [
      Shadow(color: color.withValues(alpha: 0.6), blurRadius: 6),
      Shadow(color: color.withValues(alpha: 0.35), blurRadius: 1.5),
    ],
  };
}

/// A lamp's outline.
enum StudioLampShape {
  /// A round LED (the look's).
  round,

  /// A square LED.
  square,

  /// A bar, as wide as the lamp and under half as tall.
  bar,

  /// A ring of light round a dark centre.
  ring,
}

/// A lamp's form: its outline, a jewel lens, how far its light spills.
///
/// ```dart
/// StudioLampForm.jewel.copyWith(glow: 1.5)
/// ```
@immutable
class StudioLampForm with Diagnosticable {
  /// A lamp of your own.
  const StudioLampForm({
    this.shape = StudioLampShape.round,
    this.faceted = false,
    this.glow = 1,
  });

  /// A round LED: the look's.
  static const round = StudioLampForm();

  /// A square LED.
  static const square = StudioLampForm(shape: StudioLampShape.square);

  /// A bar LED.
  static const bar = StudioLampForm(shape: StudioLampShape.bar);

  /// A ring of light.
  static const ring = StudioLampForm(shape: StudioLampShape.ring);

  /// A faceted jewel lens over the light, as a valve amp's pilot lamp.
  static const jewel = StudioLampForm(faceted: true, glow: 1.4);

  /// The outline.
  final StudioLampShape shape;

  /// Whether a faceted jewel lens covers the light.
  final bool faceted;

  /// How far and how strongly the light spills round it: 1 the look's, 0 none.
  final double glow;

  /// A copy with the given fields replaced.
  StudioLampForm copyWith({
    StudioLampShape? shape,
    bool? faceted,
    double? glow,
  }) => StudioLampForm(
    shape: shape ?? this.shape,
    faceted: faceted ?? this.faceted,
    glow: glow ?? this.glow,
  );

  /// Between [a] and [b] at [t]: the outline and lens switch half way, the glow blends.
  static StudioLampForm lerp(StudioLampForm a, StudioLampForm b, double t) {
    if (identical(a, b)) return a;
    return StudioLampForm(
      shape: t < 0.5 ? a.shape : b.shape,
      faceted: t < 0.5 ? a.faceted : b.faceted,
      glow: lerpDouble(a.glow, b.glow, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StudioLampForm &&
      other.shape == shape &&
      other.faceted == faceted &&
      other.glow == glow;

  @override
  int get hashCode => Object.hash(shape, faceted, glow);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<StudioLampShape>('shape', shape))
      ..add(FlagProperty('faceted', value: faceted, ifTrue: 'jewel'))
      ..add(DoubleProperty('glow', glow, defaultValue: 1));
  }
}
