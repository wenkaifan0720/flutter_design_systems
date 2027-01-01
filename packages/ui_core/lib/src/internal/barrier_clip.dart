/// The barrier of a route, with only what is beside the panel for a screen
/// reader.
library;

import 'package:flutter/widgets.dart';

/// Builds the barrier of [route]. For a screen reader it is smaller by [clip],
/// which is what the panel covers on each side. A tap calls [onDismiss]; null
/// pops the route.
Widget clippedModalBarrier(
  ModalRoute<Object?> route,
  ValueNotifier<EdgeInsets>? clip, {
  VoidCallback? onDismiss,
}) {
  final color = route.barrierColor;
  if (color != null && color.a != 0 && !route.offstage) {
    return AnimatedModalBarrier(
      color: route.animation!.drive(
        ColorTween(
          begin: color.withValues(alpha: 0),
          end: color,
        ).chain(CurveTween(curve: route.barrierCurve)),
      ),
      dismissible: route.barrierDismissible,
      semanticsLabel: route.barrierLabel,
      barrierSemanticsDismissible: route.semanticsDismissible,
      clipDetailsNotifier: clip,
      onDismiss: onDismiss,
    );
  }
  return ModalBarrier(
    dismissible: route.barrierDismissible,
    semanticsLabel: route.barrierLabel,
    barrierSemanticsDismissible: route.semanticsDismissible,
    clipDetailsNotifier: clip,
    onDismiss: onDismiss,
  );
}
