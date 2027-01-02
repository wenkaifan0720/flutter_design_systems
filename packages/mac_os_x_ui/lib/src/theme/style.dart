import 'package:ui_core/ui_core.dart';

/// The style of one component, or of all of a kind, as in
/// [MacOsXThemeData.buttonStyle]; a component's own style wins.
///
/// The `style` of each component says what it uses.
///
/// ```dart
/// MacOsXButton(
///   style: const MacOsXStyle(minimumSize: WidgetStatePropertyAll(Size(90, 21))),
///   onPressed: browse,
///   child: const Text('Browse…'),
/// )
/// ```
///
/// {@category Theme}
typedef MacOsXStyle = RawStyle;
