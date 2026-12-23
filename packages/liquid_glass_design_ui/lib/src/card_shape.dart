import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'glass.dart';
import 'programs.dart';

/// The outline of a card on a page. All that lies along a card's edge follows it: the fill, the shadow, what clips the content, a pressed row
/// and the keyboard's ring.
///
/// Its corners ease into the sides, but in a web build without WebAssembly they are plain round ones of the same radius. That engine fills an
/// eased corner on the processor, again in every frame, and a page of cards scrolled at a quarter of the frames in Firefox.
class CardShape extends GlassShape {
  /// The outline of a card of [shape].
  CardShape(GlassShape shape)
    : super.rounded(shape.radius ?? double.infinity, bottom: shape.bottom);

  /// The same outline as a border, with [corners].
  static OutlinedBorder border(BorderRadius corners) =>
      GlassPrograms.withoutWasm
      ? RoundedRectangleBorder(borderRadius: corners)
      : RoundedSuperellipseBorder(borderRadius: corners);

  @override
  Path path(Rect rect) {
    if (!GlassPrograms.withoutWasm) return super.path(rect);
    final r = Radius.circular(resolve(rect.size)),
        b = Radius.circular(math.min(bottom ?? r.x, rect.shortestSide / 2));
    return Path()..addRRect(
      RRect.fromRectAndCorners(
        rect,
        topLeft: r,
        topRight: r,
        bottomLeft: b,
        bottomRight: b,
      ),
    );
  }
}
