import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Keeps the text of an event in sight while the hours of a `RawSchedule` scroll
/// on under it.
///
/// Put it round what is written in an event among the hours, and let it fill the
/// event. An event that began above what is in sight then has its name at the
/// top, for as long as any of it is there. Elsewhere it does nothing.
///
/// ```dart
/// RawScheduleText(
///   extent: 16,
///   child: Text('Review', style: TextStyle(fontSize: 12, height: 16 / 12)),
/// )
/// ```
///
/// {@category Forms & fields}
class RawScheduleText extends SingleChildRenderObjectWidget {
  /// Keeps [child] in sight.
  const RawScheduleText({super.key, this.extent, required Widget super.child});

  /// How high the part of [child] is that stays to the last, such as its first
  /// line. Null: all of it.
  final double? extent;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderScheduleText(
    extent,
    Scrollable.maybeOf(context, axis: Axis.vertical)?.position,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderScheduleText)
    ..extent = extent
    ..position = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('extent', extent, defaultValue: null));
  }
}

class _RenderScheduleText extends RenderShiftedBox {
  _RenderScheduleText(this._extent, this._position) : super(null);

  double? _extent;
  set extent(double? value) {
    if (value == _extent) return;
    _extent = value;
    markNeedsPaint();
  }

  ScrollPosition? _position;
  set position(ScrollPosition? value) {
    if (value == _position) return;
    if (attached) {
      _position?.removeListener(_moved);
      value?.addListener(_moved);
    }
    _position = value;
    markNeedsPaint();
  }

  double _shift = 0;
  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _position?.addListener(_moved);
  }

  @override
  void detach() {
    _position?.removeListener(_moved);
    super.detach();
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  void _moved() {
    if (hasSize && _measure() != _shift) markNeedsPaint();
  }

  // How far its top is above what is in sight.
  double _measure() {
    final box = _position?.context.storageContext.findRenderObject();
    final child = this.child;
    if (box is! RenderBox || !box.hasSize || child == null || !child.hasSize) {
      return 0;
    }
    final above = -localToGlobal(Offset.zero, ancestor: box).dy;
    final most =
        size.height - math.min(_extent ?? double.infinity, child.size.height);
    return above <= 0 || most <= 0 ? 0 : math.min(above, most);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    child?.getDryLayout(
          constraints.copyWith(minHeight: 0, maxHeight: double.infinity),
        ) ??
        Size.zero,
  );

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity),
      parentUsesSize: true,
    );
    size = constraints.constrain(child.size);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    _shift = _measure();
    (child.parentData! as BoxParentData).offset = Offset(0, _shift);
    if (_shift + child.size.height <= size.height) {
      _clip.layer = null;
      super.paint(context, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _clip.layer,
    );
  }
}
