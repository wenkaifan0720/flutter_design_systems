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
/// class FilmsApp extends StatelessWidget {
///   const FilmsApp({super.key});
///
///   @override
///   Widget build(BuildContext context) => NeumorphicApp(
///     device: NeumorphicDevice.adaptive(context),
///     home: const Text('Films'),
///   );
/// }
/// ```
enum NeumorphicDevice {
  /// A computer: controls and rows of a menu 40 high.
  desktop(NeumorphicDensity.compact),

  /// A phone or a tablet: controls and rows of a menu 48 high. On a computer that is used with a finger, such as a
  /// till, a mouse gets the same room.
  mobile(NeumorphicDensity.standard);

  const NeumorphicDevice(this.density);

  /// How large the components are.
  final NeumorphicDensity density;

  /// The one for the device at [context]: [mobile] on a phone and a tablet, also
  /// in their browsers, and [desktop] on a computer, however small the window
  /// is.
  ///
  /// [context] is rebuilt when the answer changes.
  static NeumorphicDevice adaptive(BuildContext context) =>
      RawInput.forPlatform(RawPlatformScope.of(context)) == RawInput.pointer
      ? desktop
      : mobile;
}
