// Where a part reads its style: its own `style:` over its part theme, resolved for its states. Every colour is drawn
// as given: Comic's own inks are flat and opaque, an app's may be anything. Every slot that applies to what a part
// draws resolves as Material's do: the part's `style:`, then its theme style, then Comic's own; with none given each
// helper hands back the part as Comic draws it.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Resolves [layers] (the part's `style:` first, then its part theme) for [states].
RawStyleOf comicStyleOf(List<RawStyle?> layers, Set<WidgetState> states) =>
    RawStyleOf(layers, states);

/// The same as [comicTextStyle].
@Deprecated('Use comicTextStyle. This was deprecated in comic_ui 4.1.0.')
TextStyle comicWordsStyle(TextStyle base, RawStyleOf look) =>
    comicTextStyle(base, look);

/// [base] with [look]'s text style over it and its foreground as the colour, where it gives them.
TextStyle comicTextStyle(TextStyle base, RawStyleOf look) =>
    base.merge(look.textStyle).copyWith(color: look.foregroundColor);

/// The box a part's surface takes: at least [least] (the style's `minimumSize` where it gives one, else the part's own),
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

/// [shape] with [look]'s border on it, where it gives one.
OutlinedBorder comicShapeWith(OutlinedBorder shape, RawStyleOf look) {
  final side = look.side;
  final edge = look.sideColor;
  if (side != null) return shape.copyWith(side: side);
  if (edge != null) {
    return shape.copyWith(side: shape.side.copyWith(color: edge));
  }
  return shape;
}

/// Whether [look] asks for a size: a `fixedSize`, a `minimumSize` or a `maximumSize`.
bool comicAsksSize(RawStyleOf look) =>
    look.fixedSize != null ||
    look.minimumSize != null ||
    look.maximumSize != null;

/// [child] in the box [look]'s size properties ask ([comicSizeBox] from its `minimumSize`); [child] as it is when none is
/// given.
Widget comicSized(RawStyleOf look, Widget child) => comicAsksSize(look)
    ? ConstrainedBox(
        constraints: comicSizeBox(look, look.minimumSize ?? Size.zero),
        child: child,
      )
    : child;

/// [child] at the width [look]'s size properties ask (the widths of its `fixedSize`, `minimumSize` and `maximumSize`), its
/// height its own: for a part whose height is its text and its track (a slider). [child] as it is when none is given.
Widget comicWidthSized(RawStyleOf look, Widget child) {
  if (!comicAsksSize(look)) return child;
  final widths = comicWidthsOf(look);
  return ConstrainedBox(
    constraints: BoxConstraints(minWidth: widths.min, maxWidth: widths.max),
    child: child,
  );
}

/// A body's size: [own] (Comic's) unless [look] asks for one, then its `fixedSize` within its `minimumSize` and
/// `maximumSize`.
Size comicSizeOf(RawStyleOf look, Size own) => comicAsksSize(look)
    ? comicSizeBox(
        look,
        look.minimumSize ?? (look.fixedSize == null ? own : Size.zero),
      ).constrain(look.fixedSize ?? own)
    : own;

/// Whether [look] gives an outline: a `shape`, a `borderRadius` or `corners`.
bool comicGivesOutline(RawStyleOf look) =>
    look.shape != null || look.borderRadius != null || look.corners != null;

/// [child] with [look]'s `textStyle` over its text; [child] as it is when none is given.
Widget comicTextStyled(RawStyleOf look, Widget child) =>
    switch (look.textStyle) {
      final style? => DefaultTextStyle.merge(style: style, child: child),
      null => child,
    };

/// [child] with [look]'s `iconSize` over its glyphs; [child] as it is when none is given.
Widget comicIconSized(RawStyleOf look, Widget child) => switch (look.iconSize) {
  final size? => IconTheme.merge(
    data: IconThemeData(size: size),
    child: child,
  ),
  null => child,
};

/// [child] in [look]'s `padding` when it gives one; [child] as it is otherwise.
Widget comicPadded(BuildContext context, RawStyleOf look, Widget child) =>
    switch (look.padding(Directionality.of(context))) {
      final room? => Padding(padding: room, child: child),
      null => child,
    };

/// One side of a part's box: [look]'s finite `fixedSize` side, else its `minimumSize` side, else [own] (Comic's); at
/// most its `maximumSize` side.
double comicSideOf(RawStyleOf look, double own, {required bool vertical}) {
  double? side(Size? size) =>
      size == null ? null : (vertical ? size.height : size.width);
  final asked =
      comicFixedSide(side(look.fixedSize)) ?? side(look.minimumSize) ?? own;
  final most = side(look.maximumSize);
  return most != null && most.isFinite ? math.min(asked, most) : asked;
}

/// The widths [look] asks of a part's box: its finite `fixedSize` width, else its `minimumSize` width (or [least])
/// up to its `maximumSize` width.
({double min, double max}) comicWidthsOf(RawStyleOf look, {double least = 0}) {
  final fixed = comicFixedSide(look.fixedSize?.width);
  final lo = fixed ?? look.minimumSize?.width ?? least;
  final hi = fixed ?? look.maximumSize?.width ?? double.infinity;
  return (min: lo, max: math.max(lo, hi));
}

/// An app border with its disabled fade or explicit state colour already resolved.
class ComicAnsweredSide extends BorderSide {
  /// Keeps the stroke geometry from [side], in [color].
  ComicAnsweredSide(BorderSide side, Color color)
    : super(
        color: color,
        width: side.width,
        style: side.style,
        strokeAlign: side.strokeAlign,
      );
}

/// Hands a row's resolved press styling to its mark while retaining the state's side and edge resolvers.
RawStyle comicMarkStyle(RawStyleOf look) => look.freeze().copyWith(
  side: WidgetStateProperty.resolveWith((states) => look.at(states).side),
  sideColor: WidgetStateProperty.resolveWith(
    (states) => look.at(states).sideColor,
  ),
);
