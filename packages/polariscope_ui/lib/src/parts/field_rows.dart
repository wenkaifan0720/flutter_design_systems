import 'package:flutter/widgets.dart';

/// The list that opens from a field. The labels of its rows begin where the
/// field's text does.
class PolariscopeFieldRows extends InheritedWidget {
  /// Marks [child] as the list of a field.
  const PolariscopeFieldRows({super.key, required super.child});

  /// The inset of a row's label: [field] in the list of a field, else [menu].
  static double insetOf(
    BuildContext context, {
    required double menu,
    required double field,
  }) =>
      context.dependOnInheritedWidgetOfExactType<PolariscopeFieldRows>() == null
      ? menu
      : field;

  @override
  bool updateShouldNotify(PolariscopeFieldRows oldWidget) => false;
}
