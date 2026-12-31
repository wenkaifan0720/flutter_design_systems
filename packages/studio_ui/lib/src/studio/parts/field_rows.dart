import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The list that opens from a field. The labels of its rows begin where the
/// field's text does.
class StudioFieldRows extends InheritedWidget {
  /// Marks [child] as the list of a field.
  const StudioFieldRows({super.key, required super.child});

  /// The inset of a row's label, inside the list's rim.
  static double insetOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StudioFieldRows>() == null
      ? StudioSpacing.medium + StudioSpacing.hair - StudioMetrics.recessInset
      : StudioSpacing.medium - StudioMetrics.recessInset;

  @override
  bool updateShouldNotify(StudioFieldRows oldWidget) => false;
}
