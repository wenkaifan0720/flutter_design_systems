import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawInput, RawPlatformScope;

/// The device that the components are made for. It sets their height and the least
/// size that can be pressed, and nothing else.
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
///   Widget build(BuildContext context) => TermApp(
///     device: TermDevice.adaptive(context),
///     home: const Text('Films'),
///   );
/// }
/// ```
enum TermDevice {
  /// A computer: a row is one line high.
  desktop,

  /// A phone or a tablet: a row is two lines high. On a computer that is used with a finger, such as a
  /// till, a mouse gets the same room.
  mobile;

  /// The one for the device at [context]: [mobile] on a phone and a tablet, also
  /// in their browsers, and [desktop] on a computer, however small the window
  /// is.
  ///
  /// [context] is rebuilt when the answer changes.
  static TermDevice adaptive(BuildContext context) =>
      RawInput.forPlatform(RawPlatformScope.of(context)) == RawInput.pointer
      ? desktop
      : mobile;
}
