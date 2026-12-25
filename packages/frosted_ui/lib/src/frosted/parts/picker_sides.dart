import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'cap.dart';

/// Round a picker in a card laid sideways, where the window is too short for
/// the title, the picker's head and the acts to stand over and under its days
/// (a phone on its side): they stand at its start and the days beside them. A
/// picker that finds it hands its head and its days over apart ([lay]).
/// Plumbing of the pickers.
class FrostedPickerSides extends InheritedWidget {
  /// Lays the picker in [child] beside [title], [below] and [acts].
  const FrostedPickerSides({
    required this.room,
    required this.daysWidth,
    required this.title,
    required this.below,
    required this.acts,
    required super.child,
    super.key,
  });

  /// The height the card holds between its insets.
  final double room;

  /// The width the days take, the rest being the head's.
  final double daysWidth;

  /// The card's title; null for none.
  final Widget? title;

  /// What stands under the picker's head, such as a time; null for nothing.
  final Widget? below;

  /// The card's acts, always in sight at the start's foot.
  final Widget acts;

  /// The room between the start and the days.
  static const double gap = FrostedSpacing.s24;

  /// The one round [context]; null in a card that stands upright.
  static FrostedPickerSides? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedPickerSides>();

  /// How far apart weeks stand so that six fit under weekdays [weekdays]
  /// tall: the touch target at the least, [most] at the most.
  double weekIn(
    BuildContext context, {
    required double weekdays,
    required double most,
  }) {
    final target = FrostedBreakpoints.hitTargetOf(context);
    return target >= most
        ? most
        : ((room - weekdays) / 6).clamp(target, most).toDouble();
  }

  /// The title, [head], [below] and the acts at the start, [days] beside
  /// them; what outgrows the card's height scrolls, the acts staying.
  Widget lay(BuildContext context, {required Widget days, Widget? head}) {
    // Read and walked by the keyboard as in a card that stands upright: the
    // days before what follows them.
    Widget part(double order, Widget child) => FocusTraversalOrder(
      order: NumericFocusOrder(order),
      child: FocusTraversalGroup(
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          sortKey: OrdinalSortKey(order),
          child: child,
        ),
      ),
    );
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: SizedBox(
        height: room,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: FrostedSpacing.s16,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: FrostedSpacing.s16,
                        children: [
                          if (title != null || head != null)
                            part(
                              0,
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: FrostedSpacing.s8,
                                children: [?title, ?head],
                              ),
                            ),
                          if (below case final below?) part(2, below),
                        ],
                      ),
                    ),
                  ),
                  // Over a keyboard, stacked acts leave a field's height to
                  // what is typed.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: math.max(
                        0,
                        room - FrostedSpacing.s16 - frostedFieldHeight(context),
                      ),
                    ),
                    child: SingleChildScrollView(child: part(3, acts)),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: daysWidth,
              child: part(1, SingleChildScrollView(child: days)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool updateShouldNotify(FrostedPickerSides old) =>
      room != old.room ||
      daysWidth != old.daysWidth ||
      title != old.title ||
      below != old.below ||
      acts != old.acts;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('room', room))
      ..add(DoubleProperty('daysWidth', daysWidth));
  }
}
