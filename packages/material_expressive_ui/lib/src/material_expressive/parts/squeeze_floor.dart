/// How far a button group may narrow a member while another member is
/// pressed. A squeeze never reflows or clips a member's content: a member
/// with a label stops at its one-line width (its max intrinsic width, its
/// padding kept), and an icon-only button, which has no label to wrap,
/// keeps Compose's squeeze down to its glyph's own box. Internal: the barrel
/// never exports it.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Gives the pressable below an icon-only button its squeeze floor, the
/// glyph's box. The pressable carries it under its semantics
/// ([ExpressiveSqueezeFloor]), so the button's own render object, and the
/// semantics node it owns, stay on top.
class ExpressiveSqueezeFloorScope extends InheritedWidget {
  /// A floor of [floor] for the pressable in [child].
  const ExpressiveSqueezeFloorScope({
    super.key,
    required this.floor,
    required super.child,
  });

  /// The narrowest width a group's squeeze may give the pressable.
  final double floor;

  /// The floor the nearest scope gives, or null.
  static double? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ExpressiveSqueezeFloorScope>()
      ?.floor;

  @override
  bool updateShouldNotify(ExpressiveSqueezeFloorScope oldWidget) =>
      floor != oldWidget.floor;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('floor', floor));
  }
}

/// Marks a pressable that a group may narrow down to [floor].
class ExpressiveSqueezeFloor extends SingleChildRenderObjectWidget {
  /// A mark around [child], which a group may narrow down to [floor].
  const ExpressiveSqueezeFloor({
    super.key,
    required this.floor,
    required super.child,
  });

  /// The narrowest width a group's squeeze may give the child.
  final double floor;

  @override
  RenderProxyBox createRenderObject(BuildContext context) =>
      _RenderSqueezeFloor(floor);

  @override
  void updateRenderObject(BuildContext context, RenderProxyBox renderObject) {
    (renderObject as _RenderSqueezeFloor).floor = floor;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('floor', floor));
  }
}

class _RenderSqueezeFloor extends RenderProxyBox {
  _RenderSqueezeFloor(this._floor);

  double get floor => _floor;
  double _floor;
  set floor(double value) {
    if (value == _floor) return;
    _floor = value;
    // The group reads it while it lays its members out.
    markParentNeedsLayout();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('floor', floor));
  }
}

/// The squeeze floor a group member carries: the first mark down its
/// single-child render objects (a pressable's semantics, then its probes),
/// or null for a member without one.
double? expressiveSqueezeFloorOf(RenderBox member) {
  RenderObject? node = member;
  for (var hop = 0; hop < 8 && node != null; hop++) {
    if (node is _RenderSqueezeFloor) return node.floor;
    node = node is RenderObjectWithChildMixin ? node.child : null;
  }
  return null;
}
