import 'package:flutter/widgets.dart';

/// How far in from its sides a row keeps its text and its focus: a list
/// group's rule's width, which the group draws over its rows' sides; zero
/// outside a group.
class BrutalRowInset extends InheritedWidget {
  /// [inset] for the row in [child].
  const BrutalRowInset({super.key, required this.inset, required super.child});

  /// The space at each side.
  final double inset;

  /// The nearest inset; zero outside a group.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BrutalRowInset>()?.inset ?? 0;

  @override
  bool updateShouldNotify(BrutalRowInset old) => inset != old.inset;
}

/// [row] running to its group's sides under a rule [inset] wide: a row that
/// [keepsTextClear] keeps its text clears of the rule itself; any other stands
/// inside the rule, as it would in a frame.
Widget brutalToSides(
  Widget row,
  double inset, {
  bool? keepsTextClear,
  @Deprecated('Use keepsTextClear. This was deprecated in brutal_ui 4.1.0.')
  bool? keepsRoom,
}) {
  assert(keepsTextClear != null || keepsRoom != null);
  keepsTextClear ??= keepsRoom!;
  return keepsTextClear
      ? BrutalRowInset(inset: inset, child: row)
      : BrutalRowInset(
          inset: 0,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: inset),
            child: row,
          ),
        );
}
