/// Where an anchored surface goes: the room round its anchor, the side it
/// takes, where it lands once its size is known, and the bounds it keeps to
/// (the screen less its safe area, the on-screen keyboard, a design system's
/// own chrome and a margin). Shared by the anchored overlay, the context menu
/// and the tooltip. Inside ui_core; not exported.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../anchored_overlay.dart';

/// The rectangle in an overlay of [overlaySize] a surface keeps to: the
/// overlay less, on each side, the larger of the view's padding and its
/// insets (the on-screen keyboard), less [padding] (a design system's own
/// chrome, `RawPopoverPadding`), less [margin].
///
/// [view] is the overlay's own media query, not the anchor's: a page's
/// scaffold may have taken the keyboard's inset or the status bar's padding
/// out of what its body (and so the anchor) sees.
Rect rawOverlayBounds({
  required Size overlaySize,
  required MediaQueryData? view,
  required EdgeInsets padding,
  required double margin,
}) {
  final safe = view?.padding ?? EdgeInsets.zero;
  final insets = view?.viewInsets ?? EdgeInsets.zero;
  final left = math.max(safe.left, insets.left) + padding.left + margin;
  final top = math.max(safe.top, insets.top) + padding.top + margin;
  final right = math.max(safe.right, insets.right) + padding.right + margin;
  final bottom = math.max(safe.bottom, insets.bottom) + padding.bottom + margin;
  return Rect.fromLTRB(
    left,
    top,
    math.max(left, overlaySize.width - right),
    math.max(top, overlaySize.height - bottom),
  );
}

/// The side a surface takes: [placement]'s own, unless that side can't hold
/// what the surface needs and the opposite side has more room. It needs its
/// own [extent] along the side's axis (its height above or below), when
/// known, or [RawPopoverPlacement.preferredExtent], whichever is less: a
/// short list that fits under its field stays there, and a long one stays
/// while its side holds the preferred extent, shrinking to the room and
/// scrolling inside. A surface that does not shrink
/// ([RawPopoverFit.whole]: a calendar, a grid) needs its whole [extent]:
/// until it is measured, or while it fills its side's room (capped there,
/// it may be taller), it takes the roomier side. [bounds] is
/// [rawOverlayBounds].
RawPopoverSide rawResolveSide(
  Rect anchor,
  Rect bounds,
  RawPopoverPlacement placement,
  TextDirection textDirection, {
  double? extent,
}) {
  final side = placement.side;
  if (!placement.flip) return side;
  final gap = placement.gap;
  final room = rawOverlayRoom(anchor, bounds, side, gap, textDirection);
  final other = rawOverlayRoom(
    anchor,
    bounds,
    side.opposite,
    gap,
    textDirection,
  );
  final double needs;
  if (placement.fit == RawPopoverFit.whole) {
    // Unmeasured, or as tall as its side's room (a surface that caps itself
    // at [RawPopoverInfo.maxSize] reads no taller there): measured on the
    // roomier side first, where its whole extent shows.
    needs = extent == null || extent >= room - 0.5 ? double.infinity : extent;
  } else {
    needs = extent == null
        ? placement.preferredExtent
        : math.min(extent, placement.preferredExtent);
  }
  return room < needs && other > room ? side.opposite : side;
}

/// The bounds a surface keeps to: [clear] (the bounds less the parts a
/// toaster keeps clear along the top and the bottom, a tab bar or a page's
/// foot) when a side of [anchor] there holds what the surface needs, as
/// [rawResolveSide] reckons it; else [bounds], where it may cover them. A
/// surface that does not shrink needs its measured [extent]; unmeasured, it
/// keeps to [bounds] until it is.
Rect rawResolveBounds(
  Rect anchor,
  Rect bounds,
  Rect? clear,
  RawPopoverPlacement placement,
  TextDirection textDirection, {
  double? extent,
}) {
  if (clear == null || !placement.flip) return bounds;
  final double needs;
  if (placement.fit == RawPopoverFit.whole) {
    if (extent == null) return bounds;
    needs = extent;
  } else {
    needs = extent == null
        ? placement.preferredExtent
        : math.min(extent, placement.preferredExtent);
  }
  final gap = placement.gap;
  final side = placement.side;
  final room = rawOverlayRoom(anchor, clear, side, gap, textDirection);
  final other = rawOverlayRoom(
    anchor,
    clear,
    side.opposite,
    gap,
    textDirection,
  );
  return room >= needs || other >= needs ? clear : bounds;
}

