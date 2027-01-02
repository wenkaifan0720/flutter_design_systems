import 'package:flutter/widgets.dart';

/// Says that the [Win95Paint]s in it are pieces of one control, such as the rows
/// of a list, so that their dots are counted from the corner of that control.
/// Elsewhere each counts from its own corner.
class Win95DotOrigin extends InheritedWidget {
  /// Counts the dots in [child] from the corner of [control].
  const Win95DotOrigin({
    super.key,
    required this.control,
    required super.child,
  });

  /// The control, which is around [child].
  final BuildContext control;

  /// The control that the widget at [context] is a part of; null when it is
  /// one itself.
  static BuildContext? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Win95DotOrigin>()?.control;

  @override
  bool updateShouldNotify(Win95DotOrigin oldWidget) =>
      control != oldWidget.control;
}
