import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'glass.dart' show GlassShape;

/// Takes every tap on its [shape], between the parts it holds too, as a popover or a menu on iPhone does: a tap there stays in it and is not
/// one beside it. Past its round corners a tap goes on to what lies under it.
class GlassSolid extends SingleChildRenderObjectWidget {
  /// Takes the taps on [shape] around [child].
  const GlassSolid({super.key, required this.shape, super.child});

  /// The outline that takes the taps.
  final GlassShape shape;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSolid(shape);

  @override
  void updateRenderObject(BuildContext context, _RenderSolid renderObject) =>
      renderObject.shape = shape;
}

class _RenderSolid extends RenderProxyBox {
  _RenderSolid(this.shape);

  GlassShape shape;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    if (hitTestChildren(result, position: position) ||
        shape.path(Offset.zero & size).contains(position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}
