import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Shows a pointer what a line with knobs on it does there: an open hand over a knob, a closed one while a knob is held, and the hand of a
/// button over the rest of the line, where a click fetches a knob.
class Grip extends SingleChildRenderObjectWidget {
  /// Creates it.
  const Grip({
    required this.knob,
    required this.held,
    this.fetches = true,
    super.child,
  });

  /// Whether a knob is taken at a point of the line; null when the line can't be used.
  final bool Function(Offset at)? knob;

  /// Whether a knob is held.
  final bool held;

  /// Whether a click beside the knobs fetches one.
  final bool fetches;

  @override
  RenderMouseRegion createRenderObject(BuildContext context) =>
      _RenderGrip(knob, held, fetches);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMouseRegion renderObject,
  ) => (renderObject as _RenderGrip)
    ..knob = knob
    ..held = held
    ..fetches = fetches;
}

// The pointer's cursor is asked for right after a hit test, with every move and every frame: a knob that comes under a pointer at rest shows
// its hand too.
class _RenderGrip extends RenderMouseRegion {
  _RenderGrip(this.knob, this.held, this.fetches);

  bool Function(Offset at)? knob;
  bool held, fetches;
  bool _onKnob = false;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    _onKnob = knob?.call(position) ?? false;
    return super.hitTest(result, position: position);
  }

  @override
  MouseCursor get cursor => knob == null
      ? MouseCursor.defer
      : held
      ? SystemMouseCursors.grabbing
      : _onKnob
      ? SystemMouseCursors.grab
      : fetches
      ? SystemMouseCursors.click
      : MouseCursor.defer;
}
