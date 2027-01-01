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
///   Widget build(BuildContext context) => MinimalApp(
///     device: MinimalDevice.adaptive(context),
///     home: const Text('Films'),
///   );
/// }
/// ```
enum MinimalDevice {
  /// A computer: controls 28 high, rows of a menu 32.
  desktop(MinimalDensity.compact),

  /// A phone or a tablet: controls 32 high, rows of a menu 40. On a computer that is used with a finger, such as a
  /// till, a mouse gets the same room.
  mobile(MinimalDensity.standard);

  const MinimalDevice(this.density);

  /// How large the components are.
  final MinimalDensity density;

  /// The one for the device at [context]: [mobile] on a phone and a tablet, also
  /// in their browsers, and [desktop] on a computer, however small the window
  /// is.
  ///
  /// [context] is rebuilt when the answer changes.
  static MinimalDevice adaptive(BuildContext context) =>
      RawInput.forPlatform(RawPlatformScope.of(context)) == RawInput.pointer
      ? desktop
      : mobile;
}
