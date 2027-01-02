import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'grid.dart';

/// Places [child] on whole pixels, where an [Align] may leave it between two.
///
/// It is as large as the child, unless its constraints ask for more.
class MacOs9Align extends SingleChildRenderObjectWidget {
  /// Places [child] in the middle, or at [alignment].
  const MacOs9Align({
    super.key,
    this.alignment = Alignment.center,
    this.height,
    required Widget super.child,
  });

  /// Where the child is when there is more room.
  final AlignmentGeometry alignment;

  /// The height in pixels; a higher child reaches over it. Null takes the
  /// child's.
  final int? height;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderAlign(
    MacOs9Grid.of(context),
    alignment.resolve(Directionality.maybeOf(context)),
    height,
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderAlign)
        ..grid = MacOs9Grid.of(context)
        ..alignment = alignment.resolve(Directionality.maybeOf(context))
        ..height = height;
}

class _RenderAlign extends RenderShiftedBox {
  _RenderAlign(this._grid, this._alignment, this._height) : super(null);

  MacOs9Grid _grid;
  set grid(MacOs9Grid value) {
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

  double? get _own => switch (_height) {
    null => null,
    final pixels => _grid.size(pixels),
  };

  BoxConstraints _room(BoxConstraints constraints) => _height == null
      ? constraints.loosen()
      : BoxConstraints(maxWidth: constraints.maxWidth);

  Size _sizeFor(BoxConstraints constraints, Size child) =>
      constraints.constrain(Size(child.width, _own ?? child.height));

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
