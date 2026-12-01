// Where a part reads its style: its own `style:` over its part theme, resolved for its states. Every colour is drawn
// as given: Comic's own inks are flat and opaque, an app's may be anything.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Resolves [layers] (the part's `style:` first, then its part theme) for [states].
RawStyleOf comicStyleOf(List<RawStyle?> layers, Set<WidgetState> states) =>
    RawStyleOf(layers, states);

/// [base] with [look]'s text style over it and its foreground as the colour, where it gives them.
TextStyle comicWordsStyle(TextStyle base, RawStyleOf look) =>
    base.merge(look.textStyle).copyWith(color: look.foreground);

/// The box a part's face takes: at least [least] (the style's `minimumSize` where it gives one, else the part's own),
/// at most the style's `maximumSize`, and its `fixedSize` on each finite side, within those.
BoxConstraints comicSizeBox(RawStyleOf look, Size least) {
  final most = look.maximumSize ?? Size.infinite;
  final fixed = look.fixedSize;
  var minWidth = least.width, minHeight = least.height;
  var maxWidth = math.max(minWidth, most.width);
  var maxHeight = math.max(minHeight, most.height);
  if (fixed != null && fixed.width.isFinite) {
    minWidth = maxWidth = fixed.width.clamp(minWidth, maxWidth);
  }
  if (fixed != null && fixed.height.isFinite) {
    minHeight = maxHeight = fixed.height.clamp(minHeight, maxHeight);
  }
  return BoxConstraints(
    minWidth: minWidth,
    minHeight: minHeight,
    maxWidth: maxWidth,
    maxHeight: maxHeight,
  );
}

/// [side] when it is a finite length (a style's `fixedSize` side), else null.
double? comicFixedSide(double? side) =>
    side != null && side.isFinite ? side : null;

/// [shape] with [look]'s rim on it, where it gives one.
OutlinedBorder comicShapeWith(OutlinedBorder shape, RawStyleOf look) {
  final side = look.side;
  final edge = look.edge;
  if (side != null) return shape.copyWith(side: side);
  if (edge != null) {
    return shape.copyWith(side: shape.side.copyWith(color: edge));
  }
  return shape;
}
