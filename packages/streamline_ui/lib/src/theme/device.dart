import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawInput, RawPlatformScope;

import 'theme.dart' show StreamlineDensity;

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
///   Widget build(BuildContext context) => StreamlineApp(
///     device: StreamlineDevice.adaptive(context),
///     home: const Text('Films'),
///   );
/// }
/// ```
///
/// {@category Theme}
enum StreamlineDevice {
  /// A computer: buttons 40 high, fields 42 and rows of a menu 36.
  desktop(StreamlineDensity.compact),

  /// A phone or a tablet: buttons 48 high, fields 50 and rows of a menu 44. On a
  /// computer that is used with a finger, such as a till, a mouse gets the same
  /// room.
  mobile(StreamlineDensity.standard);

  const StreamlineDevice(this.density);

  /// How large the components are.
  final StreamlineDensity density;

  /// The one for the device at [context]: [mobile] on a phone and a tablet, also
  /// in their browsers, and [desktop] on a computer, however small the window
  /// is.
  ///
  /// [context] is rebuilt when the answer changes.
  static StreamlineDevice adaptive(BuildContext context) =>
      RawInput.forPlatform(RawPlatformScope.of(context)) == RawInput.pointer
      ? desktop
      : mobile;
}
