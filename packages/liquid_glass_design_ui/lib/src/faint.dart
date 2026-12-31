import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPaintsNothing;

import 'change.dart';
import 'run.dart';

/// Shows what can't be used now at half its strength, as one picture. It adds nothing where all is there.
class Faint extends StatelessWidget {
  /// Creates it.
  const Faint({super.key, required this.off, required this.child});

  /// Whether [child] can't be used.
  final bool off;

  /// What is shown.
  final Widget child;

  @override
  Widget build(BuildContext context) => Eased(
    to: off ? .5 : 1,
    seconds: Moves.of(context) == Moves.none ? 0 : GlassChange.duration,
    curve: Curves.easeInOut,
    builder: (context, strength, child) =>
        Strength(strength: strength, child: child),
    child: child,
  );
}

/// Shows [child] at [strength], from 0 to 1, as an [Opacity] does, but with no layer of its own where all of it shows. An [Opacity] keeps one at
/// full strength too: in the rows of a list each cuts the page's picture in two, and all the pieces are drawn in every frame.
class Strength extends SingleChildRenderObjectWidget {
  /// Creates it.
  const Strength({super.key, required this.strength, super.child});

  /// How much of [child] shows.
  final double strength;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStrength(strength);

  @override
  void updateRenderObject(BuildContext context, _RenderStrength renderObject) =>
      renderObject.strength = strength;
}

class _RenderStrength extends RenderProxyBox implements RawPaintsNothing {
  _RenderStrength(this._strength);

  double _strength;
  set strength(double value) {
    if (value == _strength) return;
    final layered = alwaysNeedsCompositing, seen = _alpha > 0;
    _strength = value;
    if (layered != alwaysNeedsCompositing) markNeedsCompositingBitsUpdate();
    if (seen != _alpha > 0) markNeedsSemanticsUpdate();
    markNeedsPaint();
  }

  int get _alpha => (255 * _strength).round();

  @override
  bool get alwaysNeedsCompositing =>
      child != null && _alpha > 0 && _alpha < 255;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_alpha == 0 || _alpha == 255) {
      layer = null;
      if (_alpha > 0) super.paint(context, offset);
    } else {
      layer = context.pushOpacity(
        offset,
        _alpha,
        super.paint,
        oldLayer: layer as OpacityLayer?,
      );
    }
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (_alpha > 0) super.visitChildrenForSemantics(visitor);
  }
}
