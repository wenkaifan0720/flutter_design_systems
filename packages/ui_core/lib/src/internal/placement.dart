/// Works out where a popover, a context menu or a tooltip goes. Inside ui_core;
/// not exported.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../anchored_overlay.dart';

/// The area a surface can use in an overlay of [overlaySize]: without the safe
/// area, the on-screen keyboard, [padding] and [margin], and inside [half] on a
/// screen that folds (`screenHalfOf`).
///
/// [view] must be the media query of the overlay, not of the anchor.
Rect rawOverlayBounds({
  required Size overlaySize,
  required MediaQueryData? view,
  required EdgeInsets padding,
  required double margin,
  Rect? half,
}) {
  final safe = view?.padding ?? EdgeInsets.zero;
  final insets = view?.viewInsets ?? EdgeInsets.zero;
  final left = math.max(safe.left, insets.left) + padding.left + margin;
  final top = math.max(safe.top, insets.top) + padding.top + margin;
  final right = math.max(safe.right, insets.right) + padding.right + margin;
  final bottom = math.max(safe.bottom, insets.bottom) + padding.bottom + margin;
  final bounds = Rect.fromLTRB(
    left,
    top,
    math.max(left, overlaySize.width - right),
    math.max(top, overlaySize.height - bottom),
  );
  final inHalf = half?.deflate(margin).intersect(bounds);
  // The on-screen keyboard can fill a half.
  return inHalf == null || inHalf.isEmpty ? bounds : inHalf;
}

/// The side for a surface: the one [placement] asks for, or the opposite side
/// if the surface doesn't fit and there is more space.
///
/// [extent] is the size of the surface if it is known.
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

/// The area for a surface: [clear], which leaves out the app's navigation bars,
/// if the surface fits there; otherwise [bounds].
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

/// The side of [anchor] with more space: [side] or its opposite.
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

/// The space on [side] of [anchor] in [bounds].
double rawOverlayRoom(
  Rect anchor,
  Rect bounds,
  RawPopoverSide side,
  double gap,
  TextDirection direction,
) {
  final startIsLeft = direction == TextDirection.ltr;
  final room = switch (side) {
    RawPopoverSide.below => bounds.bottom - anchor.bottom - gap,
    RawPopoverSide.above => anchor.top - bounds.top - gap,
    RawPopoverSide.start when startIsLeft => anchor.left - bounds.left - gap,
    RawPopoverSide.end when !startIsLeft => anchor.left - bounds.left - gap,
    _ => bounds.right - anchor.right - gap,
  };
  return room.clamp(0.0, side.isVertical ? bounds.height : bounds.width);
}

/// Whether a surface can cover its anchor, because it can't scroll and doesn't
/// fit on either side.
bool rawCoversAnchor(
  Rect anchor,
  Rect bounds,
  RawPopoverPlacement placement,
  TextDirection textDirection, {
  double? extent,
}) {
  final RawPopoverPlacement(:side, :gap) = placement;
  if (extent == null ||
      !placement.flip ||
      placement.fit != RawPopoverFit.whole ||
      !side.isVertical) {
    return false;
  }
  final room = math.max(
    rawOverlayRoom(anchor, bounds, side, gap, textDirection),
    rawOverlayRoom(anchor, bounds, side.opposite, gap, textDirection),
  );
  return extent >= room - 0.5 && bounds.height > room;
}

/// The largest size of a surface on [side] of [anchor].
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

/// The place for a surface of [size] on [side] of [anchor], moved so that it
/// stays in [bounds].
///
/// If it would cross the edge at one end of the anchor, it can use the other
/// end: always for an anchor without a size, and otherwise if [flipAlignment]
/// is true.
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

/// The place of a surface, for [RawPopoverInfo.surfaceRect].
class RawSurfaceRect extends ChangeNotifier implements ValueListenable<Rect?> {
  Rect? _value;

  @override
  Rect? get value => _value;

  /// Sets the place, and tells the listeners if it changed.
  set value(Rect? rect) {
    if (rect == _value) return;
    _value = rect;
    notifyListeners();
  }
}

/// Lays out a surface beside its anchor.
class RawOverlayLayout extends SingleChildLayoutDelegate {
  /// A layout for a surface on [side] of [anchor] in [bounds].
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
    this.mayCover = false,
    this.covers = false,
  });

  /// The rectangle of the anchor.
  final Rect anchor;

  /// The area for the surface.
  final Rect bounds;

  /// The area with the app's navigation bars; null if it is [bounds].
  final Rect? outer;

  /// The area without the app's navigation bars; null if there are none.
  final Rect? clear;

  /// Whether the surface can cover its anchor.
  final bool mayCover;

  /// Whether the surface has the full height, because it covers its anchor.
  final bool covers;

  /// The side the surface is on.
  final RawPopoverSide side;

  /// The placement that was asked for.
  final RawPopoverPlacement placement;

  /// The reading direction.
  final TextDirection textDirection;

  /// The largest size of the surface.
  final Size maxSize;

  /// Gets the place of the surface.
  final RawSurfaceRect? placed;

  /// Returns the place for a size, if the app gives it itself; null uses
  /// [rawPlaceOverlay].
  final Offset Function(Size childSize)? placeAt;

  /// Whether the surface is at least as wide as its anchor.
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
      mayCover != oldDelegate.mayCover ||
      covers != oldDelegate.covers ||
      placed != oldDelegate.placed ||
      placeAt != oldDelegate.placeAt;
}

/// Called with the height or width of a surface, and whether the layout is
/// wrong for it.
typedef RawExtentCallback = void Function(double extent, bool isWrong);

/// Lays out a surface with [layout], measures it and calls [onExtent].
///
/// An opening animation that changes the size counts as finished. A surface on
/// the wrong side isn't painted until it is built again.
class RawOverlayPlace extends SingleChildRenderObjectWidget {
  /// Lays out [child] with [layout].
  const RawOverlayPlace({
    super.key,
    required this.layout,
    this.onExtent,
    super.child,
  });

  /// The layout.
  final RawOverlayLayout layout;

  /// Called with the size at each layout.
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
      // Measured in the larger room, past the parts kept clear; in all of the
      // bounds where it may have their height, so that one that keeps to whole
      // lines or rows of its room says what it needs too.
      final inBounds =
          layout.mayCover &&
          !layout.covers &&
          placement.fit == RawPopoverFit.whole &&
          layout.side.isVertical;
      if (inBounds || roomier != layout.side || outer != layout.bounds) {
        final measure = RawOverlayLayout(
          anchor: layout.anchor,
          bounds: outer,
          side: roomier,
          placement: placement,
          textDirection: layout.textDirection,
          maxSize: inBounds
              ? outer.size
              : rawOverlayMaxSize(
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
      // With too little height it is on its side: painted, and built again.
      final covers =
          layout.mayCover &&
          !layout.covers &&
          rawCoversAnchor(
            layout.anchor,
            bounds,
            placement,
            layout.textDirection,
            extent: extent,
          );
      onExtent?.call(extent, _wrongSide || covers);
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

/// Makes its child as wide as its widest line, between the smallest and the
/// largest width it is given. A child that can't tell its width, such as a
/// `ListView`, gets the smallest.
class RawListWidth extends SingleChildRenderObjectWidget {
  /// Makes [child] as wide as its widest line.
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
