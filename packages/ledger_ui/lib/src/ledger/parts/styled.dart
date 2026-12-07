import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'face.dart';
import '../theme.dart';
import 'corners.dart';

/// A part's style layers over the surface Ledger would draw: what each part
/// reads of a `LedgerStyle`. Plumbing of the controls; pages never use it.
extension LedgerStyled on RawStyleOf {
  /// Whether no layer is set: the surface stays the book's.
  bool get isBare => layers.every((l) => l == null);

  // The states that speak for themselves: their rim keeps its own colour
  // under a plain side or edge an app gives.
  static const Set<WidgetState> _speaking = {
    WidgetState.error,
    WidgetState.disabled,
  };

  // Whether this is an error or disabled state and [slot] reads here as it
  // does at rest: a plain value the app gave for every state, as Material's
  // InputDecorator takes a plain border with no error border of its own.
  bool _plainIn(Object? Function(RawStyleOf s) slot) =>
      states.any(_speaking.contains) &&
      slot(RawStyleOf(layers, states.difference(_speaking))) == slot(this);

  /// [side] for a part whose border is [own] in its present state: in an error
  /// or disabled state a plain side (one the style gives at rest too) keeps
  /// its width and style in [own], the state's colour; a side the style
  /// gives for that state wins whole. Null where the style gives no side.
  BorderSide? sideOver(Color own) {
    final given = side;
    if (given == null) return null;
    return _plainIn((s) => s.side) ? given.copyWith(color: own) : given;
  }

  /// [sideColor] over [own], a border's colour in the present state: in an error or
  /// disabled state a plain edge (one the style gives at rest too) leaves
  /// [own]; an edge the style gives for that state wins.
  Color edgeOver(Color own) {
    final given = sideColor;
    if (given == null || _plainIn((s) => s.sideColor)) return own;
    return given;
  }

  /// [face] with this style's paper, text colour, rule, corners, shadows and overlay
  /// over it. A [nested] surface (one standing inside another) keeps the
  /// background's corners, concentric with its outer's ([ledgerNested]); its
  /// shape's rule still draws.
  LedgerSurfaceStyle dress(LedgerSurfaceStyle face, {bool nested = false}) {
    if (isBare) return face;
    final g = face.decoration;
    final corners = shape;
    final given = borderRadius;
    final shapeSide = corners == null || corners.side == BorderSide.none
        ? null
        : corners.side;
    final width = g.border is Border ? (g.border! as Border).top.width : 1.0;
    // The face's own rim in its present state: an error's or a disabled
    // part's colour outlasts a plain side or edge ([sideOver], [edgeOver]).
    final own = g.border is Border ? (g.border! as Border).top.color : null;
    final rule = own != null && side != null
        ? sideOver(own)
        : side ?? shapeSide;
    final ink = own != null && sideColor != null ? edgeOver(own) : sideColor;
    final BoxBorder? border = rule != null
        ? Border.fromBorderSide(rule)
        : ink != null
        ? Border.all(color: ink, width: width)
        : g.border;
    final paper = backgroundColor ?? g.color;
    final wash = overlayColor?.resolve(states);
    final circle = !nested && corners is CircleBorder;
    final radius = nested
        ? null
        : corners == null
        ? given
        : ledgerCorners(corners);
    return LedgerSurfaceStyle(
      foregroundColor: foregroundColor ?? face.foregroundColor,
      quiet: face.quiet,
      rule: face.rule == null ? null : (foregroundColor ?? face.rule),
      decoration: BoxDecoration(
        color: wash == null
            ? paper
            : Color.alphaBlend(wash, paper ?? const Color(0x00000000)),
        image: g.image,
        border: border,
        borderRadius: circle
            ? null
            : radius ??
                  (nested || (corners == null && given == null)
                      ? g.borderRadius
                      : null),
        boxShadow: lift(g.boxShadow),
        gradient: g.gradient,
        backgroundBlendMode: g.backgroundBlendMode,
        shape: circle
            ? BoxShape.circle
            : radius != null
            ? BoxShape.rectangle
            : g.shape,
      ),
    );
  }

  /// [paper] with this style's fill, rule, corners and overlay over it: a
  /// surface's background, with no text colour of its own.
  BoxDecoration paper(BoxDecoration paper) => isBare
      ? paper
      : dress(
          LedgerSurfaceStyle(
            foregroundColor: const Color(0x00000000),
            decoration: paper,
          ),
        ).decoration;

  /// [own] under this style's sizes: [fixedSize] pins an axis, else
  /// [minimumSize] raises the least and [maximumSize] lowers the most. An
  /// infinite side leaves its axis as it was.
  BoxConstraints sized(BoxConstraints own) {
    final fixed = fixedSize, least = minimumSize, most = maximumSize;
    if (fixed == null && least == null && most == null) return own;
    double lo(double own, double? fix, double? min) =>
        fix != null && fix.isFinite ? fix : math.max(own, min ?? 0);
    double hi(double own, double? fix, double? max, double lo) =>
        fix != null && fix.isFinite
        ? fix
        : math.max(lo, max != null && max.isFinite ? math.min(own, max) : own);
    final minW = lo(own.minWidth, fixed?.width, least?.width);
    final minH = lo(own.minHeight, fixed?.height, least?.height);
    return BoxConstraints(
      minWidth: minW,
      maxWidth: hi(own.maxWidth, fixed?.width, most?.width, minW),
      minHeight: minH,
      maxHeight: hi(own.maxHeight, fixed?.height, most?.height, minH),
    );
  }