/// The side whose room is the larger: where a surface is measured, as it
/// is laid out there when it flips.
RawPopoverSide rawRoomierSide(
  Rect anchor,
  Rect bounds,
  RawPopoverSide side,
  double gap,
  TextDirection direction,
) {
  final room = rawOverlayRoom(anchor, bounds, side, gap, direction);
  final other = rawOverlayRoom(anchor, bounds, side.opposite, gap, direction);
  return other > room ? side.opposite : side;
}

/// The room on [side] of [anchor] inside [bounds], along the side's axis.
double rawOverlayRoom(
  Rect anchor,
  Rect bounds,
  RawPopoverSide side,
  double gap,
  TextDirection direction,
) {
  final left = direction == TextDirection.ltr;
  return switch (side) {
    RawPopoverSide.below => bounds.bottom - anchor.bottom - gap,
    RawPopoverSide.above => anchor.top - bounds.top - gap,
    RawPopoverSide.start =>
      left
          ? anchor.left - bounds.left - gap
          : bounds.right - anchor.right - gap,
    RawPopoverSide.end =>
      left
          ? bounds.right - anchor.right - gap
          : anchor.left - bounds.left - gap,
  }.clamp(0.0, double.infinity);
}

/// The most room a surface on [side] of [anchor] has: the room on that side
/// along its axis, the bounds across it.
Size rawOverlayMaxSize(
  Rect anchor,
  Rect bounds,
  RawPopoverSide side,
  double gap,
  TextDirection direction,
) {
  final room = rawOverlayRoom(anchor, bounds, side, gap, direction);
  return side.isVertical ? Size(bounds.width, room) : Size(room, bounds.height);
}

/// Where a surface of [size] goes on [side] of [anchor], lined up by
/// [align] and shifted to stay inside [bounds].
///
/// A vertical menu that would cross the screen edge aligns its opposite
/// edge with the anchor when it fits there and [flipAlignment] allows it.
/// A context menu tries the other side of its pointer before shifting.
Offset rawPlaceOverlay({
  required Rect anchor,
  required Rect bounds,
  required Size size,
  required RawPopoverSide side,
  required RawPopoverAlign align,
  required double gap,
  required TextDirection textDirection,
  bool flipAlignment = true,
}) {
  final ltr = textDirection == TextDirection.ltr;
  final point = anchor.size == Size.zero;
  double x;
  double y;
  if (side.isVertical) {
    y = side == RawPopoverSide.below
        ? anchor.bottom + gap
        : anchor.top - gap - size.height;
    final startX = ltr ? anchor.left : anchor.right - size.width;
    final endX = ltr ? anchor.right - size.width : anchor.left;
    x = switch (align) {
      RawPopoverAlign.start => startX,
      RawPopoverAlign.center => anchor.center.dx - size.width / 2,
      RawPopoverAlign.end => endX,
    };
    if ((point || flipAlignment) && align != RawPopoverAlign.center) {
      final fits = x >= bounds.left && x + size.width <= bounds.right;
      final other = x == startX ? endX : startX;
      if (!fits && other >= bounds.left && other + size.width <= bounds.right) {
        x = other;
      }
    }
  } else {
    final onLeft = (side == RawPopoverSide.start) == ltr;
    x = onLeft ? anchor.left - gap - size.width : anchor.right + gap;
    y = switch (align) {
      RawPopoverAlign.start => anchor.top,
      RawPopoverAlign.center => anchor.center.dy - size.height / 2,
      RawPopoverAlign.end => anchor.bottom - size.height,
    };
    if (point && align != RawPopoverAlign.center) {
      final fits = y >= bounds.top && y + size.height <= bounds.bottom;
      final other = align == RawPopoverAlign.start
          ? anchor.bottom - size.height
          : anchor.top;
      if (!fits &&
          other >= bounds.top &&
          other + size.height <= bounds.bottom) {
        y = other;
      }
    }
  }
  // Shift to stay on screen; a surface larger than the bounds keeps its
  // start edge on screen.
  final maxX = bounds.right - size.width;
  final maxY = bounds.bottom - size.height;
  x = maxX < bounds.left
      ? (ltr ? bounds.left : maxX)
      : x.clamp(bounds.left, maxX);
  y = maxY < bounds.top ? bounds.top : y.clamp(bounds.top, maxY);
  return Offset(x, y);
}

