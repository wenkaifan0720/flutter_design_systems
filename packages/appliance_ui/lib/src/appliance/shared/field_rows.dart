import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The list that opens from a field. Its messages begin where the field's
/// text does.
class ApplianceFieldRows extends InheritedWidget {
  /// Marks [child] as the list of a field.
  const ApplianceFieldRows({super.key, required super.child});

  /// The inset of a message in the list's plate.
  static double insetOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ApplianceFieldRows>() == null
      ? ApplianceSpacing.medium
      : ApplianceSpacing.medium - ApplianceSpacing.tight;

  @override
  bool updateShouldNotify(ApplianceFieldRows oldWidget) => false;
}
