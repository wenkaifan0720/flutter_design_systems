import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/theme.dart';

/// Two areas with a bar between them that the user can drag, such as a
/// [MacOs9Tree] beside a [MacOs9Table].
///
/// ```dart
/// MacOs9SplitView(
///   initialFraction: 0.3,
///   first: const Folders(),
///   second: const Files(),
/// )
/// ```
///
/// {@category Windows}
class MacOs9SplitView extends StatelessWidget {
  /// [first] and [second] with a bar between.
  const MacOs9SplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = 0.5,
    this.onChanged,
    this.minFirst = 40,
    this.minSecond = 40,
    this.semanticLabel,
  });

  /// The area at the start or at the top.
  final Widget first;

  /// The other area.
  final Widget second;

  /// Whether the areas are side by side ([Axis.horizontal]) or one above the
  /// other.
  final Axis axis;

  /// The share of [first], from 0 to 1. Null lets it keep the share itself, from
  /// [initialFraction] on.
  final double? fraction;

  /// The share of [first] at the start, when [fraction] is null.
  final double initialFraction;

  /// Called with the new share of [first] when the user moves the bar.
  final ValueChanged<double>? onChanged;

  /// The smallest size of [first].
  final double minFirst;

  /// The smallest size of [second].
  final double minSecond;

  /// The name of the bar for a screen reader.
  final String? semanticLabel;

  // How wide the bar is, in pixels.
  static const int _bar = 7;

  @override
  Widget build(BuildContext context) {
    final grid = MacOs9Grid.of(context);
    final c = MacOs9Theme.of(context).colors;
    return RawSplitView(
      first: first,
      second: second,
      axis: axis,
      fraction: fraction,
      initialFraction: initialFraction,
      onChanged: onChanged,
      minFirst: minFirst,
      minSecond: minSecond,
      semanticLabel: semanticLabel,
      dividerThickness: grid.size(_bar),
      hitExtent: MacOs9Theme.isTouched(context) ? 24 : grid.size(_bar),
      dividerBuilder: (context, states, _) => MacOs9Paint(
        painter: (canvas) {
          final s = c.shades;
          final across = axis == Axis.horizontal;
          final length = across ? canvas.height : canvas.width;
          // [x] is across the bar, [y] along it.
          void rect(int x, int y, int w, int h, Color color) => across
              ? canvas.rect(x, y, w, h, color)
              : canvas.rect(y, x, h, w, color);
          final dark =
              states.contains(WidgetState.dragged) ||
              states.contains(WidgetState.pressed);
          rect(0, 0, _bar, length, s[0]);
          rect(1, 0, _bar - 2, length, dark ? s[7] : c.frame);
          rect(1, 0, 1, length, dark ? s[5] : s[15]);
          rect(_bar - 2, 0, 1, length, s[9]);
          // Ridges in its middle.
          for (var y = (length - 12) ~/ 2; y < (length + 12) ~/ 2; y += 3) {
            if (y < 0) break;
            rect(2, y, 3, 1, s[15]);
            rect(2, y + 1, 3, 1, s[7]);
          }
          if (states.contains(WidgetState.focused)) {
            rect(0, 0, 1, length, c.focus);
            rect(_bar - 1, 0, 1, length, c.focus);
          }
        },
        child: const SizedBox.expand(),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal))
      ..add(DoubleProperty('fraction', fraction, defaultValue: null))
      ..add(DoubleProperty('initialFraction', initialFraction))
      ..add(DoubleProperty('minFirst', minFirst))
      ..add(DoubleProperty('minSecond', minSecond))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
