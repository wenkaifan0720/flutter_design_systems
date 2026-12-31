import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The list that opens from a field. The labels of its rows begin where the
/// field's text does.
class LacquerFieldRows extends InheritedWidget {
  /// Marks [child] as the list of a field.
  const LacquerFieldRows({super.key, required super.child});

  /// The inset of a row in the panel: [menu], or in the list of a field what
  /// the panel leaves of the field's.
  static double insetOf(BuildContext context, {required double menu}) =>
      context.dependOnInheritedWidgetOfExactType<LacquerFieldRows>() == null
      ? menu
      : 10 + LacquerTheme.of(context).density.paddingDelta / 2;

  @override
  bool updateShouldNotify(LacquerFieldRows oldWidget) => false;
}
