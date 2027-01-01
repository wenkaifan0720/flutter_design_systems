import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Flutter's tap with a slop that can be none, which tells when something else
/// takes the pointer from it.
class ReachTap extends TapGestureRecognizer {
  /// A tap of [debugOwner].
  ReachTap({super.debugOwner});

  /// How far the pointer may go from where it came down; null: as far as it
  /// likes.
  double? slop;

  /// Called when something else takes the pointer, such as a scroll.
  VoidCallback? onLost;

  @override
  double? get preAcceptSlopTolerance => slop;

  @override
  double? get postAcceptSlopTolerance => slop;

  @override
  void rejectGesture(int pointer) {
    super.rejectGesture(pointer);
    onLost?.call();
  }
}

/// Whether [position] on the screen is at most [reach] outside the box at
/// [context].
bool isWithinReach(BuildContext context, Offset position, double reach) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize || !box.attached) return true;
  return (Offset.zero & box.size)
      .inflate(reach)
      .contains(box.globalToLocal(position));
}
