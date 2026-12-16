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
    this.strength = 0.7,
    this.cover = 0.75,
    this.width = 1,
    this.colors = 1,
    this.shift = 1,
  }) : assert(strength >= 0),
       assert(cover >= 0),
       assert(width >= 0),
       assert(colors >= 0),
       assert(shift >= 0);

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

  /// A copy with the given settings replaced.
  PolariscopeBands copyWith({
    double? strength,
    double? cover,
    double? width,
    double? colors,
    double? shift,
  }) => PolariscopeBands(
    strength: strength ?? this.strength,
    cover: cover ?? this.cover,
    width: width ?? this.width,
    colors: colors ?? this.colors,
    shift: shift ?? this.shift,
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
  );

  @override
  bool operator ==(Object other) =>
      other is PolariscopeBands &&
      other.strength == strength &&
      other.cover == cover &&
      other.width == width &&
      other.colors == colors &&
      other.shift == shift;

  @override
  int get hashCode => Object.hash(strength, cover, width, colors, shift);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('strength', strength))
      ..add(DoubleProperty('cover', cover))
      ..add(DoubleProperty('width', width))
      ..add(DoubleProperty('colors', colors))
      ..add(DoubleProperty('shift', shift));
  }
}
