import 'package:flutter/widgets.dart';

import 'glass.dart';
import 'programs.dart';
import 'squircle.dart';

/// The outline of a card on a page. All that lies along a card's edge follows it: the fill, the shadow, what clips the content, a pressed row
/// and the keyboard's ring.
///
/// Its corners ease into the sides, but in a web build without WebAssembly they are plain round ones of the same radius. That engine fills an
/// eased corner on the processor, again in every frame, and a page of cards scrolled at a quarter of the frames in Firefox.
class CardShape extends GlassShape {
  /// The outline of a card of [shape].
  const CardShape(this.shape) : super.capsule();

  /// The outline it draws.
  final GlassShape shape;

  @override
  double? get radius => shape.radius;

  @override
  double? get bottom => shape.bottom;

  @override
  BorderRadius cornersOn(Size size) => shape.cornersOn(size);

  /// The same outline as a border, with [corners].
  static OutlinedBorder border(BorderRadius corners) =>
      GlassPrograms.withoutWasm
      ? RoundedRectangleBorder(borderRadius: corners)
      : GlassRoundedSuperellipseBorder(borderRadius: corners);

  @override
  Path path(Rect rect) => GlassPrograms.withoutWasm
      ? (Path()..addRRect(cornersOn(rect.size).toRRect(rect)))
      : super.path(rect);

  @override
  bool operator ==(Object other) => other is CardShape && other.shape == shape;

  @override
  int get hashCode => shape.hashCode;
}
