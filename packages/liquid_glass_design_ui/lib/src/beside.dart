import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'page.dart';

/// What a bar or a column shows beside its glass or on it, such as a title or a list. It keeps what glass sees of the page in one piece: see
/// [BesideLayer].
class BesideGlass extends SingleChildRenderObjectWidget {
  /// Shows [child].
  const BesideGlass({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBeside();
}

class _RenderBeside extends RenderProxyBox {
  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final beside = (layer as BesideLayer?) ?? BesideLayer();
    layer = beside..rect = offset & size;
    context.pushLayer(beside, super.paint, offset);
  }
}
