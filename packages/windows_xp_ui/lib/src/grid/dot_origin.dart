import 'package:flutter/widgets.dart';

/// Says that the [WinXpPaint]s in it are parts of one control, such as the rows
/// of a list, so that their dots are counted from the corner of that control.
/// Elsewhere each counts from its own corner.
class WinXpDotOrigin extends InheritedWidget {
  /// Counts the dots in [child] from the corner of [control].
  const WinXpDotOrigin({
    super.key,
    required this.control,
    required super.child,
  });

  /// The control, which is around [child].
  final BuildContext control;

  /// The control that the widget at [context] is a part of; null when it is
  /// one itself.
  static BuildContext? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WinXpDotOrigin>()?.control;

  @override
  bool updateShouldNotify(WinXpDotOrigin oldWidget) =>
      control != oldWidget.control;
}
