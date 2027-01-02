import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';

/// The style of one component, or of all of a kind, as in
/// [MacOs9ThemeData.buttonStyle]; a component's own style wins.
///
/// [RawStyle.padding] and [RawStyle.minimumSize] are rounded to whole pixels of
/// the grid. The `style` of each component says what it uses.
///
/// ```dart
/// MacOs9Button(
///   style: const MacOs9Style(minimumSize: WidgetStatePropertyAll(Size(90, 20))),
///   onPressed: browse,
///   child: const Text('Browse…'),
/// )
/// ```
///
/// {@category Theme}
typedef MacOs9Style = RawStyle;

/// A padding in whole pixels.
///
/// {@category Theme}
typedef MacOs9Insets = ({int left, int top, int right, int bottom});

/// Reads the [MacOs9Style]s of a component for its states, for components of
/// your own. Sizes are in whole pixels.
///
/// ```dart
/// final look = MacOs9StyleOf([style, theme.buttonStyle], states);
/// final color = look.foregroundColor ?? theme.colors.text;
/// ```
///
/// {@category Theme}
class MacOs9StyleOf extends RawStyleOf {
  /// Reads [layers] at [states]. The first layer that sets a value wins.
  const MacOs9StyleOf(super.layers, super.states);

  /// [padding] in whole pixels of [grid]; null when no style sets one.
  MacOs9Insets? pixelPadding(MacOs9Grid grid, TextDirection direction) {
    final room = padding(direction);
    if (room == null) return null;
    int whole(double v) => math.max(0, grid.round(v));
    return (
      left: whole(room.left),
      top: whole(room.top),
      right: whole(room.right),
      bottom: whole(room.bottom),
    );
  }

  /// [minimumSize] in pixels of [grid], rounded up; null when no style sets one.
  (int, int)? pixelMinimumSize(MacOs9Grid grid) {
    final least = minimumSize;
    if (least == null) return null;
    return (grid.ceil(least.width), grid.ceil(least.height));
  }

  /// [base] with [textStyle] over it.
  TextStyle text(TextStyle base) => base.merge(textStyle);
}
