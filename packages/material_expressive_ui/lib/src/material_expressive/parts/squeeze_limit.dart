/// How far a button group may narrow a member while another member is
/// pressed. A squeeze never reflows or clips a member's content: a member
/// with a label stops at its one-line width (its max intrinsic width, its
/// padding kept), and an icon-only button, which has no label to wrap,
/// keeps Compose's squeeze down to its glyph's own box. Internal: the barrel
/// never exports it.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Gives the pressable below an icon-only button its squeeze limit, the
/// glyph's box. The pressable carries it under its semantics
/// ([ExpressiveSqueezeLimit]), so the button's own render object, and the
/// semantics node it owns, stay on top.
class ExpressiveSqueezeLimitScope extends InheritedWidget {
  /// A limit of [minWidth] for the pressable in [child].
  const ExpressiveSqueezeLimitScope({
    super.key,
    required this.minWidth,
    required super.child,
  });

  /// The narrowest width a group's squeeze may give the pressable.
  final double minWidth;

  /// The limit the nearest scope gives, or null.
  static double? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ExpressiveSqueezeLimitScope>()
      ?.minWidth;

  @override
  bool updateShouldNotify(ExpressiveSqueezeLimitScope oldWidget) =>
      minWidth != oldWidget.minWidth;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('minWidth', minWidth));
  }
}

/// Marks a pressable that a group may narrow down to [minWidth].
class ExpressiveSqueezeLimit extends SingleChildRenderObjectWidget {
  /// A mark around [child], which a group may narrow down to [minWidth].
  const ExpressiveSqueezeLimit({
    super.key,
    required this.minWidth,
    required super.child,
  });

  /// The narrowest width a group's squeeze may give the child.
  final double minWidth;

  @override
  RenderProxyBox createRenderObject(BuildContext context) =>
      _RenderSqueezeFloor(minWidth);

  @override
  void updateRenderObject(BuildContext context, RenderProxyBox renderObject) {
    (renderObject as _RenderSqueezeFloor).minWidth = minWidth;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('minWidth', minWidth));
  }
}

class _RenderSqueezeFloor extends RenderProxyBox {
  _RenderSqueezeFloor(this._floor);

  double get minWidth => _floor;
  double _floor;
  set minWidth(double value) {
    if (value == _floor) return;
    _floor = value;
    // The group reads it while it lays its members out.
    markParentNeedsLayout();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('minWidth', minWidth));
  }
}

/// The squeeze limit a group member carries: the first mark down its
/// single-child render objects (a pressable's semantics, then its probes),
/// or null for a member without one.
double? expressiveSqueezeLimitOf(RenderBox member) {
  RenderObject? node = member;
  for (var hop = 0; hop < 8 && node != null; hop++) {
    if (node is _RenderSqueezeFloor) return node.minWidth;
    node = node is RenderObjectWithChildMixin ? node.child : null;
  }
  return null;
}
