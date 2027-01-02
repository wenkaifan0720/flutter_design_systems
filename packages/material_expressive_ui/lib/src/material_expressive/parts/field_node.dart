/// Tells a text field that it belongs to a select.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Tells the text fields in it whether the list of their select is open, for a
/// screen reader.
class ExpressiveFieldNodeHost extends InheritedWidget {
  /// Fields in [child] whose list is [expanded].
  const ExpressiveFieldNodeHost({
    required this.expanded,
    required super.child,
    super.key,
  });

  /// Whether the list is open.
  final bool expanded;

  /// Whether the list is open; null for a field that belongs to no select.
  static bool? expandedOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ExpressiveFieldNodeHost>()
      ?.expanded;

  @override
  bool updateShouldNotify(ExpressiveFieldNodeHost oldWidget) =>
      expanded != oldWidget.expanded;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('expanded', value: expanded, ifTrue: 'expanded'),
    );
  }
}

/// Puts a button before or after the text of the text field in it, on the line of
/// the text.
class ExpressiveFieldSide extends InheritedWidget {
  /// Gives the field in [child] a [button].
  const ExpressiveFieldSide({
    required this.button,
    this.isStart = true,
    this.textDirection,
    required super.child,
    super.key,
  });

  /// The button, which reaches to the edge of the field; null for none.
  final Widget? button;

  /// Whether it is before the text.
  final bool isStart;

  /// The direction of the text and of what is beside it; that of the app when
  /// null. The label and the help text keep that of the app.
  final TextDirection? textDirection;

  /// The one above a field; null when there is none.
  static ExpressiveFieldSide? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ExpressiveFieldSide>();

  @override
  bool updateShouldNotify(ExpressiveFieldSide oldWidget) =>
      button != oldWidget.button ||
      isStart != oldWidget.isStart ||
      textDirection != oldWidget.textDirection;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('isStart', value: isStart, ifFalse: 'at the end'))
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: null,
        ),
      );
  }
}
