import 'package:flutter/widgets.dart';

/// Marks what a pressable card holds, so a chart in it lets a tap reach the
/// card.
class ExpressiveCardTaps extends InheritedWidget {
  /// Marks [child] as held by a card that takes a tap.
  const ExpressiveCardTaps({required super.child, super.key});

  /// Whether a pressable card holds [context].
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ExpressiveCardTaps>() != null;

  @override
  bool updateShouldNotify(ExpressiveCardTaps oldWidget) => false;
}
