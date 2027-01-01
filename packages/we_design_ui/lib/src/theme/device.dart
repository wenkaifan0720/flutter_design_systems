import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'text_theme.dart';

/// The device that the components are made for. It sets their height, the size of
/// their text and the least size that can be pressed, and nothing else.
///
/// WeUI itself is made for a phone. The sizes for a computer are this package's.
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
///   Widget build(BuildContext context) => WeApp(
///     device: WeDevice.adaptive(context),
///     home: const Text('Films'),
///   );
/// }
/// ```
///
/// {@category Theme}
enum WeDevice {
  /// A computer: fields and rows 44 high, buttons 40, rows of a menu 36, and text
  /// of 15.
  desktop,

  /// A phone or a tablet, as WeUI has it: fields and rows 56 high, buttons and
  /// rows of a menu 48, and text of 17. On a computer that is used with a finger,
  /// such as a till, a mouse gets the same room.
  mobile;

  /// The one for the device at [context]: [mobile] on a phone and a tablet, also
  /// in their browsers, and [desktop] on a computer, however small the window
  /// is.
  ///
  /// [context] is rebuilt when the answer changes.
  static WeDevice adaptive(BuildContext context) =>
      RawInput.forPlatform(RawPlatformScope.of(context)) == RawInput.pointer
      ? desktop
      : mobile;
}

/// [text] in the sizes for a computer: 15 where a phone has 17, on lines of 20.
WeTextTheme weDesktopText(WeTextTheme text) {
  TextStyle s(TextStyle own, double size, [double height = 1]) => own.copyWith(
    fontSize: own.fontSize == null ? null : own.fontSize! * size,
    height: own.height == null ? null : own.height! * height,
  );
  return text.copyWith(
    title: s(text.title, 16 / 17),
    body: s(text.body, 15 / 17, 17 / 18),
    reading: s(text.reading, 15 / 17),
    secondary: s(text.secondary, 13 / 14),
    label: s(text.label, 15 / 17, 17 / 18),
    smallLabel: s(text.smallLabel, 13 / 14, 126 / 130),
    code: s(text.code, 13 / 14),
  );
}
