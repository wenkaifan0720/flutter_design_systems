import 'dart:math' as math;
import 'dart:ui' show Color, lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show ColorProperty;
import 'package:flutter/widgets.dart' show WidgetState;

import '../theme/colors.dart';
import '../theme/effects.dart';

/// What a surface is in the projection; each kind has its own amount of
/// light at rest and its own answer to each state.
///
/// {@category Material}
enum HologramSurfaceKind {
  /// A card or a panel on the page: a faint plane with light rising from the
  /// emitter, its bottom edge.
  plane,

  /// A control that waits: a button, a field, a select. A faint plane and a
  /// lit edge.
  control,

  /// The screen's main action: the densest light, a vivid body by day.
  primary,

  /// No light at rest: a text button, a row, a menu item; light comes with
  /// hover, press and focus.
  quiet,

  /// A part lit only while chosen: a segment, a navigation destination, a
  /// tab.
  segment,

  /// A tab: lit only while chosen, its edge open at the top.
  tab,

  /// A chip or a tag.
  chip,

  /// A checkbox's or a radio's box.
  box,

  /// A small solid mark: a badge, a progress bar's filled part.
  indicator,

  /// A switch's or a slider's track.
  track,

  /// A switch's or a slider's knob.
  knob,

  /// A raised surface over the page: a menu, a dialog, a popover, a toast.
  float,

  /// A sheet risen from the bottom edge.
  sheet,

  /// A bar along the top or bottom edge.
  bar,

  /// A rail or a sidebar along the start edge.
  rail,

  /// A bar along the top of a page: its one edge along its foot.
  header,
}

/// The light a surface emits at one moment: what Hologram's shader draws.
///
/// A part's surface moves from one [HologramLight] to the next as its states
/// change ([lerp]); [HologramLight.of] gives the light for a kind of surface
/// in a set of states.
///
/// {@category Material}
@immutable
class HologramLight with Diagnosticable {
  /// Every amount given.
  const HologramLight({
    required this.light,
    required this.core,
    required this.night,
    this.inkByDay = false,
    this.panel = const Color(0xFF000000),
    this.blank = 0,
    this.fill = 0,
    this.ink = 0,
    this.edge = 0,
    this.sides = const (top: 1.0, right: 1.0, bottom: 1.0, left: 1.0),
    this.bloom = 0,
    this.bloomRadius = 6,
    this.raster = 0.45,
    this.pitch = 3,
    this.banding = 0.06,
    this.bandPeriod = 140,
    this.rise = 0.5,
    this.base = 0,
    this.beam = 0,
    this.cone = 0,
    this.fringe = 0,
    this.radius = 10,
  });

  /// The light's colour by night; the ink of lines by day.
  final Color light;

  /// The hot core by night; the film's tint by day.
  final Color core;

  /// Whether the light is emitted in a dark room (night) or drawn on a lit
  /// table (day).
  final bool night;

  /// Whether dense light by day is the deep ink of [light] rather than the
  /// vivid body of [core] ([HologramDayStyle.ink]).
  final bool inkByDay;

  /// The panel a raised surface stands on.
  final Color panel;

  /// How much of the page behind the shape the surface blanks with [panel]:
  /// 1 for a raised surface (a menu, a dialog), so the page does not show
  /// through it; 0 for light on the page.
  final double blank;

  /// The plane's light, 0 to 1.
  final double fill;

  /// By day, the plane's vivid body over its film, 0 to 1: 0.5 and over is
  /// dense light, with dark words on it.
  final double ink;

  /// The edge line's strength.
  final double edge;

  /// The edge's weight on each side (a tab's open top, a bar's one edge).
  final ({double top, double right, double bottom, double left}) sides;

  /// The bloom's strength.
  final double bloom;

  /// The bloom's radius, in logical pixels.
  final double bloomRadius;

  /// The scan raster's depth, 0 to 1.
  final double raster;

  /// The raster's pitch, in logical pixels.
  final double pitch;

  /// The interference banding's depth.
  final double banding;

  /// The banding's period, in logical pixels.
  final double bandPeriod;

