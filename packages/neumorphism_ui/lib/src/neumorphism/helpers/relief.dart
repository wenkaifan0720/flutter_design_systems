// The relief a surface casts at a moment: the theme's relief (`NeumorphicThemeData.relief`) and a part's own over it
// (its style's `NeumorphicReliefStyle.slot`, `depth` and `shadows`), and how much of its shadows show while a part
// rises, sinks or fades. Parts pass it to the painters; no page reads it.
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../component_themes.dart';
import '../theme.dart';

/// How far a surface's light and shadow stand off it ([depth], 1 as the look was designed), how much of them shows
/// ([strength]: 1 as designed, 0 none, more stronger; a part rising, sinking or fading moves it), how wide they blur
/// ([blur], a multiple of the look's own), the form of its surface ([form]; null: the part's own), and an app's own
/// shadows in their place ([shadows]), and how far a focused part rises ([focusLift]).
@immutable
class NeumorphicReliefDepth {
  /// A relief of [depth], [strength] of its shadows showing.
  const NeumorphicReliefDepth({
    this.depth = 1,
    this.strength = 1,
    this.blur = 1,
    this.form,
    this.shadows,
    this.focusLift = 1,
  });

  /// Offset multiplier.
  final double depth;

  /// Opacity multiplier; never changes the surface or its printed boundary.
  final double strength;

  /// Blur multiplier, over [depth]'s.
  final double blur;

  /// The surface's form; null: the part's own.
  final NeumorphicForm? form;

  /// Shadows drawn as given in place of the relief's pair: round a raised surface, inside a pressed one.
  final List<BoxShadow>? shadows;

  /// How far a part rises for keyboard focus, a multiple of the look's own lift and its least throw; 0 none.
  final double focusLift;

  /// A copy replacing the supplied values.
  NeumorphicReliefDepth copyWith({
    double? depth,
    double? strength,
    double? blur,
    double? focusLift,
  }) => NeumorphicReliefDepth(
    depth: depth ?? this.depth,
    strength: strength ?? this.strength,
    blur: blur ?? this.blur,
    form: form,
    shadows: shadows,
    focusLift: focusLift ?? this.focusLift,
  );

  /// Blends the multipliers; the form and the shadows change at the middle.
  static NeumorphicReliefDepth lerp(
    NeumorphicReliefDepth a,
    NeumorphicReliefDepth b,
    double t,
  ) => a == b
      ? a
      : NeumorphicReliefDepth(
          depth: lerpDouble(a.depth, b.depth, t)!,
          strength: lerpDouble(a.strength, b.strength, t)!,
          blur: lerpDouble(a.blur, b.blur, t)!,
          form: t < .5 ? a.form : b.form,
          shadows: BoxShadow.lerpList(a.shadows, b.shadows, t),
          focusLift: lerpDouble(a.focusLift, b.focusLift, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is NeumorphicReliefDepth &&
      other.depth == depth &&
      other.strength == strength &&
      other.blur == blur &&
      other.form == form &&
      other.focusLift == focusLift &&
      listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(
    depth,
    strength,
    blur,
    form,
    shadows == null ? null : Object.hashAll(shadows!),
    focusLift,
  );
}

/// The relief a theme casts: its [NeumorphicThemeData.relief].
extension NeumorphicThemeRelief on NeumorphicThemeData {
  /// The theme's relief: [NeumorphicReliefStyle.distance] (the shape scheme's depth when null), intensity, blur and
  /// form of [NeumorphicThemeData.relief].
  NeumorphicReliefDepth get reliefDepth => NeumorphicReliefDepth(
    depth: relief.distance ?? shapeScheme.depth ?? 1,
    strength: relief.intensity ?? 1,
    blur: relief.blur ?? 1,
    form: relief.form,
    focusLift: relief.focusLift ?? 1,
  );
}

/// The relief a part draws under [theme] from its style layers [look]: the theme's relief with the layers' own over it
/// ([NeumorphicReliefStyle.slot]), its distance times the layers' `depth`, and the layers' `shadows` in place of the
/// relief's pair.
NeumorphicReliefDepth neumorphicElevation(
  NeumorphicThemeData theme,
  RawStyleOf look,
) {
  final relief = theme.relief.merge(look.relief);
  return NeumorphicReliefDepth(
    depth:
        (relief.distance ?? theme.shapeScheme.depth ?? 1) * (look.depth ?? 1),
    strength: relief.intensity ?? 1,
    blur: relief.blur ?? 1,
    form: relief.form,
    shadows: look.shadows,
    focusLift: relief.focusLift ?? 1,
  );
}
