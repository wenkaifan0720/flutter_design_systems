// A piece that comes on and goes out as light does between two filters that turn.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Shows or hides [child] as [presence] runs. It keeps the state of [child].
class TurnedLight extends SingleChildRenderObjectWidget {
  /// [child], visible as far as [presence] says.
  const TurnedLight({
    super.key,
    required this.presence,
    this.from = 0,
    required Widget super.child,
  });

  /// How much of it is visible, from 0 to 1.
  final Animation<double> presence;

  /// The part of [presence] that passes before it begins, such as half while
  /// another one goes out.
  final double from;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTurnedLight(presence, from);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderTurnedLight)
        ..presence = presence
        ..from = from;
}

/// A pane that opens: its light comes on as it moves into its place from
/// [from], a part of its size away, and goes out on the way back.
class OpeningPane extends StatelessWidget {
  /// Round [child].
  const OpeningPane({
    super.key,
    required this.animation,
    required this.from,
    required this.child,
  });

  /// How far it is open, from 0 to 1; a spring may pass 1.
  final Animation<double> animation;

  /// Where it starts.
  final Offset from;

  /// The pane.
  final Widget child;

  @override
  Widget build(BuildContext context) => TurnedLight(
    presence: animation,
    child: SlideTransition(
      position: animation.drive(Tween(begin: from, end: Offset.zero)),
      child: child,
    ),
  );
}

class _RenderTurnedLight extends RenderProxyBox {
  _RenderTurnedLight(this._presence, this._from);

  Animation<double> _presence;
  set presence(Animation<double> value) {
    if (identical(value, _presence)) return;
    if (attached) _presence.removeListener(_moved);
    _presence = value;
    if (attached) _presence.addListener(_moved);
    _moved();
  }

  double _from;
  set from(double value) {
    if (value == _from) return;
    _from = value;
    _moved();
  }

  // A fade is a layer of its own: what cuts the piece off further up has to
  // cut a layer then, not a drawing.
  bool _fades = false;

  @override
  bool get alwaysNeedsCompositing => child != null && _fades;

  void _moved() {
    final t = (_presence.value - _from) / (1 - _from);
    final fades = t > 0 && t < 1;
    if (fades != _fades) {
      _fades = fades;
      markNeedsCompositingBitsUpdate();
    }
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _presence.addListener(_moved);
    _moved();
  }

  @override
  void detach() {
    _presence.removeListener(_moved);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final t = ((_presence.value - _from) / (1 - _from)).clamp(0.0, 1.0);
    if (t == 0 || t == 1) {
      layer = null;
      if (t == 1) super.paint(context, offset);
      return;
    }
    final light = math.pow(math.sin(t * math.pi / 2), 2);
    layer = context.pushOpacity(
      offset,
      (light * 255).round(),
      super.paint,
      oldLayer: layer as OpacityLayer?,
    );
  }
}