  /// How much the light rises from the emitter.
  final double rise;

  /// How much brighter the emitter, the surface's bottom edge, burns at
  /// rest, with light pooled just under it.
  final double base;

  /// The focus bar: the bottom edge burnt into a bar across its straight
  /// width, light rising into the part.
  final double beam;

  /// How deep the light pools under a raised plane's base (the full
  /// projection's cone dial).
  final double cone;

  /// How far above each edge its ghost lies, in logical pixels.
  final double fringe;

  /// The corner radius, in logical pixels.
  final double radius;

  /// The margin round the shape that the light's bloom and emitter need.
  double get margin =>
      math.max(10, math.min(28, bloomRadius * 2.6 + (cone > 0 ? 12 : 6)));

  /// The light a surface of [kind] emits in [states].
  ///
  /// [tone] colours it in a status; an error ([WidgetState.error]) speaks in
  /// danger whatever the tone. [effects] scales the decoration.
  factory HologramLight.of(
    HologramSurfaceKind kind,
    Set<WidgetState> states, {
    required HologramColors colors,
    HologramEffects effects = HologramEffects.calm,
    HologramTone? tone,
    double? radius,
  }) {
    final day = !colors.isNight;
    // Ink by day keeps the amounts its look was drawn with.
    final ink = colors.inkByDay;
    final role = ink ? _inkRoles[kind] ?? _roles[kind]! : _roles[kind]!;
    final u = _Amounts.from(_base)..merge(role.night);
    if (day) u.merge(role.day);
    final isPrimary = kind == HologramSurfaceKind.primary;
    final selected = states.contains(WidgetState.selected);
    final hovered = states.contains(WidgetState.hovered);
    final pressed = states.contains(WidgetState.pressed);
    final focused = states.contains(WidgetState.focused);
    final disabled = states.contains(WidgetState.disabled);
    final error = states.contains(WidgetState.error);
    if (selected && role.selected != null) {
      u.merge(day ? role.selectedDay! : role.selected!);
    } else if (selected) {
      if (day) {
        u.ink += isPrimary ? 0 : (ink ? 0.12 : 0.3);
        u.fill += 0.08;
      } else {
        u.fill += isPrimary ? 0.02 : 0.11;
      }
      u.edge = math.min(1.2, u.edge * 1.15 + 0.1);
      u.bloom += 0.08;
    }
    // A press is a pointer on the part: a finger's, with no hover before
    // it, gets the same lift a mouse's hover gave, so a touch reads as
    // strongly as a click.
    if ((hovered || pressed) && !disabled) {
      // By day thin light washes out, so a hover lifts the film and the
      // edge further than by night.
      u.fill += day ? 0.14 : (isPrimary ? 0.025 : 0.035);
      u.ink += day ? (ink ? 0.1 : 0.12) : 0;
      // By day the edge already carries a field's 3:1, so a hover takes it
      // further than by night to show.
      u.edge = math.min(
        day ? 1.5 : 1.25,
        u.edge * (day ? 1.45 : 1.3) + (day ? 0.2 : 0.12),
      );
      u.bloom = u.bloom * 1.6 + 0.12;
      u.bloomRadius *= 1.25;
      u.raster *= 1.1;
    }
    if (pressed && !disabled) {
      if (day && u.ink >= 0.6) {
        // Dense ink by day (a primary key, a selected tab, a checked box)
        // has no deeper ink to go to: a press burns it paler, light pushed
        // harder.
        u.ink -= isPrimary ? 0.3 : 0.22;
        u.fill += 0.12;
      } else if (day) {
        // A chosen part's film is already lit, so a hover has taken most of
        // a press's change: held, it goes on into the vivid body.
        u.ink += isPrimary
            ? 0.05
            : ink
            ? 0.15
            : (selected ? 0.38 : 0.22);
      } else {
        u.fill += isPrimary ? 0.09 : 0.12;
      }
      u.raster *= 0.35;
      u.bloom *= 0.7;
      u.bloomRadius *= 0.8;
      // A state adds to the edge it is given, never takes from a hover's.
      u.edge = math.max(u.edge, math.min(1.25, u.edge * 1.15 + 0.1));
      u.banding *= 0.3;
    }
    if (focused) {
      u.beam = 1;
      u.edge = math.max(u.edge, math.min(1.2, u.edge * 1.15 + 0.08));
      u.bloom = u.bloom * 1.25 + 0.05;
    }
    if (disabled) {
      u.fill *= isPrimary ? 0.22 : 0.4;
      u.ink *= isPrimary ? 0.2 : 0.35;
      u.edge *= 0.5;
      u.bloom = 0;
      u.base = 0;
      u.pitch *= 2;
      u.raster = math.min(0.85, u.raster * 1.35 + 0.15);
      u.beam *= 0.5;
    }
    if (error) {
      u.edge = math.max(u.edge, math.min(1.2, u.edge * 1.15 + 0.1));
      u.fill += 0.02;
      u.ink += day ? 0.06 : 0;
    }
    // The effects dial.
    final e = effects;
    u.raster = math.min(0.92, u.raster * e.raster);
    u.banding *= e.banding;
    u.fill *= isPrimary ? 1 : e.density;
    u.bloom *= e.bloom;
    u.edge *= e.edgeGain;
    u.rise *= e.rise;
    u.base *= math.min(1, e.rise);
    u.fringe = e.fringe;
    // Raised planes stand on a pool of light; a control that is off
    // projects nothing.
    if (_coneKinds.contains(kind) && e.cone > 0 && !disabled) {
      u.cone = e.cone;
      u.base = math.max(u.base, 0.75 * math.min(1, e.cone / 1.5));
    }
    final t = error ? HologramTone.danger : tone;
    return HologramLight(
      light: colors.toneLight(t),
      core: colors.toneCore(t),
      night: !day,
      inkByDay: ink,
      panel: colors.panel,
      blank: _raised.contains(kind) ? 1 : 0,
      fill: u.fill,
      ink: u.ink,
      edge: u.edge,
      sides: u.sides,
      bloom: u.bloom,
      bloomRadius: u.bloomRadius,
      raster: u.raster,
      pitch: u.pitch,
      banding: u.banding,
      bandPeriod: u.bandPeriod,
      rise: u.rise,
      base: u.base,
      beam: u.beam,
      cone: u.cone,
      fringe: u.fringe,
      radius: radius ?? u.radius,
    );
  }

