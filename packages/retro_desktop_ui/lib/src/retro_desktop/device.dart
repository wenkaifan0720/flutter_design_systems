import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawInput, RawPlatformScope;

import 'tokens.dart';

/// The device that the components are made for. It sets their [density] and the
/// least size that can be pressed, and nothing else.
///
/// ## Example
///
/// Each device shows its own:
///
/// ```dart
/// class FilmsApp extends StatelessWidget {
///   const FilmsApp({super.key});
///
///   @override
///   Widget build(BuildContext context) => RetroDesktopApp(
///     device: RetroDesktopDevice.adaptive(context),
///     home: const Text('Films'),
///   );
/// }
/// ```
enum RetroDesktopDevice {
  /// A computer: fields 34 high, rows of a menu 40.
  desktop(RetroDesktopDensity.compact),

  /// A phone or a tablet: fields 40 high, rows of a menu 42. On a computer that is used with a finger, such as a
  /// till, a mouse gets the same room.
  mobile(RetroDesktopDensity.standard);

  const RetroDesktopDevice(this.density);

  /// How large the components are.
  final RetroDesktopDensity density;

  /// The one for the device at [context]: [mobile] on a phone and a tablet, also
  /// in their browsers, and [desktop] on a computer, however small the window
  /// is.
  ///
  /// [context] is rebuilt when the answer changes.
  static RetroDesktopDevice adaptive(BuildContext context) =>
      RawInput.forPlatform(RawPlatformScope.of(context)) == RawInput.pointer
      ? desktop
      : mobile;
}
