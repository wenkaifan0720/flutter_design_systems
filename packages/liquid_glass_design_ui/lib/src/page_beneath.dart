import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A page drawn back round its middle until it lies [by] points in from each side, as it does beneath one that grows out of it. What is a
/// [KeepsPlace] in it stays where it was, as large as it was.
class DrawnBack extends InheritedWidget {
  /// [page], [by] points in.
  DrawnBack({super.key, required this.by, required Widget page})
    : super(
        child: _Page(by: by, child: page),
      );

  /// How far its sides are in, in points: it is as much smaller in height.
  final double by;

  @override
  bool updateShouldNotify(DrawnBack old) => old.by != by;
}

/// Leaves [child] in its place, at its size, on a page that is [DrawnBack]. Measured on Apple's: the band under the bar stays as wide as the
/// screen, and the smaller page lies beneath it.
class KeepsPlace extends StatelessWidget {
  /// Leaves [child] where it is.
  const KeepsPlace({super.key, required this.child});

  /// What stays: it has to be drawn past its page's sides.
  final Widget child;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    // By itself, so that the page isn't painted again in each frame.
    child: _Keeps(
      by: context.dependOnInheritedWidgetOfExactType<DrawnBack>()?.by ?? 0,
      child: child,
    ),
  );
}

class _Page extends SingleChildRenderObjectWidget {
  const _Page({required this.by, super.child});

  final double by;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPage(by);

  @override
  void updateRenderObject(BuildContext context, _RenderPage renderObject) =>
      renderObject.by = by;
}

class _Keeps extends SingleChildRenderObjectWidget {
  const _Keeps({required this.by, super.child});

  final double by;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderKeeps(by);

  @override
  void updateRenderObject(BuildContext context, _RenderKeeps renderObject) =>
      renderObject.by = by;
}

// Draws its child otherwise than it was laid out, by [turn].
abstract class _RenderTurned extends RenderProxyBox {
  _RenderTurned(this._by);

  double _by;
  set by(double value) {
    if (value == _by) return;
    _by = value;
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  Matrix4? get turn;

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (turn case final turn?) transform.multiply(turn);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: turn,
        position: position,
        hitTest: (result, at) => super.hitTestChildren(result, position: at),
      );

  @override
  void paint(PaintingContext context, Offset offset) {
    final turn = this.turn;
    if (turn == null) {
      layer = null;
      return super.paint(context, offset);
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      turn,
      super.paint,
      oldLayer: layer as TransformLayer?,
    );
  }
}

class _RenderPage extends _RenderTurned {
  _RenderPage(super.by);

  // Smaller, round its middle; or as much larger again.
  Matrix4 scaled({bool back = false}) {
    final share = 1 - 2 * _by / size.width,
        by = back ? 1 / share : share,
        middle = size.center(Offset.zero);
    return Matrix4.translationValues(middle.dx, middle.dy, 0)
      ..scaleByDouble(by, by, 1, 1)
      ..translateByDouble(-middle.dx, -middle.dy, 0, 1);
  }

  @override
  Matrix4? get turn => _by == 0 || size.width <= 2 * _by ? null : scaled();
}

class _RenderKeeps extends _RenderTurned {
  _RenderKeeps(super.by);

  // What undoes its page's, as that lies from here.
  @override
  Matrix4? get turn {
    if (_by == 0) return null;
    RenderObject? page = parent;
    while (page != null && page is! _RenderPage) {
      page = page.parent;
    }
    if (page is! _RenderPage || page.turn == null) return null;
    final to = getTransformTo(page.child), from = Matrix4.tryInvert(to);
    return from
      ?..multiply(page.scaled(back: true))
      ..multiply(to);
  }
}
