/// The click that a Mac takes for one of the right button.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Hears a click of the left button with Control held on a Mac, where it opens
/// a menu as a right click does. Nothing else under it hears that click.
class ControlClickGestureRecognizer extends TapGestureRecognizer {
  /// Creates it.
  ControlClickGestureRecognizer({super.debugOwner})
    : super(supportedDevices: const {PointerDeviceKind.mouse});

  /// Whether [event] begins such a click.
  static bool begins(PointerDownEvent event) =>
      defaultTargetPlatform == TargetPlatform.macOS &&
      event.buttons == kPrimaryButton &&
      HardwareKeyboard.instance.isControlPressed;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      begins(event) && super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }

  @override
  String get debugDescription => 'Control-click';
}

/// Calls [onTapUp] for a Control-click on [child].
class ControlClicks extends StatelessWidget {
  /// Creates it.
  const ControlClicks({super.key, required this.onTapUp, required this.child});

  /// Called with the place of the click; null when nothing hears it.
  final GestureTapUpCallback? onTapUp;

  /// What is clicked.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    behavior: HitTestBehavior.translucent,
    excludeFromSemantics: true,
    gestures: {
      if (onTapUp case final up?)
        ControlClickGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<ControlClickGestureRecognizer>(
              () => ControlClickGestureRecognizer(debugOwner: this),
              (r) => r.onTapUp = up,
            ),
    },
    child: child,
  );
}
