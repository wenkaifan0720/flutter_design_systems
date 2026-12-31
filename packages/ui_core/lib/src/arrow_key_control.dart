/// Marks a control that uses the arrow keys itself, for a toolbar.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'toolbar.dart' show RawToolbar;

/// Marks a control that uses the arrow keys itself, such as a slider that you
/// draw: in a [RawToolbar], Tab goes on from it to the next control.
///
/// In a toolbar the arrow keys move between the controls, and Tab leaves it.
/// From a control that keeps the arrow keys, the ones after it could not be
/// reached. Text fields and the sliders, ratings, radio groups and dates of
/// ui_core need no mark.
///
/// Put it round the [Focus] of the control. Outside a toolbar it does nothing.
///
/// ```dart
/// RawArrowKeyControl(
///   child: Focus(
///     onKeyEvent: turnDial,
///     child: SizedBox.square(dimension: 48, child: dial),
///   ),
/// )
/// ```
///
/// {@category Accessibility}
class RawArrowKeyControl extends InheritedWidget {
  /// Marks the control in [child].
  const RawArrowKeyControl({super.key, this.axis, required super.child});

  /// Which arrow keys the control uses: Left and Right for [Axis.horizontal],
  /// Up and Down for [Axis.vertical], all four for null.
  final Axis? axis;

  @override
  bool updateShouldNotify(RawArrowKeyControl oldWidget) => false;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Axis>('axis', axis, defaultValue: null));
  }
}