  /// A copy with the amounts given changed.
  HologramLight copyWith({
    Color? light,
    Color? core,
    bool? night,
    bool? inkByDay,
    Color? panel,
    double? blank,
    double? fill,
    double? ink,
    double? edge,
    ({double top, double right, double bottom, double left})? sides,
    double? bloom,
    double? bloomRadius,
    double? raster,
    double? pitch,
    double? banding,
    double? bandPeriod,
    double? rise,
    double? base,
    double? beam,
    double? cone,
    double? fringe,
    double? radius,
  }) => HologramLight(
    light: light ?? this.light,
    core: core ?? this.core,
    night: night ?? this.night,
    inkByDay: inkByDay ?? this.inkByDay,
    panel: panel ?? this.panel,
    blank: blank ?? this.blank,
    fill: fill ?? this.fill,
    ink: ink ?? this.ink,
    edge: edge ?? this.edge,
    sides: sides ?? this.sides,
    bloom: bloom ?? this.bloom,
    bloomRadius: bloomRadius ?? this.bloomRadius,
    raster: raster ?? this.raster,
    pitch: pitch ?? this.pitch,
    banding: banding ?? this.banding,
    bandPeriod: bandPeriod ?? this.bandPeriod,
    rise: rise ?? this.rise,
    base: base ?? this.base,
    beam: beam ?? this.beam,
    cone: cone ?? this.cone,
    fringe: fringe ?? this.fringe,
    radius: radius ?? this.radius,
  );