/// Where a surface was placed, told to its listeners as it is laid out:
/// [RawPopoverInfo.surfaceRect]'s value.
class RawSurfaceRect extends ChangeNotifier implements ValueListenable<Rect?> {
  Rect? _value;

  @override
  Rect? get value => _value;

  /// Sets the rectangle, telling the listeners when it moved.
  set value(Rect? rect) {
    if (rect == _value) return;
    _value = rect;
    notifyListeners();
  }
}

/// A surface's place round its anchor, as a [CustomSingleChildLayout]'s
/// delegate: its constraints (the room on its side; a list from a field at
/// least the field's width and at most its cap) and its offset, told to
/// [placed] as it lands.
class RawOverlayLayout extends SingleChildLayoutDelegate {
  /// The layout of a surface on [side] of [anchor] within [bounds].
  RawOverlayLayout({
    required this.anchor,
    required this.bounds,
    required this.side,
    required this.placement,
    required this.textDirection,
    required this.maxSize,
    this.placed,
    this.placeAt,
    this.outer,
    this.clear,
  });

  /// The anchor's rectangle (a point for a surface opened at one).
  final Rect anchor;

  /// What the surface keeps to.
  final Rect bounds;

  /// The bounds without the parts kept clear ([rawResolveBounds]); null:
  /// [bounds].
  final Rect? outer;

  /// The bounds less the parts kept clear; null when there are none.
  final Rect? clear;

  /// The side it takes.
  final RawPopoverSide side;

  /// The placement asked for: the preferred side, alignment, gap and margin.
  final RawPopoverPlacement placement;

  /// The reading direction.
  final TextDirection textDirection;

  /// The most room it has.
  final Size maxSize;

  /// Told where the surface lands.
  final RawSurfaceRect? placed;

  /// Where the surface goes, from its size, in place of [rawPlaceOverlay]'s
  /// (a caller's `RawPopover.positionDelegate`); null: its own.
  final Offset Function(Size childSize)? placeAt;

  /// Whether it is a list from a field: as wide as the anchor at least.
  bool get matchesAnchor => placement.matchAnchorWidth && side.isVertical;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    if (!matchesAnchor) {
      return BoxConstraints(maxWidth: maxSize.width, maxHeight: maxSize.height);
    }
    // A list from a field: the field's width, wider only to its cap
    // (RawListWidth picks within), never past the room on screen.
    final least = anchor.width.clamp(0.0, maxSize.width);
    final most = math
        .max(anchor.width, placement.maxWidth)
        .clamp(least, maxSize.width);
    return BoxConstraints(
      minWidth: least,
      maxWidth: most,
      maxHeight: maxSize.height,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final at = placeAt;
    final offset = at != null
        ? at(childSize)
        : rawPlaceOverlay(
            flipAlignment:
                placement.flip &&
                placement.matchAnchorWidth &&
                placement.align == RawPopoverAlign.start,
            anchor: anchor,
            bounds: bounds,
            size: childSize,
            side: side,
            align: placement.align,
            gap: placement.gap,
            textDirection: textDirection,
          );
    placed?.value = offset & childSize;
    return offset;
  }

