import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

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
        _Strength(strength: strength, child: child),
    child: child,
  );
}

class _Strength extends SingleChildRenderObjectWidget {
  const _Strength({required this.strength, super.child});
  final double strength;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStrength(strength);

  @override
  void updateRenderObject(BuildContext context, _RenderStrength renderObject) =>
      renderObject.strength = strength;
}

class _RenderStrength extends RenderProxyBox {
  _RenderStrength(this._strength);

  double _strength;
  set strength(double value) {
    if (value == _strength) return;
    _strength = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_strength == 1) {
      layer = null;
      super.paint(context, offset);
    } else {
      layer = context.pushOpacity(
        offset,
        (255 * _strength).round(),
        super.paint,
        oldLayer: layer as OpacityLayer?,
      );
    }
  }
}
