/// Paints what is on the screen once more, on another canvas. For
/// ui_core_test's own checks; not exported.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// A context that paints on a canvas alone and keeps no layers.
///
/// A layer made for this painting alone, as a text field makes two for its
/// handles, goes with it: nothing else holds it.
class OnceMoreContext extends TestRecordingPaintingContext {
  /// Creates a context that paints on [canvas].
  OnceMoreContext(super.canvas);

  @override
  void addLayer(Layer layer) => LayerHandle<Layer>(layer).layer = null;

  @override
  void pushLayer(
    Layer childLayer,
    PaintingContextCallback painter,
    Offset offset, {
    Rect? childPaintBounds,
  }) {
    final held = LayerHandle<Layer>(childLayer);
    super.pushLayer(
      childLayer,
      painter,
      offset,
      childPaintBounds: childPaintBounds,
    );
    held.layer = null;
  }
}
