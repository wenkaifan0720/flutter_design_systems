import 'package:flutter/widgets.dart';

/// Marks the button under it as the control that holds a part's value while
/// the part is in error, so the button says it is invalid (a file upload's
/// choose button). Helper buttons never read it.
class CyberdeckValueError extends InheritedWidget {
  /// Marks [child]'s button invalid while [error] is true.
  const CyberdeckValueError({
    super.key,
    required this.error,
    required super.child,
  });

  /// Whether the part the button holds the value of is in error.
  final bool error;

  /// Whether the button at [context] holds the value of a part in error.
  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<CyberdeckValueError>()
          ?.error ??
      false;

  @override
  bool updateShouldNotify(CyberdeckValueError old) => old.error != error;
}
