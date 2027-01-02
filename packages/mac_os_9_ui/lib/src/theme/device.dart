import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawInput, RawPlatformScope;

import 'theme.dart';

/// The device that the components are made for. It sets how large they and their
/// letters are, and how much room they have to be pressed.
///
/// Without one the device decides that the app runs on. Name one for an app that is
/// always used in the same way, such as a till with a touch screen:
///
/// ```dart
/// const MacOs9App(device: MacOs9Device.mobile, home: Text('Till'))
/// ```
///
/// {@category Theme}
enum MacOs9Device {
  /// A computer with a mouse: a button is 20 high, and what is drawn of a
  /// control is what can be pressed.
  desktop(RawInput.pointer),

  /// A phone or a tablet: larger letters, and at least 40 by 40 to press. On a
  /// computer a mouse gets the same room.
  mobile(RawInput.touch);

  const MacOs9Device(this.input);

  /// What its controls are made to be used with.
  final RawInput input;

  /// The one for the device at [context]: [mobile] on a phone and a tablet, also in
  /// their browsers, and [desktop] on a computer, however small the window is.
  ///
  /// This is what a [MacOs9ThemeData.device] of null does. Use it where your own
  /// widgets have to know it.
  static MacOs9Device adaptive(BuildContext context) =>
      RawInput.forPlatform(RawPlatformScope.of(context)) == RawInput.pointer
      ? desktop
      : mobile;
}
