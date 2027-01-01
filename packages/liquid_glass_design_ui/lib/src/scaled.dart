import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'sizes.dart';

/// Draws its child [by] times as large as it lays itself out, in the room that leaves: a part whose shape on a Mac is a phone's, smaller.
/// The part keeps one set of measures, and its lens the way it moves.
class Scaled extends StatelessWidget {
  /// Creates it. At 1 it changes nothing.
  const Scaled({super.key, required this.by, required this.child});

  /// How large it is drawn, 1 as it is.
  final double by;

  /// The part.
  final Widget child;

  /// How large what is at [context] is drawn, for what keeps its own size there, such as the keyboard's ring.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Drawn>()?.by ?? 1;

  @override
  Widget build(BuildContext context) => _Drawn(
    by: by * of(context),
    mac: MacScaled.isOver(context),
    child: _Scaled(by: by, child: child),
  );
}

class _Drawn extends InheritedWidget {
  const _Drawn({required this.by, required this.mac, required super.child});
  final double by;
  final bool mac;

  @override
  bool updateShouldNotify(_Drawn old) => old.by != by || old.mac != mac;
}

class _Scaled extends SingleChildRenderObjectWidget {
  const _Scaled({required this.by, required super.child});
  final double by;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderScaled(by);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderScaled).by = by;
}

/// A part whose measures are a phone's, such as a calendar: with a Mac's sizes drawn as large as those are beside a phone's (words of 17 as
/// 13), its own parts keeping a phone's so that they are not made smaller twice.
class MacScaled extends StatelessWidget {
  /// Creates it.
  const MacScaled({super.key, required this.child});

  /// The part.
  final Widget child;

  static final _by = Sizes.desktop.body / Sizes.touch.body;

  /// Whether what is at [context] is in such a part on a Mac: it has a phone's sizes there, and all else as on a Mac.
  static bool isOver(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Drawn>()?.mac ?? false;

  @override
  Widget build(BuildContext context) => macSizesAt(context)
      ? _Drawn(
          by: _by * Scaled.of(context),
          mac: true,
          child: _Scaled(
            by: _by,
            child: GlassDeviceScope(device: GlassDevice.mobile, child: child),
          ),
        )
      : child;
}

class _RenderScaled extends RenderProxyBox {
  _RenderScaled(this._by);

  double _by;
  set by(double value) {
    if (value == _by) return;
    _by = value;
    markNeedsLayout();
  }

  Matrix4 get _matrix => Matrix4.diagonal3Values(_by, _by, 1);

  @override
  double computeMinIntrinsicWidth(double height) =>
      super.computeMinIntrinsicWidth(height / _by) * _by;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      super.computeMaxIntrinsicWidth(height / _by) * _by;

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(width / _by) * _by;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width / _by) * _by;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    (child?.getDryLayout(constraints / _by) ?? Size.zero) * _by,
  );

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => switch (child?.getDryBaseline(constraints / _by, baseline)) {
    final at? => at * _by,
    null => null,
  };

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      switch (child?.getDistanceToActualBaseline(baseline)) {
        final at? => at * _by,
        null => null,
      };

  @override
  void performLayout() {
    child?.layout(constraints / _by, parentUsesSize: true);
    size = constraints.constrain((child?.size ?? Size.zero) * _by);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_by == 1) {
      layer = null;
      return super.paint(context, offset);
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _matrix,
      super.paint,
      oldLayer: layer as TransformLayer?,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: _matrix,
        position: position,
        hitTest: (result, at) => super.hitTestChildren(result, position: at),
      );

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.multiply(_matrix);
}
