import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawInput, RawPlatformScope;

import 'density.dart';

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
///   Widget build(BuildContext context) => LedgerApp(
///     device: LedgerDevice.adaptive(context),
///     currency: 'EUR',
///     home: const Text('Films'),
///   );
/// }
/// ```
enum LedgerDevice {
  /// A computer: controls 40 high, round buttons 32.
  desktop(LedgerDensity.compact),

  /// A phone or a tablet: controls 48 high, round buttons 40. On a computer that is used with a finger, such as a
  /// till, a mouse gets the same room.
  mobile(LedgerDensity.standard);

  const LedgerDevice(this.density);

  /// How large the components are.
  final LedgerDensity density;

  /// The one for the device at [context]: [mobile] on a phone and a tablet, also
  /// in their browsers, and [desktop] on a computer, however small the window
  /// is.
  ///
  /// [context] is rebuilt when the answer changes.
  static LedgerDevice adaptive(BuildContext context) =>
      RawInput.forPlatform(RawPlatformScope.of(context)) == RawInput.pointer
      ? desktop
      : mobile;
}
