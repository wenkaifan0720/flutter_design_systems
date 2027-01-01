import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawDensity, RawInput, RawPlatformScope;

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
///   Widget build(BuildContext context) => CarbonApp(
///     device: CarbonDevice.adaptive(context),
///     home: const Text('Films'),
///   );
/// }
/// ```
///
/// {@category Theme}
enum CarbonDevice {
  /// A computer: fields 40 high, text 14.
  desktop(RawDensity.compact),

  /// A phone or a tablet: fields 48 high, text 16, and nothing to press is
  /// smaller than 44. On a computer that is used with a finger, such as a
  /// till, a mouse gets the same room.
  mobile(RawDensity.standard);

  const CarbonDevice(this.density);

  /// How large the components are.
  final RawDensity density;

  /// The one for the device at [context]: [mobile] on a phone and a tablet, also
  /// in their browsers, and [desktop] on a computer, however small the window
  /// is.
  ///
  /// [context] is rebuilt when the answer changes.
  static CarbonDevice adaptive(BuildContext context) =>
      RawInput.forPlatform(RawPlatformScope.of(context)) == RawInput.pointer
      ? desktop
      : mobile;
}
