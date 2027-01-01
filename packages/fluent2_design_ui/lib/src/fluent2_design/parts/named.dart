import 'package:flutter/widgets.dart';

import '../components/tooltip/tooltip.dart';

/// [button] with its name or what it does in a tooltip, where there is an
/// [Overlay] for one.
Widget fluent2Named(
  BuildContext context,
  String message,
  Widget button, {
  Fluent2TooltipPosition position = Fluent2TooltipPosition.above,
  bool excludeFromSemantics = false,
}) => Overlay.maybeOf(context) == null
    ? button
    : Fluent2Tooltip(
        message: message,
        position: position,
        excludeFromSemantics: excludeFromSemantics,
        child: button,
      );