  /// Between [a] and [b].
  static HologramLight lerp(HologramLight a, HologramLight b, double t) {
    if (identical(a, b) || t <= 0) return a;
    if (t >= 1) return b;
    double l(double x, double y) => lerpDouble(x, y, t)!;
    return HologramLight(
      light: Color.lerp(a.light, b.light, t)!,
      core: Color.lerp(a.core, b.core, t)!,
      night: t < 0.5 ? a.night : b.night,
      inkByDay: t < 0.5 ? a.inkByDay : b.inkByDay,
      panel: Color.lerp(a.panel, b.panel, t)!,
      blank: l(a.blank, b.blank),
      fill: l(a.fill, b.fill),
      ink: l(a.ink, b.ink),
      edge: l(a.edge, b.edge),
      sides: (
        top: l(a.sides.top, b.sides.top),
        right: l(a.sides.right, b.sides.right),
        bottom: l(a.sides.bottom, b.sides.bottom),
        left: l(a.sides.left, b.sides.left),
      ),
      bloom: l(a.bloom, b.bloom),
      bloomRadius: l(a.bloomRadius, b.bloomRadius),
      raster: l(a.raster, b.raster),
      pitch: t < 0.5 ? a.pitch : b.pitch,
      banding: l(a.banding, b.banding),
      bandPeriod: l(a.bandPeriod, b.bandPeriod),
      rise: l(a.rise, b.rise),
      base: l(a.base, b.base),
      beam: l(a.beam, b.beam),
      cone: l(a.cone, b.cone),
      fringe: l(a.fringe, b.fringe),
      radius: l(a.radius, b.radius),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HologramLight &&
      other.light == light &&
      other.core == core &&
      other.night == night &&
      other.inkByDay == inkByDay &&
      other.panel == panel &&
      other.blank == blank &&
      other.fill == fill &&
      other.ink == ink &&
      other.edge == edge &&
      other.sides == sides &&
      other.bloom == bloom &&
      other.bloomRadius == bloomRadius &&
      other.raster == raster &&
      other.pitch == pitch &&
      other.banding == banding &&
      other.bandPeriod == bandPeriod &&
      other.rise == rise &&
      other.base == base &&
      other.beam == beam &&
      other.cone == cone &&
      other.fringe == fringe &&
      other.radius == radius;

  @override
  int get hashCode => Object.hashAll([
    light,
    core,
    night,
    inkByDay,
    panel,
    blank,
    fill,
    ink,
    edge,
    sides,
    bloom,
    bloomRadius,
    raster,
    pitch,
    banding,
    bandPeriod,
    rise,
    base,
    beam,
    cone,
    fringe,
    radius,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('light', light))
      ..add(FlagProperty('inkByDay', value: inkByDay, ifTrue: 'ink by day'))
      ..add(DoubleProperty('fill', fill))
      ..add(DoubleProperty('ink', ink, defaultValue: 0))
      ..add(DoubleProperty('edge', edge))
      ..add(DoubleProperty('bloom', bloom))
      ..add(DoubleProperty('beam', beam, defaultValue: 0));
  }
}

typedef _Sides = ({double top, double right, double bottom, double left});

class _Amounts {
  _Amounts.from(Map<Symbol, Object> m) {
    merge(m);
  }

  double fill = 0, ink = 0, edge = 0, bloom = 0, bloomRadius = 6;
  double raster = 0.45, pitch = 3, banding = 0.06, bandPeriod = 140;
  double rise = 0.5, base = 0, beam = 0, cone = 0, fringe = 0, radius = 10;
  _Sides sides = (top: 1, right: 1, bottom: 1, left: 1);

  void merge(Map<Symbol, Object> m) {
    m.forEach((k, v) {
      switch (k) {
        case #fill:
          fill = v as double;
        case #ink:
          ink = v as double;
        case #edge:
          edge = v as double;
        case #bloom:
          bloom = v as double;
        case #bloomRadius:
          bloomRadius = v as double;
        case #raster:
          raster = v as double;
        case #banding:
          banding = v as double;
        case #rise:
          rise = v as double;
        case #base:
          base = v as double;
        case #radius:
          radius = v as double;
        case #sides:
          sides = v as _Sides;
      }
    });
  }
}

const Map<Symbol, Object> _base = {};

class _Role {
  const _Role(this.night, this.day, [this.selected, this.selectedDay]);
  final Map<Symbol, Object> night;
  final Map<Symbol, Object> day;
  final Map<Symbol, Object>? selected;
  final Map<Symbol, Object>? selectedDay;
}

const Set<HologramSurfaceKind> _raised = {
  HologramSurfaceKind.float,
  HologramSurfaceKind.sheet,
};

// Planes and overlays, not controls: a key's burning base would read as
// its focus bar.
const Set<HologramSurfaceKind> _coneKinds = {
  HologramSurfaceKind.plane,
  HologramSurfaceKind.float,
  HologramSurfaceKind.sheet,
};

// Night amounts, then day's changes; lit-when-chosen kinds carry their
// chosen light. Lengths in logical pixels. From the study's measured roles.
const Map<HologramSurfaceKind, _Role> _roles = {
  HologramSurfaceKind.plane: _Role(
    {
      #fill: 0.055,
      #edge: 0.5,
      #bloom: 0.2,
      #bloomRadius: 7.0,
      #radius: 14.0,
      #rise: 1.0,
      #base: 0.5,
    },
    {#fill: 0.8, #edge: 0.45, #bloom: 0.45},
  ),
  HologramSurfaceKind.control: _Role(
    {#fill: 0.065, #edge: 0.72, #bloom: 0.2, #radius: 10.0},
    // By day the edge is what finds a field on the page: 3:1 against it.
    {#fill: 0.86, #edge: 1.05, #bloom: 0.4},
  ),
  HologramSurfaceKind.primary: _Role(
    {
      #fill: 0.34,
      #edge: 1.0,
      #bloom: 0.6,
      #bloomRadius: 8.0,
      #raster: 0.28,
      #radius: 10.0,
      #rise: 0.9,
    },
    {#fill: 0.0, #ink: 1.0, #edge: 0.75, #bloom: 0.8, #raster: 0.4},
  ),
  HologramSurfaceKind.quiet: _Role({
    #fill: 0.0,
    #edge: 0.0,
    #bloom: 0.0,
    #radius: 8.0,
  }, {}),
  HologramSurfaceKind.segment: _Role(
    {#fill: 0.0, #edge: 0.0, #bloom: 0.0, #radius: 8.0},
    {},
    {#fill: 0.15, #edge: 0.7, #bloom: 0.28},
    {#fill: 0.75, #ink: 0.35, #edge: 0.7, #bloom: 0.35},
  ),
  HologramSurfaceKind.tab: _Role(
    {
      #fill: 0.0,
      #edge: 0.0,
      #bloom: 0.0,
      #radius: 8.0,
      #rise: 0.6,
      #sides: (top: 0.08, right: 0.45, bottom: 1.0, left: 0.45),
    },
    {},
    {#fill: 0.11, #edge: 0.6, #bloom: 0.26},
    {#fill: 0.7, #ink: 0.3, #edge: 0.75, #bloom: 0.3},
  ),
  HologramSurfaceKind.chip: _Role(
    {
      #fill: 0.09,
      #edge: 0.6,
      #bloom: 0.2,
      #bloomRadius: 5.0,
      #radius: 999.0,
      #raster: 0.35,
    },
    {#fill: 0.75, #ink: 0.0, #edge: 0.65, #bloom: 0.3},
  ),
  HologramSurfaceKind.box: _Role(
    {#fill: 0.065, #edge: 0.72, #bloom: 0.3, #radius: 5.0},
    {#fill: 0.86, #edge: 1.05, #bloom: 0.3},
    {#fill: 0.3, #edge: 1.0, #bloom: 0.5},
    {#fill: 0.0, #ink: 1.0, #edge: 0.9, #bloom: 0.7},
  ),
  HologramSurfaceKind.indicator: _Role(
    {#fill: 0.16, #edge: 0.7, #bloom: 0.3, #radius: 8.0, #raster: 0.35},
    {#fill: 0.7, #ink: 0.35, #edge: 0.7, #bloom: 0.35},
  ),
  HologramSurfaceKind.track: _Role(
    {
      #fill: 0.09,
      #edge: 0.38,
      #bloom: 0.1,
      #bloomRadius: 4.0,
      #radius: 999.0,
      #raster: 0.0,
    },
    {#fill: 0.5, #ink: 0.0, #edge: 0.55, #bloom: 0.15},
    {#fill: 0.2, #edge: 0.75, #bloom: 0.25, #bloomRadius: 4.0},
    {#fill: 0.3, #ink: 1.0, #edge: 0.7, #bloom: 0.55},
  ),
  HologramSurfaceKind.knob: _Role(
    {
      #fill: 0.16,
      #edge: 0.7,
      #bloom: 0.12,
      #bloomRadius: 6.0,
      #radius: 999.0,
      #raster: 0.0,
      #banding: 0.0,
      #rise: 0.0,
    },
    {#fill: 0.95, #ink: 0.0, #edge: 0.85, #bloom: 0.3},
    {#fill: 0.66, #edge: 1.0, #bloom: 0.8},
    {#fill: 1.0, #ink: 0.0, #edge: 0.95, #bloom: 0.75},
  ),
  HologramSurfaceKind.float: _Role(
    {
      #fill: 0.085,
      #edge: 0.7,
      #bloom: 0.38,
      #bloomRadius: 9.0,
      #radius: 14.0,
      #rise: 0.9,
      #base: 0.55,
    },
    {#fill: 0.92, #edge: 0.65, #bloom: 0.6},
  ),
  HologramSurfaceKind.sheet: _Role(
    {
      #fill: 0.09,
      #edge: 0.7,
      #bloom: 0.4,
      #bloomRadius: 9.0,
      #radius: 20.0,
      #rise: 0.8,
      #sides: (top: 1.0, right: 0.55, bottom: 0.0, left: 0.55),
    },
    {#fill: 0.94, #edge: 0.65, #bloom: 0.6},
  ),
  HologramSurfaceKind.bar: _Role(
    {
      #fill: 0.035,
      #edge: 0.5,
      #bloom: 0.2,
      #radius: 0.0,
      #sides: (top: 1.0, right: 0.0, bottom: 0.0, left: 0.0),
    },
    {#fill: 0.6, #edge: 0.45, #bloom: 0.3},
  ),
  HologramSurfaceKind.rail: _Role(
    {
      #fill: 0.03,
      #edge: 0.45,
      #bloom: 0.18,
      #radius: 0.0,
      #rise: 0.3,
      #sides: (top: 0.0, right: 1.0, bottom: 0.0, left: 0.0),
    },
    {#fill: 0.5, #edge: 0.4, #bloom: 0.3},
  ),
  HologramSurfaceKind.header: _Role(
    {
      #fill: 0.0,
      #edge: 0.4,
      #bloom: 0.15,
      #radius: 0.0,
      #rise: 0.0,
      #raster: 0.0,
      #sides: (top: 0.0, right: 0.0, bottom: 1.0, left: 0.0),
    },
    {#fill: 0.0, #edge: 0.42, #bloom: 0.25},
  ),
};

// The ink look by day (HologramDayStyle.ink): night as above, day as the
// projection drawn in deep ink. Kinds not here draw as above.
final Map<HologramSurfaceKind, _Role> _inkRoles = {
  HologramSurfaceKind.plane: _Role(
    _roles[HologramSurfaceKind.plane]!.night,
    {#fill: 0.78, #edge: 0.42, #bloom: 0.3},
    _roles[HologramSurfaceKind.plane]!.selected,
    _roles[HologramSurfaceKind.plane]!.selectedDay,
  ),
  HologramSurfaceKind.control: _Role(
    _roles[HologramSurfaceKind.control]!.night,
    {#fill: 0.86, #edge: 0.95, #bloom: 0.25},
    _roles[HologramSurfaceKind.control]!.selected,
    _roles[HologramSurfaceKind.control]!.selectedDay,
  ),
  HologramSurfaceKind.primary: _Role(
    _roles[HologramSurfaceKind.primary]!.night,
    {#fill: 0.0, #ink: 0.93, #edge: 0.4, #bloom: 0.55, #raster: 0.25},
    _roles[HologramSurfaceKind.primary]!.selected,
    _roles[HologramSurfaceKind.primary]!.selectedDay,
  ),
  HologramSurfaceKind.segment: _Role(
    _roles[HologramSurfaceKind.segment]!.night,
    _roles[HologramSurfaceKind.segment]!.day,
    _roles[HologramSurfaceKind.segment]!.selected,
    {#fill: 0.75, #ink: 0.13, #edge: 0.6, #bloom: 0.2},
  ),
  HologramSurfaceKind.tab: _Role(
    _roles[HologramSurfaceKind.tab]!.night,
    _roles[HologramSurfaceKind.tab]!.day,
    _roles[HologramSurfaceKind.tab]!.selected,
    {#fill: 0.7, #ink: 0.1, #edge: 0.7},
  ),
  HologramSurfaceKind.chip: _Role(
    _roles[HologramSurfaceKind.chip]!.night,
    {#fill: 0.7, #ink: 0.08, #edge: 0.6, #bloom: 0.15},
    _roles[HologramSurfaceKind.chip]!.selected,
    _roles[HologramSurfaceKind.chip]!.selectedDay,
  ),
  HologramSurfaceKind.box: _Role(
    _roles[HologramSurfaceKind.box]!.night,
    {#fill: 0.86, #edge: 0.95, #bloom: 0.25},
    _roles[HologramSurfaceKind.box]!.selected,
    {#fill: 0.0, #ink: 0.93, #edge: 0.5, #bloom: 0.35},
  ),
  HologramSurfaceKind.indicator: _Role(
    _roles[HologramSurfaceKind.indicator]!.night,
    {#fill: 0.7, #ink: 0.13, #edge: 0.6, #bloom: 0.2},
    _roles[HologramSurfaceKind.indicator]!.selected,
    _roles[HologramSurfaceKind.indicator]!.selectedDay,
  ),
  HologramSurfaceKind.track: _Role(
    _roles[HologramSurfaceKind.track]!.night,
    {#fill: 0.3, #ink: 0.12, #edge: 0.3},
    _roles[HologramSurfaceKind.track]!.selected,
    {#fill: 0.3, #ink: 0.55, #edge: 0.45},
  ),
  HologramSurfaceKind.knob: _Role(
    _roles[HologramSurfaceKind.knob]!.night,
    {#fill: 0.0, #ink: 0.55, #edge: 0.5, #bloom: 0.2},
    _roles[HologramSurfaceKind.knob]!.selected,
    {#fill: 0.0, #ink: 1.0, #edge: 0.4, #bloom: 0.6},
  ),
  HologramSurfaceKind.float: _Role(
    _roles[HologramSurfaceKind.float]!.night,
    {#fill: 0.92, #edge: 0.6, #bloom: 0.45},
    _roles[HologramSurfaceKind.float]!.selected,
    _roles[HologramSurfaceKind.float]!.selectedDay,
  ),
  HologramSurfaceKind.sheet: _Role(
    _roles[HologramSurfaceKind.sheet]!.night,
    {#fill: 0.94, #edge: 0.6, #bloom: 0.45},
    _roles[HologramSurfaceKind.sheet]!.selected,
    _roles[HologramSurfaceKind.sheet]!.selectedDay,
  ),
  HologramSurfaceKind.bar: _Role(
    _roles[HologramSurfaceKind.bar]!.night,
    {#fill: 0.6, #edge: 0.4, #bloom: 0.15},
    _roles[HologramSurfaceKind.bar]!.selected,
    _roles[HologramSurfaceKind.bar]!.selectedDay,
  ),
  HologramSurfaceKind.rail: _Role(
    _roles[HologramSurfaceKind.rail]!.night,
    {#fill: 0.5, #edge: 0.35, #bloom: 0.15},
    _roles[HologramSurfaceKind.rail]!.selected,
    _roles[HologramSurfaceKind.rail]!.selectedDay,
  ),
};
