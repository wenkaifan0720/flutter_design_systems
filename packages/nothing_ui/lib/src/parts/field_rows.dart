import 'package:flutter/widgets.dart';

/// The list that opens from a field. The labels of its rows, where no tick is
/// before them, begin where the field's text does.
class NothingFieldRows extends InheritedWidget {
  /// Marks [child] as the list of a field.
  const NothingFieldRows({super.key, required super.child});

  /// The inset of a row's label: [field] in the list of a field, else [menu].
  static double insetOf(
    BuildContext context, {
    required double menu,
    required double field,
  }) => context.dependOnInheritedWidgetOfExactType<NothingFieldRows>() == null
      ? menu
      : field;

  @override
  bool updateShouldNotify(NothingFieldRows oldWidget) => false;
}
