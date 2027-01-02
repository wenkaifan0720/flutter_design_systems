import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'grid.dart';

/// Places [child] on whole pixels, where an [Align] may leave it between two.
///
/// It is as large as the child, unless its constraints ask for more.
class WinXpAlign extends SingleChildRenderObjectWidget {
  /// Places [child] in the middle, or at [alignment].
  const WinXpAlign({
    super.key,
    this.alignment = Alignment.center,
    this.height,
    this.fills = false,
    required Widget super.child,
  });

  /// Where the child is when there is more room.
  final AlignmentGeometry alignment;

  /// The height in pixels; a higher child reaches over it. Null takes the
  /// child's.
  final int? height;

  /// Whether it takes all the room there is.
  final bool fills;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderAlign(
    WinXpGrid.of(context),
    alignment.resolve(Directionality.maybeOf(context)),
    height,
    fills,
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderAlign)
        ..grid = WinXpGrid.of(context)
        ..alignment = alignment.resolve(Directionality.maybeOf(context))
        ..height = height
        ..fills = fills;
}

class _RenderAlign extends RenderShiftedBox {
  _RenderAlign(this._grid, this._alignment, this._height, this._fills)
    : super(null);

  WinXpGrid _grid;
  set grid(WinXpGrid value) {
    if (value == _grid) return;
    _grid = value;
    markNeedsLayout();
  }

  Alignment _alignment;
  set alignment(Alignment value) {
    if (value == _alignment) return;
    _alignment = value;
    markNeedsLayout();
  }

  int? _height;
  set height(int? value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  bool _fills;
  set fills(bool value) {
    if (value == _fills) return;
    _fills = value;
    markNeedsLayout();
  }

  double? get _own => switch (_height) {
    null => null,
    final pixels => _grid.size(pixels),
  };

  BoxConstraints _room(BoxConstraints constraints) => _height == null
      ? constraints.loosen()
      : BoxConstraints(maxWidth: constraints.maxWidth);

  Size _sizeFor(BoxConstraints constraints, Size child) =>
      constraints.constrain(
        Size(
          _fills && constraints.hasBoundedWidth
              ? constraints.maxWidth
              : child.width,
          _fills && constraints.hasBoundedHeight
              ? constraints.maxHeight
              : _own ?? child.height,
        ),
      );

  @override
  double computeMinIntrinsicHeight(double width) =>
      _own ?? super.computeMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _own ?? super.computeMaxIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) => _sizeFor(
    constraints,
    child?.getDryLayout(_room(constraints)) ?? Size.zero,
  );

  @override
  void performLayout() {
    final inside = child;
    if (inside == null) {
      size = constraints.smallest;
      return;
    }
    inside.layout(_room(constraints), parentUsesSize: true);
    size = _sizeFor(constraints, inside.size);
    double place(double room, double at) {
      final pixels = (room / _grid.unit + 1e-6).floor();
      return (pixels * (at + 1) / 2).truncate() * _grid.unit;
    }

    (inside.parentData! as BoxParentData).offset = Offset(
      place(size.width - inside.size.width, _alignment.x),
      place(size.height - inside.size.height, _alignment.y),
    );
  }
}