  /// The shadows a surface casts: this style's [shadows], else [own] at its
  /// [depth] (0 flat, 1 as drawn, 2 twice as deep).
  List<BoxShadow>? lift(List<BoxShadow>? own) {
    final given = shadows;
    if (given != null) return given;
    final k = depth;
    if (k == null || own == null || k == 1) return own;
    if (k <= 0) return const [];
    return [
      for (final s in own)
        BoxShadow(
          color: s.color.withValues(alpha: math.min(1, s.color.a * k)),
          offset: s.offset * k,
          blurRadius: s.blurRadius * k,
          spreadRadius: s.spreadRadius * k,
          blurStyle: s.blurStyle,
        ),
    ];
  }

  /// [child] held to this style's sizes ([sized]), or [child] as it is when
  /// the style gives none: a part whose own box takes its parts' sizes.
  Widget bounded(Widget child) {
    if (fixedSize == null && minimumSize == null && maximumSize == null) {
      return child;
    }
    return ConstrainedBox(
      constraints: sized(const BoxConstraints()),
      child: child,
    );
  }

  /// The same as [textStyleOver].
  @Deprecated('Use textStyleOver. This was deprecated in ledger_ui 4.1.0.')
  TextStyle wordsOver(TextStyle base) => textStyleOver(base);

  /// [base] with this style's text merged over it, in its `foreground`
  /// when it gives one: text that keep their own text colour otherwise.
  TextStyle textStyleOver(TextStyle base) {
    final over = textStyle;
    final ink = foregroundColor;
    final merged = over == null ? base : base.merge(over);
    return ink == null ? merged : merged.copyWith(color: ink);
  }

  /// [base] with this style's text style merged over it, in [color].
  TextStyle textStyleIn(TextStyle base, Color color) {
    final over = textStyle;
    return (over == null ? base : base.merge(over)).copyWith(color: color);
  }

  /// The same as [textStyleIn].
  @Deprecated('Use textStyleIn. This was deprecated in ledger_ui 4.1.0.')
  TextStyle words(TextStyle base, Color ink) => textStyleIn(base, ink);

  /// The same as [themeOver].
  @Deprecated('Use themeOver. This was deprecated in ledger_ui 4.1.0.')
  LedgerThemeData inked(LedgerThemeData t) => themeOver(t);

  /// [t] with this style's colours, for a part that draws in the theme's
  /// colours (a chart): [foregroundColor] its text colour, [sideColor] its rules, [backgroundColor] its
  /// paper and [textStyle] over its labels' type. With none of them given it
  /// is [t] itself.
  LedgerThemeData themeOver(LedgerThemeData t) {
    final ink = foregroundColor,
        rule = sideColor,
        paper = backgroundColor,
        words = textStyle;
    if (ink == null && rule == null && paper == null && words == null) {
      return t;
    }
    return t.copyWith(
      textPrimary: ink,
      hairline: rule,
      background: paper,
      meta: words == null ? null : t.meta.merge(words),
    );
  }

  /// [child] in this style's frame: its [padding], its sizes, a surface where a
  /// fill, side, shape or shadows are given, and [iconSize] over its glyphs.
  /// With none given it is [child] itself.
  Widget framed(LedgerThemeData t, TextDirection direction, Widget child) {
    var out = child;
    if (iconSize case final size?) {
      out = IconTheme.merge(
        data: IconThemeData(size: size),
        child: out,
      );
    }
    if (padding(direction) case final room?) {
      out = Padding(padding: room, child: out);
    }
    final cornered = ledgerGivesCorners(this);
    final edgeLine = side;
    if (backgroundColor != null ||
        edgeLine != null ||
        shadows != null ||
        cornered) {
      out = DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: cornered ? ledgerRadius(t, this, RawCorner.none) : null,
          border: edgeLine == null ? null : Border.fromBorderSide(edgeLine),
          boxShadow: lift(null),
        ),
        child: out,
      );
    }
    return bounded(out);
  }
}

/// [style] over [theme]: a part's own style, then the theme of what it is,
/// handed on to the part it is built on (a receipt's slip).
RawStyle? ledgerLayered(RawStyle? style, RawStyle? theme) =>
    style == null ? theme : style.merge(theme);

/// The corners of [shape] as a box's radius: a rounded rectangle's own, a
/// stadium's (every corner round), none for another outline.
BorderRadiusGeometry? ledgerCorners(OutlinedBorder shape) => switch (shape) {
  RoundedRectangleBorder(:final borderRadius) => borderRadius,
  ContinuousRectangleBorder(:final borderRadius) => borderRadius,
  StadiumBorder() => const BorderRadius.all(Radius.circular(_round)),
  _ => null,
};

// Larger than any face's half height: a stadium's corners.
const double _round = 999;
