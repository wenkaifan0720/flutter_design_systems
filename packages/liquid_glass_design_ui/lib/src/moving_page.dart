import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'page.dart' show MovingPageLayer;

/// [child] is a page that moves as a whole over what lies beneath it: the soft edges under its bars go along with it as they are, instead of
/// being drawn anew at each step.
class MovingPage extends SingleChildRenderObjectWidget {
  /// The page is [away] from its place.
  const MovingPage({
    super.key,
    required this.away,
    required this.returning,
    required Widget super.child,
  });

  /// How far it is from its place now, or null while it rests there. Asked in every frame.
  final Offset? Function(Size size) away;

  /// Whether a Mac's page is coming back from under another.
  final bool Function() returning;

  /// Marks the Back button in a Mac's bar.
  static final back = Object();

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMoving(away, returning);

  @override
  void updateRenderObject(BuildContext context, _RenderMoving renderObject) =>
      renderObject
        ..away = away
        ..returning = returning;
}

class _RenderMoving extends RenderProxyBox {
  _RenderMoving(this.away, this.returning);

  Offset? Function(Size size) away;
  bool Function() returning;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    // A second quick click finds Back where it will stand. Everything else answers where it shows.
    final by = returning() ? _away() : null;
    if (by != null) {
      final there = BoxHitTestResult();
      super.hitTestChildren(there, position: position + by);
      for (final HitTestEntry(:target) in there.path) {
        if (target is! RenderMetaData ||
            !identical(target.metaData, MovingPage.back)) {
          continue;
        }
        return result.addWithPaintOffset(
          offset: -by,
          position: position,
          hitTest: (result, at) => super.hitTestChildren(result, position: at),
        );
      }
    }
    return super.hitTestChildren(result, position: position);
  }

  // So that where it is stands on its layer alone, and what is on that stays the same.
  @override
  bool get isRepaintBoundary => true;

  Offset? _away() => away(size);

  @override
  OffsetLayer updateCompositedLayer({
    required covariant MovingPageLayer? oldLayer,
  }) => (oldLayer ?? MovingPageLayer())
    ..size = size
    ..away = _away;
}
