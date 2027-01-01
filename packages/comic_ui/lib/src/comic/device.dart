import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawInput, RawPlatformScope;

import 'knobs.dart';

/// The device that the components are made for. It sets their [density] and the
/// least size that can be pressed, and nothing else.
///
/// ## Example
///
/// Each device shows its own:
///
/// ```dart
/// ComicApp(
///   device: ComicDevice.adaptive(context),
///   home: const Text('Books'),
/// )
/// ```
enum ComicDevice {
  /// A computer: controls and rows of a menu 40 high.
  desktop(ComicDensity.compact),

  /// A phone or a tablet: controls 48 high. On a computer that is used with a
  /// finger, such as a till, a mouse gets the same room.
  mobile(ComicDensity.standard);

  const ComicDevice(this.density);

  /// How large the components are.
  final ComicDensity density;

  /// The one for the device at [context]: [mobile] on a phone and a tablet, also
  /// in their browsers, and [desktop] on a computer, however small the window
  /// is.
  ///
  /// [context] is rebuilt when the answer changes.
  static ComicDevice adaptive(BuildContext context) =>
      RawInput.forPlatform(RawPlatformScope.of(context)) == RawInput.pointer
      ? desktop
      : mobile;
}
