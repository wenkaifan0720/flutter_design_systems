import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawSliverList;

/// Where what lies on a sheet ends at an on-screen keyboard, and how far the sheet itself goes on under that.
abstract interface class KeyboardRoom implements RenderBox {
  /// Its lower end, from the top of this box.
  double get end;

  /// How far the sheet goes on there; 0 without a keyboard.
  double get under;
}

/// A [ListView] that goes on under an on-screen keyboard where it ends at one, on a sheet or on a page. It scrolls as if it ended there, so
/// that its last row and a field in it are brought over the keyboard, but its rows are drawn on: a keyboard has round corners, and is glass.
class KeyboardList extends ListView {
  /// Of [children].
  KeyboardList({
    super.key,
    super.controller,
    super.padding,
    super.shrinkWrap,
    super.addRepaintBoundaries,
    super.children,
    this.ground,
    this.indexLabels = const {},
  });

  /// Of the rows that [itemBuilder] makes.
  KeyboardList.builder({
    super.key,
    super.controller,
    super.primary,
    super.physics,
    super.padding,
    super.shrinkWrap,
    super.itemCount,
    required super.itemBuilder,
  }) : ground = null,
       indexLabels = const {},
       super.builder();

  /// What it lies on, drawn on with it.
  final Color? ground;

  /// The letters of its children in the index around it, by their place. With one of them a child far away is gone to without those between.
  final Map<int, String> indexLabels;

  @override
  Widget buildChildLayout(BuildContext context) => indexLabels.isEmpty
      ? super.buildChildLayout(context)
      : RawSliverList(delegate: childrenDelegate, indexLabels: indexLabels);

  @override
  Widget buildViewport(
    BuildContext context,
    ViewportOffset offset,
    AxisDirection axisDirection,
    List<Widget> slivers,
  ) {
    // Asked for in a context of its own: the scroll view would take a new position with every step of the keyboard.
    return Builder(
      builder: (context) {
        final keyboard = MediaQuery.maybeViewInsetsOf(context)?.bottom ?? 0,
            page = Overlay.maybeOf(context)?.context;
        return shrinkWrap
            ? _AsHigh(
                offset: offset,
                axisDirection: axisDirection,
                slivers: slivers,
                keyboard: keyboard,
                page: page,
                ground: ground,
              )
            : _Filling(
                offset: offset,
                axisDirection: axisDirection,
                slivers: slivers,
                keyboard: keyboard,
                page: page,
                ground: ground,
              );
      },
    );
  }
}

class _Filling extends Viewport {
  _Filling({
    required super.offset,
    super.axisDirection,
    super.slivers,
    required this.keyboard,
    required this.page,
    required this.ground,
  });

  final double keyboard;
  final BuildContext? page;
  final Color? ground;

  @override
  RenderViewport createRenderObject(BuildContext context) => _RenderFilling(
    axisDirection: axisDirection,
    crossAxisDirection: Viewport.getDefaultCrossAxisDirection(
      context,
      axisDirection,
    ),
    offset: offset,
  ).._tell(keyboard, page, ground);

  @override
  void updateRenderObject(BuildContext context, _RenderFilling renderObject) {
    super.updateRenderObject(context, renderObject);
    renderObject._tell(keyboard, page, ground);
  }
}

class _AsHigh extends ShrinkWrappingViewport {
  const _AsHigh({
    required super.offset,
    super.axisDirection,
    super.slivers,
    required this.keyboard,
    required this.page,
    required this.ground,
  });

  final double keyboard;
  final BuildContext? page;
  final Color? ground;

  @override
  RenderShrinkWrappingViewport createRenderObject(BuildContext context) =>
      _RenderAsHigh(
        axisDirection: axisDirection,
        crossAxisDirection: Viewport.getDefaultCrossAxisDirection(
          context,
          axisDirection,
        ),
        offset: offset,
      ).._tell(keyboard, page, ground);

  @override
  void updateRenderObject(BuildContext context, _RenderAsHigh renderObject) {
    super.updateRenderObject(context, renderObject);
    renderObject._tell(keyboard, page, ground);
  }
}

class _RenderFilling extends RenderViewport
    with _OnUnder<SliverPhysicalContainerParentData> {
  _RenderFilling({
    super.axisDirection,
    required super.crossAxisDirection,
    required super.offset,
  });
}

class _RenderAsHigh extends RenderShrinkWrappingViewport
    with _OnUnder<SliverLogicalContainerParentData> {
  _RenderAsHigh({
    super.axisDirection,
    required super.crossAxisDirection,
    required super.offset,
  });
}

mixin _OnUnder<T extends ContainerParentDataMixin<RenderSliver>>
    on RenderViewportBase<T> {
  final _cut = LayerHandle<ClipRectLayer>();
  double _keyboard = 0;
  BuildContext? _page;
  Color? _ground;
  KeyboardRoom? _sheet;

  void _tell(double keyboard, BuildContext? page, Color? ground) {
    _page = page;
    if (ground != _ground) {
      _ground = ground;
      markNeedsPaint();
    }
    if (keyboard != _keyboard) {
      _keyboard = keyboard;
      markNeedsLayout();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _sheet = null;
    for (var up = parent; up != null && _sheet == null; up = up.parent) {
      if (up is KeyboardRoom) _sheet = up;
    }
  }

  double get _under => _sheet?.under ?? _keyboard;

  // Whether it ends at the keyboard: with something between the two, it is cut off where it ends.
  bool get _reaches {
    final box = _sheet ?? _page?.findRenderObject();
    if (box is! RenderBox) return false;
    final foot = MatrixUtils.transformPoint(
      getTransformTo(box),
      Offset(0, size.height),
    ).dy;
    return foot > (_sheet?.end ?? box.size.height - _keyboard) - 1;
  }

  @override
  double layoutChildSequence({
    required RenderSliver? child,
    required double scrollOffset,
    required double overlap,
    required double layoutOffset,
    required double remainingPaintExtent,
    required double mainAxisExtent,
    required double crossAxisExtent,
    required GrowthDirection growthDirection,
    required RenderSliver? Function(RenderSliver child) advance,
    required double remainingCacheExtent,
    required double cacheOrigin,
  }) => super.layoutChildSequence(
    child: child,
    scrollOffset: scrollOffset,
    overlap: overlap,
    layoutOffset: layoutOffset,
    remainingPaintExtent: remainingPaintExtent + _under,
    mainAxisExtent: mainAxisExtent,
    crossAxisExtent: crossAxisExtent,
    growthDirection: growthDirection,
    advance: advance,
    remainingCacheExtent: remainingCacheExtent + _under,
    cacheOrigin: cacheOrigin,
  );

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_under == 0 || firstChild == null) {
      _cut.layer = null;
      return super.paint(context, offset);
    }
    final further = _reaches ? _under : 0.0, ground = _ground;
    if (ground != null && further > 0) {
      // From a point above, so that no seam shows where the two meet.
      context.canvas.drawRect(
        offset + Offset(0, size.height - 1) & Size(size.width, further + 1),
        Paint()..color = ground,
      );
    }
    _cut.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & Size(size.width, size.height + further),
      (context, offset) {
        for (final child in childrenInPaintOrder) {
          if (child.geometry!.visible) {
            context.paintChild(child, offset + paintOffsetOf(child));
          }
        }
      },
      clipBehavior: clipBehavior,
      oldLayer: _cut.layer,
    );
  }

  @override
  void dispose() {
    _cut.layer = null;
    super.dispose();
  }
}
