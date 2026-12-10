import 'package:flutter/widgets.dart';

/// Tells the one pressable below it, the key that holds a part's value (a
/// file upload's choose key), that the value is wrong: it says it is invalid
/// as a checkbox in error does. Other keys of a part in error stay neutral.
class ComicValueError extends InheritedWidget {
  /// Marks the pressable in [child] as in error when [error].
  const ComicValueError({super.key, required this.error, required super.child});

  /// Whether the value the key holds is wrong.
  final bool error;

  /// Whether a [ComicValueError] above [context] says the value is wrong.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicValueError>()?.error ??
      false;

  @override
  bool updateShouldNotify(ComicValueError oldWidget) =>
      error != oldWidget.error;
}
