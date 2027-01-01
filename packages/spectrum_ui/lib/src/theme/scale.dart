import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The device that the components are made for, a computer or a phone and a
/// tablet. It sets their [scale] and nothing else: a menu is a menu on both.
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
///   Widget build(BuildContext context) => SpectrumApp(
///     device: SpectrumDevice.adaptive(context),
///     home: const Text('Films'),
///   );
/// }
/// ```
///
/// {@category Theme}
enum SpectrumDevice {
  /// A computer: a button is 32 tall and its text 14.
  desktop(SpectrumScale.medium),

  /// A phone or a tablet: a button is 40 tall and its text 17.
  mobile(SpectrumScale.large);

  const SpectrumDevice(this.scale);

  /// The size of all components.
  final SpectrumScale scale;

  /// The one for the device at [context]: [mobile] on a phone and a tablet, also
  /// in their browsers, and [desktop] on a computer, however small the window
  /// is.
  ///
  /// [context] is rebuilt when the answer changes.
  static SpectrumDevice adaptive(BuildContext context) =>
      RawDevice.of(context) == RawDevice.desktop ? desktop : mobile;
}

/// The size of all components: normal for a mouse, a quarter larger for touch.
/// [SpectrumDevice] sets it.
///
/// {@category Theme}
enum SpectrumScale {
  /// For a mouse or a trackpad: a button is 32 tall and its text 14.
  medium(1, 14),

  /// For touch: a button is 40 tall and its text 17.
  large(1.25, 17);

  const SpectrumScale(this.factor, this.fontSize);

  /// What a size is multiplied by.
  final double factor;

  /// The text size of a medium control.
  final double fontSize;

  /// The scale for the device of [context]: [large] on Android, iOS and
  /// Fuchsia, also in a browser, and [medium] on a desktop.
  static SpectrumScale of(BuildContext context) =>
      RawTapTargets.of(context).inputOn(RawPlatformScope.of(context)) ==
          RawInput.touch
      ? large
      : medium;
}

/// The size of a control.
///
/// {@category Theme}
enum SpectrumSize {
  /// Extra small, 20 tall.
  xs(20, 14, -2),

  /// Small, 24 tall.
  s(24, 14, -1),

  /// Medium, 32 tall, the default.
  m(32, 16, 0),

  /// Large, 40 tall.
  l(40, 18, 1),

  /// Extra large, 48 tall.
  xl(48, 20, 2);

  const SpectrumSize(this.height, this.box, this.step);

  /// The height of a button or a field, before [SpectrumScale].
  final double height;

  /// The size of a checkbox, before [SpectrumScale].
  final double box;

  /// How many steps its text is larger than the medium one.
  final int step;

  /// The next smaller size; for the smallest, itself.
  SpectrumSize get smaller => values[index == 0 ? 0 : index - 1];
}