  @override
  bool shouldRelayout(RawOverlayLayout oldDelegate) =>
      anchor != oldDelegate.anchor ||
      bounds != oldDelegate.bounds ||
      outer != oldDelegate.outer ||
      clear != oldDelegate.clear ||
      side != oldDelegate.side ||
      placement != oldDelegate.placement ||
      textDirection != oldDelegate.textDirection ||
      maxSize != oldDelegate.maxSize ||
      placed != oldDelegate.placed ||
      placeAt != oldDelegate.placeAt;
}

/// Told a surface's own extent along its side's axis, as measured in the
/// larger of the rooms on its two sides and once any reveal in it has run,
/// and whether the layout's side is wrong for it ([rawResolveSide] with that
/// extent picks the other).
typedef RawExtentCallback = void Function(double extent, bool wrongSide);

/// Lays a surface out round its anchor by [layout], as a
/// [CustomSingleChildLayout] would, measuring it first: laid out in the
/// larger of the rooms on its two sides, its extent is what it needs, and
/// [onExtent] is told it. A reveal that grows its laid-out size (a
/// `SizeTransition`, an `Align` with a height or width factor, an
/// `AnimatedSize`) counts as run, so a surface growing as it opens needs its
/// whole extent from its first frame. A surface on the wrong side for that
/// extent is not painted or hit until it is built again with it.
class RawOverlayPlace extends SingleChildRenderObjectWidget {
  /// Places [child] by [layout].
  const RawOverlayPlace({
    super.key,
    required this.layout,
    this.onExtent,
    super.child,
  });

  /// Where the surface goes.
  final RawOverlayLayout layout;

  /// Told the surface's extent at each layout.
  final RawExtentCallback? onExtent;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOverlayPlace(layout, onExtent);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderOverlayPlace)
      ..placement = layout
      ..onExtent = onExtent;
  }
}

class _RenderOverlayPlace extends RenderShiftedBox {
  _RenderOverlayPlace(this._layout, this.onExtent) : super(null);

  RawOverlayLayout _layout;
  set placement(RawOverlayLayout value) {
    if (identical(value, _layout)) return;
    final relayout = value.shouldRelayout(_layout);
    _layout = value;
    if (relayout) markNeedsLayout();
  }

  RawExtentCallback? onExtent;

  // Laid out on the wrong side for its extent: built again next frame.
  bool _wrongSide = false;

  static double _extentOf(Size size, RawPopoverSide side) =>
      side.isVertical ? size.height : size.width;

  // The surface's extent once its reveal has run: as laid out, and what a
  // reveal in it holds back. A SizeTransition, an Align with a factor or an
  // AnimatedSize lays its child out whole and takes a part of it; read down
  // the surface's single-child boxes, each part held back counts, up to the
  // least room the boxes over it allow. A surface growing as it opens takes
  // the side of its whole extent from its first frame and keeps it through
  // the reveal and back. A part that grows among others (a section of a
  // Column) counts as it is laid out.
  //
  // It reads sizes below the surface's own, in a layout callback, where
  // Flutter lets a box read them. A reveal's step changes the size of each
  // box over it that sizes itself to its child, which lays this box out
  // again; a box of fixed size over it bounds the room, so its steps can't
  // change what the surface needs.
  double _wholeExtentOf(RenderBox surface, RawPopoverSide side) {
    final vertical = side.isVertical;
    double extentOf(RenderBox box) => _extentOf(box.size, side);
    var laid = 0.0;
    var held = 0.0;
    var cap = double.infinity;
    invokeLayoutCallback<BoxConstraints>((_) {
      laid = extentOf(surface);
      var room = double.infinity;
      RenderBox box = surface;
      while (box is RenderObjectWithChildMixin<RenderBox>) {
        final child = (box as RenderObjectWithChildMixin<RenderBox>).child;
        if (child == null || !child.hasSize) break;
        final constraints = box.constraints;
        room = math.min(
          room,
          vertical ? constraints.maxHeight : constraints.maxWidth,
        );
        final factor = switch (box) {
          RenderPositionedBox(:final heightFactor, :final widthFactor) =>
            vertical ? heightFactor : widthFactor,
          _ => null,
        };
        final reveals =
            (factor != null && factor < 1) || box is RenderAnimatedSize;
        final hidden = extentOf(child) - extentOf(box);
        if (reveals && hidden > 0) {
          held += hidden;
          cap = room;
        }
        box = child;
      }
    });
    return held == 0 ? laid : math.max(laid, math.min(cap, laid + held));
  }

