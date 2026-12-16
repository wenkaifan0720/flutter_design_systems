import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';

/// The bands of colour Polariscope's plastic holds at rest: the stress left
/// in each piece as it was moulded, seen in the light.
///
/// Every setting starts at 0. They belong to the theme's effects, so one part
/// of an app takes its own with a theme around it, and a card takes its own
/// with its `bands`:
///
/// ```dart
/// PolariscopeThemeData.day(
///   effects: PolariscopeEffects.standard.copyWith(
///     bands: const PolariscopeBands(strength: 0.5, cover: 0.4),
///   ),
/// )
/// PolariscopeCard(bands: PolariscopeBands.rich, child: hero)
/// ```
///
/// Words keep 4.5:1 at every setting: the plastic never takes more colour
/// than the palette's faintest reading ink stands on. A press shows its load
/// in the same bands, so they bend toward it and flow back.
///
/// {@category Theme}
@immutable
class PolariscopeBands with Diagnosticable {
  /// Bands of the given settings; the defaults are Polariscope's own.
  const PolariscopeBands({
    this.strength = 0.55,
    this.cover = 0.6,
    this.width = 1,
    this.colors = 1,
    this.shift = 1,
    this.drift = 0,
  }) : assert(strength >= 0),
       assert(cover >= 0),
       assert(width >= 0),
       assert(colors >= 0),
       assert(shift >= 0),
       assert(drift >= 0);

  /// Clear plastic: no colour until it is touched.
  static const PolariscopeBands none = PolariscopeBands(strength: 0);

  /// For what is read closely: a table, a long list, a form.
  static const PolariscopeBands calm = PolariscopeBands(
    strength: 0.4,
    cover: 0.3,
    width: 1.2,
    colors: 0.8,
    shift: 0.6,
  );

  /// For a piece that should stand out: full colour over all of it.
  static const PolariscopeBands rich = PolariscopeBands(
    strength: 1,
    cover: 1,
    width: 0.9,
    colors: 1.3,
    shift: 1.4,
  );

  /// How strong the colour is: 0 for none, 1 for the most words can stand on.
  final double strength;

  /// How much of a piece the colour covers: 0 is a narrow edge, 1 all of it.
  /// Below 1 the middle stays clear.
  final double cover;

  /// How wide the bands are, relative to Polariscope's own.
  final double width;

  /// How many colours the bands run through, relative to Polariscope's own.
  final double colors;

  /// How far the bands shift as the pointer moves, the page scrolls or a
  /// window opens, relative to Polariscope's own. Under Reduce Motion they
  /// never move.
  final double shift;

  /// How fast the bands wander by themselves, like oil on water: 0 is still,
  /// 1 takes about half a minute from one side to the other, each piece at
  /// its own pace. [PolariscopeEffects.vivid]'s drift at 1; the other
  /// presets are still.
  ///
  /// What is read closely stays still: charts, tables, fields and long lists.
  /// So does everything under Reduce Motion. The bands are redrawn about
  /// twenty times a second, and only while they can be seen; between two
  /// steps no frame is scheduled, so a widget test's `pumpAndSettle` settles.
  final double drift;

  /// A copy with the given settings replaced.
  PolariscopeBands copyWith({
    double? strength,
    double? cover,
    double? width,
    double? colors,
    double? shift,
    double? drift,
  }) => PolariscopeBands(
    strength: strength ?? this.strength,
    cover: cover ?? this.cover,
    width: width ?? this.width,
    colors: colors ?? this.colors,
    shift: shift ?? this.shift,
    drift: drift ?? this.drift,
  );

  /// Interpolates every setting.
  static PolariscopeBands lerp(
    PolariscopeBands a,
    PolariscopeBands b,
    double t,
  ) => PolariscopeBands(
    strength: lerpDouble(a.strength, b.strength, t)!,
    cover: lerpDouble(a.cover, b.cover, t)!,
    width: lerpDouble(a.width, b.width, t)!,
    colors: lerpDouble(a.colors, b.colors, t)!,
    shift: lerpDouble(a.shift, b.shift, t)!,
    drift: lerpDouble(a.drift, b.drift, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is PolariscopeBands &&
      other.strength == strength &&
      other.cover == cover &&
      other.width == width &&
      other.colors == colors &&
      other.shift == shift &&
      other.drift == drift;

  @override
  int get hashCode => Object.hash(strength, cover, width, colors, shift, drift);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('strength', strength))
      ..add(DoubleProperty('cover', cover))
      ..add(DoubleProperty('width', width))
      ..add(DoubleProperty('colors', colors))
      ..add(DoubleProperty('shift', shift))
      ..add(DoubleProperty('drift', drift));
  }
}
