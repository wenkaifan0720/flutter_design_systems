/// A list that stays as high as it was. Inside ui_core; not exported.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Is as high as its child has been at the most, with the child at the top.
class KeepsHeight extends SingleChildRenderObjectWidget {
  /// Keeps the height of [child].
  const KeepsHeight({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderKeepsHeight();
}

class _RenderKeepsHeight extends RenderProxyBox {
  double _most = 0;

  Size _sizeFor(BoxConstraints constraints, Size child) =>
      constraints.constrain(Size(child.width, math.max(_most, child.height)));

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(_most, super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(_most, super.computeMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sizeFor(constraints, child?.getDryLayout(constraints.loosen()) ?? .zero);

  @override
  void performLayout() {
    child?.layout(constraints.loosen(), parentUsesSize: true);
    size = _sizeFor(constraints, child?.size ?? .zero);
    _most = math.max(_most, child?.size.height ?? 0);
  }
}