  @override
  void performLayout() {
    size = constraints.biggest;
    final child = this.child;
    if (child == null) return;
    final layout = _layout;
    final placement = layout.placement;
    double? extent;
    final outer = layout.outer ?? layout.bounds;
    if (placement.flip) {
      final roomier = rawRoomierSide(
        layout.anchor,
        outer,
        layout.side,
        placement.gap,
        layout.textDirection,
      );
      // Measured in the larger room, past the parts kept clear.
      if (roomier != layout.side || outer != layout.bounds) {
        final measure = RawOverlayLayout(
          anchor: layout.anchor,
          bounds: outer,
          side: roomier,
          placement: placement,
          textDirection: layout.textDirection,
          maxSize: rawOverlayMaxSize(
            layout.anchor,
            outer,
            roomier,
            placement.gap,
            layout.textDirection,
          ),
        );
        child.layout(
          measure.getConstraintsForChild(constraints),
          parentUsesSize: true,
        );
        extent = _wholeExtentOf(child, roomier);
      }
    }
    child.layout(
      layout.getConstraintsForChild(constraints),
      parentUsesSize: true,
    );
    if (placement.flip) {
      // On the larger side, the layout itself measured it.
      extent ??= _wholeExtentOf(child, layout.side);
      final bounds = rawResolveBounds(
        layout.anchor,
        outer,
        layout.clear,
        placement,
        layout.textDirection,
        extent: extent,
      );
      final side = rawResolveSide(
        layout.anchor,
        bounds,
        placement,
        layout.textDirection,
        extent: extent,
      );
      _wrongSide = side != layout.side || bounds != layout.bounds;
      onExtent?.call(extent, _wrongSide);
    } else {
      _wrongSide = false;
    }
    (child.parentData! as BoxParentData).offset = layout.getPositionForChild(
      size,
      child.size,
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.biggest;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_wrongSide) super.paint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      !_wrongSide && super.hitTestChildren(result, position: position);
}

/// Its child as wide as the child's widest line (its intrinsic width) within
/// the width it is given: a list from a field, the field's width at least
/// and its cap at most, from its first frame. A child that can't say its
/// width ahead (a viewport: a lazy `ListView`, a `CustomScrollView`; a
/// `LayoutBuilder`) takes the least.
class RawListWidth extends SingleChildRenderObjectWidget {
  /// Sizes [child] to its widest line.
  const RawListWidth({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderListWidth();
}

class _RenderListWidth extends RenderProxyBox {
  // The width within [constraints] for [child]: its widest line, else the
  // least.
  static double _widthFor(RenderBox child, BoxConstraints constraints) {
    if (constraints.hasTightWidth) return constraints.minWidth;
    double? natural;
    if (_saysItsWidth(child)) {
      try {
        natural = child.getMaxIntrinsicWidth(constraints.maxHeight);
      } on Object {
        natural = null;
      }
    }
    return constraints.constrainWidth(
      natural == null || !natural.isFinite ? constraints.minWidth : natural,
    );
  }

  // Whether nothing under [node] is a viewport, which answers its intrinsic
  // width with 0 (and asserts in a debug build) rather than its items'.
  static bool _saysItsWidth(RenderObject node) {
    var says = true;
    void visit(RenderObject child) {
      if (!says) return;
      if (child is RenderViewportBase) {
        says = false;
        return;
      }
      child.visitChildren(visit);
    }

    node.visitChildren(visit);
    return says && node is! RenderViewportBase;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    final width = _widthFor(child, constraints);
    child.layout(constraints.tighten(width: width), parentUsesSize: true);
    size = constraints.constrain(child.size);
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final width = _widthFor(child, constraints);
    return constraints.constrain(
      child.getDryLayout(constraints.tighten(width: width)),
    );
  }
}
