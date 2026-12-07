/// Sketch's drawn shadow: a raised part's outline laid again under it, a
/// little toward the inline end and down, filled or hatched.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'hatch.dart';

/// The shadow a raised part (a card, a dialog, a sheet, a menu's panel, a
/// toast) casts on the page: its own hand-drawn outline again, [offset]
/// toward the inline end and down (mirrored right to left, the light
/// standing at the top start), filled solid in [color] or hatched with
/// [hatch]. A null [color] takes the part's line. Null on
/// [SketchThemeData.shadow] (the default): paper lies flat.
///
/// ```dart
/// SketchThemeData.light().copyWith(shadow: const SketchShadow(offset: Offset(5, 5), hatch: SketchHatch.dense))
/// ```
///
/// {@category Theme}
@immutable
class SketchShadow with Diagnosticable {
  /// A drawn shadow.
  const SketchShadow({
    this.offset = const Offset(4, 4),
    this.hatch,
    this.color,
  });

  /// How far the shadow falls: [Offset.dx] toward the inline end, [Offset.dy]
  /// down.
  final Offset offset;

  /// The hatching that fills it; null fills it solid.
  final SketchHatch? hatch;

  /// Its colour; null takes the part's line.
  final Color? color;

  /// This shadow with the given values replaced.
  SketchShadow copyWith({Offset? offset, SketchHatch? hatch, Color? color}) =>
      SketchShadow(
        offset: offset ?? this.offset,
        hatch: hatch ?? this.hatch,
        color: color ?? this.color,
      );

  /// Between [a] and [b] at [t]; a missing one grows from no offset.
  static SketchShadow? lerp(SketchShadow? a, SketchShadow? b, double t) {
    if (identical(a, b) || t <= 0) return a;
    if (t >= 1) return b;
    if (a == null && b == null) return null;
    final from = a ?? b!.copyWith(offset: Offset.zero);
    final to = b ?? a!.copyWith(offset: Offset.zero);
    final h = from.hatch == null || to.hatch == null
        ? (t < 0.5 ? from.hatch : to.hatch)
        : SketchHatch.lerp(from.hatch!, to.hatch!, t);
    return SketchShadow(
      offset: Offset.lerp(from.offset, to.offset, t)!,
      hatch: h,
      color: from.color == null || to.color == null
          ? (t < 0.5 ? from.color : to.color)
          : Color.lerp(from.color, to.color, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SketchShadow &&
      other.offset == offset &&
      other.hatch == hatch &&
      other.color == color;

  @override
  int get hashCode => Object.hash(offset, hatch, color);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Offset>('offset', offset))
      ..add(
        DiagnosticsProperty<SketchHatch>('hatch', hatch, defaultValue: null),
      )
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}
