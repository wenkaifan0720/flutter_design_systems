// How Fluent 2's surfaces move on ui_core's route springs: the presence a route hands its builder (0 gone, 1 open),
// turned into Fluent's entrances.
import 'package:flutter/widgets.dart';

import '../chrome_metrics.dart';

/// Fades and scales [child] in with [presence], as a dialog opens.
Widget fluent2DialogRise(Animation<double> presence, Widget child) =>
    AnimatedBuilder(
      animation: presence,
      builder: (context, child) {
        final p = presence.value.clamp(0.0, 1.0);
        return Opacity(
          opacity: p,
          child: Transform.scale(scale: 0.95 + 0.05 * p, child: child),
        );
      },
      child: child,
    );

/// Fades [child] in with [presence].
Widget fluent2Fade(Animation<double> presence, Widget child) => AnimatedBuilder(
  animation: presence,
  builder: (context, child) =>
      Opacity(opacity: presence.value.clamp(0.0, 1.0), child: child),
  child: child,
);

/// Places a bottom sheet's [child]: at the bottom, at most 600 wide and
/// [maxHeight] tall; with [fill] it takes all the height it is offered.
@Deprecated('Use the constraints of a RawBottomSheetRoute. It goes in 6.0.')
Widget fluent2BottomSheetPlace({
  required double maxHeight,
  required Widget child,
  bool fill = false,
}) => Align(
  alignment: Alignment.bottomCenter,
  heightFactor: 1,
  child: ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: Fluent2ChromeMetrics.dialogWidth,
      maxHeight: maxHeight,
    ),
    child: SizedBox(
      width: double.infinity,
      height: fill ? double.infinity : null,
      child: child,
    ),
  ),
);
