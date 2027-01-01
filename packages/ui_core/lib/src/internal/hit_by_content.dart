/// Counts a press on something in a surface as a press on the surface. Inside
/// ui_core; not exported.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Is hit wherever something in [child] takes the press.
///
/// A [MouseRegion] with `opaque: false` answers a hit test with "not hit", also
/// where a button in it takes the press. Without this the press would be one
/// beside the surface, and the page under it would hear it too.
class HitByContent extends SingleChildRenderObjectWidget {
  /// Is hit where [child] is.
  const HitByContent({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHitByContent();
}

class _RenderHitByContent extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final before = result.path.length;
    return super.hitTest(result, position: position) ||
        result.path.skip(before).any(_takes);
  }

  // What only listens leaves the press to what is under it.
  static bool _takes(HitTestEntry entry) => switch (entry.target) {
    RenderMouseRegion(opaque: false) => false,
    RenderProxyBoxWithHitTestBehavior(:final behavior) =>
      behavior != HitTestBehavior.translucent,
    _ => true,
  };
}
