import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'grid.dart';

/// A [Row] that keeps its children on whole pixels, also where the middle of the
/// row is between two.
class MacOs9Row extends Row {
  /// A row of [children].
  const MacOs9Row({
    super.key,
    super.mainAxisAlignment,
    super.mainAxisSize,
    super.children,
  });

  @override
  RenderFlex createRenderObject(BuildContext context) => _RenderRow(
    MacOs9Grid.of(context),
    mainAxisAlignment: mainAxisAlignment,
    mainAxisSize: mainAxisSize,
    textDirection: getEffectiveTextDirection(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderFlex renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderRow).grid = MacOs9Grid.of(context);
  }
}

class _RenderRow extends RenderFlex {
  _RenderRow(
    this._grid, {
    super.mainAxisAlignment,
    super.mainAxisSize,
    super.textDirection,
  });

  MacOs9Grid _grid;
  set grid(MacOs9Grid value) {
    if (value == _grid) return;
    _grid = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    super.performLayout();
    double whole(double at) =>
        (at / _grid.unit + 1e-3).floorToDouble() * _grid.unit;
    var child = firstChild;
    while (child != null) {
      final data = child.parentData! as FlexParentData;
      data.offset = Offset(whole(data.offset.dx), whole(data.offset.dy));
      child = data.nextSibling;
    }
  }
}
